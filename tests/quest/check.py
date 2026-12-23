"""Private build staging, synthetic fixtures only. No requests, credentials or hardware."""
import io, json, os, secrets, subprocess, sys, tempfile, unittest, zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
HERE=ROOT/"integrations/quest"
sys.path.insert(0,str(HERE))
import prepare as p
from verify import NS,check_manifest

class Checks(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.dir=Path(tmp.name)
        self.client={key:secrets.token_hex(16) for key in p.FIELDS}
        self.client["META_APP_ID"]=str(10000+secrets.randbelow(90000))
        self.meta={key:True for key in json.loads((HERE/"diagnostic/meta.example.json").read_text())}
        self.meta["META_APP_ID"]=self.client["META_APP_ID"]
        self.review=json.loads((HERE/"deployment.example.json").read_text())
        self.review.update({k:v for k,v in self.client.items() if k!="EOS_CLIENT_SECRET"})
        self.review.update(PUBLIC_DEPLOYMENT_ID=secrets.token_hex(16),actions=sorted(p.LOBBY))
        for k in ("mapping_verified","user_id_granted","data_review","two_adult_accounts_authorized","exclusive_adult_player_group","sdk_licenses_confirmed"):
            self.review[k]=True
    def test_policy(self):
        p.validate(self.client,self.review,False)
        self.assertRaises(p.Blocked,p.validate,self.client,self.review,True)
        self.review["actions"].append("createLobbyConference")
        for voice in [False,True]: p.validate(self.client,self.review,voice)
        for key,bad in {"platform":"Rift","mapping_verified":False,"trusted_server":True,"visibility":"Public",
                        "sandbox":"test","deployment":"Live Deployment","user_id_granted":False,"requires_user":False,
                        "PUBLIC_DEPLOYMENT_ID":self.client["EOS_DEPLOYMENT_ID"],"two_adult_accounts_authorized":False,"exclusive_adult_player_group":False,
                        "EOS_SANDBOX_ID":self.client["EOS_PRODUCT_ID"],"actions":list(p.LOBBY)+["createRoomToken"]}.items():
            with self.subTest(key=key):
                self.assertRaises(p.Blocked,p.validate,self.client,{**self.review,key:bad},False)
        for k in p.FIELDS:
            self.assertRaises(p.Blocked,p.validate,{**self.client,k:""},self.review,False)
        self.assertRaises(p.Blocked,p.validate,{**self.client,"META_APP_SECRET":None},self.review,False)
        p.validate_meta(self.meta)
        for k in self.meta:
            self.assertRaises(p.Blocked,p.validate_meta,{**self.meta,k:False})
        self.assertRaises(p.Blocked,p.validate_meta,{**self.meta,**self.client})
    def test_private(self):
        f=self.dir/"a"
        f.write_text(json.dumps(self.client))
        f.chmod(0o644)
        if os.name=="posix": self.assertRaises(p.Blocked,p.private,f)
        f.chmod(0o600)
        self.assertEqual(p.private(f),self.client)
        g=self.dir/"s"
        g.symlink_to(f)
        self.assertRaises(p.Blocked,p.private,g)
        self.assertRaises(p.Blocked,p.private,HERE/"client.example.json")
        result=subprocess.run([sys.executable,HERE/"prepare.py","--diagnostic","--client",f],capture_output=True)
        self.assertEqual(result.returncode,2)
        for v in self.client.values(): self.assertNotIn(v.encode(),result.stdout+result.stderr)
        f.write_text('{"duplicate":true,"duplicate":false}')
        self.assertRaises(p.Blocked,p.private,f)
    def test_manifest(self):
        for online,voice,diag in [(False,False,False),(False,False,True),(True,False,False),(True,True,False)]:
            v=p.DIAG if diag else p.PROFILE if online else dict(code=111,version="20.0.0-alpha.1")
            root=ET.Element("manifest",{"package":p.PROFILE["package"],NS+"versionCode":str(v["code"]),NS+"versionName":v["version"]})
            app=ET.SubElement(root,"application",{NS+"allowBackup":"false"})
            ET.SubElement(app,"meta-data",{NS+"name":"com.oculus.supportedDevices",NS+"value":"quest3|quest3s"})
            ET.SubElement(root,"uses-feature",{NS+"name":"android.hardware.vr.headtracking"})
            ET.SubElement(app,"category",{NS+"name":"com.oculus.intent.category.VR"})
            perms=["org.khronos.openxr.permission.OPENXR","org.khronos.openxr.permission.OPENXR_SYSTEM"]
            if online or diag:
                perms.append("android.permission.INTERNET")
                plugin="BagaProbe" if diag else "BagaQuest"
                ET.SubElement(app,"meta-data",{NS+"name":"org.godotengine.plugin.v2."+plugin,NS+"value":"game.bagaboo.quest."+plugin})
            if voice: perms.append("android.permission.RECORD_AUDIO")
            for name in perms: ET.SubElement(root,"uses-permission",{NS+"name":name})
            check_manifest(root,online,voice,diag)
            ET.SubElement(root,"uses-permission-sdk-23",{NS+"name":"android.permission.CAMERA"})
            self.assertRaises(p.Blocked,check_manifest,root,online,voice,diag)
    def test_stage(self):
        # Empty vendor files exercise copy boundaries only, never sdk_check or compile.
        sdk=self.dir/"fixture"
        (sdk/"include").mkdir(parents=True)
        (sdk/"arm64-v8a").mkdir()
        for lib in ("libEOSSDK.so","libovrplatformloader.so","libother.so"): (sdk/"arm64-v8a"/lib).touch()
        with zipfile.ZipFile(sdk/"godot-android-source.zip","w") as z:
            z.writestr("build.gradle","")
            z.writestr("AndroidManifest.xml","<manifest><application></application></manifest>")
        jar=io.BytesIO()
        with zipfile.ZipFile(jar,"w") as z: z.writestr("test/api/EOSSDK.class",b"")
        with zipfile.ZipFile(sdk/"eos-sdk.aar","w") as z: z.writestr("classes.jar",jar.getvalue())
        for i,(voice,diag) in enumerate([(False,True),(False,False),(True,False)]):
            out=self.dir/str(i)
            p.stage(out,sdk,self.meta if diag else self.client,voice,diag)
            build=out/"game/android/build"
            preset=(out/"game/export_presets.cfg").read_text()
            self.assertIn("version/code="+("112" if diag else "113"),preset)
            self.assertIn("permissions/record_audio="+str(voice).lower(),preset)
            self.assertTrue((out/"game/quest/entry.gd").is_file())
            self.assertFalse((build/"vendor/arm64-v8a/libother.so").exists())
            self.assertEqual((build/"vendor/eos-sdk.aar").exists(),not diag)
            self.assertEqual((build/"config/probe.txt").exists(),diag)
            self.assertEqual((build/"config/quest.json").exists(),not diag)
            self.assertEqual("BagaProbe" in (build/"AndroidManifest.xml").read_text(),diag)
            self.assertEqual("BAGA_RTC=1" in (build/"native/CMakeLists.txt").read_text(),voice)
            self.assertEqual((build/"native/probe.cpp").exists(),diag)
            self.assertFalse((out/"game/quest/session.gd").exists()==diag)
            self.assertRaises(p.Blocked,p.stage,out,sdk,self.client,False)
        self.assertFalse(p.arm64(b""))
        self.assertRaises(p.Blocked,p.preset,True,True)
        self.assertRaises(p.Blocked,p.sdk_check,sdk,False,True)
        self.assertRaises(p.Blocked,p.sdk_check,sdk,True)
if __name__=="__main__": unittest.main()
