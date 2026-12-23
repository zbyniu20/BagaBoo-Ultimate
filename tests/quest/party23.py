"""Private loopback only. No account IDs, RTC or vendor SDK."""
import os, socket, subprocess, sys, tempfile, time, resource
from pathlib import Path
script=Path(__file__).with_suffix('.gd').resolve()
print("id,n,join_ms,actors,synthetic_sources,wins,beat,miss,tx_B,peak_engine_B,tick_avg_us,tick_max_us,synthetic_queue,wall_ms",flush=True)
for n in list(map(int,sys.argv[2:])) or [2,3,4,5,6]:
    assert 2<=n<=6
    with tempfile.TemporaryDirectory() as work:
        sockets=[socket.socket(type=socket.SOCK_DGRAM) for i in range(n)]
        for sock in sockets: sock.bind(('127.0.0.1',0))
        ports=[str(s.getsockname()[1]) for s in sockets]
        for s in sockets: s.close()
        procs=[]
        start=time.monotonic()
        before=resource.getrusage(resource.RUSAGE_CHILDREN)
        ok=True
        try:
            # Seventh independent station receives a simulated lobby-full callback.
            # Host-side limits are separately exercised by seats.cpp.
            for i in range(1,n+1+int(n==6)):
                output=open(Path(work)/f'{i}.log','w')
                p=subprocess.Popen(['godot','--headless','--path',sys.argv[1],'--xr-mode','off','--script',script,
                    '--',str(i),str(n),*ports],stdout=output,stderr=subprocess.STDOUT,
                    env=dict(os.environ,XDG_DATA_HOME=str(Path(work)/str(i))))
                output.close()
                procs.append(p)
            for i,p in enumerate(procs,1):
                p.wait(timeout=185 if os.getenv("QUEST_SHIFT24")=="1" else 55)
                log=(Path(work)/f'{i}.log').read_text()
                if p.returncode or 'ERROR' in log or 'result 0' not in log or 'leaked' in log:
                    print(log[:900],log[-480:],flush=True)
                    ok=False
                else: print(next(line for line in log.splitlines() if 'RADIO23' in line or 'OVERFLOW23' in line),flush=True)
            after=resource.getrusage(resource.RUSAGE_CHILDREN)
            print('N',n,'wall_s',round(time.monotonic()-start,2),'cpu_s',round(after.ru_utime+after.ru_stime-before.ru_utime-before.ru_stime,2),flush=True)
            if not ok: raise RuntimeError("Radio group failed")
        finally:
            for p in procs:
                if p.poll() is None: p.kill()
                p.wait()
