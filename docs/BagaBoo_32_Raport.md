# BagaBoo Ultimate 32 • Skyline

Gałąź `feature/ultimate-32-skyline` korzysta z etapu 31, commit `ef3956a34422397b5385831a39ecd9df7a1babb5`. Prace przeprowadzono lokalnie bez używania GitHub Actions i bez kosztów zewnętrznych. Gałąź główna pozostaje bez zmian.

[Porównaj 35 poziomów, ich zadania i zdjęcia startowe](stage32/Kampania.md) · [Wyniki testów](stage32/tests.txt) · [Liczniki renderowania](stage32/views.txt)

## Kampania

Każdy z 35 poziomów ma inny początek trasy, rozpoznawalny obiekt i inną sekwencję trzech gestów przy nadajniku. Pierwsze sześć podejść zachowuje dawny przebieg. Na poziomach 7–35 zmieniono układ odcinków przed główną częścią trasy. Punkty kontrolne z etapu 31 są odtwarzane według liczby zaliczonych odcinków, więc gracz może wznowić grę w otoczeniu o innym wyglądzie. Test na każdym poziomie objął drugi punkt i odrzucenie zmienionej ścieżki.

Pierwsze siedem placów uczy kolejno zbierania w dowolnej kolejności, wyścigu z falą, nasłuchu, przechwytywania sygnału, transportu bezpieczników, obiegania latarni i gestów przy znaku. Następne 28 ma indywidualnie zaprojektowane sekwencje ruchu, postojów, podnoszenia i opuszczania dłoni, łapania celu, reagowania na zielone światło i wchodzenia na górę. Nazwy takie jak „Winda” czy „Kurtyna” są motywami zadań wykonywanych przy znacznikach. Na piętro prowadzą rampy. Wskazówki reagują na aktualny krok zadania, także po pomyłce. Nowe polecenia kampanii są dostępne po polsku i angielsku.

Każdy plac ma dwa pochyłe podejścia i górny taras. Na poziomach 10, 18, 22, 24, 30, 32, 34 i 35 wejście jest częścią zadania. Na pozostałych 27 można samodzielnie zdecydować o wyprawie po 12 sekund ochrony. Tarcza działa raz na próbę. Powrót inną rampą nie zalicza pozostałych celów.

Zachowano wspólną mechanikę ruchu VR, sześć rodzin środowisk, odcinki pomostów, próby gestów, cele oznaczone kulą i architekturę dwóch ramp. Unikalny jest przebieg i zestaw zadań każdego poziomu. Elementy graficzne i mechaniki mogą się powtarzać. Etap nie przebudowuje samouczka Dzwonnicy, tras stworzonych przez graczy ani całego zestawu gier towarzyskich.

### Wejścia i widok z piętra

Na obu zestawieniach od góry pokazano trasy 7, 22 i 28.

![Wejścia](stage32/Gallery.jpg)

![Widok z góry](stage32/Roof.jpg)

## Stwory i port

Rozbudowano wygląd i animacje istniejących 16 typów zachowań łowców. Widać m.in. odnóża Prządki, rogi nasłuchowe, obręcze zegarowe i dodatkowe maski. Ozdoby są łączone z geometrią części ciała. Zasięgi trafień pozostają wspólne z poprzednią wersją. W porcie budynki mają pełne kondygnacje, dachy ze spadkiem lub płaskie, zróżnicowane elewacje, kominy, markizy, witryny i balkony. Większość budynków jest scenografią. Nie dodano swobodnego wejścia do każdego mieszkania.

![Łowcy na trasach 7, 22 i 28](stage32/Hunter.jpg)

![Scary GTA](stage32/Dead-Tide.jpg)

## Nightwire

Pionowy telefon bez logo ma zaokrągloną ramkę, ciemną wyspę kamery, własną tapetę, wyodrębniony dolny rząd i 20 kafelków w czterech kolumnach. Pozostaje dostępny w Scary GTA podczas korzystania z telefonu w porcie. Zegar pokazuje czas w grze, a ikony baterii i zasięgu są dekoracyjne. Sterowanie na Quest obejmuje X lub kliknięcie prawego drążka, kierunki drążka, A i B. Na komputerze użyj P, strzałek, Enter i Esc.

![Ekran główny](stage32/Nightwire.jpg)

![Nawigacja](stage32/GPS.jpg)

![Szybkie trasy](stage32/Quick.jpg)

## Weryfikacja

W trakcie etapu uruchomiono 29 pakietów testów gry. 27 z nich podało łącznie 84 124 zaliczone sprawdzenia. Grapple i Haunt zgłosiły po zero błędów. Po zmianie początkowych odcinków ponownie sprawdzono przejście kampanii, kolejność bram, ukryte przejścia, sceny, zapisy i zgodność punktów kontrolnych. Journey zaliczył wszystkie 35 tras przy symulacji 72 oraz 90 kroków na sekundę. Sterownik testowy odtwarza pozycje dłoni dla nowych sygnałów. Skyline32 zaliczył 12 176 sprawdzeń. Przykładowe wykryte problemy obejmowały niespójny limit fali, zwalnianie dźwięku przy zamykaniu testu ponownych prób i błędne dziedziczenie sterownika wejścia testowego.

Lokalne próby integracji Quest objęły Cloud30, Crew29, Style28, Field26 i Party Policy. Po eksporcie pakietu danych presetem Meta Quest ponownie przeszły Skyline32, Nightfall31, Cloud30, Crew29, World29, Academy28 i Style28. Pakiet zasobów nie jest instalacyjnym APK. Nie weryfikowano rozgrywki wieloosobowej na żywych kontach, synchronizacji z produkcją ani komfortu na goglach.

### Koszt wybranych kadrów

Godot 4.8, Compatibility, Mesa llvmpipe na komputerze, 1440 × 810, XR wyłączony. Pojedyncze kadry po wejściu do lokacji lub otwarciu widoku. Układ scen zmienił się pomiędzy wersjami. Porównanie odpowiada temu, co gracz widzi na starcie, i nie mierzy czasu renderowania ani kosztu shaderów pikseli.

| Widok | Wywołania rysowania 31 → 32 | Prymitywy 31 → 32 |
|---|---:|---:|
| Trasa 1 | 85 → 87 | 24210 → 21152 |
| Trasa 6 | 87 → 87 | 31914 → 27672 |
| Trasa 12 | 89 → 56 | 45536 → 32080 |
| Trasa 17 | 87 → 87 | 31894 → 26038 |
| Trasa 22 | 85 → 85 | 35100 → 27466 |
| Trasa 24 | 85 → 85 | 35000 → 27562 |
| Trasa 28 | 88 → 88 | 28310 → 24652 |
| Martwa Fala | 64 → 64 | 20666 → 20666 |
| Nightwire | 63 → 54 | 20346 → 20316 |
| Mapa | 73 → 68 | 20376 → 20354 |

**Odbiór na Quest 3S pozostaje otwarty.** Na tym samym urządzeniu i ustawieniach porównać obie wersje po rozgrzaniu. Zmierzyć p95 i p99 czasu klatki CPU i GPU, opuszczone klatki i zachowanie po 20 minutach w porcie, na podjazdach i w grupie. Sprawdzić śledzenie dłoni, położenie graczy na dwóch wysokościach, ocenę głębi i czytelność telefonu obojgiem oczu. Przed sesją wszyscy uczestnicy powinni używać tego samego wydania.

### Jak odtworzyć ujęcia i próby

Uruchomić w zaimportowanej kopii projektu z przygotowanymi zasobami gry i osobnym profilem. Skrypt widoków wymaga działającego ekranu. Pobiera 49 kadrów z bufora widoku Godot. Zestawienia JPEG w raporcie grupują wybrane zrzuty. Przy zdjęciach tarasów i łowców skrypt ustawia pozycję obserwatora. Przejście bez pomijania etapów sprawdza osobny test Journey.

```sh
mkdir -p captures32
godot --headless --path game --xr-mode off --script "$PWD/tests/skyline32.gd"
godot --headless --path game --xr-mode off --script "$PWD/tests/journey.gd"
godot --audio-driver Dummy --path game --xr-mode off --rendering-method gl_compatibility --resolution 1440x810 --script "$PWD/tests/views32.gd" -- "$PWD/captures32"
```
