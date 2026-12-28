# Północ w Ultimate 101

## Od stacji do dziewiątego finału

W Nightwire wybierz Misje → Północ. Każda historia ma trzy zadania i wybór L albo R. Złota relikwia zebrana przyciskiem A daje trzeci wybór. Pozostają klucze zapisu `end97_k_e` i `relic97_k`. Pierwszy zapis zakończenia daje dotychczasową premię.

| Miejsce | Co wykrywa strażnik | Obrona i trasa | Działanie przy celu |
|---|---|---|---|
| Zatopiona nawa | Chwilę, w której odwracasz wzrok | Spójrz na niego. Przejdź przez świetlną bramę, żeby przez 2 s móc spojrzeć gdzie indziej | Odtwórz sekwencję dzwonu. Zamiast A można chwycić i pociągnąć w dół |
| Sad oczu | Ruch poza mchem | Stań, by wyciszyć kroki. Przecinaj zielone kępy, żeby zgubić pościg w ruchu | Przytrzymaj pokazany chwyt bez ruchu przez 1,8 s lub unieś nasiono trzymane właściwym chwytem |
| Peron Zero | Gracza poza schronieniem podczas ×. Na torach pościg przyspiesza | Przechodź na ●, kryj się w kręgach między słupkami | Naciśnij A lub opuść zaciśniętą dłoń na ●. Jedno skasowanie na cykl, ponowienie w tej samej fazie nie zeruje biletu |

**Puls.** Poza celem i relikwią przytrzymaj oba chwyty przez 0,55 s. Zostaw wybrany chwyt przez co najmniej 0,1 s. Serce pokazuje kierunek. Puść ostatnią dłoń, żeby na 5 s skierować strażnika do wskazanego miejsca. Równoczesne puszczenie obu anuluje celowanie. Alternatywnie przytrzymaj samo A i puść, celując obrotem głowy. Odnowienie trwa 10 s od rzutu. Rzut działa w lokalnej historii. To nie jest synchronizacja przeciwnika między urządzeniami.

**Sygnały.** Od zera do pościgu upływa 0,85 s ciągłego wykrycia. W sadzie krótka pauza wygasza nagromadzony hałas stopniowo. Nad przeciwnikiem widać ◇, …, ! albo ♪. Wskazówka podaje sposób obrony, kierunek oraz czas do pościgu lub dystans. Osobny symbol i licznik na peronie pomagają bez rozróżniania barw. Ostrzeżenie rozlega się z pozycji strażnika najwyżej raz na 2,5 s. Zwykły tryb korzysta z istniejącej puli czterech źródeł i efektów 1, 0, 5. Z miejsca wabika słychać dwa uderzenia w odstępie 0,2 s. W trybie spokojnym używamy cichego pojedynczego sygnału przestrzennego przy −27 dB. Ustawienie cichego dźwięku wyłącza lokalne sygnały historii.

**Komfort.** Gesty mają odpowiedniki przyciskowe, a próg ruchu względnego maleje z 16 do 8 cm przy krótkim zasięgu. Po utracie widoczności dłoni znika punkt odniesienia gestu. Tryb spokojny wyłącza kołysanie, obroty ozdób i wibrację sukcesu. Wolny chód obniża prędkość z 4,4 do 2,8 m/s. Kamera nie obraca się sama. Dotarcie do ściany nie blokuje ruchu wzdłuż niej.

## Co sprawdzono

Godot 4.8, Linux, dwie odrębne kopie gry i odrębne profile danych użytkownika. Próba zaczyna się na Stacji 59 na nowym zapisie, po inicjalizacji sceny. Skrypt przechodzi faktyczne menu klawiszami, potem podaje osie i maski przycisków do `voyage80.tick`. Nie zmienia pozycji postaci, zegara, celów, pościgu ani wyniku. Nie przechodzi samouczka ani ścieżki wejściowej sterowników OpenXR.

| Próba | Wynik |
|---|---|
| Prototyp pulsu przed integracją, potem powtórzony w regresji | Lewo, prawo, samo A i anulowanie przy 30, 50, 72, 90 i 120 Hz. 20 kombinacji |
| Profil podstawowy | 179/179, 9732 kroki po 20 ms, 446,27 m, 9/9 zakończeń |
| Profil itch 101.0.0-test.1 | 179/179, 9732 kroki po 20 ms, 446,27 m, 9/9 zakończeń |
| Profil itch z renderem i eksportem sześciu kadrów | 185/185, 9718 kroków wejściowych i sześć dodatkowych aktualizacji HUD, 446,27 m |

Test obejmuje błędne uderzenie dzwonu, przerwanie chwytu ruchem, podwójne kasowanie, wymóg relikwii, trafienie wabikiem, każdą osłonę i cichy sygnał przestrzenny. Cztery przejścia zawierały przewidzianą karę −10 s bez przerwania rozgrywki. Wykryte problemy obejmowały niespójny zegar peronu, zbyt szeroki kąt wabika i utratę postępu biletu przy drugim naciśnięciu. W teście wybór pozycji menu zależy teraz od nazwy, bo zmieniła się kolejność kafli.

## Porównanie kadrów

Przed oznacza tę samą mechanikę 101 przed ostatnim szlifem wizualnym. Po oznacza zmianę światła i geometrii. W nawie dodano geometryczne odbicia i promienie rozety. W sadzie większe źrenice i świetliki ułatwiają odróżnienie bezpiecznych kęp od cierni. Na peronie pojawiły się odbicia, sylwetki pasażerów i zegar. Światło jest imitowane barwą geometrii w istniejących MultiMeshach. Nie przybyło dynamicznych lamp, cieni ani przezroczystych warstw. Znak nad przeciwnikiem zwiększono z 42 do 72, skalę informacji przy celu z 0,005 do 0,0068.

Pojedyncze kadry 1600 × 900 z tej samej kamery, GL Compatibility, Mesa llvmpipe, XR wyłączone. Liczniki widoku Godot obejmują całą widoczną scenę i HUD. Nie są czasem CPU, GPU ani pomiarem FPS na goglach.

| Plik PNG | Wywołania przed → po | Prymitywy przed → po |
|---|---:|---:|
| midnight-0.png | 21 → 21 | 14 244 → 12 612 |
| lure-0.png | 20 → 20 | 14 540 → 12 908 |
| midnight-1.png | 20 → 19 | 33 732 → 26 492 |
| lure-1.png | 19 → 18 | 34 024 → 26 784 |
| midnight-2.png | 21 → 21 | 10 636 → 11 572 |
| lure-2.png | 18 → 18 | 10 960 → 11 896 |

## Powtórzenie

W katalogu repozytorium ustaw `STAGE` na nowy, pusty katalog poza projektem. Dla podstawowej gry zastąp wiersz z itch82 poleceniem `cp -r game "$STAGE/game"`.

```bash
export STAGE="$(mktemp -d)"
export XDG_DATA_HOME="$STAGE/profile"
python3 tools/itch82.py "$STAGE/game"
godot --headless --path "$STAGE/game" --xr-mode off --import
godot --headless --path "$STAGE/game" --xr-mode off --script "$PWD/tools/mix.gd"
godot --headless --path "$STAGE/game" --xr-mode off --import
godot --headless --path "$STAGE/game" --xr-mode off --script "$PWD/tests/midnight101.gd"
```

Dodatkowo przy aktywnym ekranie zapisz kadry w `$STAGE/shots/`. W porównaniu zachowano dwa katalogi o nazwach `before/` i `shots/`.

```bash
mkdir -p "$STAGE/shots"
BBU_SHOTS="$STAGE/shots" godot --path "$STAGE/game" --resolution 1600x900 --xr-mode off --audio-driver Dummy --rendering-method gl_compatibility --script "$PWD/tests/midnight101.gd"
```

**WYMAGA GOGLI.** Rzeczywista utrata śledzenia, precyzja sterowników i wibracje, lokalizacja dźwięku w słuchawkach, czytelność obuoczna, komfort i wydajność po rozgrzaniu Quest 3S. Testy dźwięku mierzą stan źródła w silniku. Sterownik Dummy nie potwierdza wrażeń słuchowych.
