#!/usr/bin/env python3
"""Prepare Discord Social SDK Java/native payload in an apktool-decoded LMM APK.

The script patches the manifest and GameActivity smali, compiles the Java
bootstrap plus SDK classes to DEX files in a separate payload directory, and
copies native libraries. DEX files are added to the rebuilt APK afterwards by
add_dex_payload.py (apktool does not assemble arbitrary root-level .dex files).
"""
from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path
import xml.etree.ElementTree as ET

ANDROID_NS = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ANDROID_NS)


def fail(message: str) -> None:
    raise SystemExit(f"ERROR: {message}")


def android_attr(name: str) -> str:
    return f"{{{ANDROID_NS}}}{name}"


def run(command: list[str]) -> None:
    # Android SDK ships d8.bat on Windows. subprocess cannot execute a .bat
    # directly unless it is routed through cmd.exe.
    if os.name == "nt" and command and str(command[0]).lower().endswith((".bat", ".cmd")):
        command = ["cmd.exe", "/c"] + command
    print("+", " ".join(map(str, command)))
    result = subprocess.run(command)
    if result.returncode:
        fail(f"Command failed with exit code {result.returncode}: {command[0]}")


def read_aar_manifest(aar: Path) -> bytes | None:
    with zipfile.ZipFile(aar) as archive:
        try:
            return archive.read("AndroidManifest.xml")
        except KeyError:
            return None


def merge_manifest_children(root: ET.Element, aar_manifest_bytes: bytes | None) -> None:
    if not aar_manifest_bytes:
        return
    try:
        aar_root = ET.fromstring(aar_manifest_bytes)
    except ET.ParseError:
        print("WARNING: AAR manifest is not text XML; relying on SDK documentation / manual merge.")
        return

    app = root.find("application")
    if app is None:
        fail("Decoded APK manifest has no <application> element.")

    root_tags = {"uses-permission", "uses-permission-sdk-23", "uses-feature", "queries"}
    app_tags = {"activity", "activity-alias", "service", "receiver", "provider", "meta-data"}

    for child in list(aar_root):
        if child.tag in root_tags:
            if child.tag == "queries":
                existing_queries = root.find("queries")
                if existing_queries is None:
                    existing_queries = ET.Element("queries")
                    app_index = list(root).index(app)
                    root.insert(app_index, existing_queries)
                existing = {p.get(android_attr("name")) for p in existing_queries}
                for query_child in list(child):
                    key = query_child.get(android_attr("name"))
                    if key not in existing:
                        existing_queries.append(query_child)
                continue
            key = child.get(android_attr("name"))
            existing = {item.get(android_attr("name")) for item in list(root) if item.tag == child.tag}
            if key not in existing:
                root.append(child)
        elif child.tag == "application":
            for app_child in list(child):
                if app_child.tag not in app_tags:
                    continue
                key = app_child.get(android_attr("name"))
                existing = {item.get(android_attr("name")) for item in list(app) if item.tag == app_child.tag}
                if key and key not in existing:
                    app.append(app_child)


def compile_bootstrap(java_file: Path, aar: Path, android_jar: Path, d8: str, temp: Path) -> list[Path]:
    javac = shutil.which("javac")
    jar = shutil.which("jar")
    if not javac or not jar:
        fail("javac and jar must be installed (JDK 8+).")
    if not android_jar.is_file(): fail(f"Android platform android.jar not found: {android_jar}")

    sdk_classes = temp / "sdk-classes.jar"
    with zipfile.ZipFile(aar) as archive:
        try:
            sdk_jar = (
                "classes.jar"
                if "classes.jar" in archive.namelist()
                else "libs/discord_partner_sdk.jar"
            )
            sdk_classes.write_bytes(archive.read(sdk_jar))
        except KeyError:
            fail("Discord AAR has no classes.jar; cannot package its Java Android bootstrap API.")

        nested_jars = []
        for name in archive.namelist():
            if name.startswith("libs/") and name.endswith(".jar"):
                if name == sdk_jar:
                    continue
                destination = temp / Path(name).name
                destination.write_bytes(archive.read(name))
                nested_jars.append(destination)

    classes = temp / "bootstrap-classes"
    classes.mkdir()
    classpath = os.pathsep.join([str(android_jar), str(sdk_classes)] + [str(p) for p in nested_jars])
    run([javac, "-source", "8", "-target", "8", "-classpath", classpath, "-d", str(classes), str(java_file)])
    helper_jar = temp / "discord-rpc-bootstrap.jar"
    run([jar, "cf", str(helper_jar), "-C", str(classes), "."])

    inputs = [str(sdk_classes), str(helper_jar)] + [str(p) for p in nested_jars]
    dex_out = temp / "dex"
    dex_out.mkdir()
    command = [d8, "--min-api", "24", "--lib", str(android_jar), "--output", str(dex_out)] + inputs
    run(command)
    dex_files = sorted(dex_out.glob("classes*.dex"))
    if not dex_files:
        fail("D8 completed but did not produce classes*.dex")
    return dex_files



def patch_game_activity_smali(decoded_apk: Path) -> Path:
    """Insert the Discord SDK's documented setEngineActivity call in onCreate."""
    target_descriptor = "Lorg/love2d/android/GameActivity;"
    candidates = sorted(decoded_apk.glob("smali*/org/love2d/android/GameActivity.smali"))
    target = None
    for candidate in candidates:
        text = candidate.read_text(encoding="utf-8")
        if re.search(r"(?m)^\.class[^\n]*" + re.escape(target_descriptor), text):
            target = candidate
            break
    if target is None:
        fail("Could not find org.love2d.android.GameActivity.smali. The target LÖVE shell changed; inspect the Activity class before injecting.")

    content = target.read_text(encoding="utf-8")
    hook = "invoke-static {p0}, Lcom/balatro/discordrpc/DiscordRpcBootstrap;->onGameActivityCreate(Landroid/app/Activity;)V"
    if hook in content:
        print("GameActivity already contains the Discord initialization hook.")
        return target

    method_match = re.search(
        r"(?ms)^\.method[^\n]*\bonCreate\(Landroid/os/Bundle;\)V[^\n]*\n.*?^\.end method",
        content,
    )
    if not method_match:
        fail("GameActivity.smali has no onCreate(Bundle) method; cannot attach Discord SDK safely.")

    method_text = method_match.group(0)
    super_match = re.search(
        r"(?m)^\s*invoke-super(?:/range)?\s+\{[^}]*\}\s*,\s*[^\n]*->onCreate\(Landroid/os/Bundle;\)V[^\n]*$",
        method_text,
    )
    if not super_match:
        fail("Could not identify GameActivity.onCreate()'s invoke-super call. No smali was changed.")

    line_end = method_text.find("\n", super_match.end())
    if line_end < 0:
        fail("Unexpected end of GameActivity.onCreate() smali method.")
    patched_method = method_text[:line_end + 1] + "    " + hook + "\n" + method_text[line_end + 1:]
    content = content[:method_match.start()] + patched_method + content[method_match.end():]
    target.write_text(content, encoding="utf-8")
    print("Injected DiscordSocialSdkInit.setEngineActivity(this) into", target.relative_to(decoded_apk))
    return target

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--decoded-apk", required=True, type=Path, help="Directory created by apktool d")
    parser.add_argument("--aar", required=True, type=Path, help="Discord discord_partner_sdk.aar")
    parser.add_argument("--native-root", required=True, type=Path, help="Output from tools/build_native.py (contains <abi>/*.so)")
    parser.add_argument("--android-jar", required=True, type=Path, help="Android SDK platform android.jar (API 24 or newer)")
    parser.add_argument("--d8", required=True, help="Path to Android SDK build-tools d8 executable")
    parser.add_argument("--dex-output", required=True, type=Path, help="Directory to store D8 output; later pass it to add_dex_payload.py")
    parser.add_argument("--bootstrap-java", type=Path, default=Path(__file__).resolve().parents[1] / "android" / "DiscordRpcBootstrap.java")
    args = parser.parse_args()

    decoded = args.decoded_apk.expanduser().resolve()
    aar = args.aar.expanduser().resolve()
    native_root = args.native_root.expanduser().resolve()
    manifest_path = decoded / "AndroidManifest.xml"
    if not decoded.is_dir() or not manifest_path.is_file(): fail("--decoded-apk must be an apktool-decoded directory containing AndroidManifest.xml")
    if not aar.is_file(): fail(f"AAR not found: {aar}")
    if not native_root.is_dir(): fail(f"Native payload directory not found: {native_root}. Run build_native.py first.")
    if not args.android_jar.expanduser().is_file(): fail(f"Android platform android.jar not found: {args.android_jar}")
    if not args.bootstrap_java.is_file(): fail(f"Bootstrap Java source not found: {args.bootstrap_java}")

    try:
        tree = ET.parse(manifest_path)
    except ET.ParseError as exc:
        fail(f"AndroidManifest.xml is not decoded text XML. Run apktool d first. {exc}")
    root = tree.getroot()
    app = root.find("application")
    if app is None: fail("AndroidManifest.xml has no <application> element.")

    with tempfile.TemporaryDirectory(prefix="balatro-discord-rpc-") as temp_name:
        temp = Path(temp_name)
        dex_files = compile_bootstrap(args.bootstrap_java.resolve(), aar, args.android_jar.expanduser().resolve(), args.d8, temp)

        merge_manifest_children(root, read_aar_manifest(aar))
        app = root.find("application")

        # Discord's direct Android Rich Presence transport discovers the Discord
        # app through PackageManager. Android 11+ requires a package visibility query.
        # Do not add OAuth redirect activities: this patch does not authenticate.
        # Android 7.0 (API 24) is the minimum version documented for Social SDK.
        uses_sdk = root.find("uses-sdk")
        min_sdk = int(uses_sdk.get(android_attr("minSdkVersion"), "1")) if uses_sdk is not None else 1
        if min_sdk < 24:
            if uses_sdk is None:
                uses_sdk = ET.Element("uses-sdk")
                root.insert(list(root).index(app), uses_sdk)
            uses_sdk.set(android_attr("minSdkVersion"), "24")
            print("Raised minSdkVersion to 24 (Android 7.0), the Discord Social SDK minimum.")

        # Android 11+ package visibility: the native RPC SDK must be able to
        # discover the installed Discord application. Only expose this package.
        queries = root.find("queries")
        if queries is None:
            queries = ET.Element("queries")
            root.insert(list(root).index(app), queries)
        if not any(q.tag == "package" and q.get(android_attr("name")) == "com.discord" for q in list(queries)):
            package_query = ET.SubElement(queries, "package")
            package_query.set(android_attr("name"), "com.discord")

        tree.write(manifest_path, encoding="utf-8", xml_declaration=True)
        patch_game_activity_smali(decoded)

        dex_output = args.dex_output.expanduser().resolve()
        dex_output.mkdir(parents=True, exist_ok=True)
        for old_dex in dex_output.glob("classes*.dex"):
            old_dex.unlink()
        for source in dex_files:
            destination = dex_output / source.name
            shutil.copy2(source, destination)
            print("Prepared DEX payload", destination)

    copied_abis = []
    for abi_dir in sorted(p for p in native_root.iterdir() if p.is_dir()):
        libraries = list(abi_dir.glob("*.so"))
        if not libraries: continue
        target = decoded / "lib" / abi_dir.name
        target.mkdir(parents=True, exist_ok=True)
        for library in libraries:
            destination = target / library.name
            if destination.exists():
                if library.name == "libc++_shared.so":
                    # LÖVE already ships the NDK C++ runtime. The SDK bridge must
                    # use a byte-identical runtime; silently choosing one version
                    # can break either the game or the SDK at load time.
                    if destination.read_bytes() != library.read_bytes():
                        fail(
                            f"C++ runtime mismatch for {destination}. "
                            "Rebuild the bridge with the same NDK libc++ runtime as the game, "
                            "or use an SDK package built against that runtime. Refusing to guess."
                        )
                    print(f"Keeping identical existing C++ runtime: {destination}")
                    continue
                if destination.read_bytes() != library.read_bytes():
                    fail(f"Native library collision for {destination}. Refusing to overwrite an existing game library.")
                print(f"Keeping identical existing library: {destination}")
                continue
            shutil.copy2(library, destination)
        copied_abis.append(abi_dir.name)
        print(f"Injected {len(libraries)} native libraries for {abi_dir.name}")

    if not copied_abis: fail(f"No ABI native libraries found in {native_root}")
    print("Discord Social SDK manifest, Activity hook and native payload prepared.")
    print("Next: apktool b the decoded APK, then run add_dex_payload.py on the rebuilt APK and sign it.")


if __name__ == "__main__":
    main()
