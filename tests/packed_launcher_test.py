"""The packed PC launcher (tools/pack_launcher.py) on the system it was packed for.

    python tests/packed_launcher_test.py dist/BalatroLauncher.exe [PICTURES]

It opens the window, then makes a whole APK and an IPA with the program standing in for
Python, as the window does, from a made-up game. PICTURES is a folder for what the screen shows, on Windows.
It takes a home folder of its own.
"""

import os
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tests"))
import fake_game  # noqa: E402  (the repository and tools/ are on the path with it)
import launcher  # noqa: E402


def check(name, good, why=""):
    if not good:
        sys.exit(f"FAIL {name}: {why}")
    print(f"ok   {name}", flush=True)


program = os.path.abspath(sys.argv[1])
home = tempfile.mkdtemp()
work = os.path.join(home, "BalatroPortrait")
game = os.path.join(home, "Downloads", "Balatro.exe")
os.makedirs(os.path.dirname(game))
fake_game.write(game, "steam", front=b"MZ LOVE")
env = {**os.environ, "HOME": home, "USERPROFILE": home, "PYTHONIOENCODING": "utf-8", "PYTHONUNBUFFERED": "1"}


def start(*parts):
    return subprocess.Popen([program, *parts], cwd=work if parts else home, env=env, stdin=subprocess.DEVNULL,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)


def picture(name):
    if os.name == "nt" and len(sys.argv) > 2:
        from PIL import ImageGrab
        os.makedirs(sys.argv[2], exist_ok=True)
        ImageGrab.grab().save(os.path.join(sys.argv[2], name))


window = start()
time.sleep(20)
check("the window opens", window.poll() is None, window.poll() is not None and window.stdout.read().decode())
picture("window.png")
launcher.kill(window)
window.wait()
check("it brought the repository", os.path.isfile(os.path.join(work, "build.py")))

made = {}
for phone, about in launcher.PHONES.items():
    choices = {"phone": phone, "game": game, "readabletro": True, "crt": True, "steamodded": True}
    build = start(os.path.join(work, "build.py"), *launcher.command(choices)[2:])
    output = build.stdout.read().decode("utf-8", "replace")
    made[phone] = os.path.join(work, os.path.relpath(about["built"], launcher.HOME))
    check(f"an {about['file']}", build.wait() == 0 and os.path.isfile(made[phone]), output[-3000:])
if os.name == "nt":
    folder = os.path.join(work, "APK")
    os.makedirs(folder)
    os.replace(made["android"], os.path.join(folder, "Balatro.apk"))
    launcher.show(folder)
    time.sleep(8)
    picture("file.png")
    left = subprocess.run(["tasklist", "/fi", f"imagename eq {os.path.basename(program)}"], stdout=subprocess.PIPE).stdout.decode()
    check("nothing is left running", os.path.basename(program) not in left, left)
print("all passed")
