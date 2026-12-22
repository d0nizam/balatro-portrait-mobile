#!/usr/bin/env python3
"""Balatro Portrait Launcher for the PC: build.py behind a window.

    python launcher.py

It finds Balatro in your Steam library, builds the portrait APK from it and puts it on a
phone over USB. The release files are this script packed with PyInstaller
(.github/workflows/launcher.yml), with no Python needed; they keep their working files in
~/BalatroPortrait.
"""

import json
import locale
import os
import queue
import runpy
import shutil
import subprocess
import sys
import threading

FROZEN = getattr(sys, "frozen", False)
SOURCE = getattr(sys, "_MEIPASS", None) or os.path.dirname(os.path.abspath(__file__))
HOME = os.path.join(os.path.expanduser("~"), "BalatroPortrait") if FROZEN else SOURCE
SETTINGS = os.path.join(HOME, ".launcher.json")
APK = os.path.join(HOME, "balatro-mobile-maker", "balatro-aligned-debugSigned.apk")

TEXT = {
    "game": ("Your Balatro", "Твоето Balatro"),
    "no_game": ("Balatro was not found in Steam. Choose Balatro.exe or Balatro.love.",
                "Не намерих Balatro в Steam. Избери Balatro.exe или Balatro.love."),
    "choose": ("Choose…", "Избери…"),
    "options": ("Options", "Настройки"),
    "readabletro": ("Readabletro font and textures", "Шрифт и текстури Readabletro"),
    "crt": ("CRT effect", "CRT ефект"),
    "steamodded": ("Steamodded, for mods", "Steamodded, за модове"),
    "discord": ("Discord Rich Presence", "Discord Rich Presence"),
    "save": ("Bring a save", "Внеси запис"),
    "no_save": ("None. A Steam save folder or a Google Takeout zip.", "Няма. Папка със записи от Steam или zip от Google Takeout."),
    "folder": ("Folder…", "Папка…"),
    "zip": ("Zip…", "Zip…"),
    "build": ("Make the APK", "Направи APK"),
    "building": ("Working… The first time takes a few minutes.", "Работя… Първия път отнема няколко минути."),
    "done": ("The APK is ready.", "APK файлът е готов."),
    "failed": ("That did not work. The last lines below say why.", "Не се получи. Последните редове долу казват защо."),
    "install": ("Install over USB", "Инсталирай през USB"),
    "show": ("Show the file", "Покажи файла"),
    "copy": ("Copy it to the phone and open it there.", "Копирай го на телефона и го отвори там."),
    "installing": ("Installing on the phone…", "Инсталирам на телефона…"),
    "installed": ("Installed. Open Balatro on the phone.", "Инсталирано. Отвори Balatro на телефона."),
    "no_phone": ("No phone found. Turn on USB debugging and connect it.", "Не виждам телефон. Включи USB debugging и го свържи."),
    "stop": ("The APK is not ready yet. Stop and close?", "APK файлът още не е готов. Да спра и да затворя ли?"),
}


def bulgarian():
    code = os.environ.get("LC_ALL") or os.environ.get("LC_MESSAGES") or os.environ.get("LANG") or ""
    if os.name == "nt":
        import ctypes
        code = locale.windows_locale.get(ctypes.windll.kernel32.GetUserDefaultUILanguage(), "")
    return code.lower().startswith("bg")


BULGARIAN = bulgarian()


def t(key):
    return TEXT[key][1 if BULGARIAN else 0]


def unpack():
    """A packed launcher brings the repository with it. build.py writes next to itself, so
    it works on a copy; the downloaded tools and the APK stay from one version to the next."""
    if not FROZEN:
        return
    for name in os.listdir(os.path.join(SOURCE, "repo")):
        source, target = os.path.join(SOURCE, "repo", name), os.path.join(HOME, name)
        if os.path.isdir(source):
            if name != "src":  # the game's extracted files live there too
                shutil.rmtree(target, ignore_errors=True)
            shutil.copytree(source, target, dirs_exist_ok=True)
        else:
            os.makedirs(HOME, exist_ok=True)
            shutil.copy2(source, target)


def load():
    try:
        with open(SETTINGS, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def store(settings):
    with open(SETTINGS, "w", encoding="utf-8") as f:
        json.dump(settings, f, indent=2)


def find_game():
    sys.path.insert(0, os.path.join(HOME, "tools"))
    import patches
    if patches.find_balatro():
        return patches.find_balatro()
    home = os.path.expanduser("~")
    steam = ["~/.steam/steam", "~/.local/share/Steam", "~/.var/app/com.valvesoftware.Steam/.local/share/Steam",
             "~/Library/Application Support/Steam"]
    for root in steam:
        folder = os.path.join(root.replace("~", home), "steamapps", "common", "Balatro")
        for name in ("Balatro.exe", os.path.join("Balatro.app", "Contents", "Resources", "Balatro.love")):
            if os.path.isfile(os.path.join(folder, name)):
                return os.path.join(folder, name)
    return ""


def stamp(path):
    info = os.stat(path)
    return f"{path}|{info.st_size}|{int(info.st_mtime)}"


def command(settings):
    """build.py with every question answered."""
    parts = [sys.executable, os.path.join(HOME, "build.py"), "--no-ios", "--balatro", settings["game"],
             "--readabletro" if settings["readabletro"] else "--no-readabletro",
             "--keep-crt" if settings["crt"] else "--disable-crt",
             "--discord-rpc" if settings.get("discord") else "--no-discord-rpc", "--force"]
    if settings["steamodded"]:
        parts.append("--steamodded")
    if settings.get("save"):
        parts += ["--import-save", settings["save"]]
    return parts


def discord_ready():
    """The Discord SDK is the builder's own download, set up once by discord-rpc/tools."""
    root = os.path.join(HOME, "discord-rpc")
    return (os.path.isfile(os.path.join(root, "vendor", "discord_partner_sdk.aar"))
            and os.path.isfile(os.path.join(root, "build", "discord-rpc", "prepare_manifest.json")))


def hidden():
    """No console window behind the launcher's on Windows."""
    return {"creationflags": subprocess.CREATE_NO_WINDOW} if os.name == "nt" else {}


class Window:
    def __init__(self, root):
        import tkinter as tk
        from tkinter import ttk
        self.tk, self.ttk, self.root = tk, ttk, root
        self.settings = {"readabletro": True, "crt": True, "steamodded": False, "discord": discord_ready(), **load()}
        self.settings["discord"] = self.settings["discord"] and discord_ready()
        self.settings.pop("save", None)
        if not os.path.isfile(self.settings.get("game") or ""):
            self.settings["game"] = find_game()
        self.lines = queue.Queue()
        self.process = None

        style = ttk.Style(root)
        if style.theme_use() == "default":  # Linux: Tk's own look is from the nineties
            style.theme_use("clam")
            root["background"] = style.lookup("TFrame", "background")
        root.title("Balatro Portrait Launcher")
        root.minsize(560, 560)
        root.protocol("WM_DELETE_WINDOW", self.close)
        page = ttk.Frame(root, padding=20)
        page.pack(fill="both", expand=True)
        page.columnconfigure(0, weight=1)

        game = self.section(page, "game")
        self.game = ttk.Label(game, wraplength=390, justify="left")
        self.game.grid(row=0, column=0, sticky="w")
        self.choose = ttk.Button(game, text=t("choose"), command=self.pick_game)
        self.choose.grid(row=0, column=1, sticky="e", padx=(12, 0))

        options = self.section(page, "options")
        self.values, self.checks = {}, []
        for row, key in enumerate(("readabletro", "crt", "steamodded") + (("discord",) if discord_ready() else ())):
            self.values[key] = tk.BooleanVar(value=self.settings[key])
            check = ttk.Checkbutton(options, text=t(key), variable=self.values[key])
            check.grid(row=row, column=0, sticky="w", pady=2)
            self.checks.append(check)

        save = self.section(page, "save")
        self.save = ttk.Label(save, wraplength=330, justify="left")
        self.save.grid(row=0, column=0, sticky="w")
        self.save_folder = ttk.Button(save, text=t("folder"), command=self.pick_save_folder)
        self.save_folder.grid(row=0, column=1, sticky="e", padx=(12, 0))
        self.save_zip = ttk.Button(save, text=t("zip"), command=self.pick_save_zip)
        self.save_zip.grid(row=0, column=2, sticky="e", padx=(6, 0))

        self.build = ttk.Button(page, text=t("build"), command=self.start)
        self.build.grid(row=6, column=0, sticky="ew", pady=(20, 0), ipady=8)
        self.message = ttk.Label(page, wraplength=500, justify="left")
        self.message.grid(row=7, column=0, sticky="w", pady=(12, 0))
        self.bar = ttk.Progressbar(page, mode="indeterminate")
        self.after = ttk.Frame(page)
        self.usb = ttk.Button(self.after, text=t("install"), command=self.install)
        if shutil.which("adb"):
            self.usb.pack(side="left", padx=(0, 8))
        ttk.Button(self.after, text=t("show"), command=self.show).pack(side="left")
        self.log = tk.Text(page, width=1, height=9, wrap="word", state="disabled", relief="flat", font="TkFixedFont")
        page.rowconfigure(10, weight=1)
        self.refresh()

    def section(self, page, title):
        frame = self.ttk.LabelFrame(page, text=t(title), padding=12)
        frame.grid(sticky="ew", pady=(0, 12))
        frame.columnconfigure(0, weight=1)
        return frame

    def refresh(self):
        busy = self.process is not None
        game = self.settings["game"]
        self.game["text"] = game or t("no_game")
        self.save["text"] = self.settings.get("save") or t("no_save")
        for control in (self.choose, self.save_folder, self.save_zip, self.usb, *self.checks):
            control["state"] = "disabled" if busy else "normal"
        self.build["state"] = "normal" if game and not busy else "disabled"
        if busy:
            self.bar.grid(row=8, column=0, sticky="ew", pady=(8, 0))
            self.bar.start(12)
        else:
            self.bar.stop()
            self.bar.grid_remove()

    def pick_game(self):
        from tkinter import filedialog
        path = filedialog.askopenfilename(parent=self.root, title=t("game"), filetypes=[("Balatro", "*.exe *.love *.apk"), ("*", "*")])
        if path:
            self.settings["game"] = path
            self.refresh()

    def pick_save_folder(self):
        from tkinter import filedialog
        self.settings["save"] = filedialog.askdirectory(parent=self.root, title=t("save"))
        self.refresh()

    def pick_save_zip(self):
        from tkinter import filedialog
        self.settings["save"] = filedialog.askopenfilename(parent=self.root, title=t("save"), filetypes=[("Zip", "*.zip")])
        self.refresh()

    def start(self):
        for key, value in self.values.items():
            self.settings[key] = value.get()
        game = stamp(self.settings["game"])
        if self.settings.get("extracted") != game:
            # Another copy of the game than last time: build.py takes its files out again.
            shutil.rmtree(os.path.join(HOME, "src", "resources"), ignore_errors=True)
        store(self.settings)
        self.after.grid_remove()

        def finished(code):
            if code == 0:
                self.settings["extracted"] = game
                store(self.settings)
                self.after.grid(row=9, column=0, sticky="w", pady=(12, 0))
            self.message["text"] = (t("done") + ("" if shutil.which("adb") else " " + t("copy"))) if code == 0 else t("failed")

        self.run(command(self.settings), t("building"), finished)

    def run(self, parts, message, finished):
        self.message["text"] = message
        self.log.grid(row=10, column=0, sticky="nsew", pady=(12, 0))
        self.log["state"] = "normal"
        self.log.delete("1.0", "end")
        self.log["state"] = "disabled"
        self.process = subprocess.Popen(parts, cwd=HOME, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                        env={**os.environ, "PYTHONIOENCODING": "utf-8", "PYTHONUNBUFFERED": "1"}, **hidden())
        self.refresh()
        threading.Thread(target=self.read, args=(self.process,), daemon=True).start()
        self.poll(finished)

    def read(self, process):
        for line in process.stdout:
            # A download redraws one line with \r: its last state is enough.
            self.lines.put(line.decode("utf-8", "replace").rstrip().split("\r")[-1])
        self.lines.put(process.wait())

    def poll(self, finished):
        while True:
            try:
                line = self.lines.get_nowait()
            except queue.Empty:
                self.root.after(100, self.poll, finished)
                return
            if isinstance(line, int):
                self.process = None
                finished(line)
                self.refresh()
                return
            self.log["state"] = "normal"
            self.log.insert("end", line + "\n")
            self.log["state"] = "disabled"
            self.log.see("end")

    def install(self):
        def finished(code):
            text = self.log.get("1.0", "end")
            missing = "no devices" in text or "unauthorized" in text or "device offline" in text
            self.message["text"] = t("installed") if code == 0 else t("no_phone") if missing else t("failed")

        self.run([shutil.which("adb"), "install", "-r", APK], t("installing"), finished)

    def show(self):
        if os.name == "nt":
            subprocess.Popen(["explorer", "/select,", APK])
        elif sys.platform == "darwin":
            subprocess.Popen(["open", "-R", APK])
        else:
            subprocess.Popen(["xdg-open", os.path.dirname(APK)])

    def close(self):
        if self.process:
            from tkinter import messagebox
            if not messagebox.askyesno("Balatro Portrait", t("stop"), parent=self.root):
                return
            if self.process:
                self.process.terminate()
        self.root.destroy()


def main():
    # build.py and the Discord tools start each other with sys.executable. In a packed
    # launcher that is this program, so it stands in for Python.
    if FROZEN and len(sys.argv) > 1 and sys.argv[1].endswith(".py"):
        sys.argv = sys.argv[1:]
        sys.path.insert(0, os.path.dirname(os.path.abspath(sys.argv[0])))
        runpy.run_path(sys.argv[0], run_name="__main__")
        return
    unpack()
    import tkinter
    root = tkinter.Tk()
    Window(root)
    root.mainloop()


if __name__ == "__main__":
    main()
