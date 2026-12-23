# BagaBoo Ultimate 3.1 · Pierwsza instalacja na Quest 3 i 3S

23 grudnia 2026 · 3.1.0-alpha.1 · Android 107 · podpisana prywatna alfa

[Zmiany w kodzie](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/0e19c684dee9e1c982b8b9a392ec117c5f887734) · [Instrukcja USB](QUEST_USB.md) · [Multi-Stage 3.0](MULTI_STAGE_3_0.md)

**Decyzja.** Wersję 107 można skierować do pierwszej nadzorowanej instalacji testowej. Nie potwierdzono jeszcze uruchomienia gry na fizycznych goglach. ADB nie wykrywało podłączonego urządzenia. Obrazy w raporcie pochodzą z silnika na komputerze.

| Etap | Efekt dla gracza | Szacunek ukończenia całej gry |
|---|---|---:|
| G · poprzednie wydanie | Gra z Podstacją 13 i rozbudowanym miastem | 77% |
| H · pierwsze minuty | Czytelne oznaczenia kontrolerów, pomoc w duecie i powrót po przerwie | 79% |
| I · instalacja i aktualizacja | Sprawdzenie urządzenia, sygnały startu i weryfikacja przenoszenia profilu | 81% |
| J · kontrola pakietu | Ponowne sprawdzenie pełnej wersji z podpisanego APK | 82% |

Procenty są oceną projektową z dokładnością do kilku punktów. Odnoszą się do docelowej gry. Wynik testów na komputerze nie pozwala obliczyć prawdopodobieństwa udanej instalacji ani podać liczby klatek na goglach.

## H. Od startu do stacji

![Start w języku polskim i podpowiedź w Dzwonnicy](alpha31/start.jpg)

1. Na czystym profilu gra zaczyna po angielsku. X wybiera kolejne języki, B ustawia łagodniejsze efekty i jazdę. L i R pokazują obecność obu kontrolerów. Przy dłuższym tytule znikają ozdobne wskaźniki, które nachodziły na oznaczenia dłoni.
2. Gra czeka na zwolnienie sterowania i świadome naciśnięcie A. Ujednoliciłem próg neutralnego położenia z progiem rozpoczęcia ruchu. Zasięg kontrolerów jest liczony względem głowy, co pozwala rozpocząć kalibrację także z dala od środka strefy. Nieprawidłowe wartości położenia lub wejścia nie uruchamiają ruchu.
3. Przy pierwszym podejściu lewa gałka wyhamowuje gracza przed stroikiem. Można dotknąć go dłonią lub użyć odpowiedniego chwytu. Wskaźnik pokazuje cztery uderzenia i moment zagrania. Po przerwie gra czeka na zwolnienie chwytu. W Dzwonnicy opcja **Y → Pomoc w duecie** zapisuje preferencję. Ręczne pociąganie poręczy pozostaje dostępne.
4. Po udanym duecie gracz przechodzi przez most. Test potwierdza odznakę, wejście do bazy, zachowanie języka i ponowne otwarcie bazy przy kolejnym starcie.

[Scenariusz nowego profilu](../tests/first_install.gd) korzysta z kontrolerów XR zasymulowanych w Godot. Sprawdza trzy kombinacje kroku obliczeń i wysokości kamery, w tym 1,19 m, 1,87 m oraz układ odniesienia blisko poziomu oczu. Przesunięcie startowe w bok wynosi 3,35 m. Przejście wykonuje wyłącznie drążkiem i chwytami w pozycji dłoni poza fizycznym zasięgiem stroików. Wynik to 51/51 bez renderowania oraz 53/53 po dodaniu dwóch zrzutów. Częstotliwości 72, 90 i 120 Hz są parametrami symulacji.

Pierwsza wersja testu usuwała drugą instancję sceny, zanim została narysowana. Sterownik OpenGL zgłosił przy zamykaniu sześć tekstur. Po poczekaniu na pierwszą pełną klatkę i powtórzeniu próby z pakietu komunikaty nie wróciły. Osobny test śledzenia i menu przeszedł 26/26, a kontrola powiązań Touch 12/12. Nie potwierdza to zachowania rzeczywistych kontrolerów podczas usypiania urządzenia.

## I. Instalacja, prywatność i powrót do zapisu

- `1-Sprawdz` weryfikuje sumę APK. `1b-Quest` dodatkowo sprawdza model, dostęp przez ADB, wersję Androida, architekturę, obecność nowszej wersji gry i miejsce na dane, jeśli można odczytać je z urządzenia. Ostatecznej kontroli miejsca dokonuje Android.
- `2-Instaluj` używa aktualizacji z zachowaniem danych. Brak poleceń odinstalowania, czyszczenia profilu, wymuszania starszego wydania i przyznawania mikrofonu. W razie konfliktu podpisów należy zachować starą instalację i dane.
- Po potwierdzeniu sterowania A można uruchomić `5-Start-VR`. Skrypt sprawdza dwa znaczniki z logu bieżącego procesu i ponownie kontroluje identyfikator procesu. Wypisuje jedynie stan sygnałów. Brak znacznika może wynikać z nadpisania logu. Nawet przy dwóch odczytach trzeba sprawdzić obraz w każdym oku, pozycję dłoni i dźwięk.
- `3-Pokoj` udostępnia prywatny pokój przez USB. `4-Raport` pobiera statystyki po świadomym eksporcie w grze. Mikrofon jest domyślnie wyłączony.

Przeszło 15 testów narzędzia z odpowiedziami symulowanego ADB. Osobno uruchomiłem skrypty powłoki z rozpakowanego zestawu w katalogu ze spacjami. Sprawdziłem zgodność argumentów plików Windows i Linux, pierwszą instalację, wykrycie aktualizacji, znaczniki procesu i odrzucenie APK po zmianie bajtów w kopii. Próba nie używała prawdziwego ADB. Skryptów CMD nie wykonywałem w systemie Windows. Oddzielny test uruchomił serwer z paczki bez systemowych zależności Pythona i potwierdził przyjęcie zaproszenia przez drugi proces klienta.

[Próba migracji](../tools/validate_upgrade.sh) rozpakowuje starsze i nowe APK w oddzielnych katalogach i uruchamia dwa procesy gry na jednym tymczasowym profilu. Z 2.1 do 3.1 przeszło 3/3 kontroli zapisu i 7/7 odczytu. Z 3.0 do 3.1 przeszło 3/3 oraz 8/8. Zachowały się język, preferencje, odblokowanie portu, stan garażu oraz wznowienie na trzecim celu. Dla 3.0 potwierdzono też aktywację latarni i obecność rekordu. Test nie zastępuje instalacji aktualizacji przez Androida.

## Postać widziana przez innych graczy

![Gracz w wariancie granatowym, przód, skos, bok i tył](alpha31/player.jpg)

[Scenariusz podglądu](../tests/player_views.gd) przekazuje do [modułu graczy](../game/scripts/crew.gd) przykładową pozycję głowy i obu kontrolerów. Widać zwykłą postać z numerem 5 bez dodatkowego nakrycia głowy i bez etykiety, w stałym oświetleniu. Dłonie są wysunięte o 46 cm do przodu. Ułożenie rąk dostosowuje się do kontrolerów. Lampka i uprząż stanowią część podstawowej geometrii. W tej wersji nie zmieniałem modelu gracza.

## J. Pakiet do próby

| Plik prywatny | Bajty | SHA-256 |
|---|---:|---|
| BagaBoo-Ultimate-Quest-3.1.0-alpha.1.apk | 28 740 217 | `471358972b950e2dceaa2f2792871852cd993ad315da19d914d7c7ced0275f57` |
| BagaBoo_3_1_USB.zip | 28 930 185 | `126782cc5cec5f2d6af5e8b69264163acd2dcaf164378a2cdd2a1e1ae2687e8b` |

Kompilacja wydania, podpis testowy, zgodny identyfikator pakietu i certyfikat względem 106, 43 skompilowane skrypty, trzy biblioteki ARM64, wyrównanie 16 KiB, minSdk 29 i targetSdk 36. APK ma deklaracje VR i OpenXR. Kontrola certyfikatów z minimalnym SDK 24 potwierdza podpisy v2 oraz v3. Archiwum zawiera 72 pozycje. Klucze, profile, APK i ZIP pozostają poza repozytorium. Użyłem darmowych narzędzi. Bez usługi publicznej, automatycznego uruchamiania GitHub Actions i scalania z gałęzią główną.

Weryfikacja obejmuje 22 scenariusze Godot z zasobami wypakowanymi z końcowego APK, 12 zestawów serwera, test katalogów językowych i instalatora. Kolekcja osiągnęła 238/238 na testowym profilu. Dwie symulacje kampanii przeszły 98/98 kontroli, geometria miasta 17 001/17 001, prowadzenie 8 910/8 910, interfejs i języki 19 381/19 381. Katalog zawiera 697 kluczy i sześć dodatkowych tłumaczeń obok angielskiego i polskiego.

Cztery sesje po dwa procesy Godot sprawdziły Podstację, zaproszenia, port i puchar. W kolejnych trzech sesjach po 30 procesów sprawdziłem Podstację, wspólną scenę z syntetycznym audio i ruch miejski. W każdej próbie raport zawiera zero błędów. W Podstacji wszystkie procesy odczytały ten sam identyfikator łowcy, 29 procesów otrzymało rolę ekipy, a jeden rolę łowcy. To symulacja lokalna bez renderowania w goglach i bez rzeczywistych mikrofonów.

Próba zmian scen na komputerze zakończyła 1 332 cykle w 120,017 s. Zmiana statycznej pamięci silnika względem 25. cyklu wyniosła +301 226 B. Potwierdziłem też zgodność pliku APK w archiwum z testowanym egzemplarzem oraz zgodność instrukcji, narzędzia USB i skryptów serwera ze źródłami w repozytorium.

## Powtórzenie testów

Przykłady z katalogu repozytorium na Linuksie. Ścieżki są zmiennymi ustawionymi na prywatne, zaufane kopie plików. Test aktualizacji trzyma własne dane w katalogu tymczasowym.

```bash
bash tools/validate_candidate.sh "$APK107"
python3 tests/bundle.py "$ZIP107"
python3 tests/kit_smoke.py "$ZIP107"
bash tools/validate_upgrade.sh "$APK105" "$APK107" 2.1.0-alpha.1
bash tools/validate_upgrade.sh "$APK106" "$APK107" 3.0.0-alpha.1
```

W trybie graficznym użyj rozpakowanego katalogu assets i istniejącego, pustego katalogu na kadry. Podgląd postaci korzysta z renderowania OpenGL z kamery ortograficznej i sztucznego oświetlenia. Pojedynczy widok z komputera nie pokazuje jakości stereo.

```bash
godot --xr-mode off --path "$ASSETS" --rendering-method gl_compatibility --audio-driver Dummy --resolution 1560x1200 --script "$PWD/tests/player_views.gd" -- "$FRAMES/"
godot --xr-mode off --path "$ASSETS" --rendering-method gl_compatibility --audio-driver Dummy --resolution 960x540 --script "$PWD/tests/first_install.gd" -- "$FRAMES/"
```

## Decyzje po pierwszej instalacji

| Obserwacja na Quest 3S i Quest 3 | Warunek przejścia dalej |
|---|---|
| Start od zamkniętej aplikacji, zgoda na mikrofon odrzucona | Obraz w obu oczach, sterowanie działa, tryb solo pozostaje dostępny |
| Dzwonnica w pozycji siedzącej i stojącej | Obie dłonie są we właściwym miejscu, stroiki osiągalne, kalibracja nie zmienia kierunku w trakcie gry |
| Menu systemowe i chwilowa utrata kontrolerów | Brak samoczynnego ruchu i niezamierzonego włączenia mikrofonu po wznowieniu |
| Aktualizacja oraz ponowne otwarcie | Zachowane język, odznaka, stan garażu, punkt kontrolny i dostęp do miasta |
| Sesja w porcie i Podstacji | Czytelny obraz, brak niewygodnych skoków pozycji i trwałego pogorszenia czasu klatek po rozgrzaniu |
| Prywatna grupa z realnymi mikrofonami | Brak dźwięku przed zgodą, wyciszanie w obie strony i powrót z przerwanego połączenia |

W razie dyskomfortu należy przerwać próbę. Do decyzji o wydaniu potrzebne są pomiary z realnego sprzętu oraz dalsza ocena różnorodności poziomów i swobody rozgrywki względem oryginału.
