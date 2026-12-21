#!/usr/bin/env python3
"""Install an optional Discord RPC hook into balatro-portrait-mobile/build.py.

The hook runs at the start of the upstream _sign_apk(signer) function. With no
private Discord AAR staged, the regular upstream build remains unchanged.
"""
from __future__ import annotations

import argparse
import ast
import shutil
from pathlib import Path

HELPER_BEGIN = "# BEGIN BALATRO DISCORD RPC BUILD HELPER"
HELPER_END = "# END BALATRO DISCORD RPC BUILD HELPER"
CALL_BEGIN = "    # BEGIN BALATRO DISCORD RPC BUILD HOOK"
CALL_END = "    # END BALATRO DISCORD RPC BUILD HOOK"

HELPER = '''# BEGIN BALATRO DISCORD RPC BUILD HELPER
# Optional hook maintained by the Balatro Discord RPC integration.
def _balatro_discord_rpc_before_sign():
    import os as _rpc_os
    import subprocess as _rpc_subprocess
    import sys as _rpc_sys

    _rpc_mode = _rpc_os.environ.get("BALATRO_DISCORD_RPC", "auto").strip().lower()
    if _rpc_mode in ("0", "false", "off", "no", "disabled"):
        print("[Balatro Discord RPC] Disabled by BALATRO_DISCORD_RPC.")
        return
    if _rpc_mode not in ("auto", "1", "true", "on", "yes", "required"):
        raise RuntimeError("[Balatro Discord RPC] Invalid BALATRO_DISCORD_RPC value: " + _rpc_mode)

    _rpc_repo = _rpc_os.path.dirname(_rpc_os.path.abspath(__file__))
    _rpc_root = _rpc_os.path.join(_rpc_repo, "discord-rpc")
    _rpc_aar = _rpc_os.path.join(_rpc_root, "vendor", "discord_partner_sdk.aar")
    if not _rpc_os.path.isfile(_rpc_aar):
        if _rpc_mode in ("1", "true", "on", "yes", "required"):
            raise RuntimeError(
                "[Balatro Discord RPC] SDK AAR is required but missing: " + _rpc_aar
                + "\\nStage the official Discord SDK with discord-rpc/tools/prepare_discord.py."
            )
        print("[Balatro Discord RPC] Official SDK AAR not staged; skipping optional APK injection.")
        return

    _rpc_script = _rpc_os.path.join(_rpc_root, "tools", "build_hook.py")
    if not _rpc_os.path.isfile(_rpc_script):
        raise RuntimeError("[Balatro Discord RPC] Build hook is missing: " + _rpc_script)
    _rpc_command = [
        _rpc_sys.executable, _rpc_script,
        "--repo-root", _rpc_repo,
        "--apk", _rpc_os.path.join(WORKDIR, "balatro.apk"),
        "--workdir", WORKDIR,
        "--java", str(JAVA_BIN),
    ]
    _rpc_apktool = _rpc_os.environ.get("BALATRO_DISCORD_RPC_APKTOOL")
    if _rpc_apktool:
        _rpc_command.extend(["--apktool", _rpc_apktool])
    _rpc_apktool_jar = _rpc_os.environ.get("BALATRO_DISCORD_RPC_APKTOOL_JAR")
    if _rpc_apktool_jar:
        _rpc_command.extend(["--apktool-jar", _rpc_apktool_jar])
    _rpc_aapt2 = _rpc_os.environ.get("BALATRO_DISCORD_RPC_AAPT2")
    if IS_TERMUX:
        _rpc_aapt2 = str(_setup_termux_aapt2())
    if _rpc_aapt2:
        _rpc_command.extend(["--aapt2", _rpc_aapt2])

    print("[Balatro Discord RPC] Injecting native Android integration before signing...")
    _rpc_subprocess.run(_rpc_command, cwd=_rpc_repo, check=True)
    print("[Balatro Discord RPC] APK payload injected; continuing with the upstream signer.")
# END BALATRO DISCORD RPC BUILD HELPER
'''


def patch_build_file(build_py: Path, backup: bool = True) -> bool:
    build_py = build_py.expanduser().resolve()
    if not build_py.is_file():
        raise SystemExit(f"ERROR: build.py not found: {build_py}")
    source = build_py.read_text(encoding="utf-8")
    if HELPER_BEGIN in source or CALL_BEGIN.strip() in source:
        if HELPER_BEGIN in source and CALL_BEGIN.strip() in source:
            print("Discord RPC build hook is already installed; no changes made.")
            return False
        raise SystemExit("ERROR: build.py contains a partial Discord RPC hook. Restore its backup and re-run the installer.")

    try:
        tree = ast.parse(source, filename=str(build_py))
    except SyntaxError as exc:
        raise SystemExit(f"ERROR: cannot parse {build_py}: {exc}")

    functions = [
        node for node in tree.body
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)) and node.name == "_sign_apk"
    ]
    if len(functions) != 1:
        raise SystemExit(
            "ERROR: expected exactly one top-level def _sign_apk(signer) in build.py; "
            f"found {len(functions)}. The upstream build structure may have changed."
        )
    function = functions[0]
    if isinstance(function, ast.AsyncFunctionDef):
        raise SystemExit("ERROR: _sign_apk unexpectedly became async; refusing to patch it.")
    if not function.args.args or function.args.args[0].arg != "signer":
        raise SystemExit("ERROR: _sign_apk signature is not compatible with the expected signer argument.")

    names = {node.id for node in ast.walk(tree) if isinstance(node, ast.Name)}
    names.update(node.name for node in ast.walk(tree) if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)))
    required_names = {"WORKDIR", "JAVA_BIN", "IS_TERMUX", "_setup_termux_aapt2"}
    missing = sorted(required_names - names)
    if missing:
        raise SystemExit(
            "ERROR: upstream build.py is missing expected build symbols: " + ", ".join(missing)
            + ". Refusing to install a hook against an unrecognized build pipeline."
        )

    # Insert the call after a possible docstring, but before all functional code.
    body = function.body
    insertion_node = body[0]
    if (
        isinstance(insertion_node, ast.Expr)
        and isinstance(insertion_node.value, ast.Constant)
        and isinstance(insertion_node.value.value, str)
    ):
        if len(body) > 1:
            insertion_line = body[1].lineno
        else:
            insertion_line = insertion_node.end_lineno + 1
    else:
        insertion_line = insertion_node.lineno

    lines = source.splitlines(keepends=True)
    if insertion_line > len(lines) + 1:
        raise SystemExit("ERROR: could not locate the first statement in _sign_apk().")

    helper_line = function.lineno - 1
    if helper_line < 0:
        raise SystemExit("ERROR: invalid _sign_apk line number.")

    # Create a backup once, never overwrite the first pristine upstream copy.
    if backup:
        backup_path = build_py.with_name(build_py.name + ".balatro-discord-rpc.bak")
        if not backup_path.exists():
            shutil.copy2(build_py, backup_path)

    # The helper is top-level and must be placed before _sign_apk.
    lines.insert(helper_line, HELPER + "\n")
    # Account for the helper's inserted line count when locating the call.
    # HELPER is stored as one list element containing embedded newlines, so
    # it shifts the list index by exactly one item (not by its physical lines).
    call_index = insertion_line
    call_block = "\n".join((
        CALL_BEGIN,
        "    _balatro_discord_rpc_before_sign()",
        CALL_END,
        "",
    ))
    lines.insert(call_index, call_block)
    patched = "".join(lines)

    # A final parse prevents writing a syntactically invalid upstream builder.
    try:
        ast.parse(patched, filename=str(build_py))
    except SyntaxError as exc:
        raise SystemExit(f"ERROR: generated build.py patch did not parse; original file was not changed: {exc}")

    build_py.write_text(patched, encoding="utf-8", newline="")
    print(f"Installed optional Discord RPC hook in {build_py}")
    if backup:
        print(f"Original build.py backup: {build_py.with_name(build_py.name + '.balatro-discord-rpc.bak')}")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("repo", type=Path, help="Path to a balatro-portrait-mobile checkout")
    parser.add_argument("--build-py", type=Path, help="Explicit build.py path (defaults to <repo>/build.py)")
    parser.add_argument("--no-backup", action="store_true", help="Do not create a pristine build.py backup")
    args = parser.parse_args()
    build_py = args.build_py or (args.repo.expanduser().resolve() / "build.py")
    patch_build_file(build_py, backup=not args.no_backup)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
