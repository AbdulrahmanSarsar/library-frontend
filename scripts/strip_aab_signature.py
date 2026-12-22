#!/usr/bin/env python3
"""Remove only the disposable top-level JAR signing files from an AAB.

Keep all other entries byte-for-byte unchanged, including nested META-INF.
The result must still be validated by Bundletool, then signed locally.
"""
import argparse
import hashlib
import re
import shutil
import subprocess
from pathlib import Path
from zipfile import ZipFile

SIGNATURE = re.compile(
    r"^META-INF/(MANIFEST\.MF|[A-Z0-9_-]+\.(?:SF|RSA|DSA|EC))$",
    re.IGNORECASE,
)


def digest_entry(zf, name):
    with zf.open(name) as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def strip_signature(source, output):
    source, output = Path(source), Path(output)
    if source.resolve() == output.resolve():
        raise ValueError("Source and output must be different paths")
    with ZipFile(source) as original:
        names = original.namelist()
        if len(names) != len(set(names)):
            raise ValueError("Duplicate entries are not supported")
        signatures = [name for name in names if SIGNATURE.fullmatch(name)]
        if not any(name.upper().endswith(".SF") for name in signatures) or not any(
            name.upper().endswith((".RSA", ".DSA", ".EC")) for name in signatures
        ):
            raise ValueError("Expected a signed source bundle")
        if any(name.upper().startswith("META-INF/SIG-") for name in names):
            raise ValueError("Unexpected JAR signature format")
        expected = {
            name: digest_entry(original, name)
            for name in names
            if name not in signatures
        }
    shutil.copy2(source, output)
    try:
        # Exact, restricted entry names: do not delete entire META-INF.
        subprocess.run(["zip", "-q", "-d", str(output), *signatures], check=True)
        with ZipFile(output) as result:
            remaining = result.namelist()
            if result.testzip() is not None:
                raise ValueError("Output ZIP integrity check failed")
            if set(remaining) != set(expected) or len(remaining) != len(expected):
                raise ValueError("Unexpected ZIP entry change")
            if any(SIGNATURE.fullmatch(name) for name in remaining):
                raise ValueError("Signature entry remains in output")
            for name, expected_hash in expected.items():
                if digest_entry(result, name) != expected_hash:
                    raise ValueError(f"Bundle entry content changed: {name}")
    except BaseException:
        output.unlink(missing_ok=True)
        raise
    return signatures


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("source")
    parser.add_argument("output")
    args = parser.parse_args()
    stripped = strip_signature(args.source, args.output)
    print("Stripped only:", ", ".join(stripped))
    print("Verified every remaining entry has identical SHA-256 content.")
