#!/usr/bin/env python3
"""Sync or release one-product MSSDK packages from this checkout."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
PACKAGES = {
    "Admob": ("MSSDKAdMob", 12),
    "Max": ("MSSDKMax", 14),
    "Ironsource": ("MSSDKIronSource", 13),
}


def git(repo, *args):
    return subprocess.check_output(["git", "-C", str(repo), *args], text=True).strip()


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def files_for(name, product):
    paths = ["Package.swift", f"{product}.podspec", "README.md", f"Sources/{product}/AdapterLinks.c",
             f"Sources/{product}/include/{product}.h"]
    if name in ("Max", "Ironsource"):
        paths.append("Pangle-LICENSE.txt")
        resources = ["PAGAdSDK.bundle"]
        if name == "Ironsource":
            paths.append(f"Sources/{product}/YandexResources.m")
            resources.append("MobileAdsBundle.bundle")
        for bundle in resources:
            folder = HERE / name / "Sources" / product / "Resources" / bundle
            require(folder.is_dir(), f"Missing {folder}")
            paths.extend(str(f.relative_to(HERE / name)) for f in sorted(folder.rglob("*"))
                         if f.is_file() and f.name != ".DS_Store" and not f.is_symlink())
    files = {path: HERE / name / path for path in paths}
    files[".gitignore"] = HERE / "package.gitignore"
    return files


def digest(file):
    with file.open("rb") as stream:
        result = hashlib.sha256()
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            result.update(block)
        return result.hexdigest()


def audit_resolved(repo, baseline):
    """Compare the artifacts SwiftPM actually resolved, including both iOS slices."""
    lock = repo / "Package.resolved"
    state = repo / ".build/workspace-state.json"
    require(lock.is_file() and state.is_file(), f"Run swift package resolve in {repo}")
    actual = {p["identity"]: p["state"]["version"] for p in json.loads(lock.read_text())["pins"]}
    require(actual == baseline["pins"], f"{repo.name}: resolved versions differ from SPM pins")
    artifacts = json.loads(state.read_text())["object"]["artifacts"]
    paths = {Path(a["path"]).stem: Path(a["path"]) for a in artifacts}
    overrides = baseline.get("spmOverrides", {})
    require(overrides.keys() <= baseline["adapters"].keys(), "Unknown SPM adapter override")
    for pod, original in baseline["adapters"].items():
        expected = overrides.get(pod, original)
        framework = original["framework"]
        require(expected["framework"] == framework, f"{pod}: unexpected framework")
        require(framework in paths, f"{pod}: missing XCFramework")
        for kind, glob in [("device", "ios-arm64"), ("simulator", "ios-*-simulator")]:
            files = list(paths[framework].glob(f"{glob}/{framework}.framework/{framework}"))
            require(len(files) == 1 and digest(files[0]) == expected[kind],
                    f"{pod} {expected['version']}: {kind} differs from the pinned binary")
    if overrides:
        print(f"{repo.name}: SPM overrides: {', '.join(overrides)}")
    print(f"{repo.name}: verified device and simulator SHA-256 for all adapters")


def validate(repo, product, count, baseline):
    data = json.loads(subprocess.check_output(
        ["swift", "package", "--package-path", str(repo), "dump-package"]))
    require([p["name"] for p in data["products"]] == [product], "Expected one product")
    require(data["products"][0]["targets"] == [product], "Unexpected product targets")
    targets = {t["name"]: t for t in data["targets"]}
    wrapper = targets.pop(product)
    require(wrapper["type"] == "regular", "Missing wrapper target")
    deps = [d["sourceControl"][0] for d in data["dependencies"]]
    pins = {d["identity"]: d["requirement"]["exact"][0] for d in deps}
    products = [d["product"] for d in wrapper["dependencies"] if "product" in d]
    require({p[1].lower() for p in products} == set(pins), "Unused or missing package")
    require(["MSSDK", "iOS-MSSDK-CocoaPods"] in [p[:2] for p in products],
            "Core dependency missing")
    for key, version in pins.items():
        require(version == baseline["pins"].get(key), f"{key} {version} differs from SPM pins")
    linked = {d["target"][0] for d in wrapper["dependencies"] if "target" in d}
    require(linked == set(targets) == set(baseline["artifacts"]), "Check binary dependencies")
    for key, target in targets.items():
        require(target["type"] == "binary", f"Unexpected target {key}")
        checksum = target.get("checksum")
        if key == "PAGAdSDK":
            info = baseline["pangle"]
            require(target.get("path") == "LocalArtifacts/" + info["asset"],
                    f"Prepare {repo.name} with prepare_pangle.py before verification")
            checksum = digest(repo / target["path"])
            manifest = (repo / "Package.swift").read_text()
            url = f"https://github.com/Avid-ly/{repo.name}/releases/download/5.0.1/{info['asset']}"
            require(f'"{url}"' in manifest and info["sha256"] in manifest,
                    f"{repo.name}: Pangle release mismatch")
        require(checksum == baseline["artifacts"][key], f"{key} checksum differs from QA")
    source = (repo / "Sources" / product / "AdapterLinks.c").read_text()
    refs = re.findall(r"^RETAIN_CLASS\((\w+)\);$", source, re.M)
    require(len(set(refs)) == len(refs) == count + 2 and "MSSDK" in refs,
            "Check adapter linker references")
    require(count == len(baseline["adapters"]), "Wrong number of adapters")
    print(f"{repo.name}: {product}, MSSDK {pins['ios-mssdk-cocoapods']}, {count} adapters")


def process(name, action, tag):
    product, count = PACKAGES[name]
    slug = f"iOS-MSSDK-{name}"
    repo = HERE.parent.parent / slug
    require(repo.is_dir() and not repo.is_symlink() and (repo / ".git").exists(),
            f"Clone {slug} next to {HERE.parent.name} first")
    urls = git(repo, "remote", "get-url", "--push", "--all", "origin").splitlines()
    require(len(urls) == 1 and urls[0] in
            (f"https://github.com/Avid-ly/{slug}.git", f"git@github.com:Avid-ly/{slug}.git"),
            f"{slug}: unexpected origin")
    files = files_for(name, product)
    for path in files:
        require((repo / path).resolve() == repo / path, f"Unexpected symlink: {path}")
    changes = [p for p, src in files.items()
               if not (repo / p).is_file() or (repo / p).read_bytes() != src.read_bytes()]
    if action == "sync":
        dirty = [p for p in changes
                 if git(repo, "status", "--porcelain", "--ignored", "--", p)]
        require(not dirty, f"{slug}: local changes in {dirty}")
        for path in changes:
            dest = repo / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(files[path].read_bytes())
            print(f"Updated {slug}/{path}")
    else:
        require(not changes, f"{slug}: run sync first for {changes}")
    source_files = {str(p.relative_to(repo)) for p in (repo / "Sources").rglob("*")
                    if p.is_file() and p.name != ".DS_Store"}
    require(source_files == {p for p in files if p.startswith("Sources/")},
            f"{slug}: unexpected files under Sources")
    baseline = json.loads((HERE / "qa-5.0.1.0.json").read_text())[name]
    validate(repo, product, count, baseline)
    if action in ("audit", "publish"):
        audit_resolved(repo, baseline)
    if action != "publish":
        return

    require(git(repo, "branch", "--show-current") == "main", f"{slug}: expected main")
    require(not git(repo, "diff", "--cached", "--name-only"), "Review staged changes first")
    require(not git(repo, "tag", "--list", tag), f"{slug}: local tag {tag} exists")
    require(not git(repo, "ls-remote", "origin", f"refs/tags/{tag}"),
            f"{slug}: remote tag {tag} exists")
    extra = set(git(repo, "ls-files").splitlines()) - set(files)
    require(not extra, f"{slug}: review additional tracked files {extra}")
    # Some development machines ignore .gitignore globally. Stage only the allowlist.
    if "pangle" in baseline:
        # An updated wrapper can keep using the original versioned release asset.
        asset = baseline["pangle"]["asset"]
        gh_repo = f"Avid-ly/{slug}"
        subprocess.run(["gh", "auth", "status", "--hostname", "github.com"], check=True)
        if tag != "5.0.1":
            subprocess.run(["gh", "release", "view", "5.0.1", "-R", gh_repo], check=True)
    git(repo, "add", "-f", "--", *files)
    git(repo, "diff", "--cached", "--check", "--", *[p for p in files if "/Resources/" not in p and not p.endswith("-LICENSE.txt")])
    if git(repo, "diff", "--cached", "--name-only"):
        git(repo, "commit", "-m", f"Release {product} {tag}")
    git(repo, "tag", "-a", tag, "-m", f"{product} {tag}")
    git(repo, "push", "--atomic", "origin", "HEAD:refs/heads/main", f"refs/tags/{tag}")
    if "pangle" in baseline and tag == "5.0.1":
        subprocess.run(["gh", "release", "create", tag, "-R", gh_repo, "--verify-tag",
                        "--title", f"{product} {tag}", "--notes", f"Pangle {baseline['pangle']['version']}",
                        str(repo / "LocalArtifacts" / asset)], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["sync", "check", "audit", "publish"])
    parser.add_argument("package", choices=[*PACKAGES, "all"], nargs="?", default="all")
    parser.add_argument("--tag")
    args = parser.parse_args()
    if args.action == "publish":
        if not re.fullmatch(r"(0|[1-9]\d*)(\.(0|[1-9]\d*)){2}", args.tag or ""):
            parser.error("publish requires --tag MAJOR.MINOR.PATCH")
        if args.package == "all":
            parser.error("publish one named package at a time")
    elif args.tag:
        parser.error("--tag is only valid for publish")
    for name in PACKAGES if args.package == "all" else [args.package]:
        process(name, args.action, args.tag)


if __name__ == "__main__":
    main()
