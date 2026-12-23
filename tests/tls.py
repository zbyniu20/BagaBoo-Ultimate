"""Private WSS test using a temporary local certificate. No external traffic."""
from network import Station, serve, asyncio, pathlib
from tempfile import TemporaryDirectory
import subprocess, ssl

async def run(path):
    cert=path/"localhost.crt"
    key=path/"localhost.key"
    subprocess.run(["openssl","req","-x509","-newkey","rsa:2048","-nodes","-days","1","-subj","/CN=localhost",
                    "-addext","subjectAltName=DNS:localhost,IP:127.0.0.1","-keyout",key,"-out",cert],
                    check=True,capture_output=True)
    ctx=ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(cert,key)
    session=Station("672658",True,path/"scratch.sqlite3")
    clients=[]
    async with serve(session.session,"127.0.0.1",0,ssl=ctx,compression=None,max_size=1024) as listener:
        url="wss://127.0.0.1:"+str(listener.sockets[0].getsockname()[1])
        task=asyncio.create_task(session.snapshots())
        try:
            for i in range(2):
                clients.append(await asyncio.create_subprocess_exec("godot","--headless","--xr-mode","off","--path","game",
                    "--script",str(pathlib.Path("tests/tls_peer.gd").resolve()),"--",url,str(cert),str(path/str(i)),
                    stdout=asyncio.subprocess.PIPE,stderr=asyncio.subprocess.STDOUT))
            output=await asyncio.wait_for(asyncio.gather(*(p.communicate() for p in clients)),38)
            for p,(data,_) in zip(clients,output):
                assert p.returncode==0 and b"WSS sync and resume OK" in data and b"ERROR" not in data, data[:960]
            assert session.store.db.execute("SELECT COUNT(*) FROM profiles").fetchone()[0]==2
            print("Local TLS: two Godot clients, identities, hats, threat, duplex voice frames, reconnect OK")
        finally:
            task.cancel()
            for p in clients:
                if p.returncode is None: p.kill()
            await asyncio.gather(*(p.wait() for p in clients))
            session.store.db.close()

if __name__=="__main__":
    with TemporaryDirectory() as tmp:
        asyncio.run(run(pathlib.Path(tmp)))
