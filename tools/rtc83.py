"""Install the pinned Godot WebRTC extension from the upstream release with notices."""
from pathlib import Path
import hashlib, zipfile, urllib.request, shutil, tempfile
URL="https://github.com/godotengine/webrtc-native/releases/download/1.2.2-stable/godot-extension-webrtc_native.zip"
SHA="98e9446921740d995bd9ca1be48798dc3c2ceed51e044a25ce18b3cff11f56e5"

def validate(archive):
    if hashlib.sha256(Path(archive).read_bytes()).hexdigest()!=SHA:
        raise ValueError("Unexpected WebRTC package")

def fetch(dest):
    if dest.exists():
        validate(dest)
        return
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        f=Path(tmp)/"rtc.zip"
        with urllib.request.urlopen(URL,timeout=120) as stream:
            f.write_bytes(stream.read(40000000))
        validate(f)
        shutil.move(f,dest)

def install(dst,archive):
    validate(archive)
    out=dst/"addons/webrtc"
    out.mkdir(parents=True)
    lines=['[configuration]','entry_symbol = "webrtc_extension_init"','compatibility_minimum = "4.3"','[libraries]']
    with zipfile.ZipFile(archive) as z:
        for os,arch in [('linux','x86_64'),('android','arm64'),('windows','x86_64')]:
            for mode in ['debug','release']:
                name='libwebrtc_native.%s.template_%s.%s.%s'%(os,mode,arch,'dll' if os=='windows' else 'so')
                data=z.read("addons/webrtc_native/lib/"+name)
                (out/name).write_bytes(data)
                lines.append('%s.%s.%s = "res://addons/webrtc/%s"'%(os,mode,arch,name))
        notices=[name+"\n"+z.read(name).decode() for name in z.namelist() if '/LICENSE.' in name]
        assert len(notices)>=7
        (dst/"i18n/webrtc-notices.txt").write_text(URL+"\n\n"+"\n\n".join(notices))
    (out/"webrtc.gdextension").write_text("\n".join(lines)+"\n")

if __name__=="__main__":
    import sys
    fetch(Path(sys.argv[1]))
