#!/usr/bin/env python3
"""Repack the verified CocoaPods SDK.zip into a single signed PAGAdSDK XCFramework."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import subprocess
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def verify(path, expected):
    actual = sha256(path)
    if actual != expected:
        raise SystemExit(f"{path}: SHA-256 mismatch, got {actual}, expected {expected}")


def download(url, path):
    # Resume interrupted transfers rather than starting the 130+ MB file over.
    for attempt in range(3):
        result = subprocess.run([
            "curl", "--fail", "--show-error", "--location", "--proto", "=https",
            "--connect-timeout", "30", "--max-time", "900", "--continue-at", "-",
            "--output", str(path), url,
        ])
        if result.returncode == 0:
            return
        if result.returncode not in (18, 28, 56, 92) or attempt == 2:
            result.check_returncode()


def repack(archive, output):
    # The original also contains TikTokBusinessSDK. SwiftPM can pick only one
    # framework from each binary target archive, regardless of the target name.
    with zipfile.ZipFile(archive) as original, zipfile.ZipFile(output, "w") as result:
        for entry in sorted(original.infolist(), key=lambda e: PurePosixPath(e.filename)):
            if entry.is_dir() or not entry.filename.startswith("SDK/PAGAdSDK.xcframework/"):
                continue
            # Keep every byte (including the vendor signature) and fix ZIP metadata.
            info = zipfile.ZipInfo(entry.filename[4:], (2020, 1, 1, 0, 0, 0))
            info.external_attr = 0o100644 << 16
            info.create_system = 3
            result.writestr(info, original.read(entry),
                            compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)


def prepare(name, spec, archive_dir):
    repo = HERE.parent.parent / f"iOS-MSSDK-{name}-SPM"
    if not repo.is_dir():
        raise SystemExit(f"Clone {repo.name} next to {HERE.parent.name} first")
    dest = repo / "LocalArtifacts" / spec["asset"]
    if dest.resolve() != dest or dest.parent != repo / "LocalArtifacts":
        raise SystemExit(f"Unexpected output path: {dest}")
    dest.parent.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        filename = f"{spec['version']}-SDK.zip"
        archive = (archive_dir or Path(tmp)) / filename
        if archive_dir is None:
            download(spec["original"], archive)
        verify(archive, spec["originalSHA256"])
        if not dest.exists() or sha256(dest) != spec["sha256"]:
            output = Path(tmp) / dest.name
            repack(archive, output)
            verify(output, spec["sha256"])
            output.replace(dest)
    print(f"{dest}  {spec['sha256']}", flush=True)


def main():
    baseline = json.loads((HERE / "qa-5.0.1.0.json").read_text())
    packages = {key: value["pangle"] for key, value in baseline.items() if "pangle" in value}
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("package", nargs="?", default="all", choices=[*packages, "all"])
    parser.add_argument("--archive-dir", type=Path,
                        help="Use existing <version>-SDK.zip files instead of downloading")
    args = parser.parse_args()
    for name in packages if args.package == "all" else [args.package]:
        prepare(name, packages[name], args.archive_dir)


if __name__ == "__main__":
    main()
