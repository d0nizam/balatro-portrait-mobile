#!/usr/bin/env python3
"""Pack launcher.py into one program that needs no Python (dist/BalatroPortraitLauncher).

    pip install pyinstaller
    python tools/pack_launcher.py

PyInstaller packs for the system it runs on; .github/workflows/launcher.yml does it on
all three. The program carries this repository and runs build.py from it, so the modules
build.py and the tools import go in as well.
"""

import ast
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAME = "BalatroPortraitLauncher"
SKIP = ("docs/", "tests/", "zygisk/", ".github/", "discord-rpc/tests/", "discord-rpc/docs/", "tools/headless/", "android/java/")


def tracked():
    out = subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, capture_output=True, check=True).stdout.decode("utf-8")
    return [n for n in out.split("\0") if n and not n.startswith(SKIP)]


def imports(names):
    """The standard library modules that the packed scripts use."""
    found = set()
    for name in names:
        if not name.endswith(".py"):
            continue
        with open(os.path.join(ROOT, name), encoding="utf-8") as f:
            for node in ast.walk(ast.parse(f.read(), name)):
                if isinstance(node, ast.Import):
                    found.update(alias.name for alias in node.names)
                elif isinstance(node, ast.ImportFrom) and node.module and not node.level:
                    found.add(node.module)
    return sorted(n for n in found if n.split(".")[0] in sys.stdlib_module_names)


def main():
    names = tracked()
    with tempfile.TemporaryDirectory() as tmp:
        repo = os.path.join(tmp, "repo")
        for name in names:
            os.makedirs(os.path.dirname(os.path.join(repo, name)), exist_ok=True)
            shutil.copy2(os.path.join(ROOT, name), os.path.join(repo, name))
        command = [sys.executable, "-m", "PyInstaller", "--noconfirm", "--clean", "--onefile", "--windowed", "--name", NAME,
                   "--distpath", os.path.join(ROOT, "dist"), "--workpath", os.path.join(tmp, "work"), "--specpath", tmp,
                   "--add-data", f"{repo}{os.pathsep}repo"]
        for module in imports(names):
            command += ["--hidden-import", module]
        subprocess.run([*command, os.path.join(ROOT, "launcher.py")], check=True, cwd=ROOT)
    print(f"  Packed {len(names)} files -> dist/{NAME}")


if __name__ == "__main__":
    main()
