"""Source and in-memory XML checks only. No Android binaries or network."""
import os
from pathlib import Path
import sys
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
os.environ.setdefault("ANDROID_HOME","unused")
import quest
import itch82

class Profile(unittest.TestCase):
    def manifest(self, *, pkg=itch82.PACKAGE, permission="INTERNET", extra="", provider=None, preview="",edition="82"):
        tree=f"""<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="{pkg}">
        <uses-sdk/><uses-permission android:name="android.permission.{permission}"/>{extra}
        <application><activity android:name="com.godot.game.GodotApp"/>
        <activity-alias android:targetActivity="com.godot.game.GodotApp"><intent-filter/></activity-alias>
        <provider android:authorities="{provider or pkg+'.share'}"/></application></manifest>"""
        with patch.dict(os.environ,BBU_ITCH=edition,BBU_OFFLINE_PREVIEW=preview), \
                patch.object(quest.sp,"check_output",return_value=tree),patch.object(quest,"ZipFile") as archive:
            archive.return_value.__enter__.return_value.namelist.return_value=[]
            return ET.fromstring(quest.quest_manifest(None,[]))
    def test_isolation(self):
        tree=self.manifest()
        self.assertEqual(tree.get("package"),itch82.PACKAGE)
        for k in ("allowBackup","usesCleartextTraffic","debuggable"):
            self.assertEqual(tree.find("application").get(quest.A+k),"false")
    def test_permissions(self):
        with self.assertRaises(ValueError): self.manifest(permission="VIBRATE")
        with self.assertRaises(ValueError): self.manifest(extra='<uses-permission android:name="android.permission.RECORD_AUDIO"/>')
    def test_voice_edition(self):
        tree=self.manifest(edition="83",extra='<uses-permission android:name="android.permission.RECORD_AUDIO"/>')
        self.assertEqual(tree.get("package"),itch82.PACKAGE)
        with self.assertRaises(ValueError): self.manifest(edition="83")
    def test_editions(self):
        with self.assertRaises(ValueError): self.manifest(pkg=itch82.PACKAGE.removesuffix(".itch"))
        with self.assertRaises(ValueError): self.manifest(preview="52")
        with self.assertRaises(ValueError): self.manifest(provider="com.example.old.share")
    @unittest.skipUnless(__name__=="__main__","run via tools/check82.sh with a staged directory")
    def test_sources(self):
        root=STAGED
        preset=(root/"export_presets.cfg").read_text().splitlines()
        for option in ('permissions/internet=true','permissions/record_audio=false','package/signed=false',
                       'package/unique_name="'+itch82.PACKAGE+'"','version/code=266','version/name="166.0.0-test.1"'):
            self.assertIn(option,preset)
        self.assertIn("const CODE=266",(root/"scripts/release99.gd").read_text().splitlines())
        self.assertIn("res://itch/entry.gd",(root/"scenes/station.tscn").read_text())
        self.assertFalse((root/"android").exists())
        self.assertFalse((root/"addons/webrtc").exists())
        with self.assertRaises(ValueError): itch82.stage(root)

if __name__=="__main__":
    STAGED=Path(sys.argv.pop())
    unittest.main()
