"""Assemble an unsigned Quest APK from Godot 4.8 and the Khronos ARM64 loader.
Run after Godot export, before zipalign and apksigner. Never edits the input.
"""
from pathlib import Path
import hashlib
import os
import subprocess as sp
import sys
import tempfile
from xml.etree import ElementTree as ET
from zipfile import ZipFile, ZIP_STORED, ZIP_DEFLATED

A = '{http://schemas.android.com/apk/res/android}'
ET.register_namespace('android', A[1:-1])
SDK = Path(os.environ['ANDROID_HOME'])
AAPT = SDK/'build-tools/36.1.0/aapt2'
ANALYZER = SDK/'cmdline-tools/latest/bin/apkanalyzer'
XR_SHA = 'a298c326085b09181c85235fb04d37510939bd30938ed4322c093c09780e8643'
LOADER = 'arm64-v8a/libopenxr_loader.so'

def tracking66(root,app):
    for name in ('com.oculus.permission.BODY_TRACKING','com.oculus.permission.HAND_TRACKING'):
        root.insert(list(root).index(app),ET.Element('uses-permission',{A+'name':name}))
    for name in ('com.oculus.software.body_tracking','oculus.software.handtracking'):
        root.insert(list(root).index(app),ET.Element('uses-feature',{A+'name':name,A+'required':'false'}))
    for name,value in [('frequency','LOW'),('version','V2.0')]:
        ET.SubElement(app,'meta-data',{A+'name':'com.oculus.handtracking.'+name,A+'value':value})

def quest_manifest(base, loader):
    root = ET.fromstring(sp.check_output([ANALYZER,'manifest','print',base]))
    preview = os.environ.get('BBU_OFFLINE_PREVIEW') == '52'
    itch = os.environ.get('BBU_ITCH') in ('82','83')
    speech = os.environ.get('BBU_ITCH') == '83'
    if itch and preview: raise ValueError('Choose one edition')
    expected = 'com.zbyniu20.bagabooultimate' + ('.itch' if itch else '.preview52' if preview else '')
    if root.get('package') != expected:
        raise ValueError('Wrong application')
    root.set(A+'installLocation','auto')
    root.find('uses-sdk').set(A+'minSdkVersion','29')
    if not itch and not preview:
        root.find('uses-sdk').set(A+'targetSdkVersion','34')
    app = root.find('application')
    app.set(A+'label','BagaBoo Ultimate Itch' if itch else 'BagaBoo Ultimate 52 Offline' if preview else 'BagaBoo Ultimate')
    app.set(A+'icon','@*com.godot.game:mipmap/icon')
    app.set(A+'appCategory','game')
    tracking66(root,app)
    # Rebuild resource references here: the final manifest is linked separately
    # against the Gradle APK. A partial set of rules must never enable backup.
    with ZipFile(base) as archive:
        rules=[("res/xml/"+n+".xml") in archive.namelist() for n in ("station_backup","station_extract")]
    if (preview or itch) and any(rules):
        raise ValueError("Offline preview cannot include a private profile")
    if any(rules):
        if not all(rules) or "game.bagaboo.quest.BagaQuest" not in [node.get(A+"value") for node in app.findall("meta-data")]:
            raise ValueError("Incomplete private backup profile")
        app.set(A+"allowBackup","true")
        app.set(A+"fullBackupContent","@*com.godot.game:xml/station_backup")
        app.set(A+"dataExtractionRules","@*com.godot.game:xml/station_extract")
    for child in list(app.findall('profileable')):
        app.remove(child)
    for entry in loader:
        if entry.tag in ('uses-permission','queries'):
            root.insert(list(root).index(app),entry)
    root.insert(list(root).index(app),ET.Element('uses-feature',{
        A+'name':'android.hardware.vr.headtracking',A+'required':'true',A+'version':'1'}))
    ET.SubElement(app,'meta-data',{A+'name':'com.oculus.supportedDevices',A+'value':'quest3|quest3s'})
    main = app.find("activity[@%s='com.godot.game.GodotApp']" % (A+'name'))
    main.attrib.update({A+'theme':'@android:style/Theme.Black.NoTitleBar.Fullscreen',
        A+'excludeFromRecents':'true',A+'exported':'true',A+'screenOrientation':'landscape',A+'launchMode':'singleTask',
        A+'configChanges':'locale|keyboard|keyboardHidden|navigation|orientation|screenLayout|uiMode|screenSize|smallestScreenSize|density|fontScale|layoutDirection|colorMode',
        A+'windowSoftInputMode':'adjustResize',A+'resizeableActivity':'false',A+'supportsPictureInPicture':'false'})
    alias = app.find('activity-alias')
    if alias.get(A+'targetActivity') != main.get(A+'name'):
        raise ValueError('Unexpected launcher alias')
    launch = alias.find('intent-filter')
    ET.SubElement(launch,'category',{A+'name':'com.oculus.intent.category.VR'})
    app.remove(alias)
    main.append(launch)
    for activity in app.findall('activity'):
        if activity.get(A+'theme') == '@ref/0x1030010':
            activity.set(A+'theme','@android:style/Theme.Translucent.NoTitleBar')
    for provider in app.findall('provider'):
        if provider.get(A+'name') == 'androidx.startup.InitializationProvider':
            provider.set(A+'authorities',root.get('package')+'.androidx-startup')
        if provider.get(A+'name') == 'androidx.core.content.FileProvider':
            provider.find('meta-data').set(A+'resource','@*com.godot.game:xml/godot_provider_paths')
    if itch:
        perms={p.get(A+"name") for p in root.findall("uses-permission")}
        if "android.permission.INTERNET" not in perms or ("android.permission.RECORD_AUDIO" in perms) != speech:
            raise ValueError("Unexpected itch permissions")
        app.set(A+"allowBackup","false")
        app.set(A+"usesCleartextTraffic","false")
        app.set(A+"debuggable","false")
        for provider in app.findall('provider'):
            if not provider.get(A+'authorities','').startswith(expected+'.'):
                raise ValueError("Separate itch provider authority required")
    data = ET.tostring(root, encoding='utf-8', xml_declaration=True)
    if b'@ref/' in data:
        raise ValueError('Template changed, check Android resources')
    return data

def assemble(base, aar, template, out, vault=None):
    if hashlib.sha256(template.read_bytes()).hexdigest() != '6318a9e7dc145a42da13f5223402efc3012dac2bafab33844ffcf4b876e34e48':
        raise ValueError('Use the official Godot 4.8 stable android_release.apk')
    if hashlib.sha256(aar.read_bytes()).hexdigest() != XR_SHA:
        raise ValueError('Use the pinned Khronos 1.1.65 AAR')
    with tempfile.TemporaryDirectory() as work, ZipFile(base) as src, ZipFile(aar) as xr:
        work = Path(work)
        if "lib/arm64-v8a/libgodotopenxrvendors.so" not in src.namelist():
            raise ValueError("Missing OpenXR Vendors ARM64 extension")
        if b'--xr_mode_openxr' not in src.read('assets/_cl_'):
            raise ValueError('OpenXR not enabled')
        manifest = work/'AndroidManifest.xml'
        manifest.write_bytes(quest_manifest(base, ET.fromstring(xr.read('AndroidManifest.xml'))))
        sp.run([AAPT,'link','-I',SDK/'platforms/android-36/android.jar','-I',base,
                '--manifest',manifest,'-o',work/'manifest.apk'],check=True)
        notices = work/'notices.txt'
        sp.run(['godot','--headless','--xr-mode','off','--script',
                Path(__file__).with_name('notices.gd').resolve(),'--',notices],check=True)
        with ZipFile(work/'manifest.apk') as compiled, ZipFile(out,'x') as dest:
            for info in src.infolist():
                name = info.filename
                if name.startswith('META-INF/') and name.endswith(('.RSA','.SF','.DSA','.EC')):
                    raise ValueError('Use an unsigned export')
                if name == 'AndroidManifest.xml':
                    continue
                dest.writestr(name,src.read(info),compress_type=info.compress_type)
            if os.environ.get("BBU_ITCH")=="83":
                if not vault or "classes2.dex" in src.namelist():
                    raise ValueError("Missing or duplicate SessionVault")
                content=vault.read_bytes()
                if not content.startswith(b"dex\n") or b"Lgame/bagaboo/itch/SessionVault;" not in content:
                    raise ValueError("Missing login bridge")
                dest.writestr("classes2.dex",content,ZIP_STORED)
            # Godot removes the optional themed XML from the non-Gradle export
            # while resources.arsc still references it. Preserve its original ID.
            themed = 'res/mipmap-anydpi-v26/themed_icon.xml'
            if themed not in src.namelist():
                with ZipFile(template) as stock:
                    dest.writestr(themed,stock.read(themed),ZIP_DEFLATED)
            dest.writestr('AndroidManifest.xml',compiled.read('AndroidManifest.xml'),ZIP_DEFLATED)
            dest.writestr('lib/'+LOADER,xr.read('jni/'+LOADER),ZIP_STORED)
            dest.writestr('assets/licenses/OpenXRVendors.txt',(Path(__file__).resolve().parents[1]/'docs/stage66/OpenXR-Vendors-LICENSE.txt').read_bytes(),ZIP_DEFLATED)
            dest.writestr('assets/licenses/Khronos.txt',xr.read('META-INF/LICENSE'),ZIP_DEFLATED)
            dest.writestr('assets/licenses/Godot.txt',notices.read_bytes(),ZIP_DEFLATED)

if __name__ == '__main__':
    assemble(*map(Path,sys.argv[1:]))
