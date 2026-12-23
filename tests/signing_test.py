#!/usr/bin/env python3
"""Android only updates an app from the key it was installed with. Every build signs with
the one inside uber-apk-signer: a new version of it with another key must not get past this.

Needs keytool on PATH. Downloads uber-apk-signer unless it is already in
balatro-mobile-maker/."""
import os
import re
import subprocess
import sys
import tempfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
import build  # noqa: E402

KEY = "1E:08:A9:03:AE:F9:C3:A7:21:51:0B:64:EC:76:4D:01:D3:D0:94:EB:95:41:61:B6:25:44:EA:8F:18:7B:59:53"

with tempfile.TemporaryDirectory() as tmp:
    signer = os.path.join(ROOT, "balatro-mobile-maker", "uber-apk-signer.jar")
    if not os.path.exists(signer):
        signer = os.path.join(tmp, "uber-apk-signer.jar")
        build._download(build.SIGNER_URL, signer)
    with zipfile.ZipFile(signer) as z:
        keystore = z.extract("debug.keystore", tmp)
    listing = subprocess.run(["keytool", "-list", "-v", "-keystore", keystore, "-storepass", "android"],
                             capture_output=True, text=True, check=True).stdout
found = re.search(r"SHA256: ([0-9A-F:]+)", listing).group(1)
if found != KEY:
    sys.exit(f"FAIL uber-apk-signer signs with {found}")
print("all passed")
