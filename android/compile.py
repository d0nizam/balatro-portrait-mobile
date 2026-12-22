#!/usr/bin/env python3
"""Compile android/java and write the smali build.py puts in the APK (src/smali).

    python android/compile.py --android-jar PATH --r8 PATH --apktool PATH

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


def main():
    parser = argparse.ArgumentParser(description="Compile android/java to src/smali.")
    parser.add_argument("--android-jar", required=True)
    parser.add_argument("--r8", required=True)
    parser.add_argument("--apktool", default=os.path.join(ROOT, "balatro-mobile-maker", "apktool.jar"))
    args = parser.parse_args()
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
        subprocess.run(["java", "-jar", args.apktool, "-q", "d", "-f", "-r", "-o", at("out"), at("code.apk")], check=True)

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
