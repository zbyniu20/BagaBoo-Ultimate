# BagaBoo Ultimate 3.0 · Martwa Fala i Podstacja 13

23 grudnia 2026 · 3.0.0-alpha.1 · Android 106 · prywatna alfa · Quest 3 i 3S

[Zmiany od 2.1](https://github.com/zbyniu20/BagaBoo-Ultimate/compare/6b998ae04ddc97066af4846f60eb528ff1b2b098...27bb225bb5687976a34fc5e4ce64f0e6ed6b2e7c) · [Instalacja i pomiar](QUEST_USB.md) · [Sterowanie](../README.md) · [Poprzednie porównanie](RAPORT_2_1.md)

**Szacuję gotowość całej gry na około 77%.** Największy postęp względem 2.1 widać poza portem. Gracz może pojechać przez całe miasto, wysiąść, wejść do stacji sygnałowej i zasilić ją dłonią. W osobnej arenie jeden z uczestników staje się łowcą. Największe braki to powtarzalność wielu odcinków kampanii, mniejsza swoboda budowania niż w oryginale i brak pomiarów na goglach.

![Martwa Fala, nadajnik i pościg w Podstacji 13](alpha3/city.jpg)

## Postęp po etapach

Przyjąłem za cel pełną wersję na Quest 3 i 3S z rozbudowaną eksploracją, dopracowanymi trybami, sprawdzoną wydajnością, stabilnością i głosem. Poniższe wartości są oceną projektową z dokładnością do kilku punktów procentowych. Liczenie testów ani zebranie wszystkich nagród nie wyznacza procentu ukończenia produkcji.

| Etap | Co się zmieniło | Szacunkowo cała gra |
|---|---|---:|
| Punkt wyjścia 2.1 | Zakres poszerzony o cel przewyższenia oryginału | 62% |
| A | 9 rejonów, ulice i aktualizacja zabudowy w pobliżu gracza | 65% |
| B | Wnętrza, 9 nadajników, nagrody i 3 próby na czas | 67% |
| C | Materiały, sześć zestawów dekoracji, stacja i postacie przeciwników | 70% |
| D | Łowca, ratowanie, role i trening solo | 73% |
| E | Kontrast, kierunek do auta, łagodne efekty i dźwięk pościgu | 75% |
| F | Podpisany pakiet, poprawka widoczności i próby z zasobami z APK | 77% |
| G | Raport i publikacja na gałęzi roboczej | 77% |

## Co można robić

**A. Miasto.** Granice to od −360 do 360 m na osi X i od −432 do 48 m na osi Z. Ulice biegną co 12 m. Dziewięć rejonów różni się paletą, wysokością, sylwetką dachów i mgłą. Stary Port zachowuje dotychczasowe zadania. Na pozostałym obszarze przeważają przejazdy i szukanie sygnału. Większość budynków jest zamknięta.

[Coast](../game/scripts/coast.gd) wykorzystuje cztery warstwy MultiMesh po 225 miejsc na ściany, dachy i detale. Przesunięcie o jedno pole wzdłuż osi zmienia 15 miejsc w każdej warstwie. Pozostawanie w polu nie przebudowuje puli. Poszczególne wnętrza są widoczne w pobliżu. To ograniczenie liczby elementów zabudowy, nie pomiar FPS ani liczba wszystkich obiektów na ekranie. Po stronie [serwera](../server/harbor.py) obowiązują te same granice dróg, wejść i zalewanej części portu.

**B. Sieć latarni.** W ukrytym mieście wybierz w pauzie **Radio i wyścigi**. Kolejność prowadzi od Starego Portu przez Szklane Ogrody, Katedrę Mgły, Targ Nocny, Stocznię, Solniska, Spalarnię i Zachodni Falochron do Cytadeli. Zaparkuj przy południowej ścianie, wysiądź i potrzymaj śledzoną dłoń przy lampie przez 0,36 s. Postęp jest lokalny. Jeżeli po aktywacji kolejna latarnia leży daleko, wskazówka pieszego prowadzi najpierw do auta.

Próby zaczynają się przy garażu. Długości poniżej wynikają z prostych odcinków między środkami bram w [definicji tras](../game/scripts/frequency.gd). Gracz może pokonać inną odległość.

| Trasa | Bramy łącznie z metą | Długość |
|---|---:|---:|
| Nadmorski sprint | 5 | 456 m |
| Ognisty łuk | 5 | 1 080 m |
| Północna korona | 6 | 2 160 m |

Zapisywane są najlepsze czasy w profilu. Pasażer, aktywne zlecenie, wyjście z pojazdu lub zbyt duży skok pozycji przerywają próbę. Brak globalnej tabeli wyników.

**C. Wygląd.** [Dekoracje](../game/scripts/craft.gd) obejmują przewody, osłony, korzenie i lampiony, stragany z maskami, szuflady archiwum, loże z kurtynami oraz mechanizmy wahadeł. Stacja dostała promienistą konstrukcję dachu i światła. Przeciwnicy mają dodatkowe detale sylwetki. Jedna proceduralna tekstura 256 × 256 i materiały współdzielone ograniczają liczbę odrębnych zasobów. Plik jest w repozytorium. Do ponownego wygenerowania służy [patina.py](../tools/patina.py) z NumPy, SciPy i Pillow.

![Sześć krain z kamery gracza](alpha3/worlds.jpg)

Zrzuty pochodzą z Godot 4.8 na Linuksie, z zasobów wyjętych z podpisanego APK. OpenGL przez Mesa llvmpipe, pojedyncza kamera 960 × 540, OpenXR wyłączony. [Scenariusz widoków](../tests/postcards_3.gd) ustawia kamerę i ukrywa panel w ujęciach przeglądowych. [Scenariusz rozgrywki](../tests/expansion.gd) korzysta z kamery gry. Obraz w goglach i jakość stereo wymagają oceny na sprzęcie.

**D. Podstacja 13.** Wybierz **Salon → Podstacja 13**. Bez pokoju działa trening z przeciwnikiem, który szuka drogi na siatce z przeszkodami. W pokoju potrzeba co najmniej dwóch osób. Po siedmiu sekundach przygotowania serwer rozdziela role. Osoby dołączające w trakcie czekają do następnej rundy.

- Ekipa ma 90 sekund. Każde z trzech kolejnych pól wymaga 0,65 s ciągłej obecności wolnego uczestnika.
- Łowca ma pięć sekund zwłoki na początku. Potem łapie z odległości poniżej 1,02 m. Między złapaniami mija przynajmniej 1,4 s.
- Inny wolny gracz może podejść na mniej niż 1,2 m do złapanego, gdy łowca oddali się powyżej 1,65 m. Uwolniony ma cztery sekundy ochrony. Przy dwóch graczach złapanie jedynej uciekającej osoby kończy rundę.
- [Serwer](../server/blackout.py) rozstrzyga wynik i pilnuje pozycji. [Klient](../game/scripts/blackout.gd) obsługuje gałki, ruch dłońmi, wizualizację łowcy, cele i zapis zwycięstwa. Podczas gry grupowej menu nie zatrzymuje czasu.

**E. Komfort.** Ciemne podkłady pod tekstem dopasowują się do szerokości glifów. Środek obrazu pozostaje otwarty. Łagodne efekty wyłączają pulsowanie lampy, ruch wskaźników w menu i przestrzenny odgłos zbliżania się przeciwnika w Podstacji. Obsługiwane języki to angielski, polski, niemiecki, hiszpański, francuski, niderlandzki, włoski i portugalski. Pierwsze uruchomienie jest po angielsku.

## Co wykryłem i poprawiłem

- Po powiększeniu mapy przypływ mógł obejmować całą północ. Teraz dotyczy basenu portowego. Rozszerzyłem zakres pozycji w protokole tylko dla współrzędnych poziomych miasta. Sprawdziłem odrzucanie skoków pozycji i przejazd do obrzeży.
- Po gwałtownej zmianie położenia dwa z czterech kontrolnych ujęć pokazały w pierwszej klatce puste ulice. Następna klatka zawierała budynki. Ustawiłem stałe granice widoczności czterech pul, dodałem 36 kontroli i powtórzyłem zrzuty bez dodatkowego oczekiwania.
- W treningu łowca startował tuż przy ostatnim polu. Zmieniłem miejsce startu i wprowadziłem ochronę przed samym złapaniem, także gdy gracz podejdzie do nieruchomego ducha.
- Klient wstrzymuje marsz do pierwszej informacji z serwera w Podstacji i koryguje rozjazd pozycji. Test wejścia do pokoju uwzględnia format liczb po odczycie JSON. Pierwsza próba błędnie czekała na zgodność typu identyfikatora.
- Uporządkowałem oznaczenia dojścia do auta, położenie dekoracji portowych i wskazówki podczas przejazdu. Oddzieliłem dane areny od wiadomości przeznaczonych dla innych stref.

## Weryfikacja wydania 106

Po ostatniej poprawce ponownie wyeksportowałem, podpisałem i rozpakowałem APK. Scenariusze testowe uruchamiały na komputerze zasoby z tego pliku przy wyłączonym XR. Skrypty testowe pozostają poza APK.

| Kontrola | Wynik |
|---|---|
| 21 scenariuszy Godot z pakietu | Wszystkie zakończone pomyślnie. Między innymi miasto 17 001/17 001, rozszerzenie 78/78, prowadzenie 8 910/8 910, profil i trasy 11 971/11 971 |
| Pełna wyprawa i zapis | Symulacje z krokiem 72 i 90 Hz, 98/98. Kolekcja 238/238 na testowym profilu, 391/391 sprawdzeń |
| Interfejs i wejście | 19 339/19 339 w teście języków, 690 kluczy z sześcioma dodatkowymi tłumaczeniami, 26/26 kontroli symulowanego wejścia i 12/12 powiązań Touch |
| Grafika | Ponowna kontrola pierwszej klatki w czterech rejonach. Zapis 11/11 ujęć galerii, 89/89 kontroli rozszerzenia z obrazem, 273/273 dla zapisu i kontynuacji z obrazem |
| Serwer | 12 zestawów, w tym ponowne połączenie, zaproszenia, izolacja dźwięku, TLS, miasto i reguły areny. Serwer odrzucił 31. uczestnika |
| Dwa procesy Godot | Podstacja, zaproszenia, port i puchar. Cztery przebiegi bez błędów |
| Po 30 procesów Godot | Trzy oddzielne przebiegi bez błędów. W Podstacji wszystkie procesy zgodnie wskazały jednego łowcę i 29 członków ekipy. Pozostałe próby objęły transmisję syntetycznych ramek audio i ruch miejski |
| Powtarzanie zmian scen | 1 298 cykli w 120,007 s, zmiana pamięci statycznej silnika o +299 100 B względem 25. cyklu. To krótka próba na komputerze |
| Zestaw USB | 12 testów z symulowanym ADB. Osobna próba rozpakowanego zestawu bez globalnych pakietów Pythona, dwie sesje serwera i zaakceptowane zaproszenie |

Wykonanie od źródeł opisuje [README](../README.md). Walidacja pliku odbywa się poleceniem `bash tools/validate_candidate.sh ŚCIEŻKA_DO_APK`. Minimalne narzędzia to Godot 4.8, Python z zależnością serwera, unzip i na potrzeby obciążenia lokalny dźwięk PulseAudio. Dla kontroli oddzielnych stref można uruchomić `bash tools/quest_traffic.sh KATALOG/assets blackout_peer.gd 30`.

## Pliki i dystrybucja

| Plik prywatny | Bajty | SHA-256 |
|---|---:|---|
| BagaBoo-Ultimate-Quest-3.0.0-alpha.1.apk | 28 740 217 | `2c3554c52ce174013417612183d587d8873412692a738525070a537a9e7545ea` |
| BagaBoo_3_0_USB.zip | 28 927 909 | `3fced18e6c68a0ccf56ee70bdf40ac8295ba55bce607aaf584c2ebe1e0adbe93` |

Prywatny podpis testowy. Kontrola apksigner z minimalnym SDK 24 potwierdziła v2 i v3. Manifest ma minSdk 29 i targetSdk 36, trzy biblioteki ARM64 są wyrównane do 16 KiB, w APK są 43 skompilowane skrypty gry. Pakiet USB zawiera również lokalny serwer i jego zależność. Klucze, dane graczy i pliki instalacyjne pozostają poza repozytorium. Użyłem darmowych narzędzi, bez płatnych usług, uruchamiania GitHub Actions, zmiany gałęzi głównej i wystawiania serwera publicznego.

## Porównanie i ryzyko

Odnoszę się do rewizji oryginału `170e5d5f450a77b800a180521e5cdbd8daed9e9d` z [porównania 2.1](RAPORT_2_1.md). Prostokąt nowej mapy ma 345 600 m² wobec 280 730 m², czyli około 23,1% więcej. To porównanie obrysów. Nie odejmuje zabudowy ani wody. Nie określa czasu zabawy. Wiele kwartałów ma podobny układ, a dziewięć wnętrz używa wspólnego projektu. Oryginał nadal daje więcej swobody w edytorze bloków, interakcjach z telefonem oraz tropieniu duchów aparatem. Podstacja zmniejsza różnicę w zabawach z rolami. W liczbie wypraw Ultimate ma przewagę, lecz duża część z nich korzysta ze wspólnej konstrukcji.

ADB nie wykrywało gogli. Nadal trzeba potwierdzić pierwszą instalację, aktualizację bez utraty profilu, stereoskopię, kalibrację na siedząco i stojąco, powrót z menu systemowego, odmowę i zgodę na mikrofon, opóźnienie głosu, komfort jazdy, nagrzewanie i czasy klatek w dłuższej sesji na obu urządzeniach. Symulowane dane ADB i częstotliwości wejścia w testach nie są wynikami z urządzenia.
