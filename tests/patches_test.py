"""The patch applier on made-up files: no game needed.

    python tests/patches_test.py
"""

import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import patches  # noqa: E402


def text(*lines):
    return "".join(f"{line}\n" for line in lines).encode()


BASE = text("a", "b", "c", "d", "e", "f", "g", "h", "i", "j")
PATCH = b"""--- a/x.lua
+++ b/x.lua
@@ -3,7 +3,7 @@
 c
 d
 e
-f
+F
 g
 h
 i
"""
WANT = BASE.replace(b"f\n", b"F\n")
hunks = patches.parse_patch(PATCH)


def check(name, got, want):
    if got != want:
        sys.exit(f"FAIL {name}: {got!r} != {want!r}")
    print(f"ok   {name}")


# Issue #16: Steamodded already supplies the probability number via #1# in its
# localized blind text. The portrait blind-choice description must not re-add
# the vanilla prefix_node next to SMODS.localize_box.
for _target in ("portrait", "portrait-mobile"):
    _patch = os.path.join(
        os.path.dirname(os.path.abspath(__file__)), "..", "patches", _target,
        "functions", "UI_definitions.lua.patch",
    )
    with open(_patch, encoding="utf-8") as _fh:
        _data = _fh.read()
    check(
        f"{_target}: blind choice does not duplicate Steamodded #1# prefix",
        "+      if prefix_node then table.insert(nodes, 1, prefix_node) end" not in _data,
        True,
    )

# The same text in the panel during the round: the function that writes the number holds back.
for edition in ("portrait", "portrait-mobile"):
    with open(os.path.join(patches.ROOT, "patches", edition, "functions", "button_callbacks.lua.patch"), "rb") as f:
        hunk = f.read().split(b"\n G.FUNCS.HUD_blind_debuff_prefix = function(e)\n")[1][:300]
    check(f"{edition}: Steamodded's number in The Wheel's text stands alone",
          b"+  if SMODS then\n+    e.config.ref_table.val, e.config.scale = '', 0\n+    return\n" in hunk, True)

check("Steam copy", patches.game_target({"version.jkr": b"1.0.1o-FULL\n1.0.1o\nPROD_PC_Console"}), "steam")
check("Play copy", patches.game_target({"version.jkr": b"1.0.1o-FULL [M]\n1.0.1o\nPROD_mobile"}), "mobile")

check("exact", patches.apply_hunks(BASE, hunks), (WANT, [], []))

moved = text("new1", "new2") + BASE
check("moved lines", patches.apply_hunks(moved, hunks), (text("new1", "new2") + WANT, [], []))

changed_edge = BASE.replace(b"c\n", b"C\n")
check("context changed at the edge", patches.apply_hunks(changed_edge, hunks),
      (WANT.replace(b"c\n", b"C\n"), [1], []))

changed_core = BASE.replace(b"f\n", b"other\n")
check("the changed line itself differs", patches.apply_hunks(changed_core, hunks), (changed_core, [], [1]))

# Two hunks: the second is found after the first and keeps its drift.
two = patches.parse_patch(b"""@@ -1,2 +1,3 @@
 a
+a2
 b
@@ -9,2 +10,2 @@
 i
-j
+J
""")
check("drift between hunks", patches.apply_hunks(BASE, two)[0],
      text("a", "a2", "b", "c", "d", "e", "f", "g", "h", "i", "J"))

# A repeated block goes to the copy nearest the line the patch names.
repeated = text("x", "y", "z", "m", "x", "y", "z")
near = patches.parse_patch(b"""@@ -5,3 +5,3 @@
 x
-y
+Y
 z
""")
check("nearest of two matches", patches.apply_hunks(repeated, near)[0],
      text("x", "y", "z", "m", "x", "Y", "z"))

no_newline = patches.parse_patch(rb"""@@ -1,2 +1,2 @@
 a
-b
\ No newline at end of file
+B
\ No newline at end of file
""")
check("no newline at the end", patches.apply_hunks(b"a\nb", no_newline)[0], b"a\nB")

# Steamodded puts the sounds of mods in this line of the game, so neither set may change it.
for edition in ("portrait", "portrait-mobile"):
    with open(os.path.join(patches.ROOT, "patches", edition, "engine", "sound_manager.lua.patch"), "rb") as f:
        lines = f.read().split(b"\n")
    check(f"{edition}: the line for the sounds of mods is kept",
          [line[:1] for line in lines if b"local s = {sound = love.audio.newSource(" in line], [b" "])

print("all passed")
