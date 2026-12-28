# Ultimate 101 • testy i ograniczenia

28 grudnia 2026. Godot 4.8 na Linuksie. Stan do wewnętrznych prób na Quest. Żaden wynik z PC nie zaświadcza o wydajności lub komforcie w goglach. Niezależny [werdykt](ULTIMATE_VS_NEXT.md) uwzględnia rozdzielenie rekordów napadów i powtórną próbę w pełnym pokoju. [Katalog](CATALOG101.md) grupuje miejsca według mechanik i podaje zakres prób.

## Co sprawdzono

| Przebieg | Dowód i granice |
|---|---|
| Pierwszy kontakt | [Dzwonnica](ARRIVAL101.md) 18/18. Wykrywanie pomyłki, kierunek, odległość i zmiana polecenia. Nie obserwowano osoby zakładającej gogle po raz pierwszy. |
| Kampania | [Traveller](TRAVELLER101.md) 112/112. Na dwóch osobnych nowych profilach po 36 zaliczeń na dysku. Wszystkie 72 cyfry do drzwi odczytano z widocznych zagadek. Bot zna cel ruchu. |
| Utrata śledzenia | [Ruch](MOTION101.md) 53/53 na profil. [Napisy](LEGIBLE101.md) 76/76 bez obrazu oraz 84/84 przy zapisie kadrów. Po ocenie obrazu dopisano kontrastowe tło także w próbach kuriera i w napadach solo. |
| Północ | [Puls i trzy sceny](MIDNIGHT101.md) 179/179, 9 finałów, 9732 kroki i 446,27 m. Odrębny test reader101 kieruje się tekstem HUD przy trzech zakończeniach. |
| Wyspy | [Kurier](COURIER101.md) 506/506. Wszystkie 60 zleceń i przejścia z dodatkowym celem. Sterownik zna mapę, położenie celu i rodzaj zadania. |
| Miasto | [Odznaki](MASTERY101.md) 1091/1091. [Napady](HEIST101.md) 195/195, 12 pełnych obwodów R, 48 zamków i sprawdzenie odrębnych rekordów na dysku. Test startuje z odblokowanym miastem. |
| Zapis | Trzykrotne przerwanie procesu podczas zapisu, weryfikacja nowej i zapasowej generacji, odzyskanie uszkodzonego portfela. Próba odczytu formatu 20.0.0-alpha.1 z zachowanych źródeł linii 100, przygotowanie 3/3 i odczyt 8/8. Nie instalowano starszego Android APK. |
| Logowanie | Cloud83 18/18. Testy interfejsu lokalnego, obsługi odpowiedzi i zapisanej sesji. Bez prób na koncie gracza, bez zmian produkcyjnego Workera i bazy. Potwierdzenie zgodności z działającą usługą pozostaje otwarte. |
| Powrót | [Trzy procesy ENet](RETURN101.md) 324/324. [Odległe postacie](ACCURACY101.md) 52/52. Ruch testowano osobno na jednym komputerze z 28 symulowanymi uczestnikami oprócz dwóch scen. P95 odchylenia głowy spadło z 19,93 do 11,54 cm, dłoni z ok. 23 do 15 cm. |

## Obraz i koszt renderowania

Próbki z [render.csv](stage101/render.csv) obejmują na przemian GL, Vulkan Mobile, Vulkan Mobile, GL na Mesa llvmpipe z czterema wątkami. Rozdzielczość 640 × 360, jedna kamera bez XR, VSync wyłączony, sterownik dźwięku Dummy. Po przygotowaniu ujęcia pominięto sześć klatek i zmierzono 30 odstępów między kolejnymi obrazami. Wyniki w ms, w każdej komórce oba przebiegi. Rozrzut jest istotny.

| Scena | Mediana GL | Mediana Vulkan | P95 GL | P95 Vulkan |
|---|---|---|---|---|
| Stacja | 17,76 / 18,40 | 49,06 / 39,79 | 20,10 / 60,81 | 93,98 / 46,88 |
| Ulica | 11,12 / 11,25 | 15,61 / 13,47 | 31,22 / 15,49 | 26,81 / 27,70 |
| Panorama | 12,65 / 11,83 | 16,59 / 14,91 | 14,94 / 12,34 | 19,76 / 17,64 |

Zostaje GL Compatibility. Na tym komputerze dawał niższe mediany w każdej parze. Stację przygotował w 408–412 ms wobec 1742–2183 ms. Tego czasu nie można utożsamiać z zimnym uruchomieniem aplikacji. Ulica wymagała 48 wywołań rysowania na GL i 49 na Vulkan. Godot raportował odpowiednio 107,7 i 118,3 MB pamięci statycznej. Nie jest to całkowita pamięć procesu. W 12 obrazach próbkowanie 960 punktów nie wykazało całkowicie czarnej sceny. Ten test nie obejmuje startu sterownika mobilnego.

**WYMAGA GOGLI.** Sprawdzić pierwszy obraz w obu oczach, CPU i GPU, pełną klatkę 13,9 ms przy 72 Hz, obciążenie i temperaturę po długiej sesji w pełnym mieście, utratę i powrót śledzenia, ruch w fotelu pasażera, dźwięk przestrzenny, wibracje, wznowienie po menu systemowym, aktualizację starszego APK oraz pełne spotkanie przez dwie sieci. [Arkusz 20 minut](QUEST101.md) służy do pierwszej kwalifikacji. Długie nagrzewanie wymaga dodatkowej sesji.

## Próby sieciowe

- ENet, WebRTC i logowanie to trzy oddzielne obszary. Przy włączonym profilu itch nowa sesja ma domyślnie wyłączony głos. Po ponownym wejściu w miejsce innego użytkownika stare próbki i pozycje są czyszczone.
- [Cztery procesy](stage101/mic4.csv) i wirtualne mikrofony, 75 s, trzy powroty po wyłączeniu hosta. Przy zamykaniu pomocniczego generatora sygnału wystąpił błąd zamkniętego potoku już po sprawdzeniu klientów. Próba nie obejmuje prawdziwych mikrofonów.
- Pierwsze uruchomienie 30 procesów przy równoległych pracach utraciło gospodarza przed zaplanowanym wyłączeniem. Następne, [B](stage101/room30.csv), zakończyło się powrotem 29/29. Mediany wyniosły 4913 ms dla pokoju i 4948 ms dla głosu. Odtworzono 730 812 ramek, odrzucono 3639. Poza migracją najdłuższa przerwa w odbiorze wyniosła 230 ms. W 123 152 próbkach poza okresem migracji nie zabrakło modelu. To sprawdzenie liczby obiektów, a nie dokładności ich położenia.
- W następnej próbie C równolegle z innymi zadaniami system zakończył dwa procesy przed wykonaniem zaplanowanego scenariusza. Zostało 28 raportów i brak zaliczonej migracji 30 → 29. Nie ustalono ostatecznie przyczyny zakończenia obu procesów.
- Wszystkie próby na 30 dotyczą 30 uruchomień silnika bez obrazu na jednym hoście, lokalnego sygnalizatora PeerJS, limitu 25 klatek/s i trzech syntetycznych nadawców zmienianych co cztery sekundy. Każda pełna próba trwa 180 s. Planowa utrata hosta następuje po 108 s. Pomiar obecności pomija początek, migrację i sekundę po odzyskaniu stanu. Nie sprawdzono WAN, NAT w domu gracza, długiej sesji ludzi ani 30 jednocześnie mówiących osób.

### Ostatnia próba D po zmianach w kodzie gry

[CSV z końcowego przebiegu](stage101/room30-final.csv). 30 procesów, 180 s, kod zakończenia 0. Zredukowano liczbę aren alokatora systemowego do jednej i wyłączono inne ciężkie zadania na czas testu. Obie zmiany dotyczą maszyny testowej. Nie zmieniano progów powodzenia, liczby graczy ani warunków migracji. Próba nie ustala przyczyny wcześniejszych niepowodzeń. [Nieudany przebieg C](stage101/room30-interrupted.csv) pozostaje do porównania.

| Miernik | Wynik |
|---|---|
| Powrót do pokoju po utracie gospodarza | 29/29. Min. 4839 ms, mediana 4974 ms, maks. 5432 ms |
| Pierwsza ramka audio po powrocie | 29/29. Min. 4859 ms, mediana 5024 ms, maks. 5552 ms |
| Brakujące modele w próbkach poza migracją | 0 / 123 422 |
| Odtworzone i odrzucone ramki głosu | 727 730 odtworzonych i 8229 odrzuconych |
| Najdłuższe odstępy poza migracją | 208 ms między przyrostami licznika dźwięku, 523 ms między sprawdzeniami pętli gry |

Dwie próby kontrolowane przeszły. Dwie z równoległym obciążeniem nie przeszły. Przerwa na migrację wyniosła ok. pięć sekund. Nie traktować tego jako zapewnienia ciągłości dźwięku. Licznik odrzuconych ramek nie mierzy wprost utraty pakietów w internecie. Przed szerszym testem potrzeba pomiaru na oddzielnych urządzeniach i dłuższej rozmowy.

## Jak powtórzyć

Godot 4.8 i jego szablony eksportowe. Do kompilacji Android potrzebne są JDK 21, Android SDK 36 z Build Tools 36.1.0, narzędzia wiersza poleceń, platformy używane przez narzędzia eksportu i ARM64. Ustaw `ANDROID_HOME`, `JAVA_HOME`, `GODOT_TEMPLATE` na oryginalny plik android_release.apk, `XR_AAR` na pakiet OpenXR 1.1.65, `BBU_XR_VENDORS_ZIP` na OpenXR Vendors 5.2.1 oraz dla itch `BBU_RTC_ZIP` na WebRTC Native 1.2.2. Użyj osobnego katalogu danych. Skrypty odmawiają nadpisania pliku wynikowego. Szczegóły konfiguracji sprawdzają narzędzia w repozytorium.

```bash
set -eu
STAGE=$(mktemp -d)
export XDG_DATA_HOME="$STAGE/data"
bash tools/check82.sh
python3 tools/itch82.py "$STAGE/game"
godot --headless --path "$STAGE/game" --xr-mode off --import
godot --headless --path "$STAGE/game" --xr-mode off --script "$PWD/tools/mix.gd"
godot --headless --path "$STAGE/game" --xr-mode off --import
python3 tools/suites101.py "$STAGE/game"
python3 tests/persistence101.py "$STAGE/game"
python3 tests/cloud83.py
python3 tools/suites101.py "$STAGE/game" getaway101
godot --headless --path "$STAGE/game" --xr-mode off --max-fps 72 --script "$PWD/tests/accuracy101.gd"
bash tools/solo101.sh "$STAGE/Ultimate-101-Solo-unsigned.apk"
bash tools/verify83.sh "$STAGE/Ultimate-101-Solo-unsigned.apk" --solo101
bash tools/itch83.sh "$STAGE/Ultimate-101-Itch-unsigned.apk"
bash tools/verify83.sh "$STAGE/Ultimate-101-Itch-unsigned.apk"
```

Dla profilu Solo utwórz odrębną kopię katalogu game i wykonaj te same kroki importu i generowania dźwięków. Pełny przebieg PC używał takiej kopii. Oddzielny zestaw `check82.sh` buduje własny tymczasowy projekt itch. Odtworzenie próby aktualizacji wymaga też zaimportowanej starszej kopii projektu i `bash tools/upgrade101.sh "$OLD_GAME" "$NEW_GAME"`.

Próba 30 procesów wymaga Linux, Node, peer 1.0.2 w PATH, PulseAudio, rozszerzeń WebRTC dla komputera i wolnych zasobów. Uruchom ją osobno, po zakończeniu poprzednich prób, bez publicznego sygnalizatora.

```bash
unset BB83_PUBLIC
MALLOC_ARENA_MAX=1 MALLOC_TRIM_THRESHOLD_=131072 bash tools/net83.sh 30 180 migration >"$STAGE/network.log" 2>&1
python3 tests/results84.py "$STAGE/network.log" "$STAGE/network.csv" 30
```

Skrypt weryfikacyjny podpisuje wyłącznie tymczasową kopię, sprawdza v2 i v3, wyrównanie 16 KiB, manifest ARM64 oraz otwiera zasoby APK w silniku komputerowym. Profil itch ma także test integracji magazynu sesji w Javie. To nie jest uruchomienie APK na Androidzie. Instrukcja [podpisania i instalacji](INSTALL101.md) używa klucza właściciela.

## Wynik końcowy buildów 201

Czyste eksporty obu konfiguracji przeszły. Po naprawie sprzątania zasobów w teście telefonu [89/89 procesów serii PC](stage101/suite.txt), trzy dodatkowe powtórki Pocket 67/67, komplet kontroli check82 oraz test przejazdu getaway101 uruchomiony osobno na obu profilach. Zestaw 89 nie obejmuje prób wymagających dodatkowych procesów, urządzeń i usług. Bez zmian progów wykrywania błędów. Załączone pakiety mają 135 skompilowanych skryptów gry w każdym profilu.

| Plik | Bajty | SHA-256 |
|---|---:|---|
| Ultimate-101-Solo-unsigned.apk | 35 220 661 | `b5e34be4f318722839ab7ff5984aad8e844f9fe431ac092c8f415567aacd6deb` |
| Ultimate-101-Itch-unsigned.apk | 38 711 773 | `f7d86aefcec695c0a18c9e97cff93242183d21e96d9967b08e09e11fb235927f` |

Obie konfiguracje przeszły weryfikację manifestu, bibliotek ARM64 (4 w Solo i 5 w itch), wyrównania, tymczasowego podpisu v2 i v3 i uruchomienia wybranych skryptów z zasobów APK w Godot na PC. Wśród nich 506/506 kuriera i 195/195 napadów pieszych. Dodatkowo na kodzie z obu APK osobno sprawdzono 25/25 w getaway101 oraz Pocket 67/67. Osobna próba skryptu `sign52.sh` z archiwum i tymczasowego certyfikatu przeszła w obu wariantach. Do gracza trafiają wyłącznie oryginalne niepodpisane paczki. Testy nie potwierdzają zgodności z prywatnym certyfikatem właściciela.

Wersja 101 nie uzyskała dopuszczenia sklepowego. Cel ośmiu wygranych nie został spełniony. Raportowanie postępów, liczby obiektów i prób nie stanowi pomiaru frajdy.
