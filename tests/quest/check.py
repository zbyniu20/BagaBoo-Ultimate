"""Private build staging, synthetic fixtures only. No requests, credentials or hardware."""
from unittest.mock import patch
import hashlib
import io, json, os, secrets, subprocess, sys, tempfile, unittest, zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
HERE=ROOT/"integrations/quest"
sys.path.insert(0,str(HERE))
import prepare as p
import verify
import review as wizard
from verify import NS,check_manifest

class Checks(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.dir=Path(tmp.name)
        self.client={key:secrets.token_hex(16) for key in p.FIELDS}
        self.client["META_APP_ID"]=str(10000+secrets.randbelow(90000))
        pins={k:hashlib.sha256(v.encode()).hexdigest() for k,v in self.client.items() if k!=p.SECRET}
        self.enterContext(patch.object(p,"PINS",pins))
        self.meta={key:True for key in json.loads((HERE/"diagnostic/meta.example.json").read_text())}
        self.meta["approved_version_code"]=p.DIAG["code"]
        self.meta["META_APP_ID"]=self.client["META_APP_ID"]
        self.review=json.loads((HERE/"deployment.example.json").read_text())
        self.review.update({k:v for k,v in self.client.items() if k!="EOS_CLIENT_SECRET"})
        self.review.update(approved_version_code=p.PROFILE["code"],PUBLIC_DEPLOYMENT_ID=secrets.token_hex(16),actions=sorted(p.LOBBY))
        for k in ("mapping_verified","user_id_granted","data_review","adult_group_2_to_6_verified","exclusive_adult_player_group","sdk_licenses_confirmed"):
            self.review[k]=True
    def test_policy(self):
        p.validate(self.client,self.review,False)
        self.assertRaises(p.Blocked,p.validate,self.client,self.review,True)
        self.review["actions"].append("createLobbyConference")
        for voice in [False,True]: p.validate(self.client,self.review,voice)
        for key,bad in {"approved_version_code":0,"platform":"Rift","mapping_verified":False,"trusted_server":True,"visibility":"Public",
                        "sandbox":"test","deployment":"Live Deployment","user_id_granted":False,"requires_user":False,
                        "PUBLIC_DEPLOYMENT_ID":self.client["EOS_DEPLOYMENT_ID"],"adult_group_2_to_6_verified":False,"exclusive_adult_player_group":False,
                        "EOS_SANDBOX_ID":self.client["EOS_PRODUCT_ID"],"actions":list(p.LOBBY)+["createRoomToken"]}.items():
            with self.subTest(key=key):
                self.assertRaises(p.Blocked,p.validate,self.client,{**self.review,key:bad},False)
        for k in p.FIELDS:
            self.assertRaises(p.Blocked,p.validate,{**self.client,k:""},self.review,False)
        self.assertRaises(p.Blocked,p.validate,{**self.client,"META_APP_SECRET":None},self.review,False)
        p.validate_meta(self.meta)
        self.assertRaises(p.Blocked,p.validate_meta,{**self.meta,"approved_version_code":112})
        self.assertTrue(118<p.DIAG["code"]<p.PROFILE["code"])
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
    def test_transcription(self):
        blank={**self.client,p.SECRET:""}
        p.validate(blank,self.review,False,without_secret=True)
        for k in p.PINS:
            new="10001" if k=="META_APP_ID" else secrets.token_hex(16)
            if new==blank[k]: new="10002"
            # Even if the operator copied the same wrong ID to both files.
            with self.subTest(field=k),self.assertRaises(p.Blocked):
                p.validate({**blank,k:new},{**self.review,k:new},False,without_secret=True)
        self.assertRaises(p.Blocked,p.validate,self.client,
                          {**self.review,"PUBLIC_DEPLOYMENT_ID":self.client["EOS_DEPLOYMENT_ID"].upper()},False)
        self.assertRaises(p.Blocked,p.validate,self.client,self.review,False,without_secret=True)
        for value in ("UZUPELNIANY_LOKALNIE","replace_me_before_use","",self.client["EOS_CLIENT_ID"]):
            self.assertRaises(p.Blocked,p.validate,{**blank,p.SECRET:value},self.review,False)

    def test_wizard(self):
        client={**self.client,p.SECRET:""}
        ids=[client[k] for k in p.FIELDS if k!=p.SECRET]+[self.review["PUBLIC_DEPLOYMENT_ID"]]
        for inputs,answers,ok in [(ids,["TAK"]*10,True),(ids,["NIE"],False),
                (ids,["TAK"]*4+["NIE"]+["TAK"]*5,False), (ids,["TAK"]*9+["NIE"],False),
                (ids[:3]+[ids[-1]],[],False)]:
            with patch.object(wizard.getpass,"getpass",side_effect=inputs),patch("builtins.input",side_effect=answers),patch("builtins.print"):
                if ok:
                    result=wizard.review(client,True)
                    self.assertNotIn(p.SECRET,result)
                    self.assertTrue(result["mapping_verified"])
                    p.validate(self.client,result,True)
                else:
                    self.assertRaises(p.Blocked,wizard.review,client,True)

    def test_hidden_input(self):
        with patch.object(sys.stdin,"isatty",return_value=False),patch.object(p.getpass,"getpass") as ask:
            self.assertRaises(p.Blocked,p.hidden_secret)
            ask.assert_not_called()
        key=self.client[p.SECRET]
        with patch.object(sys.stdin,"isatty",return_value=True),patch.object(sys.stderr,"isatty",return_value=True):
            for responses in ([key,key],[key,"other"],[EOFError],[p.getpass.GetPassWarning]):
                with patch.object(p.getpass,"getpass",side_effect=responses):
                    if responses==[key,key]:
                        self.assertTrue(p.hidden_secret()==key)
                    else:
                        self.assertRaises(p.Blocked,p.hidden_secret)

    def test_repository_and_links(self):
        file=self.dir/"private.client.json"
        file.write_text("{}")
        file.chmod(0o600)
        alias=self.dir/"alias"
        alias.hardlink_to(file)
        self.assertRaises(p.Blocked,p.private,file)
        alias.unlink()
        (self.dir/".git").mkdir()
        self.assertRaises(p.Blocked,p.private,file)

    def cloud(self):
        path=self.dir/"private.cloud.json"
        doc=dict(PDS_KEY=secrets.token_hex(32),EOS_DEPLOYMENT_ID=self.client["EOS_DEPLOYMENT_ID"],
                 own_files_read_write_only=True,meta_backup_reviewed=True)
        path.write_text(json.dumps(doc))
        path.chmod(0o600)
        return path,doc

    def test_cloud_wizard(self):
        path=self.dir/"quest.cloud.json"
        client={**self.client,p.SECRET:""}
        ids=[client[k] for k in p.FIELDS if k!=p.SECRET]+[self.review["PUBLIC_DEPLOYMENT_ID"]]
        for n in (12,11):
            with patch.object(wizard.getpass,"getpass",side_effect=ids),patch("builtins.input",side_effect=["TAK"]*n),patch("builtins.print"):
                data=wizard.review(client,True,path)
            key=p.cloud_key(path,client["EOS_DEPLOYMENT_ID"])
            if n==12: initial=key
            self.assertEqual(key,initial)
            self.assertNotIn(key,json.dumps(data))
            p.validate(self.client,data,True,cloud=path)
            self.assertRaises(p.Blocked,p.validate,self.client,data,True)
            self.assertRaises(p.Blocked,p.validate,self.client,self.review,False,cloud=path)
            self.assertRaises(p.Blocked,p.validate,self.client,{**data,"cloud_sha256":"wrong"},True,cloud=path)

    def test_cloud_gate(self):
        path,doc=self.cloud()
        deployment=self.client["EOS_DEPLOYMENT_ID"]
        self.assertEqual(p.cloud_key(path,deployment),doc["PDS_KEY"])
        for bad in [dict(PDS_KEY="a"*64),dict(PDS_KEY="."*64),dict(PDS_KEY=""),
                    dict(own_files_read_write_only=False),dict(meta_backup_reviewed=1),
                    dict(EOS_DEPLOYMENT_ID="other"),dict(server=True)]:
            path.write_text(json.dumps({**doc,**bad}))
            self.assertRaises(p.Blocked,p.cloud_key,path,deployment)

    def test_backup_allowlist(self):
        root=ET.Element("manifest")
        app=ET.SubElement(root,"application",{NS+"fullBackupContent":"@ref/0x7f050001",
                                             NS+"dataExtractionRules":"@ref/0x7f050002"})
        dump=b"resource 0x7f050001 xml/station_backup\nresource 0x7f050002 xml/station_extract"
        legacy,modern=[xml.encode() for xml in p.BACKUPS.values()]
        for raw in [legacy,modern]:
            for node in ET.fromstring(raw).iter("include"):
                self.assertEqual(node.attrib,dict(domain="file",path="station59.json.timeline"))
        with patch.object(verify,"tool",side_effect=[dump,legacy,modern]):
            verify.backup_rules("fixture",root)
        with patch.object(verify,"tool",side_effect=[dump,legacy,modern.replace(b"station59.json.timeline",b".")]):
            self.assertRaises(p.Blocked,verify.backup_rules,"fixture",root)
        app.set(NS+"fullBackupContent","@ref/0x7f050002")
        with patch.object(verify,"tool",side_effect=[dump]):
            self.assertRaises(p.Blocked,verify.backup_rules,"fixture",root)

    def test_manifest(self):
        for online,voice,diag in [(False,False,False),(False,False,True),(True,False,False),(True,True,False)]:
            v=p.DIAG if diag else p.PROFILE if online else dict(code=111,version="20.0.0-alpha.1")
            root=ET.Element("manifest",{"package":p.PROFILE["package"],NS+"versionCode":str(v["code"]),NS+"versionName":v["version"]})
            app=ET.SubElement(root,"application",{NS+"allowBackup":"false"})
            ET.SubElement(app,"meta-data",{NS+"name":"com.oculus.supportedDevices",NS+"value":"quest3|quest3s"})
            ET.SubElement(root,"uses-feature",{NS+"name":"android.hardware.vr.headtracking"})
            ET.SubElement(app,"category",{NS+"name":"com.oculus.intent.category.VR"})
            perms=["org.khronos.openxr.permission.OPENXR","org.khronos.openxr.permission.OPENXR_SYSTEM"]
            perms.extend(["com.oculus.permission.BODY_TRACKING","com.oculus.permission.HAND_TRACKING"])
            for name in ["com.oculus.software.body_tracking","oculus.software.handtracking"]:
                ET.SubElement(root,"uses-feature",{NS+"name":name,NS+"required":"false"})
            if online or diag:
                perms.append("android.permission.INTERNET")
                plugin="BagaProbe" if diag else "BagaQuest"
                ET.SubElement(app,"meta-data",{NS+"name":"org.godotengine.plugin.v2."+plugin,NS+"value":"game.bagaboo.quest."+plugin})
            if voice: perms.append("android.permission.RECORD_AUDIO")
            for name in perms: ET.SubElement(root,"uses-permission",{NS+"name":name})
            check_manifest(root,online,voice,diag)
            if online:
                app.set(NS+"allowBackup","true")
                self.assertRaises(p.Blocked,check_manifest,root,online,voice,diag,True)
                app.set(NS+"fullBackupContent","@xml/station_backup")
                app.set(NS+"dataExtractionRules","@xml/station_extract")
                check_manifest(root,online,voice,diag,True)
                self.assertRaises(p.Blocked,check_manifest,root,online,voice,diag)
                app.set(NS+"allowBackup","false")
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
            self.assertIn("version/code="+("119" if diag else "121"),preset)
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
        private_cloud,key=self.cloud()
        cloud_out=self.dir/"private_stage"
        self.assertRaises(p.Blocked,p.stage,cloud_out,sdk,self.meta,False,True,private_cloud)
        p.stage(cloud_out,sdk,self.client,True,cloud=private_cloud)
        build=cloud_out/"game/android/build"
        self.assertEqual(json.loads((build/"config/quest.json").read_text())["PDS_KEY"],key["PDS_KEY"])
        self.assertIn("BAGA_PDS=1",(build/"native/CMakeLists.txt").read_text())
        self.assertIn("BAGA_RTC=1",(build/"native/CMakeLists.txt").read_text())
        for name,xml in p.BACKUPS.items():
            self.assertEqual((build/"station-res/xml"/(name+".xml")).read_text(),xml)
        self.assertFalse((out/"game/android/build/station-res").exists())
        self.assertNotIn("PDS_KEY",json.loads((out/"game/android/build/config/quest.json").read_text()))
        aar=sdk/"eos-sdk.aar"
        with zipfile.ZipFile(aar,"a") as z:
            z.writestr("jni/arm64-v8a/libEOSSDK.so",b"fixture")
            z.writestr("jni/x86_64/libEOSSDK.so",b"other")
        self.assertRaises(p.Blocked,p.java_class,aar)
        (sdk/"arm64-v8a/libEOSSDK.so").write_bytes(b"fixture")
        original=aar.read_bytes()
        staged=self.dir/"java.aar"
        self.assertEqual(p.java_class(aar,staged),"test.api.EOSSDK")
        with zipfile.ZipFile(staged) as z: self.assertEqual(z.namelist(),["classes.jar"])
        self.assertEqual(original,aar.read_bytes())
        with zipfile.ZipFile(aar,"a") as z: z.writestr("jni/arm64-v8a/libunknown.so",b"")
        self.assertRaises(p.Blocked,p.java_class,aar)
        self.assertFalse(p.arm64(b""))
        self.assertRaises(p.Blocked,p.preset,True,True)
        self.assertRaises(p.Blocked,p.sdk_check,sdk,False,True)
        self.assertRaises(p.Blocked,p.sdk_check,sdk,True)
if __name__=="__main__": unittest.main()
