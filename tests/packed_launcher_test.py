"""The packed PC launcher (tools/pack_launcher.py) on the system it was packed for.

    python tests/packed_launcher_test.py dist/BalatroLauncher.exe [PICTURE]

It opens the window, then makes a whole APK with the program standing in for Python, as the
window does, from a made-up game; then waits for a phone with Google's adb. PICTURE is where
a picture of the window goes, on Windows. It takes a home folder of its own.
"""

import os
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tests"))
import fake_game  # noqa: E402  (tools/ is on the path with it)
import phone  # noqa: E402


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
# No adb of the system's: the launcher has to get its own.
path = os.pathsep.join(folder for folder in os.environ["PATH"].split(os.pathsep)
                       if not os.path.exists(os.path.join(folder, "adb.exe" if os.name == "nt" else "adb")))
env = {**os.environ, "HOME": home, "USERPROFILE": home, "PATH": path, "PYTHONIOENCODING": "utf-8", "PYTHONUNBUFFERED": "1"}


def start(*parts):
    return subprocess.Popen([program, *parts], cwd=work if parts else home, env=env, stdin=subprocess.DEVNULL,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)


window = start()
time.sleep(20)
check("the window opens", window.poll() is None, window.poll() is not None and window.stdout.read().decode())
if os.name == "nt" and len(sys.argv) > 2:
    from PIL import ImageGrab
    ImageGrab.grab().save(sys.argv[2])
if os.name == "nt":
    subprocess.run(["taskkill", "/f", "/t", "/pid", str(window.pid)], stdout=subprocess.DEVNULL)
else:
    window.terminate()
window.wait()
check("it brought the repository", os.path.isfile(os.path.join(work, "build.py")))

build = start(os.path.join(work, "build.py"), "--no-ios", "--balatro", game, "--readabletro", "--keep-crt", "--force", "--steamodded")
output = build.stdout.read().decode("utf-8", "replace")
apk = os.path.join(work, "balatro-mobile-maker", os.path.basename(phone.APK))
check("an APK", build.wait() == 0 and os.path.isfile(apk), output[-3000:])

waiting = start(os.path.join(work, "tools", "phone.py"), apk)
said = ""
while phone.CONNECT not in said:
    line = waiting.stdout.readline().decode("utf-8", "replace")
    check("adb, and then it waits for a phone", line, said) if not line else None
    said += line
print("ok   adb, and then it waits for a phone")
waiting.terminate()
waiting.wait()
subprocess.run([os.path.join(work, "balatro-mobile-maker", "platform-tools", os.path.basename(phone.ADB)), "kill-server"])
if os.name == "nt":
    left = subprocess.run(["tasklist", "/fi", f"imagename eq {os.path.basename(program)}"], stdout=subprocess.PIPE).stdout.decode()
    check("nothing is left running", os.path.basename(program) not in left, left)
print("all passed")
