"""Private Quest test staging. No HTTP, portal changes, signing keys or printed values."""
from pathlib import Path
import getpass, hashlib, warnings
import io, argparse, json, os, re, shutil, struct, sys, zipfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PROFILE = json.loads((HERE / "profile.json").read_text())
DIAG = json.loads((HERE / "diagnostic/profile.json").read_text())
FIELDS = tuple(json.loads((HERE / "client.example.json").read_text()))
EVIDENCE = set(json.loads((HERE / "deployment.example.json").read_text()))
LOBBY = {"connect","readLobby","findLobbies","findLobbiesByUserId","findInvitesByUserId"}

class Blocked(ValueError):
    pass

def require(test, label):
    if not test:
        raise Blocked(label)

def outside(path):
    path = Path(path)
    require(path.is_absolute() and not path.is_symlink() and not path.resolve().is_relative_to(ROOT), "external directory required")
    real=path.resolve()
    require(not any((folder/".git").exists() for folder in (real,*real.parents)), "keep outside Git")
    return real

def unique(items):
    result = dict(items)
    require(len(items)==len(result), "duplicate keys")
    return result

def private(path):
    path = outside(path)
    require(path.is_file() and path.stat().st_size<=8192 and path.stat().st_nlink==1, "missing or oversized local file")
    if os.name == "posix":
        require(not path.stat().st_mode & 0o077 and path.stat().st_uid == os.getuid(), "private file permissions")
    try:
        value = json.loads(path.read_text(),object_pairs_hook=unique)
    except (ValueError,RecursionError):
        raise Blocked("invalid local JSON") from None
    require(type(value) is dict, "object required")
    return value

# Only fingerprints of the five non-secret IDs from the owner's transcription.
# These detect substitution, not the current visibility of a deployment in Epic.
PINS = json.loads((HERE / "test_ids.sha256.json").read_text())
SECRET = "EOS_CLIENT_SECRET"

def check_ids(data, diagnostic=False):
    keys = {"META_APP_ID"} if diagnostic else set(FIELDS) - {SECRET}
    require(set(PINS) == set(FIELDS) - {SECRET}, "ID reference")
    for key in sorted(keys):
        value = data.get(key)
        require(type(value) is str and value.isascii() and
                hashlib.sha256(value.encode()).hexdigest() == PINS[key],
                "check portal ID " + key)

def hidden_secret():
    require(sys.stdin.isatty() and sys.stderr.isatty(), "interactive terminal required")
    with warnings.catch_warnings():
        warnings.simplefilter("error", getpass.GetPassWarning)
        try:
            first = getpass.getpass("BagaBooUltimateQuest Client Secret (EOS only): ")
            require(first and first == getpass.getpass("Repeat EOS Client Secret: "), "secret mismatch")
            return first
        except (getpass.GetPassWarning, EOFError, KeyboardInterrupt, OSError):
            raise Blocked("secret entry cancelled or unavailable") from None

def validate(data, review, voice, *, without_secret=False, cloud=None):
    check_ids(data)
    expected=EVIDENCE | ({"cloud_sha256"} if cloud else set())
    require(set(data)==set(FIELDS) and set(review)==expected, "unexpected or missing fields")
    if cloud:
        key=cloud_key(cloud,data["EOS_DEPLOYMENT_ID"])
        require(review["cloud_sha256"]==hashlib.sha256(key.encode()).hexdigest(),"different cloud key")
    for k in FIELDS:
        v=data[k]
        if k == SECRET and without_secret:
            require(v == "", "leave EOS_CLIENT_SECRET empty for interactive mode")
            continue
        require(type(v) is str and v.isascii() and len(set(v))>1 and not re.search("example|change.?me|placeholder|uzupe[lł]ni|lokalnie|replace.?me|insert.?here",v,re.I), k)
        pattern = r"[0-9]{5,32}" if k=="META_APP_ID" else r"[!-~]{16,256}" if k=="EOS_CLIENT_SECRET" else r"[a-zA-Z0-9_-]{8,128}"
        require(re.fullmatch(pattern,v), k)
        if k!="EOS_CLIENT_SECRET": require(review[k]==v, "private mapping " + k)
    require(len(set(data.values()))==6, "duplicate credentials")
    public=review["PUBLIC_DEPLOYMENT_ID"]
    require(type(public) is str and re.fullmatch(r"[0-9a-fA-F]{32}",public) and len(set(public))>1 and public.lower() not in {v.lower() for v in data.values()}, "public deployment")
    for k in ("sandbox","deployment","visibility","client","policy"):
        require(review[k]==PROFILE[k], k)
    require(type(review["approved_version_code"]) is int and review["approved_version_code"] == PROFILE["code"], "version code not reviewed")
    require(review["platform"]=="Oculus Quest" and review["trusted_server"] is False, "wrong platform or policy")
    for k in ("mapping_verified","user_id_granted","requires_user","data_review","adult_group_2_to_6_verified","exclusive_adult_player_group","sdk_licenses_confirmed"):
        require(review[k] is True,k)
    actions=review["actions"]
    require(type(actions) is list and all(type(a) is str for a in actions), "actions")
    require(LOBBY <= set(actions) <= LOBBY | {"createLobbyConference"} and len(actions)==len(set(actions)), "unreviewed policy")
    require(not voice or "createLobbyConference" in actions,"missing voice policy")

def arm64(blob):
    if len(blob)<64 or blob[:6]!=b'\x7fELF\x02\x01' or struct.unpack_from("<H",blob,18)[0]!=183:
        return False
    start=struct.unpack_from("<Q",blob,32)[0]
    size,n=struct.unpack_from("<HH",blob,54)
    if size<56 or start+size*n>len(blob): return False
    aligns=[struct.unpack_from("<Q",blob,i+48)[0] for i in range(start,start+n*size,size)
            if struct.unpack_from("<I",blob,i)[0]==1]
    return bool(aligns) and min(aligns)>=16384

def java_class(aar, output=None):
    # The stock Android archive may carry two ABIs. CMake imports the
    # ARM64 library separately. Check identity before staging a Java-only
    # copy. Keep the original archive intact outside the repository.
    with zipfile.ZipFile(aar) as z:
        entries=z.namelist()
        require("classes.jar" in entries and len(entries)==len(set(entries)), "ambiguous AAR")
        native={n for n in entries if n.endswith(".so")}
        if native:
            arm="jni/arm64-v8a/libEOSSDK.so"
            require(arm in native and native <= {arm,"jni/x86_64/libEOSSDK.so"}, "unreviewed AAR native libraries")
            source=Path(aar).parent/"arm64-v8a/libEOSSDK.so"
            require(source.is_file() and source.read_bytes()==z.read(arm), "EOS AAR and ARM64 library differ")
            require(not any(re.search(r'^META-INF/[^/]+\.(SF|RSA|DSA|EC)$',n,re.I) for n in entries),"signed AAR requires vendor packaging review")
        if output:
            if not native:
                shutil.copy(aar,output)
            else:
                with zipfile.ZipFile(output,"x") as dest:
                    for part in z.infolist():
                        if part.filename not in native:
                            dest.writestr(part,z.read(part))
        with zipfile.ZipFile(io.BytesIO(z.read("classes.jar"))) as classes:
            names=[n[:-6].replace("/",".") for n in classes.namelist() if n.endswith("/EOSSDK.class")]
    require(len(names)==1 and re.fullmatch(r"[a-zA-Z0-9_$.]+",names[0]),"EOSSDK Java entry point")
    return names[0]

def validate_meta(data):
    check_ids(data, diagnostic=True)
    fields=json.loads((HERE/"diagnostic/meta.example.json").read_text())
    require(set(data)==set(fields),"Meta diagnostic fields")
    require(type(data["META_APP_ID"]) is str and re.fullmatch(r"[1-9][0-9]{4,31}",data["META_APP_ID"]),"META_APP_ID")
    require(type(data["approved_version_code"]) is int and data["approved_version_code"]==DIAG["code"],"diagnostic version not reviewed")
    require(all(v is True for k,v in data.items() if k not in {"META_APP_ID","approved_version_code"}),"Meta diagnostic review")

def sdk_check(base,voice,diagnostic=False):
    base=outside(base)
    headers=["eos_sdk.h","eos_connect.h","eos_lobby.h","eos_p2p.h","eos_android.h","OVR_Platform.h"]
    if diagnostic: headers=["OVR_Platform.h"]
    if voice: headers+=["eos_rtc.h","eos_rtc_audio.h"]
    for name in headers: require((base/"include"/name).is_file(),"missing "+name)
    if not diagnostic:
        require((base/"eos-sdk.aar").is_file(),"missing EOS Android AAR")
        java_class(base/"eos-sdk.aar")
    for name in (["libovrplatformloader.so"] if diagnostic else ["libEOSSDK.so","libovrplatformloader.so"]):
        f=base/"arm64-v8a"/name
        require(f.is_file() and arm64(f.read_bytes()),"missing or incompatible "+name)
    require((base/"godot-android-source.zip").is_file(),"Godot Android source template")
    ndk=Path(os.environ.get("ANDROID_NDK_ROOT","/nonexistent"))
    require((ndk/"build/cmake/android.toolchain.cmake").is_file(),"Android NDK")
    if diagnostic: return
    text=(base/"include/eos_lobby_types.h").read_text()
    limit=re.search(r"#define\s+EOS_LOBBY_MAX_LOBBY_MEMBERS\s+\(?(\d+)",text)
    require(limit and int(limit[1])>=PROFILE["max_players"],"verify SDK lobby cap")
    if voice:
        require("EOS_LRRJAT_ManualJoin" in text and "EOS_LOBBY_JOINRTCROOM_API_LATEST" in text
                and "EOS_LOBBY_LEAVERTCROOM_API_LATEST" in text and text.count("RTCRoomJoinActionType")>=2,
                "EOS SDK with manual lobby RTC required")
        types=(base/"include/eos_rtc_audio_types.h").read_text()
        require("bUnmixedAudio" in types,"no individual streams")

def preset(voice,diagnostic=False):
    profile=DIAG if diagnostic else PROFILE
    require(not (diagnostic and voice),"diagnostic has no audio")
    old=(ROOT/"game/export_presets.cfg").read_text()
    match=re.search(r"^version/code=(\d+)$",old,re.M)
    require(match and int(match[1])<DIAG["code"]<PROFILE["code"],"non-increasing build")
    result=re.sub(r'^version/code=.*$',"version/code="+str(profile["code"]),old,flags=re.M)
    result=re.sub(r'^version/name=.*$','version/name="'+profile["version"]+'"',result,flags=re.M)
    result=result.replace('name="Meta Quest"','name="'+profile["profile"]+'"').replace('custom_features=""','custom_features="quest_private"')
    result=result.replace("use_gradle_build=false","use_gradle_build=true").replace("internet=false","internet=true")
    if voice: result=result.replace("record_audio=false","record_audio=true")
    require("permissions/internet=true" in result and "permissions/record_audio="+str(voice).lower() in result,"permission profile")
    return result

def wire(game,diagnostic=False):
    if diagnostic:
        (game/"quest").mkdir()
        shutil.copy(HERE/"diagnostic/entry.gd",game/"quest")
        shutil.copy(HERE/"runtime/labels.gd",game/"quest")
    else:
        shutil.copytree(HERE/"runtime",game/"quest")
    scene=game/"scenes/station.tscn"
    require("scripts/director.gd" in scene.read_text(),"unexpected station")
    scene.write_text(scene.read_text().replace("scripts/director.gd","quest/entry.gd"))
    director=game/"scripts/director.gd"
    src=director.read_text()
    src=src.replace("13+ • A confirms age • scares","Private test • adults only • A to continue")
    src=src.replace("13+ • A potwierdza wiek • strach","Test prywatny • dorośli • A dalej")
    start=src.index('\t\t\t"network":',src.index("func redraw()"))
    end=src.index('\t\t\t"type":',start)
    director.write_text(src[:start]+'\t\t\t"network": extra=call("hint_ab")\n'+src[end:])

def cloud_key(path, deployment):
    doc=private(path)
    require(set(doc)=={"PDS_KEY","EOS_DEPLOYMENT_ID","own_files_read_write_only","meta_backup_reviewed"}
            and doc["EOS_DEPLOYMENT_ID"]==deployment and doc["own_files_read_write_only"] is True
            and doc["meta_backup_reviewed"] is True, "cloud deployment review")
    key=doc["PDS_KEY"]
    require(type(key) is str and re.fullmatch(r"[a-fA-F0-9]{64}",key)
            and len(set(key.lower()))>=8, "cloud encryption key")
    return key

# Only progress and three prior snapshots. Never include EOS cache, profile links,
# diagnostic files, preferences, private build material or microphone data.
BACKUP_INCLUDE='<include domain="file" path="station59.json.timeline"/>'
BACKUPS={
    "station_backup": "<full-backup-content>"+BACKUP_INCLUDE+"</full-backup-content>",
    "station_extract": "<data-extraction-rules><cloud-backup>"+BACKUP_INCLUDE+
        "</cloud-backup><device-transfer>"+BACKUP_INCLUDE+"</device-transfer></data-extraction-rules>"
}

def stage(dest,sdk,data,voice,diagnostic=False,cloud=None):
    require(not (cloud and diagnostic),"no cloud in diagnostic profile")
    profile=DIAG if diagnostic else PROFILE
    plugin="BagaProbe" if diagnostic else "BagaQuest"
    dest=outside(dest)
    require(not dest.exists(),"fresh private output directory required")
    dest.mkdir(mode=0o700)
    try:
        game=dest/"game"
        shutil.copytree(ROOT/"game",game,ignore=shutil.ignore_patterns(".godot","android","*.apk","*.keystore"))
        (game/"export_presets.cfg").write_text(preset(voice,diagnostic))
        proj=game/"project.godot"
        proj.write_text(re.sub(r'^config/version=.*$','config/version="'+profile["version"]+'"',proj.read_text(),flags=re.M))
        wire(game,diagnostic)
        build=game/"android/build"
        with zipfile.ZipFile(sdk/"godot-android-source.zip") as z:
            require(all((build/n).resolve().is_relative_to(build) for n in z.namelist()),"template path")
            z.extractall(build)
        require((build/"build.gradle").is_file() and (build/"AndroidManifest.xml").is_file(),"unexpected template")
        if (build/"gradlew").exists(): (build/"gradlew").chmod(0o700)
        (game/"android/.build_version").write_text("4.8.stable")
        (game/"android/.gdignore").touch()
        (build/"private").mkdir()
        if diagnostic:
            shutil.copy(HERE/"diagnostic/BagaProbe.kt",build/"private")
            (build/"native").mkdir()
            for fn in ("CMakeLists.txt","probe.cpp","probe.hpp"):
                shutil.copy(HERE/"diagnostic"/fn,build/"native")
        else:
            shutil.copy(HERE/"android/BagaQuest.kt",build/"private")
            shutil.copytree(HERE/"native",build/"native")
            if os.environ.get("BBU_STATION30")=="1":
                # Keep the existing identity, preflight and adult tester restrictions.
                # All peers must opt into this separate bucket and wire format.
                for path,old,new in [
                    (game/"quest/signal_party.gd","const STATION_SEATS:=6","const STATION_SEATS:=30"),
                    (build/"private/BagaQuest.kt","peer !in 0..6","peer !in 0..30"),
                    (build/"native/CMakeLists.txt","target_compile_features(bagaquest","target_compile_definitions(bagaquest PRIVATE BAGA_STATION30=1)\ntarget_compile_features(bagaquest")]:
                    text=path.read_text()
                    require(text.count(old)==1,"station30 staging inputs changed")
                    path.write_text(text.replace(old,new))
        shutil.copytree(sdk/"include",build/"native/include")
        libs=build/"vendor/arm64-v8a"
        libs.mkdir(parents=True)
        for lib in (["libovrplatformloader.so"] if diagnostic else ["libEOSSDK.so","libovrplatformloader.so"]):
            shutil.copy(sdk/"arm64-v8a"/lib,libs)
        if voice:
            with (build/"native/CMakeLists.txt").open("a") as out:
                out.write("\ntarget_compile_definitions(bagaquest PRIVATE BAGA_RTC=1)\n")
        (build/"config").mkdir()
        gradle=(HERE/"android/profile.gradle").read_text()
        if diagnostic:
            gradle=gradle.split("dependencies {")[0]
            (build/"config/probe.txt").write_text(data["META_APP_ID"])
        else:
            cfg={**data,"VOICE":voice,"EOS_JAVA_CLASS":java_class(sdk/"eos-sdk.aar",build/"vendor/eos-sdk.aar")}
            if cloud:
                cfg["PDS_KEY"]=cloud_key(cloud,data["EOS_DEPLOYMENT_ID"])
                xml=build/"station-res/xml"
                xml.mkdir(parents=True)
                for name,rules in BACKUPS.items(): (xml/(name+".xml")).write_text(rules)
                gradle+="\nandroid.sourceSets.main.res.srcDirs += ['station-res']\n"
                with (build/"native/CMakeLists.txt").open("a") as out:
                    out.write("\ntarget_compile_definitions(bagaquest PRIVATE BAGA_PDS=1)\n")
            (build/"config/quest.json").write_text(json.dumps(cfg,separators=(',',':')))
        with (build/"build.gradle").open("a") as out:
            out.write("\n"+gradle)
        manifest=build/"AndroidManifest.xml"
        require("</application>" in manifest.read_text(),"application element")
        manifest.write_text(manifest.read_text().replace("</application>",'<meta-data android:name="org.godotengine.plugin.v2.'+plugin+'" android:value="game.bagaboo.quest.'+plugin+'" /></application>'))
    except Exception:
        shutil.rmtree(dest)
        raise

def main():
    parser=argparse.ArgumentParser()
    for arg in ("sdk","client","review","out"): parser.add_argument("--"+arg,type=Path)
    parser.add_argument("--cloud-file",type=Path)
    parser.add_argument("--voice",action="store_true")
    parser.add_argument("--diagnostic",action="store_true")
    mode=parser.add_mutually_exclusive_group()
    mode.add_argument("--check-ids",action="store_true",help="compare non-secret IDs with the supplied reference")
    mode.add_argument("--preflight",action="store_true",help="check SDK and review before asking for a secret")
    mode.add_argument("--prompt-secret",action="store_true",help="read EOS client credential without echo")
    args=parser.parse_args()
    require(not args.check_ids or not (args.out or args.sdk or args.diagnostic), "ID check only")
    if args.cloud_file:
        require(not args.check_ids and not args.diagnostic and args.sdk,"private online SDK required")
        require((args.sdk/"include/eos_playerdatastorage.h").is_file(),"Player Data Storage headers")
    if args.check_ids:
        require(args.client, "client file required")
        data=private(args.client)
        require(set(data)==set(FIELDS) and data[SECRET]=="", "expected empty-secret template")
        check_ids(data)
        if args.review:
            validate(data,private(args.review),args.voice,without_secret=True)
            print("Local review matches. Verify portal access separately.")
        else:
            print("Five IDs match transcription only. Portal NOT verified.")
        return
    if args.diagnostic:
        require(not args.voice and not args.review and not args.prompt_secret and not args.preflight,"diagnostic rejects online configuration")
        if args.sdk: sdk_check(args.sdk,False,True)
        require(args.client,"local Meta configuration required")
        data=private(args.client)
        validate_meta(data)
        if args.out:
            require(args.sdk,"missing Meta SDK")
            stage(args.out,args.sdk,data,False,True)
        print("Private Meta profile validated. No EOS.")
        return
    if args.sdk: sdk_check(args.sdk,args.voice)
    require(args.client and args.review and args.client.resolve()!=args.review.resolve(),"separate local client and deployment review required")
    data=private(args.client)
    review=private(args.review)
    if args.cloud_file: cloud_key(args.cloud_file,data.get("EOS_DEPLOYMENT_ID"))
    require(args.prompt_secret or args.preflight, "use interactive --prompt-secret or --preflight")
    if args.prompt_secret or args.preflight:
        validate(data,review,args.voice,without_secret=True,cloud=args.cloud_file)
        if args.preflight:
            require(args.sdk and not args.out, "preflight requires SDK and no output")
            print("Local SDK and review checked. No credentials loaded.")
            return
        if args.out:
            require(args.sdk and not outside(args.out).exists(), "SDK and fresh output required")
        data[SECRET]=hidden_secret()
    validate(data,review,args.voice,cloud=args.cloud_file)
    if args.out:
        require(args.sdk,"missing vendor kit")
        stage(args.out,args.sdk,data,args.voice,cloud=args.cloud_file)
    print("Local profile validated. Portal status is not inferred.")

if __name__=="__main__":
    os.umask(0o077)
    try: main()
    except Blocked as e: print("BLOCKED:",e,file=sys.stderr);sys.exit(2)
    except (OSError,ValueError,zipfile.BadZipFile): print("BLOCKED: input or archive",file=sys.stderr);sys.exit(2)
