#!/usr/bin/env python3
"""Build a metadata-free local copy when source lives on an external volume."""
from pathlib import Path
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parent.parent
flutter = shutil.which("flutter")
if flutter is None:
    raise SystemExit("Flutter PATH içinde bulunamadı.")
destination = Path(tempfile.mkdtemp(prefix="wordly-ios-"))
shutil.copytree(root, destination, dirs_exist_ok=True, symlinks=True,
                ignore=shutil.ignore_patterns("._*", "build", ".dart_tool", "Pods",
                                             ".symlinks", ".git", "*.log", "ephemeral"))
print(f"Temiz kaynak kopyası: {destination}", flush=True)
subprocess.run([flutter, "pub", "get"], cwd=destination, check=True)
subprocess.run([flutter, "build", "ios", "--simulator", "--debug"], cwd=destination, check=True)
print(f"Uygulama: {destination / 'build/ios/iphonesimulator/Runner.app'}")
