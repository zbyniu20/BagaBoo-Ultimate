"""Broad offline regression pass. Input is a clean imported, mixed, standalone project."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import os, re, subprocess, sys, tempfile
ROOT=Path(__file__).resolve().parents[1]
SUITES="""academy28 age_paths approach35 arrival101 art53 art64 audit23 cellars35 check city33 city65
coast collection continuity contracts33 courier101 controls_qa decisions22 deep52 discovery districts33 edge64
editor endurance endurance34 expansion first_install games22 gorilla grapple guide65 harbor_xr headset heist101 traveller101
input80 journey key_entry_qa languages legible101 life34 lights map27 mastery101 metro midnight101 motion101 motion_body
night_wire nightfall31 order27 pier playground pocket port22 progression reader101 quay retry29 ride33 rites
routes routes35 safety save29 scenes27 session signal skyline32 spatial_qa streets34 style28 tide
tracking66 ultimate undertow22 vault whisper world29 xr33 xr34 arcade charts80 voyage80 arena80
loops80 play80 city81 variety81""".split()
def run(suite):
    with tempfile.TemporaryDirectory() as work:
        cmd=['godot','--headless','--xr-mode','off','--path',sys.argv[1],'--script',str(ROOT/'tests'/(suite+'.gd'))]
        try:
            r=subprocess.run(cmd,capture_output=True,env=dict(os.environ,XDG_DATA_HOME=work),timeout=280,text=True)
        except subprocess.TimeoutExpired:
            print("FAIL",suite,"timeout",flush=True)
            return False
        msg=(r.stdout+r.stderr).strip()
        good=r.returncode==0 and not re.search('^SCRIPT ERROR|^ERROR:|^FAIL |leaked at exit',msg,re.M)
        print(('PASS' if good else 'FAIL'),suite,msg.splitlines()[-1][:150] if good and msg else msg[-1150:],flush=True)
        return good
if __name__=="__main__":
    with ThreadPoolExecutor(max_workers=3) as pool:
        results=list(pool.map(run,sys.argv[2:] or SUITES))
    print(sum(results),"/",len(results),"suite processes")
    sys.exit(int(not all(results)))
