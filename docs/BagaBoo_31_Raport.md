# BagaBoo Ultimate 31 • Nightfall

Gałąź `feature/ultimate-31-nightfall` kontynuuje etap 30 z commitu `e08700b8dd3dbfbca5f2f822eaa26127be38655a`. Kod i materiały przygotowano lokalnie za 0 €. Bez scalania z main i bez GitHub Actions.

**Wynik testu grafiki** — w 12 z 12 porównywalnych ujęć spadła liczba wywołań rysowania oraz prymitywów. Pomiary dotyczą obrazu w Godot na komputerze. Utrzymanie FPS na Quest 3S pozostaje do weryfikacji na urządzeniu.

## A. Światy i orientacja w przestrzeni

Przebudowa obejmuje wspólny sposób rysowania scen, postaci i interfejsu. Sześć regionów ma własne oświetlenie, barwy i sylwetki. Pasmo Umarłych zyskało metalowe przęsła, Sad Dzwonków leśne latarnie, Miasteczko Ciszy girlandy i stoiska, Archiwum Burz wiszące księgi, Teatr Drugiej Twarzy widownię oraz marionetki, a Serce Minuty mechanizmy zegarowe. Na trasach 22 i 24 widać różne strony teatru. Uzupełniłem również dekoracje sal z zadaniami.

Zachowałem układ tras i zadania z etapu 29. Część korytarzy nadal ma podobny przebieg. Zmiany wspólnych materiałów i interfejsu obejmują też inne tryby. Nie każda minigra dostała osobny zestaw nowych modeli.

## B. Model C i prezentacja

Model C pozostaje bez nóg. Cieniowanie krawędzi futra korzysta z istniejącej siatki i kolorów. Panel sklepu nadal pozwala oglądać postać. Zmieniłem kontrast podkładów i położenie komunikatów, aby odsłonić środek pola widzenia. Panele korzystają z płaskich powierzchni. W stacji ograniczyłem liczbę ozdobnych wskaźników z 24 do 10.

## C. Martwa Fala i Nightwire

W Scary GTA zmieniłem nocne fasady, nawierzchnię, światła i oznaczenia portu. Telefon pozostaje dostępny w porcie, gdzie działają jego aplikacje. Zwykłe trasy nie dostają dodatkowego menu. Otwarcie telefonu zatrzymuje pojazd gracza.

- Quest — X na lewym kontrolerze lub kliknięcie prawego drążka. Drążek wybiera kafelek, A zatwierdza, B wraca. Obsługa zaproszeń ma pierwszeństwo.
- Komputer — P otwiera i zamyka, strzałki wybierają, Enter zatwierdza, Esc wraca.
- 20 kafelków w układzie 5 × 4 łączy dotychczasowe funkcje, w tym aparat, SOS, garaż, wiadomości i skaner, z nowymi **Szybkimi trasami** pod gwiazdką. Czerwony znacznik sygnalizuje nieprzeczytane wiadomości.
- Mapa pokazuje trasę po siatce ulic, kierunek kolejnego odcinka względem widoku, dystans w metrach oraz tryb jazdy lub marszu. Przy wyszukiwaniu wejścia liczy się długość dostępnej drogi z uwzględnieniem przypływu.
- Wybierz na mapie dzielnicę lub wejście. W gwiazdce wybierz **Zapisz cel GPS**. Można zachować trzy cele, wrócić do bazy, wybrać najbliższe wejście albo usunąć pojedynczy wpis. Szybka trasa nie przerywa aktywnej dostawy. Zapis przechowuje wyłącznie identyfikatory miejsc z gry. Historię z etapu 30 rozszerzono o te dane.
- Nowe polecenia szybkich tras mają osiem wersji językowych. Telefon nie wymaga zewnętrznej mapy, prawdziwego GPS, numeru telefonu ani usługi sieciowej.

## D. Koszt renderowania

Statyczne elementy o różnych kolorach współdzielą MultiMesh według bryły i powierzchni. Kolor i informacja o podświetleniu są danymi instancji. Uprościłem siatki małych obiektów i cienie dużych grup. Materiał patyny korzysta z jednego odczytu tekstury. Interfejs telefonu korzysta z dwóch atlasów SVG i nie renderuje drugiej sceny. Zmniejszenie liczby grup może pogorszyć odrzucanie niewidocznych fragmentów w niektórych widokach. Koszt pikseli i pracy GPU w stereo wymaga pomiaru na sprzęcie.

Godot 4.8, Compatibility, Mesa llvmpipe, 1440 × 810, XR wyłączony. Ten sam skrypt, ziarno 31031 i kontrolowane pozycje kamery w obu seriach. Liczniki dotyczą jednego widocznego kadru na ujęcie. Sumy wywołań z tych kadrów to 1192 i 879, spadek o 26,3%. Brak pomiaru czasu klatki w goglach.

| Ujęcie | Wywołania 30 → 31 | Prymitywy 30 → 31 |
|---|---:|---:|
| Station | 60 → 38 | 23216 → 13564 |
| Level-1 | 108 → 85 | 43528 → 24210 |
| Level-6 | 113 → 87 | 57064 → 31914 |
| Level-12 | 125 → 89 | 103592 → 45536 |
| Level-17 | 111 → 87 | 60128 → 31894 |
| Level-22 | 116 → 85 | 98120 → 35100 |
| Level-24 | 118 → 85 | 103088 → 35000 |
| Curtain | 61 → 35 | 87960 → 28448 |
| Level-28 | 110 → 88 | 67464 → 28310 |
| Dead-Tide | 75 → 64 | 24196 → 20666 |
| Nightwire | 70 → 63 | 23926 → 20346 |
| GPS | 125 → 73 | 24574 → 20376 |

## E. Testy i ograniczenia

23 pakiety testowe gry przeszły 49 631 sprawdzeń. Poniżej są pojedyncze wyniki bez dodawania powtórek z eksportu do sumy.

| Zakres | Pakiety i liczba zaliczonych sprawdzeń |
|---|---|
| Sceny, trasy i model | nightfall31 2430, world29 1120, routes 11971, scenes27 669, gorilla 1493, lights 458, style28 78 |
| Port i zadania | night_wire 1420, pocket 67, harbor_xr 450, port22 536, map27 89, undertow22 253, games22 4955 |
| Start, zapis i pozostałe | first_install 78, academy28 1872, languages 21033, safety 167, continuity 271, retry29 80, playground 24, ultimate 94, save29 23 |

Nightfall31 sprawdza m.in. 35 tras, ruch po kafelkach, 720 kombinacji startu, celu, stanu wody i środka transportu, sterowanie kierunkiem głową, błędne dane i trwałość ulubionych. W trakcie kontroli poprawiłem przycięte ikony, odświeżanie zegara, kierunek strzałki oraz zamykanie sceny testowej przy aktywnej próbce dźwięku. Po korekcie cztery kolejne próby Nightfall31 zakończyły się bez błędu zwalniania zasobu.

Dodatkowo w lokalnej konfiguracji integracji Quest przeszły cloud30 83/83, crew29 298/298, style28, field26 774645/774645, ab 520/520 i party_policy 1178/1178. Po eksporcie pakietu danych presetem Meta Quest i rozpakowaniu przeszły nightfall31, cloud30, crew29, world29, academy28 i style28. To uruchomienia lokalne z symulowanymi wejściami. Nie testowano połączeń z usługami produkcyjnymi ani instalacji APK.

### Powtórzenie pomiarów

Użyj zaimportowanej kopii projektu z przygotowanymi zasobami gry i osobnego profilu testowego. Uruchom z katalogu repozytorium z aktywnym ekranem. Test ekranów przechodzi przez scenę stacji i ustawia stan rozgrywki bez przechodzenia kampanii. Wariant bazowy używa tego samego skryptu skierowanego na kopię etapu 30. Dwa dodatkowe ujęcia są poza porównaniem.

```sh
mkdir -p captures31
godot --headless --path game --xr-mode off --script "$PWD/tests/nightfall31.gd"
godot --audio-driver Dummy --path game --xr-mode off --rendering-method gl_compatibility --resolution 1440x810 --script "$PWD/tests/views31.gd" -- "$PWD/captures31" > views31.log 2>&1
python3 tests/render31.py docs/stage31/baseline.txt views31.log
```

[Liczniki etapu 30](stage31/baseline.txt) • [Liczniki etapu 31](stage31/nightfall.txt). Przy innym sterowniku porównaj obie wersje na tym samym stanowisku. Skrypt odrzuca zera, brak ujęcia, błędy wykonania i wzrost któregokolwiek licznika w 12 badanych kadrach.

### Pozostały test na Quest 3S

Porównać obie wersje na tym samym urządzeniu i tych samych ustawieniach rozdzielczości, odświeżania i obciążenia graczami. Po rozgrzaniu powtórzyć przejście przez teatr, przejazd tramwajem i samochodem, nawigację oraz zatłoczoną stację. Zebrać czasy CPU i GPU, p95 i p99, opuszczone klatki i zmianę wydajności po 20 minutach. Sprawdzić czytelność obojgiem oczu, komfort HUD i realne kontrolery. Dla 72 Hz budżet klatki wynosi 13,89 ms, dla 90 Hz wynosi 11,11 ms. Do tego czasu brak potwierdzenia utrzymania FPS.

## F. Kadry z gry

Zrzuty pobrano z bufora widoku Godot. Repozytorium zawiera wersje JPEG w oryginalnym rozmiarze. Kamera w sklepie korzysta z FOV 42°. Kurtyna pokazuje późniejszy fragment trasy 24. Ujęcia telefonu pochodzą z kontrolowanego stanu w porcie.

![Model-C](stage31/Model-C.jpg)

![Station](stage31/Station.jpg)

![Level-1](stage31/Level-1.jpg)

![Level-6](stage31/Level-6.jpg)

![Level-12](stage31/Level-12.jpg)

![Level-17](stage31/Level-17.jpg)

![Level-22](stage31/Level-22.jpg)

![Level-24](stage31/Level-24.jpg)

![Curtain](stage31/Curtain.jpg)

![Level-28](stage31/Level-28.jpg)

![Dead-Tide](stage31/Dead-Tide.jpg)

![Nightwire](stage31/Nightwire.jpg)

![GPS](stage31/GPS.jpg)

![Quick](stage31/Quick.jpg)
