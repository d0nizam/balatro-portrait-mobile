#!/usr/bin/env python3
"""Smoke test for the Android Auto Backup manifest/rule patch."""
from pathlib import Path
import sys
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import build  # noqa: E402

ANDROID_NS = "http://schemas.android.com/apk/res/android"


def main():
    with tempfile.TemporaryDirectory() as temp:
        apk_out = Path(temp)
        res_xml = apk_out / "res" / "xml"
        res_xml.mkdir(parents=True)
        manifest_path = apk_out / "AndroidManifest.xml"
        manifest_path.write_text(
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '  <application android:allowBackup="false" android:label="Balatro">\n'
            '  </application>\n'
            '</manifest>\n',
            encoding="utf-8",
        )

        build._patch_android_backup(str(apk_out))

        manifest = manifest_path.read_text(encoding="utf-8")
        assert 'android:allowBackup="true"' in manifest
        assert 'android:fullBackupContent="@xml/balatro_backup_rules"' in manifest
        assert 'android:dataExtractionRules="@xml/balatro_data_extraction_rules"' in manifest

        expected = {("file", "save/ASET/"), ("file", "save/game/Mods/")}
        legacy = ET.parse(res_xml / "balatro_backup_rules.xml").getroot()
        found_legacy = {
            (node.attrib["domain"], node.attrib["path"])
            for node in legacy.findall("exclude")
        }
        assert expected <= found_legacy, found_legacy

        modern = ET.parse(res_xml / "balatro_data_extraction_rules.xml").getroot()
        for section in ("cloud-backup", "device-transfer"):
            parent = modern.find(section)
            assert parent is not None, section
            found = {
                (node.attrib["domain"], node.attrib["path"])
                for node in parent.findall("exclude")
            }
            assert expected <= found, (section, found)

    print("Android Auto Backup patch test: OK")


if __name__ == "__main__":
    main()
