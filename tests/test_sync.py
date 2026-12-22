import base64
import hashlib
import io
import json
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile
import unittest
from unittest.mock import patch

from scripts import sync

ROOT = Path(__file__).resolve().parents[1]


def sha(data):
    return hashlib.sha256(data).hexdigest()


def archive(prefix, files):
    data = io.BytesIO()
    with tarfile.open(fileobj=data, mode="w:gz") as tar:
        for name, payload in files.items():
            info = tarfile.TarInfo(prefix + name)
            info.size = len(payload)
            tar.addfile(info, io.BytesIO(payload))
    return data.getvalue()


class Release:
    """Offline fixtures for the actual public URL and checksum conventions."""

    def __init__(self, repo, version="90.10.3"):
        package = sync.TOOLS[repo][0]
        self.version = version
        self.npm = {
            "name": f"@cognelis/{package}",
            "version": version,
            "repository": {"url": f"git+https://github.com/cognelis/{repo}.git"},
        }
        self.release = {"tag_name": "v" + version, "draft": False, "prerelease": False, "assets": []}
        self.files = {}
        if repo in ("jira-cli", "redis-cli"):
            manifest = json.dumps(self.npm).encode()
            files = {"package.json": manifest, f"bin/{package}.js": b"CLI", "skills/demo": b"Skill"}
            npm = archive("package/", files)
            self.npm["dist"] = {"integrity": "sha512-" + base64.b64encode(hashlib.sha512(npm).digest()).decode()}
            self.files[f"cognelis-{package}-{version}.tgz"] = npm
            if repo == "redis-cli":
                files["package-lock.json"] = manifest
                self.source = archive(f"redis-cli-{version}/", files)
        else:
            for os in ("darwin", "linux"):
                for arch in ("amd64", "arm64"):
                    name = f"{repo}-{os}-{arch}"
                    if repo == "argocd-cli":
                        name = f"{repo}-{version}-{os}-{arch.replace('amd64', 'x64')}.tgz"
                    self.files[name] = name.encode()
            sums = [f"{sha(data)}  {name}\n" for name, data in self.files.items()]
            self.manifest = "SHA256SUMS" if repo == "argocd-cli" else "checksums.txt"
            self.files[self.manifest] = "".join(reversed(sums)).encode()
        self.record_assets()
        self.repo = repo

    def record_assets(self):
        self.release["assets"] = [
            {"name": name, "digest": "sha256:" + sha(data), "size": len(data), "state": "uploaded"}
            for name, data in self.files.items()
        ]

    def download(self, url, *, sha_only=False, size=None):
        if url == f'https://registry.npmjs.org/{self.npm["name"].replace("/", "%2f")}/latest':
            return json.dumps(self.npm).encode()
        if url == f"https://api.github.com/repos/cognelis/{self.repo}/releases/latest":
            return json.dumps(self.release).encode()
        if url == f"https://github.com/cognelis/redis-cli/archive/refs/tags/v{self.version}.tar.gz":
            return sha(self.source) if sha_only else self.source
        prefix = f"https://github.com/cognelis/{self.repo}/releases/download/v{self.version}/"
        if not url.startswith(prefix):
            raise AssertionError(url)
        data = self.files[url.removeprefix(prefix)]
        return sha(data) if sha_only else data


class SyncTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.formulae = self.root / "Formula"
        shutil.copytree(sync.FORMULAE, self.formulae)
        patcher = patch.object(sync, "FORMULAE", self.formulae)
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_all_six_upgrades_and_replays(self):
        for repo, (_, formula) in sync.TOOLS.items():
            release = Release(repo)
            path = sync.formula_path(repo)
            before = path.read_text()
            with self.subTest(repo=repo), patch.object(sync, "download", release.download):
                self.assertEqual(sync.prepare(repo, "v" + release.version), formula)
                after = path.read_text()
                self.assertNotEqual(before, after)
                self.assertEqual(sync.current(after), release.version)
                self.assertEqual(before.split("def install")[1], after.split("def install")[1])
                for url, digest in sync.PAIR.findall(after):
                    self.assertEqual(digest, release.download(url.replace("#{release}", release.version), sha_only=True))
                sync.prepare(repo, "")
                self.assertEqual(path.read_text(), after)

    def reject(self, release, tag=""):
        path = sync.formula_path(release.repo)
        before = path.read_bytes()
        with patch.object(sync, "download", release.download), self.assertRaises(ValueError):
            sync.prepare(release.repo, tag)
        self.assertEqual(path.read_bytes(), before)

    def test_reject_downgrade_changed_pins_and_wrong_tag(self):
        self.reject(Release("jira-cli", "0.0.0"))
        self.reject(Release("signoz-cli", sync.current(sync.formula_path("signoz-cli").read_text())))
        self.reject(Release("signoz-cli"), "v0.0.1")
        self.reject(Release("signoz-cli"), "v90.10.3\ninvalid")
        self.reject(Release("mongodb-cli", "90.10.3-rc.1"))

    def test_reject_ineligible_or_unrelated_release(self):
        for key, value in (("draft", True), ("prerelease", True), ("tag_name", "v90.10.2")):
            release = Release("langfuse-cli")
            release.release[key] = value
            self.reject(release)
        release = Release("jira-cli")
        release.npm["repository"]["url"] = "https://example.org/wrong"
        self.reject(release)

    def test_reject_invalid_manifest_or_binary(self):
        for transform in (lambda data: data.splitlines()[0], lambda data: data + data,
                          lambda data: b"invalid", lambda data: b"1" * 64 + data[64:]):
            release = Release("argocd-cli")
            release.files[release.manifest] = transform(release.files[release.manifest])
            release.record_assets()
            self.reject(release)
        release = Release("mongodb-cli")
        release.files["mongodb-cli-linux-arm64"] = b"replacement"
        self.reject(release)

    def test_reject_npm_or_redys_source_mismatch(self):
        for repo in ("jira-cli", "redis-cli"):
            release = Release(repo)
            release.npm["dist"]["integrity"] = "sha512-different"
            self.reject(release)
        release = Release("redis-cli")
        files = sync.package_files(release.source, f"redis-cli-{release.version}/")
        files["bin/redys-cli.js"] = b"changed"
        release.source = archive(f"redis-cli-{release.version}/", files)
        self.reject(release)

    def test_refuse_ambiguous_formula(self):
        path = sync.formula_path("argocd-cli")
        path.write_text(path.read_text().replace("linux-arm64", "darwin-arm64"))
        self.reject(Release("argocd-cli"))

    def test_selection_isolated_and_numerical(self):
        def fetch(repo):
            if repo == "jira-cli":
                raise OSError("temporary npm error")
            if repo == "signoz-cli":
                return {"version": "90.1.0"}
            return {"version": sync.current(sync.formula_path(repo).read_text())}
        with patch.object(sync, "npm_release", fetch):
            self.assertEqual(sync.plan(False), ["jira-cli", "signoz-cli"])
        self.assertGreater(sync.version_key("1.10.0"), sync.version_key("1.9.9"))

    def test_wait_for_npm_visibility(self):
        release = Release("jira-cli")
        with patch.object(sync, "npm_release", side_effect=[{"version": "0.0.1"}, release.npm]), \
                patch.object(sync, "download", release.download), patch.object(sync.time, "sleep") as wait:
            sync.prepare("jira-cli", "v" + release.version)
            wait.assert_called_once_with(5)

    def test_npm_tag_can_appear_after_two_minutes(self):
        release = Release("argocd-cli")
        elapsed = 0

        def advance(seconds):
            nonlocal elapsed
            elapsed += seconds

        def fetch(repo):
            return release.npm if elapsed >= 126 else {"version": "0.6.0"}

        with patch.object(sync, "npm_release", fetch), patch.object(sync.time, "sleep", advance), \
                patch.object(sync, "download", release.download):
            sync.prepare(release.repo, "v" + release.version)
        self.assertEqual(sync.current(sync.formula_path(release.repo).read_text()), release.version)
        self.assertLessEqual(elapsed, 300)

    def test_stale_latest_times_out_without_installing_and_newer_versions_fail_immediately(self):
        release = Release("jira-cli")
        with patch.object(sync.time, "sleep") as wait:
            self.reject(release, "v91.0.0")
            self.assertLessEqual(sum(call.args[0] for call in wait.call_args_list), 300)
            wait.reset_mock()
            self.reject(release, "v89.0.0")
            wait.assert_not_called()

    def test_tap_check_waits_for_npm_when_github_publishes_first(self):
        release = Release("signoz-cli")
        with patch.object(sync, "npm_release", side_effect=[{"version": "0.17.0"}, release.npm]), \
                patch.object(sync, "download", release.download), patch.object(sync.time, "sleep") as wait:
            sync.prepare(release.repo, "")
            wait.assert_called_once_with(5)
        self.assertEqual(sync.current(sync.formula_path(release.repo).read_text()), release.version)

    def test_recheck_github_if_a_different_release_appears_while_waiting(self):
        release = Release("signoz-cli")
        before = sync.formula_path(release.repo).read_bytes()
        with patch.object(sync, "npm_release", side_effect=[{"version": "0.17.0"}, release.npm]), \
                patch.object(sync, "download", release.download), \
                patch.object(sync.time, "sleep", side_effect=lambda _: release.release.update(tag_name="v91.0.0")), \
                self.assertRaisesRegex(ValueError, "GitHub stable release"):
            sync.prepare(release.repo, "")
        self.assertEqual(sync.formula_path(release.repo).read_bytes(), before)

    def test_retry_short_download_before_accepting_digest(self):
        responses = [io.BytesIO(b"short"), io.BytesIO(b"complete")]
        with patch.object(sync.urllib.request, "urlopen", side_effect=responses), \
                patch.object(sync.time, "sleep") as wait:
            self.assertEqual(sync.download("https://example.org/a", sha_only=True, size=8), sha(b"complete"))
            wait.assert_called_once_with(3)

    def test_token_only_on_direct_github_api_request(self):
        class Response(io.BytesIO):
            headers = {}

        api = "https://api.github.com/repos/cognelis/jira-cli/releases/latest"
        urls = [api, "https://registry.npmjs.org/@cognelis%2fjira-cli/latest",
                "https://github.com/cognelis/jira-cli/releases/download/v1.2.3/tool.tgz"]
        with patch.dict(sync.os.environ, RELEASE_API_TOKEN="test-only"), \
                patch.object(sync.urllib.request, "urlopen", side_effect=[Response() for _ in urls]) as fetch:
            for url in urls:
                sync.download(url)
            first, *others = [call.args[0] for call in fetch.call_args_list]
            self.assertEqual(first.get_header("Authorization"), "Bearer test-only")
            redirected = sync.urllib.request.HTTPRedirectHandler().redirect_request(
                first, None, 302, "", {}, "https://example.org/download")
            for request in [redirected, *others]:
                self.assertFalse(request.has_header("Authorization"))


class PublishTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.run_git(self.root, "init", "-b", "main", "source")
        self.source = self.root / "source"
        (self.source / "Formula").mkdir()
        for name in ("jira", "other"):
            (self.source / f"Formula/{name}.rb").write_text("original\n")
        self.run_git(self.source, "add", ".")
        self.run_git(self.source, "-c", "user.name=Test", "-c", "user.email=test@example.org", "commit", "-m", "base")
        self.run_git(self.root, "clone", "--bare", "source", "origin.git")
        for name in ("first", "second"):
            self.run_git(self.root, "clone", "origin.git", name)

    @staticmethod
    def run_git(cwd, *args):
        return subprocess.check_output(["git", *args], cwd=cwd, stderr=subprocess.STDOUT, text=True)

    def publish(self, checkout, name, content, success=True):
        folder = self.root / checkout
        (folder / f"Formula/{name}.rb").write_text(content)
        proc = subprocess.run(["bash", ROOT / "scripts/publish.sh", name], cwd=folder, capture_output=True, text=True)
        self.assertEqual(proc.returncode == 0, success, proc.stdout + proc.stderr)

    def test_dry_run_and_concurrent_updates_preserve_both(self):
        self.publish("first", "jira", "original\n")
        self.publish("first", "jira", "jira\n")
        self.publish("second", "other", "other\n")
        origin = self.root / "origin.git"
        self.assertEqual(self.run_git(origin, "rev-list", "--count", "main"), "3\n")
        for name in ("jira", "other"):
            self.assertEqual(self.run_git(origin, "show", "main:Formula/" + name + ".rb"), name + "\n")

    def test_never_overwrite_a_concurrent_same_formula_edit(self):
        self.publish("first", "jira", "newer\n")
        self.publish("second", "jira", "stale\n", success=False)
        self.assertEqual(self.run_git(self.root / "origin.git", "show", "main:Formula/jira.rb"), "newer\n")

    def test_dry_run_after_another_formula_lands(self):
        self.publish("first", "jira", "newer\n")
        self.publish("second", "other", "original\n")
        self.assertEqual(self.run_git(self.root / "origin.git", "rev-list", "--count", "main"), "2\n")
