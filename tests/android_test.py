#!/usr/bin/env python3
"""The Android side without a phone: where saves and mods go, and the launcher.

    python tests/android_test.py

Needs a JDK (javac). The storage rules and the installer are plain Java and run here over
stand-ins for a handful of Android classes. The installer is then held to build.py: from
the same copy of the game both must give the same files, byte for byte, for Steam's copy and
Google Play's, with the options on and off.
"""

import os
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path
from unittest import mock

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tests"))
sys.path.insert(0, os.path.join(ROOT, "discord-rpc", "tools"))
import fake_game  # noqa: E402
import launcher_payload  # noqa: E402
import make_pack  # noqa: E402

LOGIC = ("PortraitComponents", "PortraitDiscord", "PortraitExternalStorage", "PortraitFiles", "PortraitInstaller", "PortraitPatch", "PortraitText", "PortraitZip")


def run(command, **kwargs):
    done = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, **kwargs)
    if done.returncode:
        sys.exit(f"FAIL {' '.join(command[:6])} ...\n{done.stdout}")
    return done.stdout


def contents(path):
    with zipfile.ZipFile(path) as z:
        if z.testzip():
            sys.exit(f"FAIL {path} is damaged")
        return {n.replace("\\", "/"): z.read(n) for n in z.namelist() if not n.endswith("/") and n != ".patched.json"}


def discord_pack(tmp):
    """make_pack.py's own pack, with stand-ins for Discord's library and the compiler."""
    root = Path(tmp) / "discord-rpc"
    native = root / "build" / "discord-rpc" / "native" / make_pack.ABI
    native.mkdir(parents=True)
    (root / "vendor").mkdir()
    sdk = "ab" * 32
    (root / "vendor" / "discord_sdk_info.json").write_text('{"sha256": "%s"}' % sdk)
    (root / "build" / "discord-rpc" / "prepare_manifest.json").write_text("{}")
    for name in ("libbalatro_discord_rpc.so", "libdiscord_partner_sdk.so", "libc++_shared.so"):
        (native / name).write_bytes(os.urandom(50000))

    def compiled(java, aar, android_jar, d8, temp):
        (temp / "classes.dex").write_bytes(b"dex")
        return [temp / "classes.dex"]

    with mock.patch.object(make_pack.build_hook, "resolve_android_tools", return_value=(None, None, native.parent)), \
            mock.patch.object(make_pack.inject_apk, "compile_bootstrap", side_effect=compiled):
        pack = make_pack.make(root, Path(tmp) / make_pack.NAME)
    with zipfile.ZipFile(pack) as whole, zipfile.ZipFile(Path(tmp) / "half.zip", "w") as half:
        for name in ("pack.json", "discord.jar"):
            half.writestr(name, whole.read(name))
    return str(pack), sdk


def main():
    if not shutil.which("javac"):
        sys.exit("FAIL no JDK here: javac is needed")
    with tempfile.TemporaryDirectory() as tmp:
        def at(name):
            return os.path.join(tmp, name)

        classes = at("classes")
        stubs = [os.path.join(base, name) for base, _, names in os.walk(os.path.join(ROOT, "tests", "android", "stubs"))
                 for name in names]
        java = [os.path.join(ROOT, "android", "java", "org", "love2d", "android", name + ".java") for name in LOGIC]
        run(["javac", "-Xlint:-options", "-encoding", "UTF-8", "-d", classes, *stubs, *java,
             os.path.join(ROOT, "tests", "android", "AndroidTest.java")])
        test = ["java", "-cp", classes, "org.love2d.android.AndroidTest"]

        launcher_payload.write(at("payload"), ("test", {
            "version.lua": b"return 'test'", "src/core.lua": b"-- core", "lovely/core.toml": b"", "manifest.json": b"{}"}))

        # Steam's file is a program with the zip after it; Google Play's an APK.
        fake_game.write(at("Balatro.exe"), "steam", front=b"MZ" + os.urandom(3000))
        fake_game.write(at("play.apk"), "mobile", prefix="assets/", more={"classes.dex": b"dex", "AndroidManifest.xml": b"x"})
        fake_game.write(at("game.love"), "steam")
        with zipfile.ZipFile(at("maker.apk"), "w", zipfile.ZIP_DEFLATED) as z:
            z.write(at("game.love"), "assets/game.love")
        with open(at("junk"), "wb") as f:
            f.write(os.urandom(70000))
        with zipfile.ZipFile(at("takeout.zip"), "w") as z:
            folder = "Takeout/Google Play Games/Games/Balatro/Saved Games/"
            z.writestr(folder + "1-profile.jkr/Data.bin", "takeout")
            z.writestr(folder + "1-meta.jkr/Data.bin", "meta")
            z.writestr(folder + "1-save.jkr/Data.bin", "run")
        with zipfile.ZipFile(at("desktop.zip"), "w") as z:
            for name in ("settings.jkr", "1/profile.jkr", "1/meta.jkr", "1/save.jkr", "3/profile.jkr", "11/profile.jkr"):
                z.writestr("Balatro/" + name, "x")

        print(run([*test, "logic", at("payload"), at("Balatro.exe"), at("maker.apk"), at("junk"), *discord_pack(tmp)]), end="")

        for game in ("Balatro.exe", "play.apk", "maker.apk"):
            # build.py works in its own folder: give it a copy of the repository.
            repo = at("repo-" + game)
            for name in run(["git", "ls-files", "-co", "--exclude-standard"], cwd=ROOT).splitlines():
                if name.startswith(("docs/", "discord-rpc/", "zygisk/")) or not os.path.isfile(os.path.join(ROOT, name)):
                    continue
                os.makedirs(os.path.dirname(os.path.join(repo, name)), exist_ok=True)
                shutil.copy(os.path.join(ROOT, name), os.path.join(repo, name))
            source = "game.love" if game == "maker.apk" else game
            for options in ((), ("readabletro",), ("nocrt",), ("readabletro", "nocrt")):
                run([sys.executable, "build.py", "--balatro", at(source), "--skip-apk", "--force", "--no-ios", "--no-discord-rpc",
                     "--readabletro" if "readabletro" in options else "--no-readabletro",
                     "--disable-crt" if "nocrt" in options else "--keep-crt"], cwd=repo)
                run([*test, "build", at("payload"), at(game), at("phone.love"), *options])
                want, got = contents(os.path.join(repo, "Game.love")), contents(at("phone.love"))
                name = f"{game} {'+'.join(options) or 'plain'}: the phone and build.py agree"
                wrong = sorted(n for n in set(want) | set(got) if want.get(n) != got.get(n))
                if wrong:
                    sys.exit(f"FAIL {name}: {wrong[:8]}")
                print(f"ok   {name} ({len(got)} files)")
    print("all passed")


if __name__ == "__main__":
    main()
