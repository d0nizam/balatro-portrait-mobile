#!/usr/bin/env python3
"""Balatro Launcher for the PC: build.py behind a window.

    python launcher.py

It finds your Balatro, makes the portrait game from it, an APK for Android or an IPA for an
iPhone, and shows the file. The release files are this script packed with PyInstaller
(tools/pack_launcher.py), with no Python needed; they keep their working files in
~/BalatroPortrait.
"""

import glob
import hashlib
import json
import math
import os
import queue
import re
import runpy
import shutil
import subprocess
import sys
import threading

FROZEN = getattr(sys, "frozen", False)
SOURCE = getattr(sys, "_MEIPASS", None) or os.path.dirname(os.path.abspath(__file__))
HOME = os.path.join(os.path.expanduser("~"), "BalatroPortrait") if FROZEN else SOURCE
SETTINGS = os.path.join(HOME, ".launcher.json")

# The Android launcher's colors (PortraitLauncher.java).
BACKGROUND, CARD, TEXT, MUTED = "#1b2429", "#28343b", "#f0f4f6", "#aab8bf"
RED, BLUE, LINE = "#d6493e", "#1d7abd", "#54646d"

NO_GAME = "Balatro was not found. Install it from Steam, or choose Balatro.exe or Balatro.love."
PHONES = {
    "android": {
        "name": "Android", "file": "APK", "flags": [],
        "built": os.path.join(HOME, "balatro-mobile-maker", "balatro-aligned-debugSigned.apk"),
        "mods": "Documents/Balatro/ASET/Mods on the phone",
        "note": "Discord status: you turn it on in the game, Options > Settings > Discord. For age 13 and up.",
        "ready": "The APK is ready. Copy it to the phone and open it there.",
    },
    "iphone": {
        "name": "iPhone", "file": "IPA", "flags": ["--ios", "--skip-apk"],
        "built": os.path.join(HOME, "balatro-portrait.ipa"),
        "mods": "Files > On My iPhone > Balatro > game > Mods",
        "note": "An iPhone takes it only signed with your Apple ID. Sideloadly or AltStore does that, "
                "again every 7 days with a free one. Not tried on a real iPhone yet.",
        "ready": "The IPA is ready. Open it in Sideloadly or AltStore with the iPhone connected.",
    },
}
OPTIONS = {
    "readabletro": ("Readabletro font and textures", "Sharper text and cards on a small screen"),
    "crt": ("CRT effect", "The old-screen look. Off saves battery"),
    "steamodded": ("Steamodded", "Needed for mods. They go in {mods}"),
}
NO_SAVE = "Bring a save: Steam's Balatro folder, or a zip from Google Takeout."
MAKING = "Making the {file}... The first time takes a few minutes."
FAILED = "That did not work. The last lines below say why."
STOP = "The {file} is not ready yet. Stop and close?"


def unpack():
    """A packed launcher brings the repository with it. build.py writes next to itself, so
    it works on a copy; the downloaded tools and what was made stay from one version to the next."""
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


def look_at(path):
    """What it is, in words, and whether the game can be made from it."""
    import patches
    name = os.path.basename(path)
    try:
        version = patches.game_version(patches.read_game(path))
    except (patches.PatchError, OSError):
        return f"{name} is not Balatro.", False
    if version not in patches.TESTED_VERSIONS:
        return (f"This Balatro is version {version}, and this launcher is made for {', '.join(patches.TESTED_VERSIONS)}. "
                "Look for an update of the launcher."), False
    return f"{name}, version {version}", True


def find_game():
    """Steam's copy, or a file somewhere in Downloads, Desktop or Documents."""
    import patches
    steam = patches.find_balatro()
    if steam:
        return steam
    for folder in ("Downloads", "Desktop", "Documents"):
        for deep in ("", "*", os.path.join("*", "*")):
            for path in glob.glob(os.path.join(os.path.expanduser("~"), folder, deep, "[Bb]alatro*")):
                if path.lower().endswith((".exe", ".love")) and look_at(path)[1]:
                    return path
    return ""


def stamp(path):
    info = os.stat(path)
    return f"{path}|{info.st_size}|{int(info.st_mtime)}"


def program():
    """A mark of what goes in besides the game. It changes with an update."""
    mark = hashlib.sha256()
    for name in ("build.py", "src/portrait_*.lua", "src/smali/**", "patches/**", "android/**", "tools/*.py"):
        for path in sorted(glob.glob(os.path.join(HOME, *name.split("/")), recursive=True)):
            if os.path.isfile(path):
                with open(path, "rb") as f:
                    mark.update(f.read())
    return mark.hexdigest()


def command(settings):
    """build.py with every question answered."""
    parts = [sys.executable, os.path.join(HOME, "build.py"), "--balatro", settings["game"],
             *(PHONES[settings["phone"]]["flags"] or ["--no-ios"]),
             "--readabletro" if settings["readabletro"] else "--no-readabletro",
             "--keep-crt" if settings["crt"] else "--disable-crt", "--force"]
    if settings["steamodded"]:
        parts.append("--steamodded")
    if settings.get("save"):
        parts += ["--import-save", settings["save"]]
    return parts


def hidden():
    """No console window behind the launcher's on Windows."""
    return {"creationflags": subprocess.CREATE_NO_WINDOW} if os.name == "nt" else {}


def kill(process):
    """With what it has started. On Windows a program packed in one file is two processes,
    and ending the one we know leaves the other at work."""
    if os.name == "nt":
        subprocess.run(["taskkill", "/f", "/t", "/pid", str(process.pid)], stdout=subprocess.DEVNULL, **hidden())
    else:
        process.terminate()


def show(folder):
    """In the system's file manager."""
    if os.name == "nt":
        os.startfile(folder)
    else:
        subprocess.Popen(["open" if sys.platform == "darwin" else "xdg-open", folder])


class Window:
    def __init__(self, root):
        import tkinter as tk
        from tkinter import ttk
        import build
        self.ttk, self.root = ttk, root
        self.settings = {"phone": "android", "game": "", "save": "", "readabletro": True, "crt": True, "steamodded": True, **load()}
        if not os.path.isfile(self.settings["game"]):
            self.settings["game"] = find_game()
        if not os.path.exists(self.settings["save"]):
            self.settings["save"] = ""
        self.program = program()
        self.process = None

        root.title("Balatro Launcher")
        root["background"] = BACKGROUND
        root.resizable(False, False)
        # High enough for the longest it gets, also on a small laptop.
        root.geometry("+%d+%d" % (max(root.winfo_screenwidth() - self.px(640), 0) // 2, max(root.winfo_screenheight() - self.px(800), 0) // 2))
        root.protocol("WM_DELETE_WINDOW", self.close)
        self.styles()
        page = ttk.Frame(root, padding=self.px(18))
        page.pack(fill="both", expand=True)
        page.columnconfigure(0, weight=1)
        ttk.Label(page, text="Balatro Launcher", style="Title.TLabel").grid(sticky="w")
        ttk.Label(page, text=build.MOD_VERSION, style="Muted.TLabel").grid(sticky="w")

        self.phone = tk.StringVar(value=self.settings["phone"])
        self.pick = []
        phones = ttk.Frame(page)
        phones.grid(sticky="ew", pady=(self.px(12), 0))
        phones.columnconfigure((0, 1), weight=1, uniform="half")
        for column, (key, phone) in enumerate(PHONES.items()):
            self.pick.append(ttk.Radiobutton(phones, text=phone["name"], value=key, variable=self.phone, command=self.choose))
            self.pick[-1].grid(row=0, column=column, sticky="ew")

        game = self.card(page, "Your Balatro")
        self.game = self.label(game, 380)
        self.game.grid(row=1, column=0, sticky="w")
        self.pick.append(self.button(game, "Choose...", self.pick_game))
        self.pick[-1].grid(row=1, column=1, sticky="e", padx=(self.px(12), 0))

        options = self.card(page, "Options")
        self.values, self.infos = {}, {}
        for key, (name, _) in OPTIONS.items():
            self.values[key] = tk.BooleanVar(value=self.settings[key])
            check = ttk.Checkbutton(options, text=name, variable=self.values[key], command=self.choose)
            check.grid(sticky="ew")
            self.infos[key] = ttk.Label(options, style="Info.TLabel")
            self.infos[key].grid(sticky="w", pady=(0, self.px(6)))
            self.pick.append(check)
        self.note = self.label(options, 560, style="Info.TLabel")
        self.note.grid(sticky="w", pady=(self.px(4), 0))

        save = self.card(page, "Your progress")
        self.save = self.label(save, 310)
        self.save.grid(row=1, column=0, sticky="w")
        for column, (name, action) in enumerate((("Folder...", self.pick_save_folder), ("Zip...", self.pick_save_zip)), 1):
            self.pick.append(self.button(save, name, action))
            self.pick[-1].grid(row=1, column=column, sticky="e", padx=(self.px(12 if column == 1 else 6), 0))

        self.message = self.label(page, 590, style="TLabel")
        self.bar = ttk.Progressbar(page, mode="indeterminate")
        self.line = self.label(page, 590, style="Muted.TLabel")
        self.make = self.button(page, "", self.start, "Red.TButton")
        self.show = self.button(page, "", lambda: show(os.path.dirname(self.ready())))
        self.log = tk.Text(page, width=1, height=7, wrap="word", state="disabled", relief="flat", font="TkFixedFont",
                           background=CARD, foreground=TEXT, padx=self.px(10), pady=self.px(8))
        self.refresh()

    # -- how it looks --

    def px(self, size):
        """A length at 96 dots per inch, on this screen."""
        return round(size * self.root.winfo_fpixels("1i") / 96) if os.name == "nt" else size

    def styles(self):
        from tkinter import font
        family = font.nametofont("TkDefaultFont").actual("family")
        style = self.ttk.Style(self.root)
        style.theme_use("clam")  # the one theme that takes colors on every system
        style.configure(".", background=BACKGROUND, foreground=TEXT, font=(family, 11))
        for name, options in {
            "Title.TLabel": {"font": (family, 20, "bold")},
            "Muted.TLabel": {"foreground": MUTED, "font": (family, 10)},
            "Card.TFrame": {"background": CARD},
            "Card.TLabel": {"background": CARD},
            "Info.TLabel": {"background": CARD, "foreground": MUTED, "font": (family, 10)},
            "TCheckbutton": {"background": CARD, "padding": (self.px(2), 0, 0, 0)},
            "TButton": {"background": CARD, "bordercolor": LINE, "lightcolor": CARD, "darkcolor": CARD, "focuscolor": CARD,
                        "padding": (self.px(12), self.px(6))},
            "Red.TButton": {"background": RED, "bordercolor": RED, "lightcolor": RED, "darkcolor": RED, "focuscolor": RED,
                            "font": (family, 13, "bold"), "padding": self.px(10)},
            "TRadiobutton": {"background": CARD, "anchor": "center", "padding": self.px(8), "relief": "flat"},
            "TProgressbar": {"background": BLUE, "troughcolor": CARD, "bordercolor": CARD, "lightcolor": BLUE, "darkcolor": BLUE},
        }.items():
            style.configure(name, **options)
        self.switches = [self.switch(BACKGROUND, MUTED, 0), self.switch(BLUE, TEXT, 1)]  # Tk keeps no reference
        style.element_create("Switch", "image", self.switches[0], ("selected", self.switches[1]))
        style.layout("TCheckbutton", [("Checkbutton.padding", {"sticky": "nswe", "children": [
            ("Switch", {"side": "right"}), ("Checkbutton.label", {"side": "left"})]})])
        style.map("TCheckbutton", background=[("active", CARD)], foreground=[("disabled", LINE)])
        style.layout("TRadiobutton", [("Button.border", {"sticky": "nswe", "children": [
            ("Radiobutton.padding", {"sticky": "nswe", "children": [("Radiobutton.label", {"sticky": ""})]})]})])
        style.map("TRadiobutton", background=[("selected", BLUE), ("active", LINE)], foreground=[("disabled", MUTED)])
        style.map("TButton", background=[("disabled", CARD), ("active", LINE)], foreground=[("disabled", LINE)], bordercolor=[("focus", TEXT)])
        style.map("Red.TButton", background=[("active", "#e2645a")])

    def switch(self, track, knob, on):
        """The switch of an option: a track with round ends and a knob, smooth against the card."""
        from tkinter import PhotoImage
        height = self.px(20)
        width, middle, radius = round(height * 1.8), (height - 1) / 2, height / 2
        image = PhotoImage(width=width, height=height)

        def mix(under, over, amount):
            return [a + (b - a) * min(max(amount, 0), 1) for a, b in zip(under, over)]

        card, track, knob = ([int(color[n:n + 2], 16) for n in (1, 3, 5)] for color in (CARD, track, knob))
        center = width - 1 - middle if on else middle
        for y in range(height):
            for x in range(width):
                near = min(max(x, middle), width - 1 - middle)
                color = mix(card, track, radius + 0.5 - math.hypot(x - near, y - middle))
                color = mix(color, knob, radius * 0.7 + 0.5 - math.hypot(x - center, y - middle))
                image.put("#%02x%02x%02x" % tuple(round(part) for part in color), (x, y))
        return image

    def card(self, page, heading):
        card = self.ttk.Frame(page, style="Card.TFrame", padding=(self.px(16), self.px(12)))
        card.grid(sticky="ew", pady=(self.px(12), 0))
        card.columnconfigure(0, weight=1)
        self.ttk.Label(card, text=heading, style="Info.TLabel").grid(row=0, sticky="w", pady=(0, self.px(4)))
        return card

    def label(self, parent, width, text="", style="Card.TLabel"):
        return self.ttk.Label(parent, text=text, style=style, wraplength=self.px(width), justify="left")

    def button(self, parent, text, action, style="TButton"):
        return self.ttk.Button(parent, text=text, command=action, style=style)

    def refresh(self):
        busy = self.process is not None
        phone, game = PHONES[self.settings["phone"]], self.settings["game"]
        for key, (_, info) in OPTIONS.items():
            self.infos[key]["text"] = info.format(**phone)
        self.note["text"] = phone["note"]
        self.make["text"], self.show["text"] = "Make the " + phone["file"], "Show the " + phone["file"]
        self.game["text"], usable = look_at(game) if game else (NO_GAME, False)
        self.save["text"] = self.settings["save"] or NO_SAVE
        for control in self.pick:
            control.state(["disabled" if busy else "!disabled"])
        made = usable and self.settings.get("made " + phone["file"]) == self.wanted() and os.path.isfile(self.ready())
        if made:
            self.message["text"] = phone["ready"]
        self.place(self.make, usable and not made and not busy, row=13, pady=(self.px(16), 0))
        self.place(self.show, made and not busy, row=14, pady=(self.px(12), 0))
        self.place(self.message, bool(self.message["text"]), row=10, pady=(self.px(14), 0))
        self.place(self.bar, busy, row=11, pady=(self.px(8), 0))
        self.place(self.line, busy, row=12, pady=(self.px(6), 0))
        if busy:
            self.bar.start(12)
        else:
            self.bar.stop()

    @staticmethod
    def place(control, shown, **where):
        if shown:
            control.grid(sticky="ew", **where)
        else:
            control.grid_remove()

    # -- what is chosen --

    def ready(self):
        """The finished file: alone in its folder, so there is nothing to look for."""
        kind = PHONES[self.settings["phone"]]["file"]
        return os.path.join(HOME, kind, "Balatro." + kind.lower())

    def wanted(self):
        """What it is made from, to tell whether the one there still is that."""
        return "|".join([self.program, stamp(self.settings["game"]), self.settings["save"],
                         *(key for key in OPTIONS if self.settings[key])])

    def choose(self, **chosen):
        self.settings.update(chosen, phone=self.phone.get(), **{key: value.get() for key, value in self.values.items()})
        self.message["text"] = ""
        self.log.grid_remove()
        self.refresh()

    def pick_game(self):
        from tkinter import filedialog
        path = filedialog.askopenfilename(parent=self.root, title="Your Balatro",
                                          filetypes=[("Balatro", "*.exe *.love *.apk"), ("All files", "*")])
        if path:
            self.choose(game=path)

    def pick_save_folder(self):
        from tkinter import filedialog
        home = os.environ.get("APPDATA") or os.path.expanduser("~/Library/Application Support")  # Windows, macOS
        self.choose(save=filedialog.askdirectory(parent=self.root, title="Your progress",
                                                 initialdir=os.path.join(home, "Balatro")) or "")

    def pick_save_zip(self):
        from tkinter import filedialog
        self.choose(save=filedialog.askopenfilename(parent=self.root, title="Your progress", filetypes=[("Zip", "*.zip")]) or "")

    # -- work --

    def start(self):
        self.log.grid_remove()
        phone, wanted, game = PHONES[self.settings["phone"]], self.wanted(), stamp(self.settings["game"])
        if self.settings.get("extracted") != game:
            # Another copy of the game than last time: build.py takes its files out again.
            shutil.rmtree(os.path.join(HOME, "src", "resources"), ignore_errors=True)

        store(self.settings)
        self.message["text"] = MAKING.format(**phone)
        self.lines = []
        self.process = subprocess.Popen(command(self.settings), cwd=HOME, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                        stderr=subprocess.STDOUT, **hidden(),
                                        env={**os.environ, "PYTHONIOENCODING": "utf-8", "PYTHONUNBUFFERED": "1"})
        output = queue.Queue()
        threading.Thread(target=self.read, args=(self.process, output), daemon=True).start()
        self.refresh()

        def finished(code):
            self.process = None
            if code:
                self.failed()
                return
            os.makedirs(os.path.dirname(self.ready()), exist_ok=True)
            os.replace(phone["built"], self.ready())
            self.settings.update({"extracted": game, "made " + phone["file"]: wanted})
            store(self.settings)
            self.refresh()
            show(os.path.dirname(self.ready()))

        self.poll(output, finished)

    def failed(self):
        self.message["text"] = FAILED
        self.log.grid(row=15, sticky="nsew", pady=(self.px(12), 0))
        self.log["state"] = "normal"
        self.log.delete("1.0", "end")
        self.log.insert("end", "\n".join(self.lines))
        self.log["state"] = "disabled"
        self.log.see("end")
        self.refresh()

    @staticmethod
    def read(process, output):
        rest = b""
        for chunk in iter(lambda: process.stdout.read1(65536), b""):
            *lines, rest = (rest + chunk).split(b"\n")
            for line in lines:
                output.put((clean(line), True))
            output.put((clean(rest), False))  # a download redraws one line with \r
        output.put((process.wait(), None))

    def poll(self, output, finished):
        while not output.empty():
            text, whole = output.get()
            if whole is None:
                finished(text)
                return
            if text:
                self.line["text"] = text
                if whole:
                    self.lines.append(text)
        self.root.after(100, self.poll, output, finished)

    def close(self):
        if self.process:
            from tkinter import messagebox
            if not messagebox.askyesno("Balatro Launcher", STOP.format(**PHONES[self.settings["phone"]]), parent=self.root):
                return
            if self.process:
                kill(self.process)
        self.root.destroy()


def clean(line):
    """The last state of a line, without the bar that build.py draws for a terminal."""
    text = line.decode("utf-8", "replace").rstrip().split("\r")[-1]
    return re.sub(r"\[[#-]+\]\s*", "", text).strip()


def stand_in():
    """build.py and the tools start each other with sys.executable. In a packed launcher
    that is this program, so it runs the script it is given, as Python would."""
    sys.argv = sys.argv[1:]
    sys.path.insert(0, os.path.dirname(os.path.abspath(sys.argv[0])))
    if os.name == "nt":
        # It has no console to share, and Java would open one of its own.
        class Popen(subprocess.Popen):
            def __init__(self, *args, **options):
                super().__init__(*args, **{**hidden(), **options})
        subprocess.Popen = Popen
    runpy.run_path(sys.argv[0], run_name="__main__")


def main():
    if FROZEN and len(sys.argv) > 1 and sys.argv[1].endswith(".py"):
        stand_in()
        return
    unpack()
    sys.path[:0] = [HOME, os.path.join(HOME, "tools")]
    if os.name == "nt":
        import ctypes
        ctypes.windll.shcore.SetProcessDpiAwareness(1)  # sharp on a scaled screen
    import tkinter
    root = tkinter.Tk()
    Window(root)
    root.mainloop()


if __name__ == "__main__":
    main()
