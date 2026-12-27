"""Install only the OpenXR Vendors GDExtension into a disposable export tree.
No vendor AAR, duplicate loader, account, client ID or app build is needed here.
"""
from pathlib import Path
import hashlib, os, sys, urllib.request, zipfile, io

URL = "https://github.com/GodotVR/godot_openxr_vendors/releases/download/5.2.1-stable/godotopenxrvendorsaddon.zip"
SHA = "feeac18cae3274b007607ddd032bdf4aaf3f1f60cba13619b7d7e02019dee2f8"

def install(game, raw):
    if hashlib.sha256(raw).hexdigest() != SHA:
        raise ValueError("Unexpected OpenXR Vendors package")
    target = game/"addons"/"tracking66"
    if target.exists():
        raise FileExistsError(target)
    if not (game/"project.godot").is_file():
        raise ValueError("Expected disposable Godot project")
    # Standard GDExtension packaging. The game's own assembler supplies
    # Khronos and the two optional manifest features, also for non-Gradle.
    cfg = ['[configuration]', 'entry_symbol = "plugin_library_init"',
           'compatibility_minimum = "4.6"', '', '[libraries]']
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        for platform, abi, suffix in [('linux','x86_64','so'), ('linux','arm64','so'),
                                       ('windows','x86_64','dll'), ('android','arm64','so')]:
            for mode in ('debug','release'):
                rel=f".bin/{platform}/template_{mode}/{abi}/libgodotopenxrvendors.{suffix}"
                blob=archive.read("asset/addons/godotopenxrvendors/"+rel)
                if suffix=='so' and blob[:4]!=b'\x7fELF':
                    raise ValueError(rel)
                path=target/rel
                path.parent.mkdir(parents=True,exist_ok=True)
                path.write_bytes(blob)
                cfg.append(f'{platform}.{mode}.{abi} = "res://addons/tracking66/{rel}"')
    (target/"tracking.gdextension").write_text("\n".join(cfg)+"\n")

if __name__=="__main__":
    local=os.getenv("BBU_XR_VENDORS_ZIP")
    if local:
        payload=Path(local).read_bytes()
    else:
        with urllib.request.urlopen(URL,timeout=100) as response:
            payload=response.read(32*1024*1024)
    install(Path(sys.argv[1]),payload)
