#!/usr/bin/env python3
"""Check locked imports in a temporary copy without changing the working tree."""

import hashlib
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
IMPORTS = ("plugins/pstack", "vendor/evals-skills", "vendor/scientific-agent-skills")


def snapshot(root):
    result = {}
    for folder in IMPORTS:
        for parent, directories, files in os.walk(root / folder, followlinks=False):
            for name in directories + files:
                path = Path(parent) / name
                relative = str(path.relative_to(root))
                if path.is_symlink():
                    result[relative] = ("symlink", os.readlink(path))
                elif path.is_file():
                    result[relative] = (
                        hashlib.sha256(path.read_bytes()).hexdigest(),
                        stat.S_IMODE(path.stat().st_mode) & 0o111,
                    )
    return result


def main():
    expected = snapshot(ROOT)
    with tempfile.TemporaryDirectory(prefix="verify-vendir-") as temporary:
        staging = Path(temporary)
        for name in ("vendir.yml", "vendir.lock.yml"):
            shutil.copy2(ROOT / name, staging / name)
        for folder in IMPORTS:
            shutil.copytree(ROOT / folder, staging / folder, symlinks=True)
            (staging / folder / ".vendir-verification-sentinel").write_text("remove me\n")
        print("Checking locked imports with vendir in a temporary copy...", flush=True)
        result = subprocess.run(
            ["vendir", "sync", "-l", "--chdir", str(staging)],
            capture_output=True,
            text=True,
        )
        if result.returncode:
            print(result.stdout, end="")
            print(result.stderr, end="", file=sys.stderr)
            return result.returncode
        actual = snapshot(staging)
        differences = sorted(
            path for path in expected.keys() | actual.keys()
            if expected.get(path) != actual.get(path)
        )
        if differences:
            print("Files differ from their locked versions:", file=sys.stderr)
            for path in differences[:30]:
                print(f"  {path}", file=sys.stderr)
            return 1
    if snapshot(ROOT) != expected:
        print("Working-tree files changed during verification. Run the check again.", file=sys.stderr)
        return 1
    print("PASS: all three imports match their locks, including preserved local files.")
    print("PASS: vendir removes unpreserved files. Working-tree files are unchanged.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
