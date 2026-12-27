"""Isolated API contract. No production password, key or endpoint is used."""
import base64, json, os, secrets, subprocess, tempfile, time, threading
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from pathlib import Path
from cryptography.hazmat.primitives import hashes,serialization
from cryptography.hazmat.primitives.asymmetric import ec,utils

def enc(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=")
key=ec.generate_private_key(ec.SECP256R1())
public=key.public_key().public_bytes(serialization.Encoding.PEM,serialization.PublicFormat.SubjectPublicKeyInfo).decode()
session=secrets.token_urlsafe(42)
counts=[]
class Api(BaseHTTPRequestHandler):
    def log_message(self,*args): pass
    def reply(self,status,**data):
        body=json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type","application/json")
        self.send_header("Content-Length",str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def do_POST(self):
        message=json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        counts.append(self.path)
        if self.path=="/login":
            assert "Authorization" not in self.headers
            if message!={"nick":"Pilot_59","password":"demo-local-83"}:
                return self.reply(401,error="bad_credentials")
            return self.reply(200,ok=True,token=session,account={"nick":"Pilot_59"})
        assert self.path=="/vouch"
        assert set(message)=={"aud","nonce"}
        aud=message["aud"]
        assert aud in ("bagaboo-ultimate-self","bagaboo-ultimate-room")
        assert len(aud)<=80 and 8<=len(message["nonce"])<=80
        if self.headers.get("Authorization")!="Bearer "+session: return self.reply(401,error="bad_token")
        body=dict(typ="join",nick="Pilot_59",exp=int(time.time())+60,**message)
        data=enc(b'{"alg":"ES256"}')+b"."+enc(json.dumps(body).encode())
        r,s=utils.decode_dss_signature(key.sign(data,ec.ECDSA(hashes.SHA256())))
        proof=data+b"."+enc(r.to_bytes(32,"big")+s.to_bytes(32,"big"))
        return self.reply(200,ok=True,proof=proof.decode())

root=Path(__file__).resolve().parents[1]
with ThreadingHTTPServer(("127.0.0.1",0),Api) as api,tempfile.TemporaryDirectory() as work:
    threading.Thread(target=api.serve_forever,daemon=True).start()
    game=Path(work)/"demo"
    (game/"itch").mkdir(parents=True)
    (game/"project.godot").write_text('[application]\nconfig/name="Cloud test"\n')
    for f in (root/"integrations/itch").glob("*.gd"):
        if f.name=="entry.gd": continue
        text=f.read_text()
        if f.name=="account.gd":
            text=text.replace("https://bagaboo-api.bagaboo-api.workers.dev",f"http://127.0.0.1:{api.server_port}")
            assert "workers.dev" not in text
        if f.name=="proof.gd":
            text="\n".join("const PUBLIC_KEY="+json.dumps(public) if l.startswith("const PUBLIC_KEY=") else l for l in text.splitlines())+"\n"
        (game/"itch"/f.name).write_text(text)
    result=subprocess.run(["godot","--headless","--path",game,"--xr-mode","off","--script",root/"tests/cloud83.gd"],
        text=True,env=dict(os.environ,XDG_DATA_HOME=work),stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=45)
    api.shutdown()
    assert session not in result.stdout
    print(result.stdout)
    assert not result.returncode and "ERROR:" not in result.stdout and "leaked at exit" not in result.stdout
    assert counts==["/login","/vouch","/vouch","/vouch","/vouch"],counts
    print("Cloud83 HTTP • login, restore, guest ticket, invalidated token. No second password.")
