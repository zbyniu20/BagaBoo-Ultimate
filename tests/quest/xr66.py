"""Validate release inputs without exporting an application."""
import importlib.util
import os
from pathlib import Path
import tempfile
import xml.etree.ElementTree as ET
import struct
import unittest

ROOT=Path(__file__).resolve().parents[2]

def load(name):
    spec=importlib.util.spec_from_file_location('test_'+name, ROOT/'tools'/(name+'.py'))
    mod=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod

class Tracking(unittest.TestCase):
    def test_features(self):
        os.environ.setdefault("ANDROID_HOME",str(ROOT/"unused"))
        q=load('quest')
        root=ET.Element("manifest")
        app=ET.SubElement(root,"application")
        q.tracking66(root,app)
        self.assertEqual({x.get(q.A+'name') for x in root.findall('uses-permission')},
                         {"com.oculus.permission.BODY_TRACKING","com.oculus.permission.HAND_TRACKING"})
        self.assertEqual({(x.get(q.A+'name'),x.get(q.A+'required')) for x in root.findall('uses-feature')},
                         {("com.oculus.software.body_tracking","false"),("oculus.software.handtracking","false")})
        self.assertEqual({x.get(q.A+'value') for x in app.findall('meta-data')},{"LOW","V2.0"})

    def test_wrong_package(self):
        with tempfile.TemporaryDirectory() as work:
            self.assertRaises(ValueError,load("xr66").install,Path(work),b'wrong')
            self.assertFalse(list(Path(work).iterdir()))

    @unittest.skipUnless(os.getenv('BBU_XR_VENDORS_ZIP'),'offline release package not provided')
    def test_extension(self):
        with tempfile.TemporaryDirectory() as work:
            game=Path(work)
            (game/"project.godot").touch()
            raw=Path(os.environ['BBU_XR_VENDORS_ZIP']).read_bytes()
            load("xr66").install(game,raw)
            self.assertFalse(list(game.rglob('*.aar')))
            ext=game/'addons/tracking66'
            self.assertTrue((ext/'tracking.gdextension').is_file())
            for mode in ('debug','release'):
                data=(ext/'.bin/android'/('template_'+mode)/'arm64/libgodotopenxrvendors.so').read_bytes()
                self.assertEqual(struct.unpack_from('<H',data,18)[0],183)
                ph=struct.unpack_from('<Q',data,32)[0]
                size,count=struct.unpack_from('<HH',data,54)
                loads=0
                for i in range(count):
                    k=ph+i*size
                    if struct.unpack_from('<I',data,k)[0]!=1: continue
                    offset,addr=struct.unpack_from('<QQ',data,k+8)
                    self.assertGreaterEqual(struct.unpack_from('<Q',data,k+48)[0],16384)
                    self.assertEqual((offset-addr)%16384,0)
                    loads+=1
                self.assertGreater(loads,0)

if __name__=="__main__": unittest.main()
