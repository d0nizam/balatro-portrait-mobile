#!/usr/bin/env python3
"""Compile android/java and write the smali build.py puts in the APK (src/smali).

    python android/compile.py --android-jar PATH --r8 PATH --apktool PATH
    python android/compile.py ... --dexer      # android/dexer.jar anew, for a new D8

build.py, Termux included, only copies the smali, so this is for whoever edits the Java:
a JDK, android.jar from the Android SDK platform, D8 (r8.jar from Google's Maven
repository) and apktool.jar, which build.py leaves in balatro-mobile-maker/.
"""

import argparse
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JAVA = os.path.join(ROOT, "android", "java")
PACKAGE = os.path.join("org", "love2d", "android")
SMALI = os.path.join(ROOT, "src", "smali", PACKAGE)


DEXER = os.path.join(ROOT, "android", "dexer.jar")
DEXER_KEEPS = """
-keep class org.love2d.android.PortraitDexer { public static *** run(...); public static *** toArray(...); }
-keep class com.android.tools.r8.threading.** { *; }
-dontwarn **
"""
# D8 calls this in a few places, and Android has it only from 13 on.
NEW_CALL = re.compile(r"invoke-(?:interface|virtual)(/range)? (\{[^}]*\}), L[\w/$]+;->toArray\(Ljava/util/function/IntFunction;\)\[Ljava/lang/Object;")
OWN_CALL = (r"invoke-static\1 \2, Lorg/love2d/android/PortraitDexer;->toArray"
            r"(Ljava/util/Collection;Ljava/util/function/IntFunction;)[Ljava/lang/Object;")


def make_dexer(args):
    """D8 with everything taken out that PortraitDexer does not use, as Android runs it."""
    with tempfile.TemporaryDirectory() as tmp:
        def at(name):
            return os.path.join(tmp, name)

        subprocess.run(["javac", "-source", "8", "-target", "8", "-Xlint:-options", "-classpath", args.r8, "-d", at("classes"),
                        os.path.join(ROOT, "android", "dexer", "PortraitDexer.java")], check=True)
        subprocess.run(["jar", "cf", at("own.jar"), "-C", at("classes"), "."], check=True)
        with open(at("keep.pro"), "w") as f:
            f.write(DEXER_KEEPS)
        # The warnings are about java.lang.invoke and the like, which this never reaches.
        subprocess.run(["java", "-Xmx3g", "-cp", args.r8, "com.android.tools.r8.R8", "--release", "--min-api", "29", "--lib", args.android_jar,
                        "--pg-conf", at("keep.pro"), "--output", at("code.zip"), args.r8, at("own.jar")], check=True, stderr=subprocess.DEVNULL)
        with zipfile.ZipFile(at("code.zip")) as z, zipfile.ZipFile(at("code.apk"), "w") as apk:
            apk.writestr("classes.dex", z.read("classes.dex"))
        subprocess.run(["java", "-jar", args.apktool, "d", "-f", "-r", "-o", at("out"), at("code.apk")], check=True)
        changed = 0
        for path in glob.glob(os.path.join(at("out"), "smali", "**", "*.smali"), recursive=True):
            with open(path, encoding="utf-8") as f:
                text = f.read()
            text, count = NEW_CALL.subn(OWN_CALL, text)
            if count:
                changed += count
                with open(path, "w", encoding="utf-8", newline="\n") as f:
                    f.write(text)
        subprocess.run(["java", "-jar", args.apktool, "b", at("out"), "-o", at("done.apk")], check=True)
        with zipfile.ZipFile(at("done.apk")) as z, zipfile.ZipFile(args.r8) as r8, zipfile.ZipFile(DEXER, "w", zipfile.ZIP_DEFLATED) as out:
            for name, data in (("classes.dex", z.read("classes.dex")), ("LICENSE", r8.read("LICENSE"))):
                out.writestr(zipfile.ZipInfo(name), data, zipfile.ZIP_DEFLATED, 9)
    print(f"  android/dexer.jar: {os.path.getsize(DEXER) // 1024} KB, {changed} calls for Android 10 to 12")


def main():
    parser = argparse.ArgumentParser(description="Compile android/java to src/smali.")
    parser.add_argument("--android-jar", required=True)
    parser.add_argument("--r8", required=True)
    parser.add_argument("--apktool", default=os.path.join(ROOT, "balatro-mobile-maker", "apktool.jar"))
    parser.add_argument("--dexer", action="store_true")
    args = parser.parse_args()
    if args.dexer:
        make_dexer(args)
        return
    sources = sorted(glob.glob(os.path.join(JAVA, PACKAGE, "*.java")))

    with tempfile.TemporaryDirectory() as tmp:
        def at(name):
            return os.path.join(tmp, name)

        subprocess.run(["javac", "-source", "8", "-target", "8", "-Xlint:-options", "-Xlint:-deprecation", "-encoding", "UTF-8",
                        "-g:none", "-classpath", args.android_jar, "-d", at("classes"), *sources], check=True)
        classes = glob.glob(os.path.join(at("classes"), PACKAGE, "*.class"))
        os.makedirs(at("dex"))
        subprocess.run(["java", "-cp", args.r8, "com.android.tools.r8.D8", "--release", "--min-api", "21",
                        "--lib", args.android_jar, "--output", at("dex"), *classes], check=True)
        # apktool disassembles any APK, also one with nothing but the code in it.
        with zipfile.ZipFile(at("code.apk"), "w") as z:
            z.write(os.path.join(at("dex"), "classes.dex"), "classes.dex")
        subprocess.run(["java", "-jar", args.apktool, "d", "-f", "-r", "-o", at("out"), at("code.apk")], check=True)

        for old in glob.glob(os.path.join(SMALI, "Portrait*.smali")):
            os.remove(old)
        made = sorted(glob.glob(os.path.join(at("out"), "smali", PACKAGE, "*.smali")))
        if not made:
            sys.exit("ERROR: no smali came out")
        for path in made:
            with open(path, encoding="utf-8") as f:
                text = re.sub(r"\n{3,}", "\n\n", f.read())
            with open(os.path.join(SMALI, os.path.basename(path)), "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
    print(f"  {len(sources)} Java files -> {len(made)} smali files in src/smali/{PACKAGE.replace(os.sep, '/')}/")


if __name__ == "__main__":
    main()
