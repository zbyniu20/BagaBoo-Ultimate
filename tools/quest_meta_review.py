"""Private Meta-only operator review. Prompts are local and never echoed for the ID."""
import argparse
import getpass
import json
import os
from pathlib import Path
import sys
import warnings

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"integrations/quest"))
from prepare import DIAG, Blocked, outside, require, validate_meta
from review import confirm

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out",required=True)
    dest=outside(parser.parse_args().out)
    require(sys.stdin.isatty() and sys.stderr.isatty(),"Wymagany terminal")
    require(not dest.exists(),"Plik istnieje. Wybierz inny QUEST_META_FILE.")
    warnings.simplefilter("error",getpass.GetPassWarning)
    data={"META_APP_ID":getpass.getpass("Meta App ID z panelu. Bez sekretów > ").strip()}
    for key,prompt in [
        ("app_and_package_verified","Aplikacja Meta Quest i pakiet com.zbyniu20.bagabooultimate są prawidłowe?"),
        ("user_id_granted","User ID jest aktywne?"),
        ("sdk_license_confirmed","Masz uprawnienia do SDK?"),
        ("diagnostic_data_review","Zweryfikowano prywatność, zgody i użycie ID wyłącznie w diagnostyce?")]:
        confirm(prompt)
        data[key]=True
    confirm(f"Kod {DIAG['code']} jest wolny i wyższy od wszystkich użytych na kanałach i urządzeniach?")
    data["approved_version_code"]=DIAG["code"]
    validate_meta(data)
    with dest.open("x",encoding="utf-8") as f:
        json.dump(data,f)
    print("Zapisano lokalny przegląd diagnostyki Meta. Potwierdzenia pochodzą od operatora.")

if __name__=="__main__":
    os.umask(0o077)
    try: main()
    except Blocked as e: sys.exit("BLOCKED • "+str(e))
    except (OSError, EOFError, KeyboardInterrupt, getpass.GetPassWarning): sys.exit("BLOCKED • sprawdź terminal i plik")
