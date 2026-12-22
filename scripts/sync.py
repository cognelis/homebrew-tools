"""Select stable npm releases and verify their Homebrew inputs without running them."""

import argparse
import base64
import concurrent.futures
import hashlib
import http.client
import io
import json
import os
from pathlib import Path
import re
import sys
import tarfile
import time
import urllib.request

FORMULAE = Path(__file__).resolve().parents[1] / "Formula"
# GitHub repository -> (npm package below @cognelis, canonical formula)
TOOLS = {
    "argocd-cli": ("argocd-cli", "argocd-cli"),
    "jira-cli": ("jira-cli", "cognelis-jira-cli"),
    "langfuse-cli": ("langfuse-cli", "langfuse-cli"),
    "mongodb-cli": ("mongodb-cli", "mongodb-cli"),
    "redis-cli": ("redys-cli", "redys-cli"),
    "signoz-cli": ("signoz-cli", "signoz-cli"),
}
TARGETS = ("darwin-arm64", "darwin-amd64", "linux-arm64", "linux-amd64")
NUMBER = r"(?:0|[1-9][0-9]*)"
VERSION = rf"{NUMBER}\.{NUMBER}\.{NUMBER}"
DIGEST = r"[a-f0-9]{64}"
PIN = re.compile(
    r'^  (?:release = "|url "https://github\.com/cognelis/'
    r'(?:jira-cli/releases/download|redis-cli/archive/refs/tags)/v)'
    rf'({VERSION})(?=["/]|\.tar\.gz")',
    re.M,
)
PAIR = re.compile(rf'^ +url "([^"]+)"(?:, using: :nounzip)?\n +sha256 "({DIGEST})"$', re.M)


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def version_key(version):
    require(re.fullmatch(VERSION, version), "expected a stable X.Y.Z version")
    return tuple(map(int, version.split(".")))


def download(url, *, sha_only=False, size=None):
    request = urllib.request.Request(url)
    token = os.environ.get("RELEASE_API_TOKEN")
    if token and url.startswith("https://api.github.com/repos/cognelis/"):
        # Hosted runners can share the anonymous API quota. Keep credentials
        # off registry requests, release downloads and all redirect targets.
        request.add_unredirected_header("Authorization", f"Bearer {token}")
    for attempt in range(3):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                expected = size if size is not None else response.headers.get("Content-Length")
                if sha_only:
                    digest = hashlib.sha256()
                    received = 0
                    for chunk in iter(lambda: response.read(1024 * 1024), b""):
                        received += len(chunk)
                        digest.update(chunk)
                else:
                    data = response.read(16 * 1024 * 1024 + 1)
                    received = len(data)
                    require(received <= 16 * 1024 * 1024, "oversized release metadata or source")
                if expected is not None and received != int(expected):
                    raise OSError(f"expected {expected} bytes from {url}, received {received}")
                return digest.hexdigest() if sha_only else data
        except (OSError, http.client.IncompleteRead):
            if attempt == 2:
                raise
            time.sleep(3 * (attempt + 1))


def npm_release(repo):
    package = TOOLS[repo][0]
    meta = json.loads(download(f"https://registry.npmjs.org/@cognelis%2f{package}/latest"))
    require(meta["name"] == f"@cognelis/{package}", "unexpected npm package")
    require(meta["repository"]["url"] == f"git+https://github.com/cognelis/{repo}.git",
            "unexpected npm repository")
    version_key(meta["version"])
    return meta


def current(text):
    versions = PIN.findall(text)
    require(len(versions) == 1, "missing or ambiguous formula version")
    return versions[0]


def formula_path(repo):
    return FORMULAE / (TOOLS[repo][1] + ".rb")


def plan(all_tools):
    def pending(repo):
        if all_tools:
            return True
        try:
            return npm_release(repo)["version"] != current(formula_path(repo).read_text())
        except (KeyError, OSError, ValueError, TypeError):
            # Retry in an isolated job. One registry failure must not block the others.
            return True

    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        return [repo for repo, changed in zip(TOOLS, pool.map(pending, TOOLS)) if changed]


def assets_for(repo, version):
    if repo == "jira-cli":
        return [f"cognelis-jira-cli-{version}.tgz"]
    if repo == "redis-cli":
        return [f"v{version}.tar.gz"]
    if repo == "argocd-cli":
        return [f"argocd-cli-{version}-{target.replace('amd64', 'x64')}.tgz" for target in TARGETS]
    return [f"{repo}-{target}" for target in TARGETS]


def urls(repo, version):
    base = f"https://github.com/cognelis/{repo}"
    path = "archive/refs/tags" if repo == "redis-cli" else f"releases/download/v{version}"
    return {f"{base}/{path}/{name}": name for name in assets_for(repo, version)}


def checksums(data, names):
    pins = {}
    for line in data.decode().splitlines():
        match = re.fullmatch(rf"({DIGEST})  (\S+)", line)
        require(match, "invalid checksum entry")
        digest, name = match.groups()
        require(name not in pins, "duplicate checksum entry")
        pins[name] = digest
    require(set(names) <= pins.keys(), "incomplete platform checksums")
    return {name: pins[name] for name in names}


def package_files(data, prefix):
    # Read only regular files, never extract downloaded paths or execute package scripts.
    files = {}
    with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
        for member in archive:
            if member.isfile() and member.name.startswith(prefix):
                name = member.name[len(prefix):]
                if name.startswith(("bin/", "src/", "skills/")) or name in ("package.json", "package-lock.json"):
                    require(member.size < 8 * 1024 * 1024 and name not in files, "invalid package member")
                    files[name] = archive.extractfile(member).read()
    return files


def redys_pin(source, npm, version):
    files = package_files(source, f"redis-cli-{version}/")
    lock = json.loads(files.pop("package-lock.json"))
    require(lock["version"] == version and lock["name"] == "@cognelis/redys-cli", "wrong Redys lockfile")
    require(json.loads(files["package.json"])["version"] == version, "wrong Redys source version")
    require("bin/redys-cli.js" in files and files == package_files(npm, "package/"),
            "Redys source differs from the npm package")
    return hashlib.sha256(source).hexdigest()


def latest_release(repo):
    release = json.loads(download(f"https://api.github.com/repos/cognelis/{repo}/releases/latest"))
    require(not release["draft"] and not release["prerelease"] and re.fullmatch("v" + VERSION, release["tag_name"]),
            f"{repo}: expected a stable GitHub release")
    return release


def verified_pins(repo, meta, release=None):
    version = meta["version"]
    tag = "v" + version
    if release is None:
        release = latest_release(repo)
    require(release["tag_name"] == tag,
            f"{repo}: GitHub stable release does not match npm {tag}")
    base = f"https://github.com/cognelis/{repo}/releases/download/{tag}"
    assets = {item["name"]: item for item in release["assets"] if item["state"] == "uploaded"}

    def asset(name, sha_only=False):
        require(name in assets, f"missing GitHub asset {name}")
        data = download(f"{base}/{name}", sha_only=sha_only, size=assets[name]["size"])
        sha = data if sha_only else hashlib.sha256(data).hexdigest()
        require(assets[name]["digest"] == f"sha256:{sha}", f"GitHub digest mismatch for {name}")
        return data

    names = assets_for(repo, version)
    if repo in ("jira-cli", "redis-cli"):
        npm = asset(f"cognelis-{TOOLS[repo][0]}-{version}.tgz")
        integrity = "sha512-" + base64.b64encode(hashlib.sha512(npm).digest()).decode()
        require(integrity == meta["dist"]["integrity"], "GitHub tarball differs from npm")
        if repo == "redis-cli":
            source = download(next(iter(urls(repo, version))))
            return {names[0]: redys_pin(source, npm, version)}
        return {names[0]: hashlib.sha256(npm).hexdigest()}

    manifest = "SHA256SUMS" if repo == "argocd-cli" else "checksums.txt"
    pins = checksums(asset(manifest), names)
    require(len(set(pins.values())) == len(names), "duplicate platform checksums")
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        actual = list(pool.map(lambda name: asset(name, sha_only=True), names))
    require(actual == list(pins.values()), "published checksums differ from downloads")
    return pins


def render(repo, text, version, pins):
    old = current(text)
    require(version_key(version) >= version_key(old), "refusing a version downgrade")
    # Match by the asset in each URL, independent of the order of the platform blocks.
    updated = PIN.sub(lambda m: m[0][:-len(old)] + version, text)
    if repo == "jira-cli":
        updated = updated.replace(f"/cognelis-jira-cli-{old}.tgz", f"/cognelis-jira-cli-{version}.tgz")
    expected = urls(repo, version)
    seen = set()

    def repin(match):
        url = match[1].replace("#{release}", version)
        require(url in expected and url not in seen, "unexpected or duplicate formula URL")
        seen.add(url)
        digest = pins[expected[url]]
        require(re.fullmatch(DIGEST, digest), "invalid SHA-256")
        return match[0].replace(match[2], digest)

    updated = PAIR.sub(repin, updated)
    require(seen == expected.keys() and updated.count('sha256 "') == len(seen), "incomplete formula")
    require(old != version or updated == text, "refusing changed checksums for the same version")
    return updated


def prepare(repo, tag):
    path = formula_path(repo)
    text = path.read_text()
    release = None
    if tag:
        require(re.fullmatch("v" + VERSION, tag), "invalid release tag")
    else:
        # A tap check can start between the GitHub release and its npm publication.
        release = latest_release(repo)
        tag = release["tag_name"]
    # npm can acknowledge publication more than two minutes before latest changes.
    # Keep the total backoff under five minutes and never wait on a newer version.
    meta = npm_release(repo)
    for delay in (5, 15, 30, 60, 60, 60, 60):
        if version_key(meta["version"]) >= version_key(tag[1:]):
            break
        release = None  # Recheck the stable GitHub tag after waiting.
        print(f"{repo}: npm latest is {meta['version']}, waiting {delay}s for {tag}", file=sys.stderr)
        time.sleep(delay)
        meta = npm_release(repo)
    version = meta["version"]
    require(tag == "v" + version, f"{repo}: requested {tag}, npm latest is {version}")
    require(version_key(version) >= version_key(current(text)), "refusing a version downgrade")
    updated = render(repo, text, version, verified_pins(repo, meta, release))
    if updated != text:
        path.write_text(updated)
    print(f"{repo} v{version} verified ({'update' if updated != text else 'current'})", file=sys.stderr)
    return path.stem


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    scan = sub.add_parser("plan")
    scan.add_argument("--all", action="store_true", help="also verify existing pins")
    check = sub.add_parser("prepare")
    check.add_argument("repo", choices=TOOLS)
    check.add_argument("--tag", default="")
    args = parser.parse_args()
    if args.command == "plan":
        print(json.dumps(plan(args.all)))
    else:
        print(prepare(args.repo, args.tag))
