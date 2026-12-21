from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock
import zipfile
import tarfile
import io
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = ROOT.parent
MOD_ROOT = REPO_ROOT / "src" / "install_mods" / "BalatroDiscordRPC"
sys.path.insert(0, str(ROOT / "tools"))

import add_dex_payload
import auto_setup
import build_native
import build_hook
import inject_apk
import patch_build
import stage_discord_sdk
import prepare_discord
import termux_setup


class PatchTests(unittest.TestCase):
    def test_mod_manifest_is_valid_and_names_mod(self):
        data = json.loads((MOD_ROOT / "BalatroDiscordRPC.json").read_text(encoding="utf-8"))
        self.assertEqual(data["id"], "BalatroDiscordRPC")
        self.assertEqual(data["main_file"], "main.lua")

    def test_bulgarian_presence_strings_are_present(self):
        localization = (MOD_ROOT / "lib" / "localization.lua").read_text(encoding="utf-8")
        presence = (MOD_ROOT / "lib" / "presence.lua").read_text(encoding="utf-8")
        combined = localization + presence
        for term in ("Анте", "Пари", "Ръце", "Изхвърляния", "Резултат", "Жокери"):
            self.assertIn(term, combined)

    def test_default_application_id_is_bundled_and_no_setting_is_needed(self):
        config = (MOD_ROOT / "config.lua").read_text(encoding="utf-8")
        presence = (MOD_ROOT / "lib" / "presence.lua").read_text(encoding="utf-8")
        main = (MOD_ROOT / "main.lua").read_text(encoding="utf-8")
        self.assertIn("DEFAULT_APPLICATION_ID = '1584301502133051394'", presence)
        self.assertIn("local app_id = DEFAULT_APPLICATION_ID", presence)
        self.assertNotIn("application_id", config)
        self.assertNotIn("Application ID", main)
        self.assertNotIn("application_id", main)

    def test_language_options_come_from_game_and_mod_languages(self):
        localization = (MOD_ROOT / "lib" / "localization.lua").read_text(encoding="utf-8")
        main = (MOD_ROOT / "main.lua").read_text(encoding="utf-8")
        self.assertIn("G.LANGUAGES", localization)
        self.assertIn("function M.language_options", localization)
        self.assertIn("localization.language_options(CFG)", main)
        self.assertIn("localization.language_key(selected, CFG)", main)
        for term in ("Hauptmenü", "В главном меню", "メインメニュー"):
            self.assertIn(term, localization)

    def test_mod_icon_and_steamodded_atlas_are_present(self):
        import struct
        for rel, expected in (("assets/1x/modicon.png", (32, 32)), ("assets/2x/modicon.png", (64, 64))):
            data = (MOD_ROOT / rel).read_bytes()
            self.assertEqual(data[:8], b"\x89PNG\r\n\x1a\n", rel)
            width, height = struct.unpack(">II", data[16:24])
            self.assertEqual((width, height), expected, rel)
        manifest = json.loads((MOD_ROOT / "BalatroDiscordRPC.json").read_text(encoding="utf-8"))
        self.assertEqual(manifest.get("icon_path"), "modicon.png")
        self.assertEqual(manifest.get("prefix"), "bdrpc")

    def test_rich_presence_artwork_and_asset_keys_are_present(self):
        import struct
        asset_root = ROOT / "assets" / "rich-presence"
        for name in ("balatro_logo.png", "icon_joker.png", "icon_daily.png", "icon_win.png", "icon_lose.png"):
            data = (asset_root / name).read_bytes()
            self.assertEqual(data[:8], b"\x89PNG\r\n\x1a\n", name)
            width, height = struct.unpack(">II", data[16:24])
            self.assertEqual(width, height, name)
            self.assertGreaterEqual(width, 512, name)
            self.assertLessEqual(width, 1024, name)
        presence = (MOD_ROOT / "lib" / "presence.lua").read_text(encoding="utf-8")
        for key in ("balatro_logo", "icon_joker", "icon_daily", "icon_win", "icon_lose"):
            self.assertIn(key, presence)
        native = (MOD_ROOT / "lib" / "native.lua").read_text(encoding="utf-8")
        self.assertIn("const char *small_text", native)
        self.assertIn("large_image, large_text, small_image, small_text", presence)
        localization = (MOD_ROOT / "lib" / "localization.lua").read_text(encoding="utf-8")
        self.assertIn("daily_challenge", localization)

    def test_cpp_uses_direct_rpc_without_user_auth(self):
        source = (ROOT / "native" / "discord_rpc_bridge.cpp").read_text(encoding="utf-8")
        self.assertIn("SetApplicationId", source)
        self.assertIn("SetName(activity_name", source)
        self.assertIn("UpdateRichPresence", source)
        self.assertIn("SetSupportedPlatforms(discordpp::ActivityGamePlatforms::Android)", source)
        self.assertIn("timestamps.SetStart(static_cast<uint64_t>(start_time_seconds))", source)
        self.assertIn("discordpp::ActivityAssets assets;", source)
        self.assertIn("assets.SetLargeImage(large_image)", source)
        self.assertIn("assets.SetSmallImage(small_image)", source)
        self.assertIn("activity.SetAssets(assets)", source)
        self.assertNotIn("* 1000ULL", source)
        self.assertNotIn("Authorize(", source)
        self.assertNotIn("Connect(", source)
        self.assertNotIn("discord-rpc.dll", source)

    def test_activity_hook_is_inserted_after_super_and_is_idempotent(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            decoded = Path(temp_dir)
            target = decoded / "smali" / "org" / "love2d" / "android" / "GameActivity.smali"
            target.parent.mkdir(parents=True)
            target.write_text(
                ".class public Lorg/love2d/android/GameActivity;\n"
                ".super Landroid/app/Activity;\n\n"
                ".method protected onCreate(Landroid/os/Bundle;)V\n"
                "    .locals 1\n"
                "    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            inject_apk.patch_game_activity_smali(decoded)
            result = target.read_text(encoding="utf-8")
            hook = "invoke-static {p0}, Lcom/balatro/discordrpc/DiscordRpcBootstrap;->onGameActivityCreate(Landroid/app/Activity;)V"
            self.assertEqual(result.count(hook), 1)
            self.assertLess(result.index("invoke-super"), result.index(hook))
            inject_apk.patch_game_activity_smali(decoded)
            self.assertEqual(target.read_text(encoding="utf-8").count(hook), 1)

    def test_dex_payload_is_added_without_overwriting_existing_dex(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            apk = root / "unsigned.apk"
            payload = root / "dex"
            payload.mkdir()
            (payload / "classes.dex").write_bytes(b"new-sdk-dex-one")
            (payload / "classes2.dex").write_bytes(b"new-sdk-dex-two")

            with zipfile.ZipFile(apk, "w") as archive:
                archive.writestr("AndroidManifest.xml", b"manifest", compress_type=zipfile.ZIP_DEFLATED)
                archive.writestr("classes.dex", b"original-game-dex", compress_type=zipfile.ZIP_STORED)
                archive.writestr("assets/Game.love", b"love-game", compress_type=zipfile.ZIP_DEFLATED)
                archive.writestr("META-INF/CERT.SF", b"old-signature")

            added = add_dex_payload.add_dex(apk, payload)
            self.assertEqual(added, ["classes2.dex", "classes3.dex"])
            with zipfile.ZipFile(apk, "r") as archive:
                self.assertEqual(archive.read("classes.dex"), b"original-game-dex")
                self.assertEqual(archive.read("classes2.dex"), b"new-sdk-dex-one")
                self.assertEqual(archive.read("classes3.dex"), b"new-sdk-dex-two")
                self.assertEqual(archive.read("assets/Game.love"), b"love-game")
                self.assertEqual(archive.getinfo("classes2.dex").compress_type, zipfile.ZIP_STORED)
                self.assertEqual(archive.getinfo("classes3.dex").compress_type, zipfile.ZIP_STORED)
                self.assertNotIn("META-INF/CERT.SF", archive.namelist())

    def test_local_native_library_names_and_java_activity_hook_match(self):
        java = (ROOT / "android" / "DiscordRpcBootstrap.java").read_text(encoding="utf-8")
        smali_tool = (ROOT / "tools" / "inject_apk.py").read_text(encoding="utf-8")
        self.assertIn("DiscordSocialSdkInit.setEngineActivity(activity)", java)
        self.assertIn("onGameActivityCreate(Landroid/app/Activity;)V", smali_tool)

    def test_lua_syntax_and_presence_smoke_when_texlua_is_available(self):
        texlua = shutil.which("texlua")
        if not texlua:
            self.skipTest("texlua is not installed; run tests/lua_presence_smoke.lua with a Lua interpreter")
        result = subprocess.run(
            [texlua, str(ROOT / "tests" / "lua_presence_smoke.lua")],
            cwd=ROOT, text=True, capture_output=True
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("Lua syntax and presence smoke tests passed", result.stdout)



    def test_sdk_stager_extracts_and_validates_official_android_aar(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            sdk_zip = root / "DiscordSocialSdk-test.zip"
            aar_bytes_path = root / "discord_partner_sdk.aar"
            with zipfile.ZipFile(aar_bytes_path, "w") as aar:
                aar.writestr("classes.jar", b"fake-classes")
                aar.writestr("prefab/modules/discord_partner_sdk/include/discordpp.h", b"// header")
                aar.writestr(
                    "prefab/modules/discord_partner_sdk/libs/android.arm64-v8a/libdiscord_partner_sdk.so",
                    b"fake-arm64-lib",
                )
            with zipfile.ZipFile(sdk_zip, "w") as sdk:
                sdk.write(aar_bytes_path, "discord_social_sdk/lib/release/discord_partner_sdk.aar")
            output = root / "vendor" / "discord_partner_sdk.aar"
            result = subprocess.run(
                [sys.executable, str(ROOT / "tools" / "stage_discord_sdk.py"), str(sdk_zip), "--output", str(output)],
                cwd=ROOT, text=True, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertTrue(output.is_file())
            self.assertTrue(output.with_name("discord_sdk_info.json").is_file())
            self.assertIn("arm64-v8a", result.stdout)

    def test_sdk_stager_accepts_extracted_sdk_folder_and_sha256_pin(self):
        import hashlib
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            sdk_root = root / "discord_social_sdk"
            aar_path = sdk_root / "lib" / "release" / "discord_partner_sdk.aar"
            aar_path.parent.mkdir(parents=True)
            with zipfile.ZipFile(aar_path, "w") as aar:
                aar.writestr("classes.jar", b"fake-classes")
                aar.writestr("prefab/modules/discord_partner_sdk/include/discordpp.h", b"// header")
                aar.writestr(
                    "prefab/modules/discord_partner_sdk/libs/android.arm64-v8a/libdiscord_partner_sdk.so",
                    b"fake-arm64-lib",
                )
            expected = hashlib.sha256(aar_path.read_bytes()).hexdigest()
            output = root / "vendor" / "discord_partner_sdk.aar"
            result = subprocess.run(
                [sys.executable, str(ROOT / "tools" / "stage_discord_sdk.py"), str(sdk_root),
                 "--output", str(output), "--expected-sha256", expected],
                cwd=ROOT, text=True, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            metadata = json.loads(output.with_name("discord_sdk_info.json").read_text(encoding="utf-8"))
            self.assertEqual(metadata["source_member"], "lib/release/discord_partner_sdk.aar")
            self.assertEqual(metadata["sha256"], expected)

            mismatch = subprocess.run(
                [sys.executable, str(ROOT / "tools" / "stage_discord_sdk.py"), str(sdk_root),
                 "--output", str(root / "other.aar"), "--expected-sha256", "0" * 64],
                cwd=ROOT, text=True, capture_output=True,
            )
            self.assertNotEqual(mismatch.returncode, 0)
            self.assertIn("SHA-256 mismatch", mismatch.stderr)

    def test_sdk_stager_accepts_direct_aar_file(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            aar_path = root / "discord_partner_sdk.aar"
            with zipfile.ZipFile(aar_path, "w") as aar:
                aar.writestr("AndroidManifest.xml", b"<manifest/>")
                aar.writestr("libs/discord_partner_sdk.jar", b"fake-jar")
                aar.writestr("prefab/modules/discord_partner_sdk/include/discordpp.h", b"// header")
                aar.writestr(
                    "prefab/modules/discord_partner_sdk/libs/android.arm64-v8a/libdiscord_partner_sdk.so",
                    b"fake-arm64-lib",
                )
            output = root / "vendor" / "discord_partner_sdk.aar"
            result = subprocess.run(
                [sys.executable, str(ROOT / "tools" / "stage_discord_sdk.py"), str(aar_path), "--output", str(output)],
                cwd=ROOT, text=True, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertTrue(output.is_file())
            metadata = json.loads(output.with_name("discord_sdk_info.json").read_text(encoding="utf-8"))
            self.assertEqual(metadata["source"], "discord_partner_sdk.aar")
            self.assertEqual(metadata["android_abis"], ["arm64-v8a"])

    def test_sdk_stager_downloads_private_url_with_bearer_token_and_sha_pin(self):
        import hashlib
        import http.server
        import threading
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            payload_buffer = io.BytesIO()
            with zipfile.ZipFile(payload_buffer, "w") as aar:
                aar.writestr("AndroidManifest.xml", b"<manifest/>")
                aar.writestr("libs/discord_partner_sdk.jar", b"fake-jar")
                aar.writestr("prefab/modules/discord_partner_sdk/include/discordpp.h", b"// header")
                aar.writestr(
                    "prefab/modules/discord_partner_sdk/libs/android.arm64-v8a/libdiscord_partner_sdk.so",
                    b"fake-arm64-lib",
                )
            payload = payload_buffer.getvalue()
            expected = hashlib.sha256(payload).hexdigest()
            seen = {}

            class Handler(http.server.BaseHTTPRequestHandler):
                def do_GET(self):
                    seen["path"] = self.path
                    seen["auth"] = self.headers.get("Authorization")
                    seen["accept"] = self.headers.get("Accept")
                    if self.path == "/discord_partner_sdk.aar":
                        self.send_response(200)
                        self.send_header("Content-Type", "application/octet-stream")
                        self.send_header("Content-Length", str(len(payload)))
                        self.end_headers()
                        self.wfile.write(payload)
                    else:
                        self.send_response(404)
                        self.end_headers()

                def log_message(self, *args):
                    pass

            server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
            thread = threading.Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                url = f"http://127.0.0.1:{server.server_address[1]}/discord_partner_sdk.aar"
                output = root / "vendor" / "discord_partner_sdk.aar"
                env = os.environ.copy()
                env["BALATRO_DISCORD_SDK_TOKEN"] = "secret-test-token"
                result = subprocess.run(
                    [sys.executable, str(ROOT / "tools" / "stage_discord_sdk.py"), "--url", url,
                     "--output", str(output), "--expected-sha256", expected],
                    cwd=ROOT, env=env, text=True, capture_output=True,
                )
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertEqual(seen.get("auth"), "Bearer secret-test-token")
                self.assertEqual(seen.get("accept"), "application/octet-stream")
                self.assertTrue(output.is_file())
                metadata_text = output.with_name("discord_sdk_info.json").read_text(encoding="utf-8")
                self.assertNotIn("secret-test-token", result.stdout + result.stderr + metadata_text)
                metadata = json.loads(metadata_text)
                self.assertEqual(metadata["source"], "127.0.0.1/discord_partner_sdk.aar")
                self.assertEqual(metadata["sha256"], expected)
            finally:
                server.shutdown()
                server.server_close()
                thread.join(timeout=5)

    def test_auto_setup_env_files_include_project_and_downloads_locations(self):
        names = [str(p).replace("\\", "/") for p in auto_setup.env_files()]
        self.assertTrue(any(n.endswith("/.discord-sdk-env") for n in names))
        self.assertTrue(any(n.endswith("/sdk.env") for n in names))
        self.assertTrue(any(n.endswith("/discord-sdk.env") for n in names))
        self.assertTrue(any("/storage/downloads/discord-sdk.env" in n for n in names))
        self.assertTrue(any("/storage/downloads/.discord-sdk-env" in n for n in names))

    def test_auto_setup_loads_local_env_files_without_overriding_explicit_env(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            env_file = Path(temp_dir) / "sdk.env"
            env_file.write_text(
                'export BALATRO_DISCORD_SDK_URL="https://example.invalid/sdk.aar"\n'
                'BALATRO_DISCORD_SDK_TOKEN="file-token"\n'
                '# comment\nIGNORED_KEY="x"\n',
                encoding="utf-8",
            )
            old_env = {key: os.environ.get(key) for key in auto_setup.ENV_KEYS}
            old_files = auto_setup.env_files
            try:
                for key in auto_setup.ENV_KEYS:
                    os.environ.pop(key, None)
                os.environ["BALATRO_DISCORD_SDK_TOKEN"] = "explicit-token"
                auto_setup.env_files = lambda: (env_file,)
                loaded = auto_setup.load_local_env()
                self.assertEqual(loaded, [str(env_file)])
                self.assertEqual(os.environ.get("BALATRO_DISCORD_SDK_URL"), "https://example.invalid/sdk.aar")
                self.assertEqual(os.environ.get("BALATRO_DISCORD_SDK_TOKEN"), "explicit-token")
                self.assertNotIn("IGNORED_KEY", os.environ)
            finally:
                auto_setup.env_files = old_files
                for key, value in old_env.items():
                    if value is None:
                        os.environ.pop(key, None)
                    else:
                        os.environ[key] = value

    def test_auto_setup_selects_private_url_or_local_sdk_and_explains_missing_sdk(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            downloads = root / "downloads"
            downloads.mkdir()
            old_env = {key: os.environ.get(key) for key in auto_setup.ENV_KEYS}
            old_dirs = auto_setup.DOWNLOAD_DIRS
            try:
                for key in auto_setup.ENV_KEYS:
                    os.environ.pop(key, None)
                auto_setup.DOWNLOAD_DIRS = (downloads,)
                args = argparse.Namespace(termux=False, reference_apk=None)
                with mock.patch.object(auto_setup, "DEFAULT_STAGED_AAR", root / "missing.aar"), \
                     mock.patch.object(auto_setup, "DEFAULT_STAGED_METADATA", root / "missing.json"), \
                     mock.patch.object(auto_setup, "stdin_is_interactive", return_value=False):
                    with self.assertRaisesRegex(SystemExit, "Discord Developer Portal"):
                        auto_setup.build_command(args)
                    os.environ["BALATRO_DISCORD_SDK_URL"] = "https://example.invalid/sdk.aar"
                    os.environ["BALATRO_DISCORD_SDK_SHA256"] = "a" * 64
                    command = auto_setup.build_command(args)
                    self.assertIn("--sdk-url", command)
                    self.assertIn("https://example.invalid/sdk.aar", command)
                    self.assertIn("--expected-sha256", command)
                    os.environ.pop("BALATRO_DISCORD_SDK_URL")
                    local_aar = downloads / "DiscordSocialSdk-new.aar"
                    local_aar.write_bytes(b"fake-aar")
                    command = auto_setup.build_command(args)
                    self.assertIn("--sdk", command)
                    self.assertIn(str(local_aar), command)
            finally:
                auto_setup.DOWNLOAD_DIRS = old_dirs
                for key, value in old_env.items():
                    if value is None:
                        os.environ.pop(key, None)
                    else:
                        os.environ[key] = value

    def test_auto_setup_passes_reference_apk_on_desktop_too(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            reference = root / "lovely-base.apk"
            reference.write_bytes(b"apk")
            sdk = root / "discord_partner_sdk.aar"
            sdk.write_bytes(b"aar")
            old_env = {key: os.environ.get(key) for key in auto_setup.ENV_KEYS}
            old_dirs = auto_setup.DOWNLOAD_DIRS
            try:
                for key in auto_setup.ENV_KEYS:
                    os.environ.pop(key, None)
                auto_setup.DOWNLOAD_DIRS = (root,)
                os.environ["BALATRO_DISCORD_SDK_ZIP"] = str(sdk)
                args = argparse.Namespace(termux=False, reference_apk=None)
                with mock.patch.object(auto_setup, "find_reference_apk", return_value=(reference, False)) as finder:
                    command = auto_setup.build_command(args)
                finder.assert_called_once_with()
                self.assertIn("--reference-apk", command)
                self.assertIn(str(reference), command)
                self.assertNotIn("--termux", command)
            finally:
                auto_setup.DOWNLOAD_DIRS = old_dirs
                for key, value in old_env.items():
                    if value is None:
                        os.environ.pop(key, None)
                    else:
                        os.environ[key] = value

    def test_auto_setup_opens_portal_and_waits_for_downloaded_sdk(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            downloads = Path(temp_dir) / "downloads"
            downloads.mkdir()
            sdk = downloads / "DiscordSocialSdk-1.0.zip"
            old_env = {key: os.environ.get(key) for key in auto_setup.ENV_KEYS}
            old_dirs = auto_setup.DOWNLOAD_DIRS
            slept = []
            try:
                for key in auto_setup.ENV_KEYS:
                    os.environ.pop(key, None)
                auto_setup.DOWNLOAD_DIRS = (downloads,)

                def fake_sleep(seconds):
                    slept.append(seconds)
                    sdk.write_bytes(b"zip")

                out = io.StringIO()
                with mock.patch.object(auto_setup, "open_sdk_portal", return_value=True) as opener, \
                     mock.patch.object(auto_setup.time, "sleep", side_effect=fake_sleep), \
                     mock.patch("sys.stdout", out):
                    found = auto_setup.acquire_sdk_from_portal(timeout_seconds=5)
                self.assertEqual(found, sdk)
                opener.assert_called_once_with()
                self.assertEqual(len(slept), 1)
                text = out.getvalue()
                self.assertIn("Opened Discord Developer Portal", text)
                self.assertIn("DiscordSocialSdk*.zip", text)
                self.assertIn(str(downloads), text)
            finally:
                auto_setup.DOWNLOAD_DIRS = old_dirs
                for key, value in old_env.items():
                    if value is None:
                        os.environ.pop(key, None)
                    else:
                        os.environ[key] = value

    def test_auto_setup_portal_fallback_and_timeout(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            downloads = Path(temp_dir) / "downloads"
            downloads.mkdir()
            old_env = {key: os.environ.get(key) for key in auto_setup.ENV_KEYS}
            old_dirs = auto_setup.DOWNLOAD_DIRS
            try:
                for key in auto_setup.ENV_KEYS:
                    os.environ.pop(key, None)
                auto_setup.DOWNLOAD_DIRS = (downloads,)
                out = io.StringIO()
                with mock.patch.object(auto_setup, "open_sdk_portal", return_value=False), \
                     mock.patch("sys.stdout", out):
                    with self.assertRaisesRegex(SystemExit, "Timed out waiting"):
                        auto_setup.acquire_sdk_from_portal(timeout_seconds=0)
                text = out.getvalue()
                self.assertIn("Open this URL in your browser", text)
                self.assertIn(auto_setup.SDK_PORTAL_URL, text)
            finally:
                auto_setup.DOWNLOAD_DIRS = old_dirs
                for key, value in old_env.items():
                    if value is None:
                        os.environ.pop(key, None)
                    else:
                        os.environ[key] = value

    def test_auto_setup_portal_requires_a_downloads_folder(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            missing = Path(temp_dir) / "missing-downloads"
            old_dirs = auto_setup.DOWNLOAD_DIRS
            try:
                auto_setup.DOWNLOAD_DIRS = (missing,)
                with mock.patch.object(auto_setup, "open_sdk_portal") as opener:
                    with self.assertRaisesRegex(SystemExit, "termux-setup-storage"):
                        auto_setup.acquire_sdk_from_portal(timeout_seconds=0)
                opener.assert_not_called()
            finally:
                auto_setup.DOWNLOAD_DIRS = old_dirs

    def test_auto_setup_prefers_termux_open_url_for_portal(self):
        completed = mock.Mock(returncode=0)
        with mock.patch.object(
            auto_setup.shutil, "which", return_value="/usr/bin/termux-open-url"
        ), mock.patch.object(auto_setup.subprocess, "run", return_value=completed) as run, \
             mock.patch.object(auto_setup.webbrowser, "open") as browser:
            self.assertTrue(auto_setup.open_sdk_portal())
        self.assertEqual(run.call_args.args[0], ["/usr/bin/termux-open-url", auto_setup.SDK_PORTAL_URL])
        browser.assert_not_called()

    def test_auto_setup_interactive_build_uses_sdk_downloaded_from_portal(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            downloads = root / "downloads"
            downloads.mkdir()
            sdk = downloads / "DiscordSocialSdk.zip"
            reference = root / "lovely-base.apk"
            reference.write_bytes(b"apk")
            old_env = {key: os.environ.get(key) for key in auto_setup.ENV_KEYS}
            old_dirs = auto_setup.DOWNLOAD_DIRS
            try:
                for key in auto_setup.ENV_KEYS:
                    os.environ.pop(key, None)
                auto_setup.DOWNLOAD_DIRS = (downloads,)

                def fake_acquire():
                    sdk.write_bytes(b"zip")
                    return sdk

                args = argparse.Namespace(termux=False, reference_apk=None)
                with mock.patch.object(auto_setup, "stdin_is_interactive", return_value=True), \
                     mock.patch.object(auto_setup, "acquire_sdk_from_portal", side_effect=fake_acquire) as acquire, \
                     mock.patch.object(auto_setup, "find_reference_apk", return_value=(reference, False)), \
                     mock.patch.object(auto_setup, "DEFAULT_STAGED_AAR", root / "missing.aar"), \
                     mock.patch.object(auto_setup, "DEFAULT_STAGED_METADATA", root / "missing.json"):
                    command = auto_setup.build_command(args)
                acquire.assert_called_once_with()
                self.assertIn("--sdk", command)
                self.assertEqual(command[command.index("--sdk") + 1], str(sdk))
            finally:
                auto_setup.DOWNLOAD_DIRS = old_dirs
                for key, value in old_env.items():
                    if value is None:
                        os.environ.pop(key, None)
                    else:
                        os.environ[key] = value

    def test_build_integration_asks_discord_presence_and_auto_prepares(self):
        build_py = (REPO_ROOT / "build.py").read_text(encoding="utf-8")
        termux_build = (REPO_ROOT / "termux-build.sh").read_text(encoding="utf-8")
        self.assertIn("Add Discord Rich Presence?", build_py)
        self.assertIn("def _prepare_discord_rpc", build_py)
        self.assertIn("include_discord_rpc", build_py)
        self.assertIn("--discord-rpc", build_py)
        self.assertIn("--no-discord-rpc", build_py)
        self.assertIn("Add Discord Rich Presence?", termux_build)
        self.assertIn("auto_setup.py --termux", termux_build)
        self.assertIn("--discord-rpc", termux_build)
        self.assertIn("--no-discord-rpc", termux_build)

    def test_private_sdk_artifact_options_are_wired(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "prepare_discord.py"), "--help"],
            cwd=ROOT, text=True, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        for flag in ("--sdk-url", "--expected-sha256"):
            self.assertIn(flag, result.stdout)
        wrapper = (ROOT / "tools" / "termux-build.sh").read_text(encoding="utf-8")
        for token in ("--sdk-url", "--sdk-sha256", "BALATRO_DISCORD_SDK_URL",
                      "BALATRO_DISCORD_SDK_TOKEN", "BALATRO_DISCORD_SDK_SHA256"):
            self.assertIn(token, wrapper)

    def test_native_builder_collects_transitive_sdk_libraries_for_target_abi(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            main_lib = root / "prefab" / "modules" / "discord_partner_sdk" / "libs" / "android.arm64-v8a" / "libdiscord_partner_sdk.so"
            dep_lib = root / "prefab" / "modules" / "common" / "libs" / "android.arm64-v8a" / "libcommon.so"
            other_abi = root / "prefab" / "modules" / "common" / "libs" / "android.armeabi-v7a" / "libcommon.so"
            for path in (main_lib, dep_lib, other_abi):
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(b"stub")
            names = {path.name for path in build_native.sdk_library_paths(root, "arm64-v8a")}
            self.assertEqual(names, {"libdiscord_partner_sdk.so", "libcommon.so"})

    def test_native_builder_wraps_ndk_toolchain_for_android_host(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            ndk = root / "ndk"
            toolchain = ndk / "build" / "cmake" / "android.toolchain.cmake"
            toolchain.parent.mkdir(parents=True)
            toolchain.write_text("# NDK toolchain", encoding="utf-8")
            build_root = root / "build"

            wrapper = build_native.ndk_cmake_toolchain(ndk, build_root, android_host=True)
            self.assertEqual(wrapper, build_root / "termux-host-toolchain.cmake")
            text = wrapper.read_text(encoding="utf-8")
            self.assertIn('if(CMAKE_HOST_SYSTEM_NAME STREQUAL "Android")', text)
            self.assertIn('set(CMAKE_HOST_SYSTEM_NAME "Linux")', text)
            self.assertIn('set(CMAKE_HOST_SYSTEM_NAME "${_balatro_host_system_name}")', text)
            self.assertIn(f'include("{toolchain.resolve().as_posix()}")', text)
            self.assertEqual(
                build_native.ndk_cmake_toolchain(ndk, root / "plain", android_host=False),
                toolchain,
            )

    def test_native_builder_clears_stale_cmake_tree_before_configure(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            build_dir = Path(temp_dir) / "cmake-arm64-v8a"
            build_dir.mkdir()
            (build_dir / "CMakeCache.txt").write_text("stale toolchain path", encoding="utf-8")
            build_native.prepare_build_directory(build_dir)
            self.assertTrue(build_dir.is_dir())
            self.assertFalse((build_dir / "CMakeCache.txt").exists())

    def test_native_builder_detects_termux_android_host(self):
        with mock.patch.object(build_native.sys, "platform", "android"), \
             mock.patch.dict(build_native.os.environ, {}, clear=True):
            self.assertTrue(build_native.running_on_android_host())
        with mock.patch.object(build_native.sys, "platform", "linux"), \
             mock.patch.dict(build_native.os.environ, {"PREFIX": "/data/data/com.termux/files/usr"}, clear=True):
            self.assertTrue(build_native.running_on_android_host())
        with mock.patch.object(build_native.sys, "platform", "linux"), \
             mock.patch.dict(build_native.os.environ, {"PREFIX": "/usr"}, clear=True):
            self.assertFalse(build_native.running_on_android_host())

    def test_native_cpp_syntax_against_api_shaped_stub_when_compiler_is_available(self):
        compiler = shutil.which("clang++") or shutil.which("g++")
        if not compiler:
            self.skipTest("No C++ compiler found; use the Android NDK for the real SDK build")
        result = subprocess.run(
            [
                compiler, "-std=c++20", "-Wall", "-Wextra", "-Wpedantic", "-fsyntax-only",
                "-I", str(ROOT / "tests" / "stubs"), str(ROOT / "native" / "discord_rpc_bridge.cpp")
            ],
            cwd=ROOT, text=True, capture_output=True
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


    def test_reference_apk_cpp_runtime_is_read_and_required(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            apk = root / "base.apk"
            payload = b"reference-libcxx-runtime"
            with zipfile.ZipFile(apk, "w") as archive:
                archive.writestr("lib/arm64-v8a/libc++_shared.so", payload)
            self.assertEqual(build_native.reference_runtime_from_apk(apk, "arm64-v8a"), payload)
            with self.assertRaises(SystemExit):
                build_native.reference_runtime_from_apk(apk, "armeabi-v7a")

    def test_explicit_android_sdk_root_is_used_for_ndk_discovery(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            sdk_root = Path(temp_dir) / "android-sdk"
            ndk = sdk_root / "ndk" / "25.2.9519653"
            toolchain = ndk / "build" / "cmake" / "android.toolchain.cmake"
            toolchain.parent.mkdir(parents=True)
            toolchain.write_text("# test toolchain", encoding="utf-8")
            env_keys = ("ANDROID_SDK_ROOT", "ANDROID_HOME", "ANDROID_NDK_HOME", "ANDROID_NDK_ROOT")
            previous = {key: os.environ.get(key) for key in env_keys}
            try:
                for key in env_keys:
                    os.environ.pop(key, None)
                prepare_discord.configure_sdk_environment(sdk_root)
                self.assertEqual(prepare_discord.discover_ndk(None), ndk.resolve())
            finally:
                for key, value in previous.items():
                    if value is None:
                        os.environ.pop(key, None)
                    else:
                        os.environ[key] = value

    def test_prepare_script_discovers_sdkmanager_in_sdk_root(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            sdk_root = Path(temp_dir) / "Android" / "Sdk"
            sdkmanager = sdk_root / "cmdline-tools" / "latest" / "bin" / "sdkmanager"
            sdkmanager.parent.mkdir(parents=True)
            sdkmanager.write_text("#!/bin/sh\nexit 0\n", encoding="utf-8")
            self.assertEqual(prepare_discord.find_sdkmanager(sdk_root), str(sdkmanager))

    def test_prepare_script_help_is_available(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "prepare_discord.py"), "--help"],
            cwd=ROOT, text=True, capture_output=True
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("--install-android-tools", result.stdout)
        self.assertIn("--reference-apk", result.stdout)

    def test_build_py_hook_is_inserted_before_signing_and_is_idempotent(self):
        fixture = """import os
import sys
import subprocess
WORKDIR = "build-work"
JAVA_BIN = "java"
IS_TERMUX = False
def _setup_termux_aapt2():
    return "aapt2"
def _sign_apk(signer):
    """ + '"""Existing upstream signing function."""' + """
    return "signed"
"""
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            build_py = root / "build.py"
            build_py.write_text(fixture, encoding="utf-8")
            changed = patch_build.patch_build_file(build_py)
            self.assertTrue(changed)
            patched = build_py.read_text(encoding="utf-8")
            sign_function = patched[patched.index("def _sign_apk"):]
            self.assertLess(sign_function.index("_balatro_discord_rpc_before_sign()"), sign_function.index('return "signed"'))
            self.assertTrue(build_py.with_name("build.py.balatro-discord-rpc.bak").is_file())
            compile(patched, str(build_py), "exec")
            self.assertFalse(patch_build.patch_build_file(build_py))
            self.assertEqual(patched, build_py.read_text(encoding="utf-8"))

    def test_build_hook_skips_cleanly_when_private_aar_is_not_staged(self):
        fixture = """import os
import sys
import subprocess
WORKDIR = "work"
JAVA_BIN = "java"
IS_TERMUX = False
sign_calls = []
def _setup_termux_aapt2():
    return "aapt2"
def _sign_apk(signer):
    _balatro_discord_rpc_before_sign()
    sign_calls.append(signer)
"""
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            workdir = root / "work"
            workdir.mkdir()
            build_py = root / "build.py"
            build_py.write_text(fixture, encoding="utf-8")
            patch_build.patch_build_file(build_py)
            namespace = {"__file__": str(build_py)}
            import os
            old = os.environ.get("BALATRO_DISCORD_RPC")
            os.environ["BALATRO_DISCORD_RPC"] = "auto"
            try:
                exec(compile(build_py.read_text(encoding="utf-8"), str(build_py), "exec"), namespace)
                namespace["WORKDIR"] = str(workdir)
                namespace["_sign_apk"]("signer-test")
                self.assertEqual(namespace["sign_calls"], ["signer-test"])
            finally:
                if old is None:
                    os.environ.pop("BALATRO_DISCORD_RPC", None)
                else:
                    os.environ["BALATRO_DISCORD_RPC"] = old


    def test_build_hook_completes_pre_sign_pipeline_atomically_with_fixtures(self):
        import hashlib
        from types import SimpleNamespace
        from unittest.mock import patch

        with tempfile.TemporaryDirectory() as temp_dir:
            repo = Path(temp_dir) / "repo"
            workdir = repo / "balatro-mobile-maker"
            discord_root = repo / "discord-rpc"
            vendor = discord_root / "vendor"
            build_root = discord_root / "build" / "discord-rpc"
            native_root = build_root / "native"
            for path in (workdir, vendor, native_root / "arm64-v8a"):
                path.mkdir(parents=True, exist_ok=True)

            aar = vendor / "discord_partner_sdk.aar"
            with zipfile.ZipFile(aar, "w") as archive:
                archive.writestr("classes.jar", b"fixture-classes")
            digest = hashlib.sha256(aar.read_bytes()).hexdigest()
            (vendor / "discord_sdk_info.json").write_text(json.dumps({"sha256": digest}), encoding="utf-8")

            android_jar = repo / "android.jar"
            d8 = repo / "d8"
            java = repo / "java"
            apktool = repo / "apktool"
            for path in (android_jar, d8, java, apktool):
                path.write_bytes(b"fixture")
            native_libs = [
                native_root / "arm64-v8a" / "libbalatro_discord_rpc.so",
                native_root / "arm64-v8a" / "libdiscord_partner_sdk.so",
                native_root / "arm64-v8a" / "libc++_shared.so",
            ]
            for library in native_libs:
                library.write_bytes(b"native-fixture:" + library.name.encode())

            (build_root / "prepare_manifest.json").write_text(json.dumps({
                "aar_sha256": digest,
                "android_jar": str(android_jar),
                "d8": str(d8),
                "native_output": str(native_root),
                "android_sdk_root": str(repo),
            }), encoding="utf-8")

            base_apk = workdir / "balatro.apk"
            with zipfile.ZipFile(base_apk, "w") as archive:
                archive.writestr("AndroidManifest.xml", b"base-manifest")
                archive.writestr("classes.dex", b"game-dex")
            original_bytes = base_apk.read_bytes()

            args = SimpleNamespace(
                repo_root=repo,
                apk=base_apk,
                workdir=workdir,
                java=str(java),
                apktool=str(apktool),
                apktool_jar=None,
                aapt2=None,
            )
            calls = []

            def fake_run(command, cwd, env):
                calls.append(command)
                if " d " in (" " + " ".join(command) + " "):
                    decoded = Path(command[command.index("-o") + 1])
                    (decoded / "smali" / "org" / "love2d" / "android").mkdir(parents=True, exist_ok=True)
                    (decoded / "AndroidManifest.xml").write_text(
                        '<manifest xmlns:android="http://schemas.android.com/apk/res/android"><application/></manifest>',
                        encoding="utf-8",
                    )
                    (decoded / "smali" / "org" / "love2d" / "android" / "GameActivity.smali").write_text(
                        '.class public Lorg/love2d/android/GameActivity;\n'
                        '.super Landroid/app/Activity;\n'
                        '.method protected onCreate(Landroid/os/Bundle;)V\n'
                        '    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V\n'
                        '    return-void\n.end method\n', encoding="utf-8",
                    )
                elif any(str(part).endswith("inject_apk.py") for part in command):
                    decoded = Path(command[command.index("--decoded-apk") + 1])
                    dex_dir = Path(command[command.index("--dex-output") + 1])
                    dex_dir.mkdir(parents=True, exist_ok=True)
                    (dex_dir / "classes.dex").write_bytes(b"fixture DiscordRpcBootstrap DEX")
                    for lib in native_libs:
                        target = decoded / "lib" / "arm64-v8a" / lib.name
                        target.parent.mkdir(parents=True, exist_ok=True)
                        shutil.copy2(lib, target)
                elif " b " in (" " + " ".join(command) + " "):
                    output = Path(command[command.index("-o") + 1])
                    decoded = Path(command[2])
                    with zipfile.ZipFile(output, "w") as archive:
                        archive.writestr("AndroidManifest.xml", (decoded / "AndroidManifest.xml").read_bytes())
                        for lib in native_libs:
                            archive.write(decoded / "lib" / "arm64-v8a" / lib.name,
                                          f"lib/arm64-v8a/{lib.name}")
                else:
                    self.fail("Unexpected build_hook command: " + " ".join(command))

            with patch.object(build_hook, "run_command", side_effect=fake_run):
                build_hook.run_hook(args)

            self.assertEqual(len(calls), 3)
            self.assertNotEqual(base_apk.read_bytes(), original_bytes)
            with zipfile.ZipFile(base_apk) as archive:
                self.assertIsNone(archive.testzip())
                names = set(archive.namelist())
                self.assertIn(build_hook.MARKER, names)
                self.assertIn("classes2.dex", names)
                self.assertIn("lib/arm64-v8a/libbalatro_discord_rpc.so", names)

    def test_build_hook_cli_help_is_available(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "build_hook.py"), "--help"],
            cwd=ROOT, text=True, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("--apk", result.stdout)
        self.assertIn("--repo-root", result.stdout)

    def test_build_hook_requires_sdk_when_strict_flag_is_set(self):
        fixture = """import os
import sys
import subprocess
WORKDIR = "work"
JAVA_BIN = "java"
IS_TERMUX = False
sign_calls = []
def _setup_termux_aapt2():
    return "aapt2"
def _sign_apk(signer):
    _balatro_discord_rpc_before_sign()
    sign_calls.append(signer)
"""
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            build_py = root / "build.py"
            build_py.write_text(fixture, encoding="utf-8")
            patch_build.patch_build_file(build_py)
            namespace = {"__file__": str(build_py)}
            import os
            old = os.environ.get("BALATRO_DISCORD_RPC")
            os.environ["BALATRO_DISCORD_RPC"] = "1"
            try:
                exec(compile(build_py.read_text(encoding="utf-8"), str(build_py), "exec"), namespace)
                with self.assertRaisesRegex(RuntimeError, "SDK AAR is required"):
                    namespace["_sign_apk"]("signer-test")
                self.assertEqual(namespace["sign_calls"], [])
            finally:
                if old is None:
                    os.environ.pop("BALATRO_DISCORD_RPC", None)
                else:
                    os.environ["BALATRO_DISCORD_RPC"] = old

    def test_build_hook_apktool_jar_detection_ignores_non_apktool_jars(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            workdir = root / "work"
            workdir.mkdir()
            (workdir / "d8.jar").write_bytes(b"not-a-zip")
            apktool = workdir / "apktool_2.9.3.jar"
            with zipfile.ZipFile(apktool, "w") as archive:
                archive.writestr("brut/androlib/Apktool.class", b"stub")
            self.assertEqual(build_hook.find_apktool_jar(root, workdir, None), apktool.resolve())

    def test_fork_installer_patches_upstream_build_pipeline(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            checkout = Path(temp_dir) / "balatro-portrait-mobile"
            (checkout / "src").mkdir(parents=True)
            checkout.joinpath("build.py").write_text(
                "import os\nimport sys\nimport subprocess\n"
                "WORKDIR = 'work'\nJAVA_BIN = 'java'\nIS_TERMUX = False\n"
                "def _setup_termux_aapt2():\n    return 'aapt2'\n"
                "def _sign_apk(signer):\n    return 'signed'\n",
                encoding="utf-8",
            )
            result = subprocess.run(
                [sys.executable, str(ROOT / "tools" / "install_into_fork.py"), str(checkout)],
                cwd=ROOT, text=True, capture_output=True
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertTrue((checkout / "src" / "install_mods" / "BalatroDiscordRPC" / "main.lua").is_file())
            self.assertTrue((checkout / "discord-rpc" / "native" / "discord_rpc_bridge.cpp").is_file())
            self.assertTrue((checkout / "discord-rpc" / "tools" / "build_hook.py").is_file())
            self.assertTrue((checkout / "discord-rpc" / "tools" / "termux_setup.py").is_file())
            self.assertTrue((checkout / "discord-rpc" / "tools" / "termux-build.sh").is_file())
            self.assertTrue((checkout / "discord-rpc" / "docs" / "TERMUX_BUILD.md").is_file())
            self.assertTrue((checkout / "build.py.balatro-discord-rpc.bak").is_file())
            patched = (checkout / "build.py").read_text(encoding="utf-8")
            self.assertIn("_balatro_discord_rpc_before_sign()", patched)
            self.assertIn("/discord-rpc/vendor/", (checkout / ".gitignore").read_text(encoding="utf-8"))
            self.assertFalse((checkout / "discord-rpc" / "tools" / "__pycache__").exists())

    def test_termux_setup_detects_abandoned_play_store_sources(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            prefix = Path(temp_dir)
            sources = prefix / "etc" / "apt" / "sources.list"
            sources.parent.mkdir(parents=True)
            sources.write_text("deb https://termux.net stable main\n", encoding="utf-8")
            self.assertTrue(termux_setup.is_abandoned_play_store_termux(str(prefix), ""))
            sources.write_text("deb https://packages.termux.dev/apt/termux-main stable main\n", encoding="utf-8")
            self.assertFalse(termux_setup.is_abandoned_play_store_termux(str(prefix), ""))
        self.assertTrue(termux_setup.is_abandoned_play_store_termux("/tmp/prefix", "PLAY_STORE"))

    def test_termux_java_installer_falls_back_across_package_names(self):
        state = {"ready": False}
        attempted = []

        def fake_which(command):
            if command == "pkg":
                return "/data/data/com.termux/files/usr/bin/pkg"
            if command in {"java", "javac"} and state["ready"]:
                return f"/data/data/com.termux/files/usr/bin/{command}"
            return None

        def fake_run(command, check=False):
            attempted.append(command[-1])
            if command[-1] == "openjdk-21":
                state["ready"] = True
            return subprocess.CompletedProcess(command, 0)

        with mock.patch.object(termux_setup.shutil, "which", side_effect=fake_which), \
             mock.patch.object(termux_setup.subprocess, "run", side_effect=fake_run):
            termux_setup.ensure_termux_java()

        self.assertEqual(attempted, ["openjdk-17", "openjdk-21"])
        self.assertTrue(state["ready"])

    def test_termux_cmake_libcxx_skew_runs_pkg_upgrade(self):
        calls = []
        probes = [
            subprocess.CompletedProcess(
                ["cmake", "--version"], 1, "",
                'CANNOT LINK EXECUTABLE "cmake": cannot locate symbol "_ZNSt6__ndk113__hash_memoryEPKvm"',
            ),
            subprocess.CompletedProcess(["cmake", "--version"], 0, "cmake version 4.0.0\n", ""),
        ]

        def fake_run(command, **kwargs):
            calls.append(command)
            if command == ["/usr/bin/cmake", "--version"]:
                return probes.pop(0)
            return subprocess.CompletedProcess(command, 0)

        with mock.patch.object(termux_setup.shutil, "which", return_value="/usr/bin/cmake"), \
             mock.patch.object(termux_setup.subprocess, "run", side_effect=fake_run):
            termux_setup.ensure_termux_cmake_runs("/usr/bin/pkg", skip=False)

        self.assertIn(["/usr/bin/pkg", "upgrade", "-y"], calls)
        self.assertEqual(calls.count(["/usr/bin/cmake", "--version"]), 2)

    def test_termux_release_asset_selector_picks_arm64_r25c_archive(self):
        release = {
            "tag_name": termux_setup.NDK_TAG,
            "assets": [
                {"name": "android-ndk-r25c-aarch64.tar.xz", "browser_download_url": "https://example.invalid/ndk.tar.xz"},
                {"name": "source.zip", "browser_download_url": "https://example.invalid/source.zip"},
            ],
        }
        selected = termux_setup.select_ndk_asset(release)
        self.assertEqual(selected["name"], "android-ndk-r25c-aarch64.tar.xz")

    def test_termux_release_asset_selector_accepts_unique_archive_when_release_metadata_says_aarch64(self):
        release = {
            "tag_name": termux_setup.NDK_TAG,
            "body": "Automated upload of Android NDK r25c for aarch64",
            "assets": [{"name": "android-ndk-r25c.tar.xz"}],
        }
        self.assertEqual(termux_setup.select_ndk_asset(release)["name"], "android-ndk-r25c.tar.xz")

    def test_termux_release_asset_selector_rejects_ambiguous_archives(self):
        release = {
            "tag_name": termux_setup.NDK_TAG,
            "assets": [
                {"name": "android-ndk-r25c-aarch64.tar.xz"},
                {"name": "android-ndk-r25c-aarch64.zip"},
            ],
        }
        with self.assertRaisesRegex(termux_setup.SetupError, "еднозначно"):
            termux_setup.select_ndk_asset(release)

    def test_termux_platform_metadata_parser_reads_official_archive_and_checksum(self):
        xml = b"""<?xml version='1.0'?>
        <repository xmlns:xsi='http://www.w3.org/2001/XMLSchema-instance'>
          <remotePackage path='platforms;android-35'>
            <revision><major>2</major><minor>0</minor><micro>0</micro></revision>
            <archives><archive><complete>
              <checksum type='sha1'>0123456789abcdef0123456789abcdef01234567</checksum>
              <url>platform-35_r02.zip</url>
            </complete></archive></archives>
          </remotePackage>
        </repository>"""
        url, checksum, algorithm = termux_setup.parse_platform_archive(xml, 35)
        self.assertEqual(url, "platform-35_r02.zip")
        self.assertEqual(checksum, "0123456789abcdef0123456789abcdef01234567")
        self.assertEqual(algorithm, "sha1")

    def test_termux_platform_metadata_parser_rejects_missing_api(self):
        with self.assertRaisesRegex(termux_setup.SetupError, "не съдържа"):
            termux_setup.parse_platform_archive(b"<repository />", 99)

    def test_termux_ndk_root_requires_r25c_and_aarch64_runnable_clang(self):
        if os.name == "nt":
            self.skipTest("Termux NDK probe uses a POSIX shell-script fixture")
        with tempfile.TemporaryDirectory() as temp_dir:
            ndk = Path(temp_dir) / "android-ndk-r25c"
            (ndk / "build" / "cmake").mkdir(parents=True)
            (ndk / "build" / "cmake" / "android.toolchain.cmake").write_text("# toolchain", encoding="utf-8")
            (ndk / "source.properties").write_text("Pkg.Revision = 25.2.9519653\n", encoding="utf-8")
            clang = ndk / "toolchains" / "llvm" / "prebuilt" / "linux-aarch64" / "bin" / "clang++"
            clang.parent.mkdir(parents=True)
            clang.write_text("#!/bin/sh\necho 'clang version 14'\n", encoding="utf-8")
            clang.chmod(0o755)
            resolved = termux_setup.validate_ndk_root(ndk)
            self.assertEqual(resolved, ndk.resolve())

    def test_termux_ndk_validation_rejects_desktop_only_host(self):
        if os.name == "nt":
            self.skipTest("Termux NDK probe uses a POSIX shell-script fixture")
        with tempfile.TemporaryDirectory() as temp_dir:
            ndk = Path(temp_dir) / "android-ndk-r25c"
            (ndk / "build" / "cmake").mkdir(parents=True)
            (ndk / "build" / "cmake" / "android.toolchain.cmake").write_text("# toolchain", encoding="utf-8")
            (ndk / "source.properties").write_text("Pkg.Revision = 25.2.9519653\n", encoding="utf-8")
            clang = ndk / "toolchains" / "llvm" / "prebuilt" / "linux-x86_64" / "bin" / "clang++"
            clang.parent.mkdir(parents=True)
            clang.write_text("#!/bin/sh\nexit 0\n", encoding="utf-8")
            clang.chmod(0o755)
            with self.assertRaisesRegex(termux_setup.SetupError, "ARM64/Bionic"):
                termux_setup.validate_ndk_root(ndk)

    def test_termux_safe_tar_extraction_rejects_path_traversal(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            archive_path = root / "bad.tar"
            data = b"unsafe"
            info = tarfile.TarInfo("../escape.txt")
            info.size = len(data)
            with tarfile.open(archive_path, "w") as archive:
                archive.addfile(info, io.BytesIO(data))
            with self.assertRaisesRegex(termux_setup.SetupError, "Небезопасен път"):
                termux_setup.safe_extract_tar(archive_path, root / "extract")

    def test_termux_prepare_help_exposes_termux_mode(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "tools" / "prepare_discord.py"), "--help"],
            cwd=ROOT, text=True, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("--termux", result.stdout)
        self.assertIn("--ndk-archive", result.stdout)

    def test_termux_build_wrapper_has_valid_shell_syntax(self):
        bash = shutil.which("bash")
        if not bash:
            self.skipTest("bash not available")
        result = subprocess.run([bash, "-n", str(ROOT / "tools" / "termux-build.sh")], cwd=ROOT, text=True, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_termux_wrapper_delegates_to_upstream_helper_and_forwards_build_flags(self):
        wrapper = (ROOT / "tools" / "termux-build.sh").read_text(encoding="utf-8")
        self.assertIn('bash "$REPO_ROOT/termux-build.sh" --discord-rpc "${BUILD_ARGS[@]}"', wrapper)
        self.assertIn('BUILD_ARGS+=("$1")', wrapper)
        self.assertIn('BUILD_ARGS+=("$@")', wrapper)
        self.assertNotIn('"$PYTHON_BIN" "$REPO_ROOT/build.py"', wrapper)


if __name__ == "__main__":
    unittest.main(verbosity=2)
