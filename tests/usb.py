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
        version="versionCode=111 versionName=20.0.0-alpha.1"
        self.adb.side_effect=["35","arm64-v8a","versionCode=106","/dev/data 200000 100 199900 1% /data","Success",version,version,"Status: ok","1521"]
        usb.install("ABC",Path(__file__))
        usb.launch("ABC")
        verify.assert_called_once()
        self.assertEqual(self.adb.call_args_list[4].args[2:4],("install","-r"))
        self.assertEqual(self.adb.call_args_list[-1].args[-2:],("pidof",usb.APP))

    @patch("quest_usb.verify")
    def test_no_downgrade(self,verify):
        self.adb.side_effect=["35","arm64-v8a","versionCode=112"]
        with self.assertRaisesRegex(ValueError,"Newer"): usb.install("ABC",Path(__file__))
        self.assertEqual(self.adb.call_count,3)

    @patch("quest_usb.verify")
    def test_storage_and_abi(self,verify):
        for inputs in [["28","arm64-v8a"],["35","x86"],["35","arm64-v8a","","data 100 100 0 100% /data"]]:
            self.adb.side_effect=inputs
            with self.assertRaises(ValueError): usb.install("ABC",Path(__file__))
        self.assertFalse(any("install" in c.args for c in self.adb.call_args_list))

    @patch("quest_usb.installed",return_value=True)
    def test_startup(self,installed):
        import io
        from contextlib import redirect_stdout
        self.adb.side_effect=["82","PRIVATE\nBBU111_XR\nBBU111_READY","82"]
        out=io.StringIO()
        with redirect_stdout(out): usb.startup("HEADSET")
        self.assertNotIn("PRIVATE",out.getvalue())
        self.assertNotIn("HEADSET",out.getvalue())
        self.assertIn("--pid=82",self.adb.call_args_list[1].args)
        for inputs in [["82","BBU111_XR","82"],["82","BBU111_READY","82"],["82","BBU111_XR\nBBU111_READY","99"]]:
            self.adb.side_effect=inputs
            with self.assertRaises(RuntimeError): usb.startup("ABC")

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

    def sample(self):
        return dict(frames=900,seconds=10.05,p95_ms=12,p99_ms=17,peak_ms=42.,
                    over_72_hz=30,over_90_hz=310,interruptions=1)

    def test_frame_budget(self):
        text=usb.interpret(self.sample())
        self.assertIn("3.33%",text)
        self.assertIn("34.44%",text)
        self.assertIn("Krótka",text)
        self.assertIn("Przerwy",text)
        text=usb.interpret(dict(self.sample(),seconds=70.,interruptions=0,p99_ms=250))
        self.assertNotIn("Krótka",text)
        self.assertIn("histogramu",text)

    def test_select_latest_valid(self):
        valid="BBU111_FRAMES "+usb.json.dumps(self.sample())
        invalid="BBU111_FRAMES "+usb.json.dumps(dict(self.sample(),name="private"))
        self.assertEqual(usb.read_counters("debug\n"+valid+"\n"+invalid),self.sample())

    def test_invalid_export(self):
        for row in (None, [], dict(self.sample(),peak_ms=float("nan")),dict(self.sample(),frames=True),
                    dict(self.sample(),frames=-2),dict(self.sample(),p95_ms=1000),
                    dict(self.sample(),over_72_hz=500),dict(self.sample(),seconds=0),dict(self.sample(),ip="x")):
            with self.assertRaises(ValueError):
                usb.read_counters("BBU111_FRAMES "+usb.json.dumps(row))

    def test_process_changed(self):
        self.adb.side_effect=["versionCode=111 versionName=20.0.0-alpha.1","12",
                              "BBU111_FRAMES "+usb.json.dumps(self.sample()),"13"]
        with self.assertRaisesRegex(RuntimeError,"Session changed"): usb.report("ABC")
        self.assertIn("--pid=12",self.adb.call_args_list[2].args)

    def test_private_export(self):
        from tempfile import TemporaryDirectory
        from contextlib import chdir
        self.adb.side_effect=["versionCode=111 versionName=20.0.0-alpha.1","17",
                              "private\nBBU111_FRAMES "+usb.json.dumps(self.sample()),"17"]
        with TemporaryDirectory() as work, chdir(work):
            usb.report("PRIVATE")
            result,=Path(".").glob("*.json")
            self.assertEqual(usb.json.loads(result.read_text()),self.sample())
            summary=result.with_suffix(".md").read_text(encoding="utf-8")
            self.assertIn("90 Hz",summary)
            self.assertNotIn("private",summary.lower())

if __name__=="__main__": unittest.main()
