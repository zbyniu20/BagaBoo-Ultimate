# BagaBoo Ultimate 100 · Odtwarzanie testów

Bazą jest lokalny commit ffcca44. Profil itch ma protokół 100. Wszyscy w pokoju muszą mieć tę wersję. Poniższe polecenia uruchamia się z katalogu projektu. Wymagania środowiskowe oraz opis starszych skryptów są w docs/stage83/Testy.md i docs/stage84/Testy.md.

```bash
bash tools/check82.sh
bash tests/channel99.sh
MALLOC_ARENA_MAX=2 MALLOC_TRIM_THRESHOLD_=131072 bash tools/net83.sh 30 180 migration > ../net100.log 2>&1
python3 tests/results84.py ../net100.log ../net100.csv
MALLOC_ARENA_MAX=2 bash tools/net83.sh 4 65 migration-mic > ../mic100.log 2>&1
python3 tests/results84.py ../mic100.log ../mic100.csv 4
bash tools/itch83.sh ../Ultimate100.apk
bash tools/verify83.sh ../Ultimate100.apk
```

Wymagany Godot 4.8, a dla sieci lokalny PeerJS, WebRTC i PulseAudio. Aby porównać obciążenie, uruchamiaj próby po kolei na wolnej maszynie. Zmienne MALLOC dotyczą alokatora komputera testowego. Quest nie używa tych ustawień. W teście 30 procesów aplikacji działa w trybie bez wyświetlania, z limitem 25 FPS i 30 krokami fizyki na sekundę. Proces serwera jest celowo zabijany po 60% czasu. Licznik missing dotyczy liczby aktorów w scenie podczas aktywnych okien pomiarowych i pomija czas odzyskiwania. Odrzucone ramki nie są pomiarem utraty pakietów na łączu internetowym. W tej izolacji system ogranicza getifaddrs. Skrypt wykorzystuje lokalne sygnalizowanie i lokalny STUN.

## Jak odtworzyć ujęcia

Przygotuj pusty katalog docelowy dla BBU_SHOTS. Dla projektu itch wygenerowanego w katalogu ../U100 użyj plików po imporcie zasobów. Skrypty wymagają działającego wyświetlacza i osobnego profilu testowego.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
export BBU_SHOTS="$(mktemp -d)"
python3 tools/itch82.py ../U100
godot --headless --path ../U100 --xr-mode off --import
godot --headless --path ../U100 --xr-mode off --script "$PWD/tools/mix.gd"
godot --headless --path ../U100 --xr-mode off --import
for capture in monster100 sights100
do
  godot --path ../U100 --resolution 1600x900 --xr-mode off --audio-driver Dummy --rendering-method gl_compatibility --script "$PWD/tools/$capture.gd"
done
```

## Aktualizacje

Kanał jest domyślnie nieaktywny. Skrypt tools/feed99.py wymaga rzeczywistej strony gry na itch.io, rosnącego numeru wersji, klucza RSA do podpisywania komunikatów poza repozytorium i nowej nazwy pliku wynikowego. To osobny klucz od klucza APK. Test kanału generuje własny tymczasowy klucz i nie publikuje pliku.

Przed kompilacją wersji z aktywnym kanałem ustaw BBU_FEED99 na stały adres HTTPS komunikatu i BBU_PUBLIC99 na plik PEM z kluczem publicznym. Po włączeniu gra sprawdza aktualizacje po 12 s, a następnie co 6 h w obrębie sesji. Pobiera maksymalnie 8 KiB, nie obsługuje przekierowań. Oferta musi mieć prawidłowy podpis, nazwę pakietu i numer. Kliknięcie zweryfikowanej oferty otwiera stronę gry na itch.io. Pobranie i instalacja pozostają po stronie użytkownika. Nie ma połączenia z produkcją w dostarczonym APK.

## Kontrola przed wydaniem

- Dwa realne Quest 3S na osobnych sieciach, potem większa grupa. Sprawdzić transport bez TURN, utratę hosta i brak odsłuchu po zablokowaniu.
- Zmierzyć rzeczywisty czas klatki CPU/GPU, pamięć, temperaturę i zużycie baterii przez co najmniej 45 minut w mieście i na arenie. Przy 72 Hz czas klatki wynosi około 13,9 ms.
- Sprawdzić chwyt oburącz, widok pasażera, wyjście z auta, wysokość kierownicy, przesłanianie tarcz i pozycję podglądu w laboratorium na stojąco oraz siedząco.
- Zweryfikować login testowy, odtworzenie i cofnięcie sesji, uprawnienie mikrofonu, aktualizację z zachowaniem zapisu i podpisu oraz instalację przez QuestLoad na docelowych goglach.
- Dopiero po tych próbach ocenić wydanie publiczne oraz grupę wiekową. Prywatny tryb sieciowy itch zachowuje obecne potwierdzenie pełnoletności.
