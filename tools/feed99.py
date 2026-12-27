"""Sign the itch page pointer offline. The signing key stays outside the project."""
import argparse, base64, json, re, subprocess
from pathlib import Path
def publish(page, code, secret, output):
    if not re.fullmatch(r"https://[a-z0-9-]+\.itch\.io/[a-z0-9-]+",page) or not 200<=code<=2100000000:
        raise ValueError("Invalid itch page or build")
    if secret.resolve().is_relative_to(Path(__file__).resolve().parents[1]):
        raise ValueError("Keep the private key outside this checkout")
    payload=json.dumps(dict(app="com.zbyniu20.bagabooultimate.itch",code=code,page=page),separators=(",",":")).encode()
    sig=subprocess.run(["openssl","dgst","-sha256","-sign",str(secret)],input=payload,check=True,capture_output=True).stdout
    with output.open("xb") as f:
        f.write(payload+b"\n"+base64.b64encode(sig))
if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("page")
    p.add_argument("code",type=int)
    p.add_argument("key",type=Path)
    p.add_argument("output",type=Path)
    a=p.parse_args()
    publish(a.page,a.code,a.key,a.output)
