"""Emulate authorized ADB output, never contact hardware."""
import sys
import unittest
from pathlib import Path
from unittest.mock import patch, call
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"tools"))
import quest_usb as usb

class USB(unittest.TestCase):
    def setUp(self):
        mock=patch("quest_usb.adb")
        self.addCleanup(mock.stop)
        self.adb=mock.start()

    def test_select(self):
        self.adb.side_effect=["List of devices attached\nABC device\nDEF unauthorized","Meta Quest 3S"]
        self.assertEqual(usb.devices(None),["ABC"])

    def test_ambiguity(self):
        self.adb.return_value="ABC device\nDEF device"
        with self.assertRaises(ValueError): usb.devices(None)

    def test_model(self):
        self.adb.side_effect=["ABC device","Pixel"]
        with self.assertRaises(ValueError): usb.devices(None)

    def test_old_build(self):
        self.adb.return_value="versionCode=100 versionName=1.0.0-rc.1"
        with self.assertRaises(RuntimeError): usb.launch("ABC")
        self.assertEqual(self.adb.call_count,1)

    def test_invalid_file(self):
        with self.assertRaises(ValueError): usb.install("ABC",Path(__file__))
        self.adb.assert_not_called()

    @patch("quest_usb.time.sleep")
    @patch("quest_usb.verify")
    def test_update(self,verify,sleep):
        version="versionCode=104 versionName=2.0.0-alpha.1"
        self.adb.side_effect=["Success",version,version,"Status: ok","1521"]
        usb.install("ABC",Path("test.apk"))
        usb.launch("ABC")
        verify.assert_called_once()
        self.assertEqual(self.adb.call_args_list[0].args[2:4],("install","-r"))
        self.assertEqual(self.adb.call_args_list[-1].args[-2:],("pidof",usb.APP))

    def test_partial_bridge(self):
        self.adb.side_effect=["",RuntimeError("busy"),""]
        with self.assertRaises(RuntimeError):
            with usb.bridge(["ABC","DEF"]): self.fail("overwrote bridge")
        self.assertEqual(self.adb.call_args_list[-1],call("-s","ABC","reverse","--remove",usb.PORT))
        self.assertEqual(self.adb.call_count,3)

    def test_interrupted_bridge(self):
        with self.assertRaises(KeyboardInterrupt):
            with usb.bridge(["ABC"]): raise KeyboardInterrupt
        self.assertEqual(self.adb.call_args_list[-1],call("-s","ABC","reverse","--remove",usb.PORT))

if __name__=="__main__": unittest.main()
