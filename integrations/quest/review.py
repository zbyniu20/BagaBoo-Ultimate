"""Offline operator review of a private group build. Never asks for a secret."""
import argparse
import getpass
import hashlib
import secrets
import json
import os
import sys
import warnings
from pathlib import Path

from prepare import (Blocked, FIELDS, HERE, LOBBY, PROFILE, SECRET, check_ids, outside,
                     private, require, validate, cloud_key)


def confirm(question):
    require(input(question + " [wpisz TAK, aby potwierdzić] ").strip() == "TAK",
            "Brak potwierdzenia. Niczego nie zapisano.")


def review(client, voice, cloud=None):
    require(set(client) == set(FIELDS) and client[SECRET] == "", "Wymagany pusty sekret w pliku klienta")
    check_ids(client)
    data = json.loads((HERE / "deployment.example.json").read_text())
    print("Otwórz BagaBoo Ultimate w panelach Meta i Epic. Wklejaj tylko ID, bez sekretów.")
    print("Wartości nie będą widoczne. Program nie łączy się z portalami.")
    for key in FIELDS:
        if key == SECRET:
            continue
        data[key] = getpass.getpass(key + " z panelu: ").strip()
        require(data[key] == client[key], "Rozbieżność z transkrypcją w polu " + key)
    data["PUBLIC_DEPLOYMENT_ID"] = getpass.getpass(
        "ID publicznego Live Deployment tylko do wykluczenia, nigdy do APK: ").strip()
    confirm("Czy w sandboxie Live wybrano BagaBooQuestTest (Private), Oculus / Quest i poprawny Meta App ID?")
    data["mapping_verified"] = True
    confirm("Czy User ID w Meta ma status Active?")
    data["user_id_granted"] = True
    confirm("Czy BagaBooUltimateQuest używa BagaBooQuestPlayer z User required, bez Trusted Server?")
    actions = sorted(LOBBY)
    confirm("Czy w Lobbies są dokładnie te akcje — " + ", ".join(actions) + "?")
    answer = input("Czy włączono Voice → createLobbyConference? [TAK/NIE] ").strip()
    require(answer in ("TAK", "NIE"), "Nie potwierdzono uprawnień Voice")
    if answer == "TAK":
        actions.append("createLobbyConference")
    if cloud:
        confirm("Czy dodatkowe uprawnienia dotyczą wyłącznie własnych plików Player Data Storage, bez uprawnień serwera i createRoomToken?")
        confirm("Czy w Meta sprawdzono Automatic Cloud Backup i zakres danych kopii?")
    else:
        confirm("Czy poza tymi akcjami klient nie ma innych uprawnień, w tym createRoomToken?")
    data["actions"] = actions
    confirm("Czy po ponownym otwarciu grupy widać dostęp wyłącznie dla 2–6 zweryfikowanych dorosłych kont do prywatnego wdrożenia?")
    data["adult_group_2_to_6_verified"] = True
    data["exclusive_adult_player_group"] = True
    confirm("Czy sprawdzono przepływy danych, DUC, prywatność i zgody dla tej próby?")
    data["data_review"] = True
    confirm("Czy dostęp i licencje dla użytych SDK są potwierdzone?")
    data["sdk_licenses_confirmed"] = True
    confirm(f"Czy w panelu Meta i we wszystkich kanałach sprawdzono, że kod {PROFILE['code']} jest nowy i wyższy od ostatniego wydania?")
    data["approved_version_code"] = PROFILE["code"]
    validate(client, data, voice, without_secret=True)
    if cloud:
        path=outside(cloud)
        require(path.name.endswith(".cloud.json"),"Użyj prywatnej nazwy *.cloud.json")
        if not path.exists():
            confirm("Czy to pierwsze uruchomienie PDS w tym wdrożeniu i utworzyć stały klucz? Jeśli są już zapisy, przerwij i wskaż istniejący plik")
            doc=dict(PDS_KEY=secrets.token_hex(32),EOS_DEPLOYMENT_ID=client["EOS_DEPLOYMENT_ID"],
                     own_files_read_write_only=True,meta_backup_reviewed=True)
            with os.fdopen(os.open(path,os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o600),"w") as out:
                json.dump(doc,out)
            print("Zachowaj bezpieczną kopię prywatnego pliku chmury dla kolejnych wersji gry.")
        key=cloud_key(path,client["EOS_DEPLOYMENT_ID"])
        data["cloud_sha256"]=hashlib.sha256(key.encode()).hexdigest()
        validate(client,data,voice,without_secret=True,cloud=path)
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--client", type=Path, required=True)
    parser.add_argument("--review", type=Path, required=True)
    parser.add_argument("--cloud-file", type=Path)
    parser.add_argument("--voice", action="store_true")
    args = parser.parse_args()
    require(sys.stdin.isatty() and sys.stderr.isatty(), "Wymagany terminal")
    dest = outside(args.review)
    require(not dest.exists(), "Podaj nową nazwę pliku przeglądu")
    with warnings.catch_warnings():
        warnings.simplefilter("error", getpass.GetPassWarning)
        data = review(private(args.client), args.voice, args.cloud_file)
    with dest.open("x", encoding="utf-8") as out:
        json.dump(data, out, indent=2)
        out.write("\n")
    print("Zapisano lokalny przegląd bez sekretów. Potwierdzenia pochodzą od operatora.")


if __name__ == "__main__":
    os.umask(0o077)
    try:
        main()
    except Blocked as error:
        sys.exit("BLOCKED: " + str(error))
    except (OSError, EOFError, KeyboardInterrupt, getpass.GetPassWarning):
        sys.exit("BLOCKED: przerwano przegląd lub niedostępny plik albo terminal")
