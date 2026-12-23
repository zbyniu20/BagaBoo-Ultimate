# BagaBoo Ultimate · Multi-Stage 14.0–20.0

23 grudnia 2026 · 20.0.0-alpha.1 · Android 111 · 13+ · prywatny kandydat do prób solo

[Wersja 13.0 i zakres A–O](../BagaBoo_Meta_Mixed_Ages_Compliance.md) · [Sterowanie i instalacja](QUEST_USB.md) · [Stan projektu](PROJECT_STATE.md) · [Porównanie z oryginałem](#porównanie-z-oryginałem)

**Największa zmiana dla gracza** to możliwość spędzenia całej sesji w porcie bez wybierania głównej misji. Zostawiasz auto, odprowadzasz mieszkańca, wchodzisz do palmiarni, zdobywasz pieczęć i jedziesz kolejką do innej dzielnicy. Możesz też zacząć zlecenie gangu i zerwać pościg w bocznych ulicach. Do tych aktywności trzeba wcześniej samodzielnie odblokować port.

**Stan wydania** oceniam na zaawansowaną alfę. Zakres zmian powstał w Godot 4.8 i Pythonie przy użyciu bezpłatnych narzędzi. Bez podłączania gogli, integracji Epic, usług płatnych, uruchamiania GitHub Actions i scalania z gałęzią główną. Punktem wyjścia jest [rewizja 13.0](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/4e2629cebfe30ee844f5380eea7ba57d4bd14af7).

![Dziewięć kadrów z zasobów wydania 20.0](alpha20/visual.jpg)

Od lewej w pierwszym rzędzie widać port, palmiarnię i taras kolejki. Drugi rząd pokazuje próby na trasach 14, 6 i 24. W trzecim są kręgle, kosz i ruchoma tarcza. Są to ujęcia z kamery w Godot po wyodrębnieniu zasobów z podpisanego APK. Użyto renderera OpenGL na komputerze z wyłączonym XR i ukrytym interfejsem. Kadry nie pokazują widoku stereoskopowego ani płynności na goglach.

## Porównanie z oryginałem

Odniesieniem jest ta sama rewizja BagaBoo co w [porównaniu 2.1](RAPORT_2_1.md), `170e5d5f`. Ponownie sprawdziłem rejestr poziomów, układ miasta, mechaniki wybranych lokacji, warsztat i sieć. Po stronie Ultimate oceniam zawartość dostępną graczowi w APK 111. Ocena frajdy to moja prognoza projektowa. Nie przeprowadzono badania z graczami.

| Co porównuję | BagaBoo | Ultimate 20.0 | Wniosek |
|---|---|---|---|
| Pierwsza sesja | Szybki dostęp do różnych miejsc i zabaw grupowych | Samouczek z pomocą, łagodny start, sterowanie ruchem lub gałką. Port za osobistą zagadką | Ultimate lepiej prowadzi przez naukę sterowania. Do swobodnej zabawy w mieście potrzeba czasu |
| Gra solo i powroty | 21 pozycji typu poziom, w tym miasto i laboratorium | Prolog, 35 tras, w tym sześć tajnych, sześciu bossów, trzy osobne rozdziały i port | Ultimate daje więcej krótkich celów i okazji do poprawienia wyniku |
| Różnorodność horroru | Przestrzeń i zachowanie wroga zmieniają zasady. W szpitalu liczy się kierunek latarki, w metrze ruch w wodzie, w pralni kryjówki | Sześć światów, zmienne zachowania, echo, skróty, opcjonalne próby i różne zadania w dodatkowych rozdziałach | Oryginał daje większą zmianę sposobu myślenia po zmianie lokacji. Pomosty często wracają w Ultimate |
| Wielkość miasta | 670 × 419 m, czyli 280 730 m² | 720 × 480 m, czyli 345 600 m² | Ultimate ma o 64 870 m² większy obrys, czyli o 23,1%. Nie odjęto budynków ani wody |
| Otwarty świat | Marina, otwarte place, różne funkcje kwartałów i wydarzenia, które można łączyć | Dziewięć dzielnic, 2376 adresów, kolejka, dachy nabrzeża, spacer z mieszkańcem, pojazdy i pływy | Ultimate ułatwia przemieszczanie się. Oryginał wciąż lepiej nagradza improwizację |
| Pościgi i telefon | Kontakty, przebrania, listy gończe, szersza eskalacja pościgów i role graczy | Obrót towarem, dwa gangi, patrol i dron, aparat, SOS i lokalizator | Oryginał ma więcej systemów wpływających na siebie podczas jednej ucieczki |
| Krótkie gry | 11 pozycji typu gra, w tym pełne tryby grupowe | 16 prób w salonie, pięć w Arenie ruchu i trzy nowe gry rzutowe, poza nimi także treningi | Ultimate wygrywa liczbą prób solo. Wielu krótkich prób opartych na dwóch polach nie można utożsamiać z pełnymi trybami grupowymi |
| Budowanie | Siatka 20 × 20, warsztat połączony z testem toru i wyścigiem | Plansza 20 × 20, 80 bloków, 3 wysokości, cofanie, obrót i odbicie. Oddzielny edytor tras o 5–16 odcinkach | Podobny rozmiar planszy. Oryginał lepiej łączy projektowanie i granie na swoim torze |
| Potwory i personalizacja | Laboratorium z doborem części i próbą zachowania stwora | Trzy ustawienia wyglądu strażnika, garderoba, lustro, rękawice i goryl B z nastroszonym futrem | W Ultimate mocniejszy jest model gracza. W oryginale bardziej rozbudowano tworzenie własnego potwora |
| Oprawa | Bardziej surowa, rozpoznawalne sylwetki lokacji | Materiały drewna, kamienia i metalu, światła przy celach, mokre ulice i spójna kolorystyka | Preferuję czytelność Ultimate. W starym BagaBoo łatwiej rozróżnić miejsca po ich układzie |
| Gra ze znajomymi | Kod pokoi dla gospodarza i dziewięciu gości, komunikacja głosowa i gry z rolami | APK jest jednoosobowe. Oddzielny test komputerowy obsługuje do 30 klientów | Zdecydowana przewaga oryginału dla grupy. Wynik laboratoryjny nie daje dostępu do sieci w APK |
| Komfort i wydajność | Brak wspólnego pomiaru obu gier na tym samym sprzęcie | Ustawienia komfortu, testy sterowania i liczników klatek | Brak wyniku porównawczego na Quest 3 i 3S |

**Werdykt.** Na wieczór solo z konkretnymi wyzwaniami wybrałbym Ultimate 20.0. Do wspólnego wymyślania zabaw, pogoni bez planu i horroru zmieniającego zasady wraz z miejscem wciąż wybrałbym oryginał. Najwięcej dla kolejnej wersji dałyby dwie dzielnice o zupełnie innej topografii, reakcje mieszkańców na reputację i kilka pełnych lokacji horroru poza pomostami. Wspólna zabawa wymaga osobnego, sprawdzonego wydania sieciowego.

## Etapy i zakres

Liczby w ostatniej kolumnie to przybliżona ocena postępu całej gry względem zakresu przyjętego przed etapem 14. Punktem startowym było około 80%. To skala planistyczna. Wyników nie należy mieszać ani z procentem zebranych przedmiotów, ani z wynikiem pomiarów VR. Starsze raporty miały różne zakresy, więc ich procenty nie tworzą jednolitej serii.

| Etap | Zmiana | Szacunek po etapie |
|---|---|---:|
| [14.0](../game/scripts/loft.gd) | Wejścia do zabudowy, pieczęcie, winda i szybki przejazd | 82% |
| [15.0](../game/scripts/commute.gd) | Ruch uliczny, piesi i odprowadzanie do celu | 83% |
| [16.0](../game/scripts/watch.gd) | Cztery zlecenia, handel, rywalizacja i reakcja patrolu | 85% |
| [17.0](../game/scripts/ritual.gd) | Nocne rytuały osadzone w 35 trasach | 86% |
| [18.0](../game/scripts/throws.gd) | Trzy gry na molo z obsługą obu dłoni | 88% |
| [19.0](../game/scripts/skyline.gd) | Materiały, oświetlenie, animacje i kontrola kadrów | 89% |
| [20.0](../tools/validate_candidate.sh) | Integracja, ograniczenie pracy symulacji, APK, migracja i testy | 90% |

### 14.0 · Eksploracja portu

[Mapa](../game/scripts/coast.gd) i [wejścia](../game/scripts/street.gd) korzystają ze wspólnej reguły obecności budynku. Ze wszystkich 2400 pól zabudowy 24 są zarezerwowane m.in. dla latarni i starszych miejsc. Przy pozostałych 2376 adresach da się podejść od południa do progu. Po wyjściu z auta wejdź w zasięg 2,35 m i użyj A lub spacji. Potrzebujesz wolnych rąk i zakończonych aktywności telefonu, dostaw, wyścigów i ratownictwa.

Za drzwiami jest osobna scena. Podczas wizyty miasto czeka. Zachowywane są pozycja auta, stan garażu i zegar pływu. Winda łączy wnętrze z tarasem. Na tarasie można zmienić przystanek oraz natychmiast przenieść się do jednej z dziewięciu dzielnic. Samochód zostaje na miejscu. W razie zgubienia samochodu działa lokalizator w telefonie.

**Skala różnorodności.** Wnętrza korzystają ze wspólnego planu z sześcioma zestawami wyposażenia. To palmiarnia, archiwum, klub muzyczny, pracownia, wieża zegarowa i oceanarium. Dostępnych jest 54 kombinacji dzielnicy i typu. Pierwsza pieczęć każdej kombinacji daje 15 monet, czyli łącznie do 810. Kolejne odwiedziny tego samego typu w tej samej dzielnicy nie wypłacają nagrody. Nie powstało 2376 indywidualnie zaprojektowanych lokacji. Przejazd kolejką nie jest symulacją pełnej trasy wagonika.

### 15.0 · Mieszkańcy i pojazdy

W pobliżu gracza działa stała pula ośmiu pojazdów i dwunastu przechodniów. Pojazdy jadą po zamkniętych pętlach, reagują na światła, pieszych, inne pojazdy i położenie gracza. Piesi poruszają się od narożnika do narożnika i zatrzymują po dotarciu do celu. Woda wpływa na widoczność ruchu. Dalsze modele wracają do puli.

Przy przechodniu pojawia się prośba o odprowadzenie. A rozpoczyna spacer do złotego znaku. Przy odległości powyżej 4,5 m mieszkaniec czeka, a po oddaleniu się na ponad 18 m zadanie znika. Powodzenie daje 25 monet. To lokalna symulacja. Każdy mieszkaniec nie ma własnej trwałej historii ani całodobowego rozkładu zajęć. Samochody tła nie symulują uszkodzeń ani wypadków.

### 16.0 · Zlecenia i gospodarka

Po wyjściu z auta wybierz **Pauza → Zlecenia dzielnicy**. Zlecenia wykorzystują istniejące saldo garażu. Oddzielny portfel Nabrzeża Latarni pozostaje bez zmian. Czas na jedno zadanie wynosi 145 sekund.

| Droga | Zasady i konsekwencje |
|---|---|
| Odzyskanie dowodu | Trzy punkty. Podnosi doświadczenie służby i zmniejsza podaż. Zapłata rośnie od 70 do 100 monet |
| Handel | Kupno z góry i dwa miejsca na trasie. Koszt zależy od dzielnicy, czasu i wcześniejszych dostaw. Nasycony rynek zmniejsza marżę. Anulowanie nie zwraca kosztu |
| Gang Iskier | Zabierz szyfr, zgub samochód patrolowy i dostarcz ładunek. Wypłata od 110 do 190 monet |
| Gang Mgły | W pościgu pomaga patrolowi dron. Odmienna trasa i reputacja. Wypłata według tej samej skali |

Pościg reaguje na przeszkody między graczem a patrolem. Samochód podąża do ostatniej znanej pozycji. Cztery sekundy poza obserwacją kończą alarm. Utrzymanie kontaktu przez patrol w promieniu 3 m przez 2,2 s kończy próbę mandatem. Potrącenie nie przekracza stanu konta. Udane zadanie podnosi reputację jednego gangu i zmniejsza wpływ rywala. Zlecenia dotyczą ruchu pieszo. Starsze kontrakty samochodowe działają osobno. Po wyjściu z gry trwające zlecenie nie jest wznawiane.

### 17.0 · Trasy horroru

**Wyprawy → pauza → Nocny rytuał** włącza dodatkowy cel. Nowy profil ma go domyślnie wyłączonego. Trzy punkty powstają na odcinkach aktualnej trasy. W każdej wyprawie jest inna sekwencja z zestawu 15 działań. Przykładowo na trasie 6 gracz łapie opadającą iskrę, opuszcza obie dłonie, potem zostawia nisko prawą rękę. Na trasie 14 ma zastygnąć, wyciszyć ruch bez echa i podążyć za ognikiem. Na trasie 24 odwraca wzrok, unosi ręce i zasłania oba światła.

Kierunek patrzenia jest wyznaczany przez kamerę. Nie ma śledzenia oczu ani nasłuchu mikrofonu. W czasie pojedynku lub zagadki głównej rytuał ustępuje miejsca dotychczasowym mechanikom. Ukończenie daje pięć sekund ochrony i trwały znacznik. Wyłączone są trasy pocztówkowe i pokoje. Powstało 35 różnych układów prób, przy zachowaniu konstrukcji i warunków zwycięstwa pierwotnych tras. Nie są to 35 odrębnych rodzajów przeciwników ani 35 nowych map.

### 18.0 · Molo i rzuty

Trzy gry są na końcu listy salonu. Tor można przesunąć lewą gałką albo klawiszami A i D. A na kontrolerze lub spacja rozpoczyna ułatwiony rzut. W wariancie ręcznym przyłóż dłoń do piłki, zaciśnij chwyt i puść w trakcie krótkiego ruchu do przodu. Śledzenie jest sprawdzane przed zwolnieniem piłki. Utrata danych lub skok pozycji o ponad 35 cm anuluje chwyt.

* **Kręgle na molo** mają 10 kręgli, kontakt kuli z kręglami i przewracanie sąsiednich sztuk. Próg odznaki wynosi 10 punktów.
* **Księżycowe kosze** wymagają przelotu z góry w dół. Obręcz odbija piłkę, cel zmienia położenie. Dwa trafienia dają 4 punkty.
* **Ruchome tarcze** przyznają 1 punkt za trafienie i 2 za środek. Próg wynosi 6 punktów.

Każda seria obejmuje osiem rzutów. Rekordy zapisują się oddzielnie. Obliczenia uwzględniają grawitację, prędkość dłoni, obrót piłki, odbicie od podłoża i band oraz kilka kroków fizyki na klatkę. To uproszczona fizyka sportowa. Kręgle korzystają z kontrolowanej animacji przewrócenia. Test idealnego celowania nie przesądza o poziomie trudności dla człowieka.

### 19.0 · Obraz i czytelność

Dodałem oświetlone panoramy, księżyc, girlandy, gzymsy, obramowania okien i dekoracje wnętrz. Zmieniłem sposób cieniowania drewna, kamienia, mokrego asfaltu i fasad. Wykorzystałem dotychczasową teksturę i proceduralne detale. Animowane są m.in. kończyny mieszkańców, położenie oka rytuału, pieczęć, wskazówka kolejki i piłka. Zatwierdzony model goryla B pozostał bez zmian. Wydanie zachowuje dotychczasowe ustawienia komfortu.

### 20.0 · Integracja i poprawki

* Pierwszy test ruchu ujawnił blokadę pojazdów przy nieruchomym graczu w garażu. Zmieniłem przebieg pętli i ich położenie na obrzeżach. Po naprawie w 30 sekundach symulacji przy garażu odnotowano 47 przejazdów przez narożniki i 13 dojść pieszych do końca odcinka.
* Oddzieliłem symulację ruchu od odczytu kontrolerów. Świat ulicy wykonuje 30 aktualizacji na sekundę i najwyżej dwie po przerwie. Test objął cztery narożniki mapy. Rysowanie zabudowy nadal korzysta z ruchomego obszaru 15 × 15 pól.
* Usunąłem deskę rozdzielczą z widoku wnętrza. Po powrocie z kolejki test odświeża także pozycję zabudowy, zanim wykona zdjęcie ulicy. Poprawiłem błąd typu współrzędnej w dekoracjach i powtórzyłem renderowanie.
* Weryfikacja obejmuje przytrzymanie przycisku na windzie i podczas rzutu, odczyt nowego zapisu, ponowne wejście do dzielnicy, izolację własnych tras i brak aktywacji sieci.
* Aktualizacja używa tego samego identyfikatora aplikacji, kodu Android 111 i nowych znaczników diagnostycznych BBU111. Instalator weryfikuje sumę APK i blokuje przejście wstecz z nowszego wydania.

## Kontrola wydania

| Sprawdzenie | Wynik bez gogli |
|---|---|
| Podpis i struktura Android | PASS. Weryfikacja apksigner, v2 i v3 przy kontroli z minimalnym API 24, wyrównanie ZIP 16 KiB, trzy biblioteki ARM64. W manifeście tylko dwa uprawnienia OpenXR. Brak INTERNET, RECORD_AUDIO i kopii zapasowej Android |
| Migracja 110 → 111 | PASS. Profil tymczasowy został utworzony przez zasoby poprzedniego APK. Zapis 3/3, odczyt 11/11. Zachowane m.in. język, pojazd, saldo, blokada portu po rozwiązaniu, rekord, album, plansza, postęp dzielnicy, wygląd i wznowienie |
| Gra | PASS. 35 zestawów Godot na rozpakowanych zasobach APK, w tym metro 2607/2607, rites 389/389, pier 66/66, harbor_xr 342/342 |
| Dotychczasowa zawartość | PASS. Kolekcja 238/238 utrzymana na profilu testowym. Przejście kampanii 98/98 przy symulowanych krokach 72 i 90 Hz, trasy i profil 11971/11971, jazda 12648/12648, goryl 1197/1197 |
| Obsługa i języki | PASS. Pierwsze uruchomienie 51/51, sterowanie w symulacji 27/27, przypisania Touch 12/12, języki 20529/20529. 48 dodatkowych zwrotów w ośmiu językach |
| Obraz | PASS na komputerze. Ponowny render dziewięciu kadrów przez testy metro, rites i pier z zasobów APK |
| Serwer laboratoryjny | PASS. 19 zestawów Pythona. Spośród 10 dodatkowych sesji pełnych scen sześć miało po dwóch klientów, cztery po 30. Wszystkie zakończyły się bez błędów. Odrzucono klienta nr 31 w próbie sieciowej. Syntetyczny dźwięk i lokalny transport korzystają z odrębnych uprawnień testowych |
| Próba wielokrotnych wejść | PASS. 1149 pętli w 120,08 s. Różnica pamięci statycznej silnika względem 25. pętli wyniosła +298 760 B. Scenariusz obejmuje wyprawy i salon. Nie jest pomiarem pamięci urządzenia |
| Pakiet USB | PASS. 16 testów narzędzia, kontrola ZIP, syntetyczne ADB z aktualizacją, sprawdzeniem uruchomienia, ścieżką ze spacjami i odrzuceniem zmodyfikowanego pliku |
| Sprzęt i usługi | NOT TESTED. Nie instalowano na Quest 3 ani 3S. Nie potwierdzono stabilnych 72 FPS, temperatur, zasięgu rąk, długich sesji, rzeczywistej aktualizacji Android, mikrofonu ani gry przez internet |

### Odtworzenie

Wymagania środowiska są w [README](../README.md). Po wskazaniu własnych lokalnych zależności i klucza uruchom z katalogu repozytorium poniższe polecenia. Zmienne APK_110 i APK_111 oznaczają ścieżki do dwóch podpisanych pakietów. Każda kompilacja ma własną sumę kontrolną.

```sh
bash tools/quest.sh
bash tools/validate_upgrade.sh "$APK_110" "$APK_111" 13.0.0-alpha.1
bash tools/validate_candidate.sh "$APK_111"
python3 tests/release_privacy.py "$APK_111" 4e2629cebfe30ee844f5380eea7ba57d4bd14af7
python3 tools/quest_bundle.py "$APK_111" BagaBoo_20_0_USB.zip
python3 tests/bundle.py BagaBoo_20_0_USB.zip
python3 tests/kit_smoke.py BagaBoo_20_0_USB.zip
```

Dla nowej własnej kompilacji najpierw zweryfikuj podpis i zawartość, potem uaktualnij lokalną oczekiwaną sumę instalatora. Narzędzie domyślnie odrzuca inny plik. W tym przebiegu wykonano eksport i weryfikację, następnie komplet testów na wyodrębnionych zasobach. Nie wykonywano dwukrotnie tej samej pętli testów.

| Plik prywatny | Bajty | SHA-256 |
|---|---:|---|
| BagaBoo-Ultimate-Quest-20.0.0-alpha.1.apk | 29 205 703 | `3c57b8808b1a79a65c350ecbf82fc5741ddd317ad4e66bd524d41ecca5e57c5f` |
| BagaBoo_20_0_USB.zip | 29 402 509 | `1722de6656b0ea544c58460c51a9691aad18fa4c2ea7fecbcf7ca45a765b6869` |

## Decyzja o wydaniu

Kod wydania znajduje się w [rewizji 86e87d2](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/86e87d26502850371f4017771043fb4985dc3b03). Binariów, prywatnego klucza, poświadczeń i profili graczy nie dodano do repozytorium. Wersja nadaje się do pierwszej prywatnej próby solo. Nie potwierdzono gotowości sklepowej. Oznaczenie 13+ opisuje grupę docelową.

W razie regresji porównaj kod z gałęzią 13.0 w osobnym katalogu. Zachowaj aplikację i dane użytkownika. Przywracaj działającą funkcję przez nowe wydanie z wyższym kodem i zgodnym podpisem, bez wymuszania obniżenia wersji i bez odinstalowania aplikacji.
