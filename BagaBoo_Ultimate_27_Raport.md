# BagaBoo Ultimate • Multi-Stage 27 • raport A–I

**24 grudnia 2026 • kod źródłowy • odbiór lokalny PASS • odbiór na Quest BLOCKED**

Na nowej gałęzi można sprawdzić zmienione zasady i testy. Do testu grupowego na sprzęcie potrzebny jest wspólny prywatny build. Nie ma nowego APK, publikacji sklepowej ani potwierdzenia 72 FPS.

## A. Pochodzenie i granice zmiany

- [Baza 26.2.0-rc.1](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/5ccfbef30ef8abfe40bacdf8b3331852d4f3caeb) na `feature/ultimate-25-26-beta` ma SHA `5ccfbef30ef8abfe40bacdf8b3331852d4f3caeb`. Git potwierdził ten sam stan przed publikacją. Zawiera poprawkę `b92b91d` z pokazaniem Meta ID przed logowaniem i późniejszą instrukcję dla Chromebooka.
- [Kod 27](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/aca941deba103f0743bc96fa9092ada86248baef) ma SHA `aca941deba103f0743bc96fa9092ada86248baef`, drzewo `5cbd1b5bfbf9f2cd5110c07584acf048313d3e77`. Pierwszą wersję raportu zapisano w `1b3c91afd33d6e4ec7db41316b7f673a6ae069d8` na `feature/ultimate-27-gameplay-variety`.
- [Poprawki po dodatkowej kontroli](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/d8c7a82ec65202e11440b50bd55fd5b11abe2d40) mają SHA `d8c7a82ec65202e11440b50bd55fd5b11abe2d40` i obejmują cztery pliki gry i dwa pliki testów. Drzewo źródeł z poprawkami przed aktualizacją tego raportu ma SHA `6c204d77552bf11662d9a7424afaabe2c604727d`. Łącznie względem 26 źródła, README i testy obejmują 46 zmienionych plików, 2355 dodanych i 95 usuniętych linii.
- Koszt dodatkowy 0 €. Bez merge, force push, Actions, zmian w infrastrukturze i panelach. Pliki prywatne, SDK, dane testerów i pakiety instalacyjne pozostają poza Git. Serwery w testach oznaczają procesy na pętli lokalnej.
- Baza przeszła 41 zestawów Godot i lokalną próbę profilu prywatnego. Testy nie wychwytywały zaliczania węzła przez echo, niedostępnego treningu solo i pozycji łowcy w ścianie. Pierwszy import wypisywał błędy katalogu ObjectDB i ikony edytora. Przygotowanie katalogu danych użytkownika przed czystym importem usunęło oba komunikaty. Nie zmieniano silnika.
- README bety proponuje prywatny kod 121. Sam projekt bazowy ma starsze oznaczenie 20.0.0-alpha.1 i preset 111. To osobne ścieżki przygotowania paczki. Numery pozostały bez zmian. Nie należy mieszać klientów 26 i 27. Zachowano gałąź i instrukcję instalacji dotychczasowej bety.

## B. Co wynika ze źródeł pierwowzoru

Osobne repozytorium właściciela [zbyniu20/bagaboo](https://github.com/zbyniu20/bagaboo/tree/170e5d5f450a77b800a180521e5cdbd8daed9e9d) to gra JavaScript/WebXR. Porównano kod z rewizji `170e5d5f450a77b800a180521e5cdbd8daed9e9d`. W package.json brak wersji liczbowej. Porównanie dotyczy kodu. Nie było wspólnej sesji w oryginale ani kopiowania jego modeli lub poziomów.

| Plik w levels/ | Co decyduje o wyniku w oryginale | Wniosek dla Ultimate |
|---|---|---|
| silence.js | Ślepy przeciwnik reaguje na dźwięk. Odciąganie i ratowanie innych zmieniają plan grupy. | Odtworzyć napięcie przez wybór chwili przynęty, pozycji i osłony. Mikrofon jest zbędny. |
| memory.js | Pościg na odpadającej podłodze. Po powrocie można wykorzystać wiedzę o układzie. | Zachować możliwość nauczenia się reguły. Na kolejnej wyprawie zmieniać dane zadania. |
| maze.js | Szukanie wyjścia, pułapka prowadząca do Silence i kolejne układy po śmierci. | Utrzymać sekret jako własną nagrodę. Niedopuszczalne jest pominięcie kawałka trasy przy odbiorze. |
| well.js | Chwytanie rur i wspinaczka pod presją rosnącej czarnej cieczy. | Zmienić rolę dłoni między niesieniem, równoważeniem, podtrzymaniem i puszczeniem. |
| hideseek.js | Kryjówka zależy od ruchu szukającego, którym może być też człowiek. | Solo ma przeciwnika, a złapany w grupie może wysłać fałszywy sygnał. |
| scarygta.js | Kierowanie pojazdem, torby i opcjonalna łódź zmieniają rytm eksploracji. | Zostawić otwarty Port. Urozmaicić sposób dostawy, ucieczki, zarobku i wejścia do wnętrz. |

Pierwowzór często zmienia cel po zmianie miejsca. W 26 wiele wypraw łączyło zbieranie rdzeni z jedną regułą dodatkową. Zmiany 27 przesuwają decyzję na konkretne czynności. Pozostały wspólne modele przejść, powtarzalne gesty lewo/prawo i wspólne ekrany wyniku. Nie przeprowadzono badania, czy każda para poziomów jest rozróżnialna bez oprawy.

## C–E. Inwentaryzacja, wejścia i zasady

**154 pozycje w poniższym katalogu. Zmienione reguły lub dostępność mają 94 pozycje. 60 zachowuje dotychczasową podstawową zasadę.** W liczbie 94 są 24 kombinacje trybu i planszy należące do ośmiu rodzin oraz osobna zmiana sekretu K7. Nie jest to liczba całkowicie nowych gier. Do tej liczby nie wliczam samego dopisania mapy, zmian podpowiedzi ani ruchu tarcz. 54 pieczęcie grupuję w sześć mechanik. Dziesięć miejsc Undertow liczę jednokrotnie, mimo dwóch wejść. Ziarna, poziomy trudności, rewanże, ręcznie ułożone kartki i dekoracje nie mnożą liczby pozycji.

**Testy** obejmują wszystkie 154 pozycje na poziomie przeglądu kodu i powiązania z menu. Dla 99 pozycji da się wyodrębnić regularną serię prób każdego ID w teście mechanicznym lub scenie. To 35 tras, 10 miejsc, 16 gier, 5 dyscyplin, 3 boty, 6 stylów wnętrz i 24 kombinacje aren. Pozostałe 55 ma dowody o różnym zakresie wymienione poniżej, w tym testy wspólnych systemów. Nie przypisuję im 55 kompletnych przejść. Zablokowanych lokalnie w tej pierwszej grupie jest 0. Zablokowany jest odbiór sprzętowy wszystkich 154, w tym internetowy 24 aren i 6 pozycji N. Liczby się nakładają. Zestawy testowe i liczby asercji są odrębne.

### Droga do gry i odczytywanie tabeli

Wspólnym punktem wejścia jest [station.tscn](game/scenes/station.tscn) ze skryptem [director.gd](game/scripts/director.gd) opartym na bell.gd. Druga scena bell.tscn służy próbom. Właściwe lokacje i obiekty powstają w kodzie przy wejściu. Przejrzano spis scen, konfigurację eksportu całego projektu i wiązanie profilu przez [prepare.py](integrations/quest/prepare.py). W kopii online wejście rozszerza [entry.gd](integrations/quest/runtime/entry.gd). Profil diagnostyczny służy sprawdzeniom platformy. W menu Wypraw znajdują się też wznowienie, tablica postępu i wskazówki. Pominięte numery stref nie oznaczają dodatkowych grywalnych scen. Nie znalazłem innej samodzielnej sceny w katalogu game/scenes. Lokalnie zweryfikowano import i uruchomienie kopii. Zawartości podpisanych paczek nie badano.

Identyfikatory są indeksami katalogu. S i T używają też numerów stref. W kolumnie „wcześniej” znak = oznacza zachowaną zasadę. Kolumna błędu obejmuje też odmowę zaliczenia bez końca rundy. Przy każdej grupie podaję wejście, pliki w game/scripts, liczbę osób, powtórkę i znaczenie kodu testu w tests. Nazwa testu oznacza zakres sprawdzony w danej rodzinie, nie dowód wszystkich kombinacji błędów w każdym wierszu.

### Wyprawy i osobiste odnogi

Wyprawy → świat → trasa T1–29. T30–35 przez Tropy i prywatne zamki 0–5. Solo. atlas, walk, crossing, crossing_words, transmission, haunt, conductor, bookmark. Najpierw radio, dalej obowiązkowe próby na początku części zadaniowej, pośrodku i na końcu. T2 i inne trasy powrotne kończą ostatnią próbę przy starcie. Trzy błędy próby cofają do punktu kontrolnego. Dodatkowo łowca, hałas i przynęta. T4, 9, 14, 19, 24 i 29 mają pojedynek. Powtórka zmienia wariant przez ziarno profilu, odwiedziny i ID. Test T obejmuje crossing, pairs27, scenes27, order27, journey, continuity oraz collection.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| T1 Druty nad przepaścią | Dotknij bursztynowych rdzeni | Przenieś ciężar między szalami i pozwól wózkowi przejechać w równowadze | Chwyt i puszczenie nad drugą szalą lub spust | meta | Przechył albo upuszczenie | T34 | T |
| T2 Kabina bez drzwi | Zbierz rdzenie i wróć na start | Zwolnij rygiel i przejdź bez dotyku na przeciwną stronę | Impuls, puść, gałka w bok | powrót na start | Zły rygiel | T8 | T |
| T3 Audycja z jutra | Czerwone oczy? Zatrzymaj się | Nadaj wzór wyłącznie w oknie odbioru | Pojedyncze impulsy przy ♫ | meta po skradaniu | Nadawanie poza oknem | U1 | T |
| T4 Ktoś nadaje | Dotknij rdzenia, kiedy świeci | Rozładuj akumulator bez przekroczenia zera | Wybierz słabszy lub mocniejszy odpływ | meta w impulsie | Przepalenie | T33 | T |
| T5 Korzenie nad głową | Dotknij bursztynowych rdzeni | Prześledź splot, zmieniając stronę przy każdym przecięciu | Wskaż końcówkę po zamianach | meta | Błędny splot | T25 | T |
| T6 Owoc z zębami | Nieś ładunek. Omijaj strażnika | Nakarm ruchomą paszczę tylko gdy się otwiera | Dopasuj stronę do zębów | dostawa | Zaciśnięcie | T23 | T |
| T7 Prządka | Zbierz rdzenie i wróć na start | Zszyj przerwę zanim wygaśnie poprzedni ścieg | Naprzemienne dotknięcia | powrót na start | Zwłoka lub zła ręka | T26 | T |
| T8 Szklarnia po zmroku | Czerwone oczy? Zatrzymaj się | Odciągnij patrol, przejdź cichym pasem i przytrzymaj eskortę | Wabik, ruch i przytrzymanie po zmianie pasa | meta po skradaniu | Pozostanie przy patrolu | T2 | T |
| T9 Ostatnie zbiory | Dotknij rdzenia, kiedy świeci | Przechwyć spadający plon po przekroczeniu połowy i opróżnij drugi kosz | Późny chwyt i dotyk po drugiej stronie | meta w impulsie | Za wcześnie | T14 | T |
| T10 Wejście dla obsługi | Zbierz rdzenie i wróć na start | Dopełnij cel z obowiązkowym podwojeniem | Dodaj lub pomnóż | powrót na start | Przestrzelenie lub brak mnożenia | T12 | T |
| T11 Karuzela bez koni | Dotykaj na zmianę. Zacznij lewą | Wyzeruj obrót i zahamuj w zaznaczonym oknie | Korekta obrotu i hamulec | meta właściwą ręką | Złe hamowanie | T18 | T |
| T12 Stoisko z nagrodami | Nieś ładunek. Omijaj strażnika | Wydaj dokładną kwotę ustaloną pulą monet | Dobierz nominały | dostawa | Niezgodna suma | T10 | T |
| T13 Próba cienia | Dotknij rdzenia, kiedy świeci | Zajmij cień i podtrzymaj go po tej samej stronie | Gałka i przytrzymanie po stronie cienia | meta w impulsie | Światło zeruje postęp | U8 | T |
| T14 Ostatnia parada | Czerwone oczy? Zatrzymaj się | Zwab prześladowcę, ustąp mu z drogi i zatrzaśnij klatkę | Przynęta, krok i spust przy ✓ | meta po skradaniu | Zamknięcie spoza pasa | U7 | T |
| T15 Pismo błyskawic | Dotknij rdzenia, kiedy świeci | Zapal oba przekaźniki i zablokuj układ ciężarem ciała | Zmień oba lub prawy, potem stań na pasie | meta w impulsie | Nieodpowiedni stan lub pas | T4 | T |
| T16 Czytelnia ciszy | Czerwone oczy? Zatrzymaj się | Odłóż książkę i poczekaj nieruchomo na wyschnięcie strony | Wskaż, puść, zatrzymaj ruch | meta po skradaniu | Przesunięcie lub ponowny nacisk | T21 | T |
| T17 Katalog kroków | Dotykaj na zmianę. Zacznij lewą | Przejdź po śladach przez środek i przypieczętuj ostatni krok | Gałka przez środek i dotyk ostatniej strony | meta właściwą ręką | Zła kolejność | T7 | T |
| T18 Deszcz do góry | Nieś ładunek. Omijaj strażnika | Wyreguluj ciśnienie i wystartuj na końcu skali | Korekta, potem prawy spust | dostawa | Za wczesny wyrzut | T11 | T |
| T19 Burza pod szkłem | Zbierz rdzenie i wróć na start | Prowadź tratwę, pompując po kolejnych wezbraniach | Odpływ lub dopływ, obserwuj poziom | powrót na start | Zalanie albo osuszenie | U4 | T |
| T20 Próba generalna | Dotykaj na zmianę. Zacznij lewą | Zmień prowadzącą rękę po utrzymaniu pozy | Przytrzymania po kolei | meta właściwą ręką | Zły początek | T26 | T |
| T21 Pod deskami | Czerwone oczy? Zatrzymaj się | Przejdź nad drgającą podłogą, zastygając na sygnał | Sam ruch i zatrzymanie bez spustów | meta po skradaniu | Dotknięcie lub ruch | T16 | T |
| T22 Fałszywa widownia | Dotknij rdzenia, kiedy świeci | Porównaj numery świadków i wyłącz sprzeczny identyfikator | Wskaż jedyny niezgodny numer | meta w impulsie | Oskarżenie zamienia strony | T30 | T |
| T23 Dubler ucieka | Nieś ładunek. Omijaj strażnika | Przetnij drogę uciekającej kopii z dala od skraju | Przechwytuj kierunek po odbiciu | dostawa | Zła krawędź | T6 | T |
| T24 Bez aktorów | Dotykaj na zmianę. Zacznij lewą | Podnieś obie kukły w dowolnej kolejności i odwołaj wskazaną | Różne wejścia i wybór odwołania | meta właściwą ręką | Duplikat albo złe odwołanie | T15 | T |
| T25 Pod stacją | Dotknij bursztynowych rdzeni | Zbadaj szynę i odłącz tor bez napięcia | Sonda, potem przeciwna do wskazania | meta | Odcięcie zasilanej szyny | T5 | T |
| T26 Sześć oddechów | Nieś ładunek. Omijaj strażnika | Oddychaj naprzemiennie z pełną przerwą między przytrzymaniami | Przytrzymaj, puść na ○, zmień rękę | dostawa | Nacisk w przerwie | T20 | T |
| T27 Minuta w rozsypce | Czerwone oczy? Zatrzymaj się | Wyzeruj przekładnię przy zmianie skoku bez zejścia poniżej zera | Koryguj w obie strony | meta po skradaniu | Ujemny wynik | T34 | T |
| T28 Ten, który powtarza | Dotykaj na zmianę. Zacznij lewą | Zapamiętaj frazę i uzupełnij wyłącznie lukę | Poczekaj na zanik i wybierz brakujący gest | meta właściwą ręką | Za wczesna odpowiedź | A1 | T |
| T29 Zaginiona sekunda | Na końcu stój w ciszy 3 sekundy | Powtórz pozę, skontruj ją i zablokuj wypad | Kopia, odwrócenie i blok na znak | cisza na mecie | Zły odczyt fazy | A0 | T |
| T30 Pokój ujemny | Zbierz rdzenie i wróć na start | Rozpoznaj wyjście, którego oznaczenie zmieniło się po zapętleniu | Porównaj dwa widoki i wskaż zmianę | powrót na start | Zły zjazd lub pośpiech | T22 | T |
| T31 Pod korą | Czerwone oczy? Zatrzymaj się | Wywab stwora powtórzonym pukaniem i zamknij norę z drugiego pasa | Pukaj, odsuń się, sięgnij do poprzedniego przełącznika | meta po skradaniu | Zamknięcie z zagrożonej strony | T8 | T |
| T32 Trzynasty wagonik | Dotknij rdzenia, kiedy świeci | Wybierz stronę przejazdu i skasuj bilet po tej samej stronie na znak | Wolny wybór, ponowny nacisk przy ✓ | meta w impulsie | Pomyłka lub pośpiech | T14 | T |
| T33 Biała strona | Nieś ładunek. Omijaj strażnika | Zużyj tusz do końca, zamykając rysunek szerokim śladem bez powtórzenia | Wąski albo szeroki ruch | dostawa | Brak tuszu na szeroki finał | T4 | T |
| T34 Garderoba zero | Dotykaj na zmianę. Zacznij lewą | Wyrównaj kostiumy, przewidując zmianę ciężaru i możliwość przejścia przez zero | Zmieniaj stronę obciążenia | meta właściwą ręką | Nadmierny przechył | T27 | T |
| T35 Jutro o tej samej porze | Na końcu stój w ciszy 3 sekundy | Nakręć zegar i zwolnij uchwyt podczas pokrycia wskazówek | Trzymaj wskazaną stronę, puść przy ✓ | cisza na mecie | Puszczenie poza oknem | T11 | T |

### Undertow

Wyprawy → Undertow lub pieszo przez bramę w Porcie. Solo. undertow, frequency_lock, crossing. W każdym miejscu ważna jest kolejność instrumentów, nowa próba przed strojeniem trzeciego, potem wyjście. Błąd może zwabić potwora. Strach cofa do bezpiecznego miejsca. Nowy układ zmienia połączenia. Znaki dive i undertow są osobne. U obejmuje undertow22, night_wire, order27 i scenes27.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| U0 Terminal Zero | strojenie i wyjście | Klasyfikuj bagaż według progu wagi | Odsyłaj do lekkich lub ciężkich | dostrój i wyjdź | Zła waga | A8 | U |
| U1 Floodlight Stadium | strojenie i wyjście | Przekaż po echu i odbierz podanie zwrotne | Podaj na znak, wróć na stronę startu | dostrój i wyjdź | Spóźnienie | T14 | U |
| U2 Mercy Hospital | strojenie i wyjście | Wznów puls przez serię pełnych ucisków z odpuszczeniem | Ucisk i pełne zwolnienie | dostrój i wyjdź | Za długi ucisk | T26 | U |
| U3 Afterhours Mall | strojenie i wyjście | Zamknij rolety, zachowując wskazane wyjście | Odcinaj przeciwną stronę | dostrój i wyjdź | Zablokowanie wyjścia | T5 | U |
| U4 The Dry Aquarium | strojenie i wyjście | Wyrównaj zbiorniki i odsuń się od pompy | Korekta i wycofanie gałką | dostrój i wyjdź | Skrajne napełnienie | T19 | U |
| U5 Dead Letter Office | strojenie i wyjście | Stempluj wyłącznie nieoznaczoną pocztę | Omiń już podbitą przesyłkę | dostrój i wyjdź | Powtórne stemplowanie | U7 | U |
| U6 Kiln Nine | strojenie i wyjście | Rozgrzej piec i ugaś go przed utratą temperatury | Podbij, potem schłodź | dostrój i wyjdź | Przegrzanie | T18 | U |
| U7 The Sunken Choir | strojenie i wyjście | Zagraj odpowiedź z obowiązkową pauzą | Zmień stronę po przerwie | dostrój i wyjdź | Naciśnięcie w pauzie | T14 | U |
| U8 The Wax Ferry | strojenie i wyjście | Zrównoważ prom naciskiem po przeciwnej stronie niż pozycja ciała | Stań na pasie i trzymaj przeciwny spust | dostrój i wyjdź | Utrata równowagi | T13 | U |
| U9 Last Transmission | strojenie i wyjście | Prześledź sygnał, odwróć go i przetnij w ciemności | Powtórz, odwróć i przerwij poza światłem | dostrój i wyjdź | Odcięcie przy świetle | T29 | U |

### Salon

Salon → wybór karty. Solo, osobny puchar w starszym laboratorium. arcade i director. Rewanż lub zmiana gry po wyniku. Tarcze A4, A6 i A13 reagują też położeniem przy włączonych efektach. A obejmuje arcade, collection i arcade_driver.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| A0 Sztafeta przez czas | jak dziś | Nagraj własny rytm i odbij go przeciwną ręką | Zapis i kontrgest | domknij serię | pomyłki lub czas | A14 | A |
| A1 Głuchy dyrygent | jak dziś | Powtórz cały wzór po sygnale | Zapamiętaj ciąg | domknij serię | pomyłki lub czas | T28 | A |
| A2 Czyja to ręka? | jak dziś | Rozpoznaj stronę zmiany w odbiciu | Porównaj symbole | domknij serię | pomyłki lub czas | T30 | A |
| A3 Trumna na wynajem | jak dziś | Poziomuj kufer uderzeniem w wyższy bok | Koryguj przechył | domknij serię | pomyłki lub czas | T1 | A |
| A4 Szept w rurach | jak dziś | Wypuść parę dopiero po obróceniu zaworu | Obracaj lewą i zwalniaj prawą | domknij serię | pomyłki lub czas | T11 | A |
| A5 Pożyczone plecy | jak dziś | Odpowiadaj lustrzanie na znak | Odwróć kierunek | domknij serię | pomyłki lub czas | A2 | A |
| A6 Krawcy przepaści | jak dziś | Wybieraj krótszą nić | Porównaj długości | domknij serię | pomyłki lub czas | A10 | A |
| A7 Nie karm podłogi | jak dziś | Nie pozwól paczce spaść | Odbijaj naprzemiennie | domknij serię | pomyłki lub czas | T7 | A |
| A8 Nocna zmiana | jak dziś | Odróżniaj oddech przesyłki od bezruchu | Obserwuj i segreguj | domknij serię | pomyłki lub czas | U0 | A |
| A9 Kradzież cienia | cień bez kary za przeczekanie | Przybij cień przed zmianą oświetlenia | Celuj poza światłem | domknij serię | pomyłki lub czas | A5 | A |
| A10 Seans przerwany | wcześniejsza klatka w parze | Odtwórz film zdejmując kolejną klatkę z właściwego końca | Wybierz dostępny brzeg | domknij serię | pomyłki lub czas | A6 | A |
| A11 Kto zatrzymał windę? | jak dziś | Dojedź na piętro bez wyjścia poza zakres | Podnoś lub opuszczaj | domknij serię | pomyłki lub czas | T27 | A |
| A12 Czerwona nić | jak dziś | Wróć po wzorze od końca ze zmianą kierunku | Odwróć kolejność i strony | domknij serię | pomyłki lub czas | A1 | A |
| A13 Pchli targ klątw | jakość bez ceny | Kupuj całe maski w ramach salda | Pomiń aby zarobić lub zapłać | domknij serię | pomyłki lub czas | T12 | A |
| A14 Konstruktor koszmarów | jak dziś | Zaprojektuj tor i omijaj swoje bariery | Zapisuj i unikaj kolejno | domknij serię | pomyłki lub czas | A0 | A |
| A15 Pogrzeb orkiestry | jak dziś | Wycofaj się z nutami przed alarmem | Dokładaj lewą, zamknij prawą | domknij serię | pomyłki lub czas | A7 | A |

### Stacja, epizody i zabawy

S0 przy pierwszym wejściu lub w pierwszym świecie. S38–45 w grupie Salonu, Strażnik przez osobny wpis. S50–52 w Wyprawach. S54–56 w Salonie. Solo, starsze warianty pokojowe 38–45 w laboratorium. bell, duet, blackout, playground, episodes i throws. Powrót przez B, ponowne wejście, przy botach automatyczny rewanż. S obejmuje journey, scenes27, playground, expansion, pier i lokalne sesje social oraz blackout. S43–45 offline są treningiem punktowym bez wymuszonego zakończenia.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| S0 Dzwonnica | = | Rozkołysz dzwon i odpowiedz zsynchronizowanym gestem | Chwyt i ruch dłoni | Odznaka stacji | Utrata synchronizacji | A0 | S |
| S38 Podstacja i Strażnik | = | Naładuj płyty pod presją albo jako strażnik zatrzymaj biegacza | Ruch i postój | Komplet płyt lub schwytanie | Czas lub przegrany pościg | S39 | S |
| S39 Chowany | brak solo | Zerwij widoczność i przetrwaj rundę | Zmień kryjówkę | Przetrwanie | Kontakt | F1 | S |
| S40 Infekcja | brak solo | Przechwyć uciekającego po kolejnych odrodzeniach | Wytnij zakręt | Seria zakażeń | Czas | F2 | S |
| S41 Kontrola stref | brak solo | Zajmuj zmieniający się cel bez rywala w środku | Broń lub zmień pole | Próg punktów albo przewaga | Remis lub przewaga bota | S44 | S |
| S42 Budowa | = | Zostaw przejezdny tor w siatce i wykonaj próbę | Celuj, stawiaj, cofaj | Swoboda lub przejazd | Niedrożność | K2 | S |
| S43 Piłka portowa | = | Skieruj piłkę do bramki po odbiciu | Zamach albo A | Gol treningowy | Pudło | M0 | S |
| S44 Ruchoma latarnia | = | Idź wraz z ruchomym okręgiem | Wyprzedź ruch | Czas wewnątrz | Poza polem brak punktów | S41 | S |
| S45 Sztafeta gwiazd | = | Dobiegaj do gwiazd po przeskoku celu | Zmień kierunek | Punkt za kontakt | Brak kontaktu | S44 | S |
| S50 Latarnia migawkowa | = | Poruszaj się między błyskami | Stój na czerwonym i zapal A | Komplet świateł | Alarm | T21 | S |
| S51 Ostatni tramwaj | = | Przełóż zwrotnicę przed wjazdem tramwaju | A zmienia tor | Poprawne przyjazdy | Zły tor | T32 | S |
| S52 Szklany przypływ | = | Dotrzyj do dzwonów ponad rosnącą wodą | Spuść wodę A | Ostatni dzwon | Zalanie | T19 | S |
| S54 Kręgle | = | Potocz kulę przez ustawienie kręgli | Rzut lub A | Próg strąceń | Pudło | S55 | S |
| S55 Kosze | = | Przerzuć piłkę łukiem przez kosz | Dobierz kąt | Próg trafień | Obręcz | M0 | S |
| S56 Tarcze | = | Wyprzedź ruch tarczy przy rzucie | Wybierz moment | Próg trafień | Za późno | S54 | S |

### Arena ruchu

Salon → Arena ruchu. Solo. arena i director. Po serii powrót do wyboru. M obejmuje sport_driver w collection i testy ruchu.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| M0 Brama | = | Przerzuć kulę przez obręcz | Chwyt, tor i zwolnienie | Trafienia | Pudła | S55 | M |
| M1 Łapacz | = | Zatrzymaj nadlatujący obiekt w dłoni | Chwyć na czas | Chwyty | Minięcie | M0 | M |
| M2 Unik | = | Przenieś obie dłonie na bezpieczną stronę | Wspólny unik | Uniki | Kontakt | T13 | M |
| M3 Wspinaczka | = | Wyciągaj się naprzemiennie po uchwytach | Chwyć wysoko i ściągnij | Podejścia | Utrata uchwytu | M4 | M |
| M4 Dwie dłonie | = | Dopasuj końce belki do obręczy | Równoczesny chwyt i ustawienie | Dopasowania | Puszczenie | M3 | M |

### Port, ładunki i wyścigi

Tropy → indywidualny zamek 6 → Port. P0–7 zlecenia, P8–12 trasy. Solo, oddzielne reguły starszego serwera nie zostały przeniesione na EOS. tide, coast, frequency, ghost_lap. Wróć do garażu lub rozpocznij następny kurs. P obejmuje tide, driving, vault, expansion, port22 i coast.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| P0 Skrzynie | = | Zdecyduj kiedy wrócić z ładunkiem między przypływami | Prowadź i hamuj | Rozładunek bez końca gry | Utrata ładunku | P6 | P |
| P1 Nocny kurier | kontakt | Podejdź do przesyłki niemal zatrzymanym pojazdem | Hamuj przy ładunku | Powrót z paczką | Przejazd z rozpędu | P0 | P |
| P2 Widmowy kurier | garaż pod pościgiem | Zgub radiowóz przed rozliczeniem | Zbuduj i utrzymaj dystans | Powrót bez ogona | Pościg lub pojmanie | P3 | P |
| P3 Napad | dowolny porządek | Opróżnij skrytki w ustalonym porządku pod presją | Jedź III, I, II | Łup w garażu | Pominięta skrytka | P4 | P |
| P4 Czarny przypływ | dowolna syrena | Wybierz flankę i aktywuj środek przed przeciwną stroną | Wybór początku | Komplet i powrót | Koniec cyklu | P3 | P |
| P5 Pusty fotel | = | Odróżnij prawdziwy kurs od wabika | Zatrzymaj się na odczyt | Właściwy kurs i powrót | Fałszywy trop | P2 | P |
| P6 Konwoje | = | Wybieraj wartość kursu w wyścigu z konkurencją | Waż zysk i odległość | Próg przed rywalem | Szybszy rywal | P0 | P |
| P7 Skarbiec | = | Zdobądź kartę, otwórz sejf i odetnij alarm | Utrzymuj postój | Zdeponuj zawartość | Alarm lub czas | P3 | P |
| P8 Latarnie | = | Odszukaj przekaźniki i zasil je z ulicy | Przytrzymaj dłoń na pieszo | Komplet znaków | Zły przekaźnik | P9 | P |
| P9 Nadmorski sprint | = | Wytycz przejazd przez kolejne obręcze | Prowadź po znacznikach | Pełne okrążenie | Skok pozycji anuluje | P10 | P |
| P10 Ognisty łuk | sam kontakt | Przekrocz bramki z zachowaniem pędu | Dawkuj gaz | Pełna trasa w ruchu | Za wolno | P11 | P |
| P11 Północna korona | sam kontakt | Przeplataj jazdę z kontrolowanym postojem | Hamuj co drugi punkt | Ostatnia bramka | Brak postoju | P10 | P |
| P12 Seria | = | Utrzymaj ciąg startów na różnych trasach | Zmieniaj styl jazdy | Łączny wynik | Przerwanie | P9 | P |

### Nabrzeże Latarni

Odblokowany Port → Nabrzeże. Solo. quay. Przyjmij zadanie A, używaj drabin i pilnuj czasu oraz patrolu. Powtórka przy punkcie zlecenia. Q obejmuje quay.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| Q0 Kurier | = | Przenieś przesyłkę między piętrami | Drabina i A | Doręczenie | Termin | Q1 | Q |
| Q1 Ratownik | sam kontakt | Utrzymaj pozycję podczas udzielania pomocy | Stój i potwierdź A | Przekazanie | Ruch | D0 | Q |
| Q2 Gang Iskier | sam kontakt | Wybierz przerwę w patrolu na dachu | A przy ✓ | Dokończ kurs | Złe okno | Q3 | Q |
| Q3 Gang Mgły | sam kontakt | Podejdź precyzyjnie do punktu zrzutu | Wyceluj pozycją i A | Dokończ kurs | Za daleko | Q2 | Q |

### Praca w dzielnicach

Port → wysiądź bez ładunku → Zlecenia dzielnicy. Solo. watch i street. Wybierz nową pracę po zamknięciu poprzedniej. D obejmuje metro i night_wire.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| D0 Dowody | kontakt | Zatrzymaj się przy kolejnych dowodach na czas skanu | Stabilizuj pozycję | Wszystkie skany | Ruch resetuje skan | Q1 | D |
| D1 Handel | jedna dostawa | Zapłać, dostarcz i wróć po pokwitowanie | A przy zakupie i powrocie | Pokwitowanie | Brak środków lub czasu | P1 | D |
| D2 Szyfr Iskier | = | Zerwij widoczność po przejęciu szyfru | Wykorzystaj budynki | Ukrycie i zdanie | Mandat | D3 | D |
| D3 Szyfr Mgły | kontakt | Zgub zwiad i ukryj szyfr po właściwej stronie | Podejdź od zachodu lub wschodu i A | Boczny zrzut | Środek odrzucony | D2 | D |

### Wnętrza

Port → pieszo przez drzwi → A. Solo. loft i street. Każda reguła występuje w dziewięciu dzielnicach. Po błędzie można ponowić próbę, po wyjściu zacząć od nowa. Znak i wypłata są jednorazowe dla pary dzielnica/styl. Winda i kolejka służą podróży i nie przyznają pieczęci. L obejmuje metro oraz harbor_xr przez symulowane przyciski Touch.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| L0 Palmiarnia | A przy pieczęci | Przenieś pyłek między przeciwległymi kołami | A na aktywnych polach | Odbierz pieczęć | Zła kolejność | L5 | L |
| L1 Archiwum | A przy pieczęci | Dopasuj na dachu przystanek do dzielnicy i wróć | Winda i pokrętło A | Odbierz na dole | Zły numer | S51 | L |
| L2 Klub | A przy pieczęci | Złap kolejne oddzielne pulsy | A przy ✓ w różnych cyklach | Odbierz po serii | Poza oknem reset | L4 | L |
| L3 Pracownia | A przy pieczęci | Wywołaj odbitkę na polu bocznym | Stań w kole | Odbierz po ekspozycji | Zejście z pola | D0 | L |
| L4 Zegar | A przy pieczęci | Zatrzymaj cykl we właściwej fazie | A na ✓ i potwierdzenie | Pieczęć po zatrzymaniu | Nietrafiona faza | L2 | L |
| L5 Oceanarium | A przy pieczęci | Uruchom syfon, wróć po powietrze i zejdź ponownie | A przy znaku i przy bocznym kole | Powrót po pieczęć | Brak powietrza | L0 | L |

### Prywatne areny

Ekipa i głos → prywatny pokój → wybór gospodarza za lokalnym raportem. 2–6 osób. integrations/quest/runtime/field26, yard26, entry. Powrót grupowy B i ponowna zgoda. F obejmuje quest/field26 i lokalny transport party23. Sufiksy a, b i c oznaczają Radar, Foundry i Prism. W ramach rodziny mapa może zmieniać położenie, trasę lub współdziałanie przy tym samym zwycięstwie.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| F0a Eksploracja Radar | swobodny ruch | Szukaj opcjonalnego układu stacji | A w kolejności • I III II | Znak, gra trwa | Brak znaku | F3 | F |
| F0b Eksploracja Foundry | swobodny ruch | Szukaj opcjonalnego układu stacji | A w kolejności • II I ×2 | Znak, gra trwa | Brak znaku | F3 | F |
| F0c Eksploracja Prism | swobodny ruch | Szukaj opcjonalnego układu stacji | A w kolejności • ×2 III I | Znak, gra trwa | Brak znaku | F3 | F |
| F1a Chowany Radar | bierny po złapaniu | Ucieknij szukającemu lub odnajdź wszystkich | Po schwytaniu A myli pościg • fałsz I | Przetrwanie lub komplet | Schwytanie | S39 | F |
| F1b Chowany Foundry | bierny po złapaniu | Ucieknij szukającemu lub odnajdź wszystkich | Po schwytaniu A myli pościg • fałsz II | Przetrwanie lub komplet | Schwytanie | S39 | F |
| F1c Chowany Prism | bierny po złapaniu | Ucieknij szukającemu lub odnajdź wszystkich | Po schwytaniu A myli pościg • fałsz III | Przetrwanie lub komplet | Schwytanie | S39 | F |
| F2a Infekcja Radar | kontakt | Przerwij łańcuch zakażeń jednorazową osłoną | A przed kontaktem • osłona I | Ocalały albo wszyscy zakażeni | Kontakt | S40 | F |
| F2b Infekcja Foundry | kontakt | Przerwij łańcuch zakażeń jednorazową osłoną | A przed kontaktem • osłona ×2 | Ocalały albo wszyscy zakażeni | Kontakt | S40 | F |
| F2c Infekcja Prism | kontakt | Przerwij łańcuch zakażeń jednorazową osłoną | A przed kontaktem • osłona III | Ocalały albo wszyscy zakażeni | Kontakt | S40 | F |
| F3a Ucieczka Radar | wspólne dźwignie | Wymieniaj rolę zwiadowcy i wykonawcy | Wskaż A, aktywuj A, potem szuflada i wspólny nacisk • sygnał z trasy | Wszyscy wolni przy wyjściu | Brak uczestnika, pojmanie lub czas | F6 | F |
| F3b Ucieczka Foundry | wspólne dźwignie | Wymieniaj rolę zwiadowcy i wykonawcy | Wskaż A, aktywuj A, potem szuflada i wspólny nacisk • sygnał z ×2 | Wszyscy wolni przy wyjściu | Brak uczestnika, pojmanie lub czas | F6 | F |
| F3c Ucieczka Prism | wspólne dźwignie | Wymieniaj rolę zwiadowcy i wykonawcy | Wskaż A, aktywuj A, potem szuflada i wspólny nacisk • odwrócona wskazówka | Wszyscy wolni przy wyjściu | Brak uczestnika, pojmanie lub czas | F6 | F |
| F4a Lawa Radar | eliminacja | Wybierz wysokość i odzyskaj sąsiada po fali | Ruch w górę i A • schody | Ktoś przeżywa | Wszyscy zamarzli | F6 | F |
| F4b Lawa Foundry | eliminacja | Wybierz wysokość i odzyskaj sąsiada po fali | Ruch w górę i A • hale | Ktoś przeżywa | Wszyscy zamarzli | F6 | F |
| F4c Lawa Prism | eliminacja | Wybierz wysokość i odzyskaj sąsiada po fali | Ruch w górę i A • przesłony | Ktoś przeżywa | Wszyscy zamarzli | F6 | F |
| F5a Łowcy Radar | uderzenia | Zgraj pomocnika z atakiem z bliska | Wspólny nacisk A przy celu i na stacji • pomoc I | Komplet ataków z udziałem wszystkich | Czas | F7 | F |
| F5b Łowcy Foundry | uderzenia | Zgraj pomocnika z atakiem z bliska | Wspólny nacisk A przy celu i na stacji • ×2 i zasięg | Komplet ataków z udziałem wszystkich | Czas | F7 | F |
| F5c Łowcy Prism | uderzenia | Zgraj pomocnika z atakiem z bliska | Wspólny nacisk A przy celu i na stacji • II i hałas | Komplet ataków z udziałem wszystkich | Czas | F7 | F |
| F6a Ratunek Radar | wyjście | Uwolnij ofiarę i doprowadź zespół do schronu | A przy koledze i zespołowe trzymanie • schron I | Pełna grupa bez pojmanych u wyjścia | Utrata całej grupy | F3 | F |
| F6b Ratunek Foundry | wyjście | Uwolnij ofiarę i doprowadź zespół do schronu | A przy koledze i zespołowe trzymanie • schron ×2 | Pełna grupa bez pojmanych u wyjścia | Utrata całej grupy | F3 | F |
| F6c Ratunek Prism | wyjście | Uwolnij ofiarę i doprowadź zespół do schronu | A przy koledze i zespołowe trzymanie • schron III | Pełna grupa bez pojmanych u wyjścia | Utrata całej grupy | F3 | F |
| F7a Port Radar | jazda do punktu | Przekazuj kolejne dostawy innemu kierowcy | Prowadź i potwierdź A • I i II | Każdy uczestniczy w dostawie | Czas lub brak dostępu | F5 | F |
| F7b Port Foundry | jazda do punktu | Przekazuj kolejne dostawy innemu kierowcy | Prowadź i potwierdź A • II i ×2, para aut | Każdy uczestniczy w dostawie | Czas lub brak dostępu | F5 | F |
| F7c Port Prism | jazda do punktu | Przekazuj kolejne dostawy innemu kierowcy | Prowadź i potwierdź A • ×2 i I, pilot na II | Każdy uczestniczy w dostawie | Czas lub brak dostępu | F5 | F |

### Dodatki i warianty

Solo z wyjątkiem opcjonalnej pary K4. K1–5 z Wypraw, K6–7 na trasach, K8–16 po własnym odblokowaniu Portu przez aktywności, telefon lub bezpośrednio w świecie. Powtórka przez ponowne wejście, odkrycia zapisują się oddzielnie. K1–3 atlas, locks, director i testy editor, routes. K4 last_run, wire_apps i decisions22. K5 monster_lab i undertow22. K6–7 ritual, afterimage, whisper, lanterns i rites, ultimate, collection. K8–10 strand, pocket i signal, pocket. K11–15 market_hall, night_wire, wire_apps, street i port22, night_wire. K16 commute i metro.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| K1 Pocztówki | = | Odtwórz trasę z kodu | Ruch i dotyk w kolejności | Ostatni punkt karty | Błędny kod albo upadek | K2 | K |
| K2 Edytor | = | Narysuj nieprzecinającą się drogę i sprawdź ją | Wybierz odcinki i zagraj | Ważny kod i meta | Kolizja trasy | S42 | K |
| K3 Tropy | = | Odczytaj własną sekwencję wejścia | Wprowadź symbole | Własny zamek | Błąd sekwencji | K4 | K |
| K4 Ostatni kurs | = | Zidentyfikuj kanał, dotrzyj do odbiorników i wybierz zakończenie | Radio i A, w parze uzgodnij role | Prom albo wieża | Zła stacja lub kanał | N0 | K |
| K5 Laboratorium | = | Skonfiguruj legalnego stwora i skontruj go w treningu | Wybierz cechy i steruj w próbie | Wyjdź bez medalu | Zły zestaw albo strach | U2 | K |
| K6 Rytuały | = | Odczytaj gesty duchów poza głównym zadaniem | Wzrok, echo, pozycje dłoni | Ukończ frazę | Przerwanie gestu | K7 | K |
| K7 Echo i sekrety | skrót nad punktem | Otwórz odnogę przez opóźnioną kopię własnej dłoni | Przełącz kontakt między gniazdami | Premia bez zmiany postępu | Równoczesny dotyk | A0 | K |
| K8 Rozbitkowie | = | Odpowiedz flagami na wezwania z brzegu | Podnoś odpowiednie ręce | Zakończ sekwencje | Zbyt daleko lub zła poza | K6 | K |
| K9 Album | = | Ustaw widmo w celowniku | Kadruj głową | Kolekcja zdjęć | Poza kadrem | K10 | K |
| K10 SOS | = | Dojeżdżaj do zanikających sygnałów | Zatrzymaj pojazd na sygnale | Pomoc i kolejne wezwanie | Zmiana celu | P8 | K |
| K11 Nocny targ | = | Znajdź znak i wróć przez halę | Podejdź i użyj A | Osobne znalezisko | Wyjście bez znaku | L0 | K |
| K12 Listy i ślady | = | Odtwórz historię przez sygnały, ciszę i kierunek patrzenia | Odczyt A, obrót, bezruch | Komplet wpisów | Zły kierunek lub ruch | K13 | K |
| K13 Wieloryb | = | Połącz ukryte wskazówki w połączenie telefoniczne | Wprowadź odkryte cyfry | Pojawienie się znaku | Sam numer nie wystarczy | K3 | K |
| K14 Zlecenia najemców | = | Zabierz przesyłkę z bazy i odszukaj najemcę | Telefon, marsz i A | Dostawa | Pominięcie odbioru | D1 | K |
| K15 Wolny Port | = | Wybieraj własne odkrycia między kursami | Jedź lub idź pieszo | Brak końca | Brak wymaganego wyniku | F0 | K |
| K16 Pasażer | = | Podejmij przechodnia i odprowadź do domu | Podejdź i użyj A | Jedna wypłata | Pominięty cel | K14 | K |

### Zadania radiowe i para

Ekipa i głos → pokój, poza arenami F. N0–4 dla 2–6, N5 dla pary w Porcie. integrations/quest/runtime/signal_party, convoy, entry. Powtórka po ponowieniu gotowości. N obejmuje quest/shift24, party23, relay22 i duo22. To osobne zasady od scen przestrzennych.

| ID i nazwa | Wcześniej | Teraz i decyzja | Co gracz robi rękami | Warunek wygranej | Porażka lub błąd | Podobny | Dowód |
|---|---|---|---|---|---|---|---|
| N0 Last Run | = | Przekaż wskazanie sąsiadowi i wybierz swój znak | Odpowiedz z podpowiedzi | Wspólna seria | Pomyłka lub czas | K4 | N |
| N1 Cold Corridor | = | Odczytaj symbol swojej drogi ucieczki | Wybierz wyjście | Zgodna seria | Złe drzwi | F3 | N |
| N2 Rescue | = | Odblokuj partnera zanim odpowie | Ratuj przed liderem | Potwierdzenie uwięzionego | Zła kolejność | F6 | N |
| N3 Hide & Survive | = | Wyklucz sektor wybrany przez łowcę | Reakcja po skanie | Bezpieczna seria | Sektor łowcy | F1 | N |
| N4 Blackout | = | Przywróć obwody za poprzednikiem | Podaj impuls dalej | Pełny łańcuch | Przedwczesny sygnał | S38 | N |
| N5 Konwój w parze | = | Uzgodnij postój pojazdów w kolejnych punktach | Prowadź i zatrzymaj razem | Potwierdzone postoje | Nieświeża pozycja lub ruch | F7 | N |

## F. Przestrzeń, rytm i zakaz pomijania

Na trasie są ruchome rekwizyty, szale, śluzy, postacie, wskaźniki i pasy. Dotyk sprawdzany jest względem pozycji widocznego elementu. To własne bryły kontaktu i reguły ruchu Godot. Przeciwwaga jest symulowana dyskretnie, a nie przez pełną dynamikę brył. Tratwa, patrol, dowody i korytarz są lokalnymi zadaniami w obrębie wyprawy. Nie dodano osobnej symulacji płynów, eskorty przez całą mapę ani nowej pełnej kampanii pościgowej. Nie wszystkie lokacje zmieniły topologię. Na części widać pokrewne dwustronne stanowiska. Komfortowe sterowanie spustami i gałką pozostaje równoważne bez potrzeby wstawania.

- **Trasa** — Aktywna jest bieżąca kładka i przebyta część. Ruch rozbijany jest na małe odcinki. Obrót sprawdza tor przesunięcia, a każdy wymagany odcinek ma kontrolę przejścia przez środek. Sam kontakt na końcu nie wystarcza. Gra kontroluje zgodność celu z licznikiem, kierunek, radio, pojedynek, obowiązkowe zadania i osobno dostawę, rytm lub ciszę. Tropy oraz pocztówki zachowują własne warunki. Wyboru niezależnej aktywności w menu nie uzależniono od ukończenia całej poprzedniej kampanii.
- **Sekrety** — W 26 afterimage zwiększał licznik i przestawiał cel. W 27 daje odkrycie i pomoc obronną. Usunięto również próbny skrót po przekątnej. Odnogi whisper, soczewka, skarbiec, latarnie, rytuały i taśmy nie zastępują zadania. Znaki kart nie występują w normalnym numerze poziomu.
- **Wznowienie** — Punkt kontrolny v2 sprawdza wersję, trasę, tryb, licznik i maskę zaliczonych prób. Przy starszym v1 gra wraca najwyżej do punktu po radiu, a po użyciu dawnej odnogi najwyżej za pierwszy punkt. Dotyczy tylko niedokończonej trasy. Nie usuwa trwałych odblokowań. Wznowienie pozostaje bez rekordu. Porażka czyści niedokończoną próbę, a pauza przerywa gest. Nie badano celowej modyfikacji plików lub klienta.
- **Port i Undertow** — Podejście do wyjścia przed zakończeniem instrumentów nie daje znaku. Przy trzecim stroiku trzeba najpierw wykonać próbę. Trening stwora jest osobny. Znacznik ani szybki transport nie dopisują pieczęci. Umowy mają własny porządek, a wyścig odrzuca zbyt duży skok pozycji. Swobodna eksploracja nie ma przymusowej mety.
- **Odkrycia** — K3 grupuje siedem indywidualnych układów wskazówek. Po kolei są to liczenie kropek, uzupełnianie luki, dodawanie, odejmowanie, środek układu, większa wartość i odczyt symbolu kluczyka. K4 zaczyna się na stacji, potem wymaga własnego dostępu do Portu i kolejnych punktów Nightwire. K12 grupuje 45 miejsc po dziewięć dla poczty, szczególnych wskazówek, bezruchu oraz patrzenia na północ i południe. K14 to trzy warianty sklepu. Na Nabrzeżu poza zleceniami są również buty, poddasze, notatka na dachu i trop Strażnika. W bazie pozostają dziennik, zakończenia, gabloty, taśmy, warsztat, sprzęt, garderoba, schron, garaż i ekonomia najmu. To elementy progresji, bez dodatkowego wyniku za otwarcie menu. Szukanie samochodu i nawigacja są narzędziami. Puchar wykorzystuje reguły Salonu. Szafa, administrator i statystyki nie są poziomami.

### Minimapę wywołuje lewy kontroler

Domyślnie funkcja jest dostępna. Unieś lewy kontroler przed twarzą na ok. 0,18 s. Opuszczenie ręki zamyka mapę. Na komputerze przytrzymaj M. Zmiana w Komfort → Mapa na nadgarstku zapisuje się lokalnie. Północ jest u góry, biały grot wskazuje kierunek patrzenia, złoty romb to cel, turkusowa linia to droga w Porcie. Na piechotę widać również zaparkowany pojazd. Kwadraty oznaczają widocznych partnerów, koralowy kolor sygnalizuje oznaczoną osobę.

W Porcie/GTA używana jest siatka ulic HarborMap, w Undertow tylko odwiedzone pomieszczenia i połączenia bieżącego podejścia. Nie ma podglądu potwora. Na arenach działa w Ucieczce, Ratunku, Lawie, Łowcach i drużynowym GTA. Zwiadowca może odsłonić cel partnerowi przyciskiem A. Nie ma mapy w Chowanym, Infekcji, eksploracji areny ani na zwykłych trasach. Nie włącza drugiej kamery. Pozycje odświeżają się co ok. 125 ms podczas oglądania. Na arenach zmiana roli, sygnału, widoczności partnera lub stanu ratunku wymusza odrysowanie przy kolejnej próbce po odebraniu danych. Pozostaje sprawdzić czy mapa nie zasłania dłoni przy celowaniu i czy kierunek patrzenia jest wygodny w pojeździe.

## G. Prywatna grupa

Gospodarz rozstrzyga wynik. Kolejka zadań, maski udziału, stan sygnału i ratunku są częścią stanu pokoju. Przy utracie aktualnych pozycji próba zatrzymuje postęp, po ponad czterech sekundach braku pełnego składu następuje reset. Zmiana składu lub wyjście kończy wspólną próbę w obsługiwanej ścieżce. Akcje są związane z miejscem oraz rolą, obowiązuje odstęp między zmianami tur. Pakiety planszy i wejścia otrzymały identyfikatory 93 i 94 przy długości 60 bajtów. Nowy klient odrzuca stary typ pakietu areny. Nie dodano nagrody ekonomicznej za pakiet wyniku.

W F3 i F6 drużyna musi wyjść w komplecie i bez pojmanych osób. Jeśli łowca dopadnie kogoś przy bramie, gracz widzi komunikat o oczekiwaniu na pomoc. Pozostali dostają wskazówkę, aby użyć A przy oznaczonej osobie. Na czas ratunku znikają znaczniki dalszego zadania w świecie i na nadgarstku. Po uwolnieniu wraca właściwy cel.

W F3 pierwsze dwie tury prowadzą do różnych rzeczywistych dźwigni. Bez obu nie otwiera się szuflada. Kolejni gracze rotują. Na końcu jest przytrzymanie w parze i wspólne wyjście. W F6 trzeba uwolnić oznaczonego, zebrać wszystkich przy schronie, podtrzymać A i razem wyjść. W F5 i F7 rotuje osoba wykonująca zadanie i jej partner. F7 wymaga osobnego dostępu każdego gracza. F0 pozostaje swobodne. W F4 można ratować innych, zwycięstwo zależy od przetrwania przynajmniej jednej osoby. Warianty F1, F2 i F4 nadal mają wspólną zasadę końca na wszystkich trzech planszach. Nie wymuszałem pojedynczej roli na każdym uczestniku w grze swobodnej.

Głos jest opcjonalny. Nie wprowadzono obowiązkowej analizy mikrofonu. Pozostają zaproszenia, maksymalnie trzy oczekujące, wygaśnięcie po dziesięciu sekundach, ponowienie, gotowość, wyciszanie i prywatne uprawnienia. Testy z atrapami usług nie potwierdzają działania na kontach Epic ani możliwości urządzenia. EN pozostaje domyślny. Nowe instrukcje prób oraz przełącznik mapy mają EN, PL, DE, ES, FR, NL, IT i PT. Dotychczasowy eksperymentalny interfejs aren pozostaje EN/PL z symbolami. Część nazw i starszych podpowiedzi pozostaje po angielsku.

## H. Wykryte problemy i powtórki

| Problem | Poprawka oraz ponowna próba |
|---|---|
| Gra przyznawała zwycięstwo w chwili złapania członka drużyny przy bramie | Liczenie graczy u wyjścia poprzedzało ruch łowcy. Po ruchu gra sprawdza jeszcze, czy wszyscy są wolni. PASS dla Ucieczki i Ratunku na Radar, Foundry i Prism. W każdym teście sprawdzono blokadę, pomoc partnera oraz wygraną po uwolnieniu. |
| Po zmianie roli przez chwilę pozostawał stary cel. Ukryty gracz znikał z opóźnieniem. Znacznik kierował przedwcześnie do schronu | Zmiana widoczności i zadania odświeża mapę poza cyklem ruchu. Podpowiedź, cel 3D i mapa uwzględniają ratunek. Pierwszy test FIELD26 miał 15 niezaliczonych sprawdzeń na 774638, w tym następstwa wcześniejszego błędu bramy. Po poprawkach i dodaniu dalszych przypadków PASS 774645/774645. |
| Po rozszerzeniu map27 test zakończył 88/88 sprawdzeń, lecz silnik zgłosił przy zamykaniu dwa zalegające obiekty i jeden zasób | Ten przebieg oznaczono FAIL. Ustalono ziarna 27000–27009 i dodano klatkę na usunięcie sceny przed odczekaniem 0,35 s. Nie udało się potwierdzić przyczyny pojedynczego komunikatu. Nowe próby bez tego ostrzeżenia, w tym czysty import. Liczba kontroli zależy od długości drogi do instrumentu. W pierwszym podglądzie zabrakło katalogu pamięci podręcznej shaderów. Po utworzeniu go powtórzono test obrazu. |
| Sekret zaliczał punkt, stary zapis mógł przenieść za nowe zadanie | Rozdzielono nagrodę i postęp. Kontrole odcinka, kierunku i zapisu. PASS order27 400/400, continuity 271/271, ultimate 94/94. |
| Dwie pary przechodziły na tych samych wejściach w obie strony | T4/T15 rozdziela ustabilizowanie przekaźników na pasie, T14/U7 wymóg uskoku przed zatrzaśnięciem. PASS ponowne porównanie 990 par. |
| Niewłaściwe odpuszczenie lub utrata śledzenia ciężarka | Upuszczenie przywraca stan. Sprawdzono złapanie, błędne puszczenie i przeniesienie. PASS crossing 2810/2810. |
| Panel zasłaniał sygnał, kokpit przecinał mapę | Ukrycie etykiety po wejściu w interakcję, właściwy priorytet rysowania mapy. PASS ujęcia 35 tras, 10 pomieszczeń i mapa Portu na desktopie. |
| Stary sterownik testu przechodził jedynie strojenie. Pierwszy test Nightwire 1362/1393 | Dodano fizyczne próbki. W trakcie poprawiono typ nacisku i oscylację przy celu po krokach 0,195 m. PASS Nightwire 1414/1414 z obu wejść i Undertow 253/253. |
| Pomijanie drugiej dźwigni przez automatyczne ustawienie obu flag | Usunięto dopisywanie brakującej flagi. Sprawdzono po 65 535 wartości na trzech planszach i maskę po każdym użyciu. PASS FIELD26. |
| Łowca pojawiał się w ścianie, stare akcje przechodziły na następną rundę | Skorygowano początek i powrót łowców, reset stanu, kolejność pakietów oraz kontrolę ponowienia. PASS scenariusze grupowe i utrata gracza. |
| Brak samodzielnego wejścia S39–41 | Dodano boty, osobne znaki treningu, wynik i rewanż. PASS scenes27. |
| Testy szybkiej jazdy nie rozróżniały tempa i postoju | Zmieniono próbki sterowania, sprawdzono bramki i odrzucenie kontaktów poza regułą. PASS expansion 78/78 oraz driving 12648/12648. |
| Powrót do zapisu po serializacji odrzucał numeryczną wersję z JSON | Normalizacja liczby po sprawdzeniu jej całkowitości. Pierwsza próba 87/271, po poprawce 271/271. Migracja z kopii źródeł 26 przeszła 3/3 oraz 8/8. |
| Próba pobrania pieczęci lub wypłaty od razu | Interakcje lokalne wymagane przed wypłatą. PASS metro 2625/2625, harbor_xr 450/450, Nightwire. |
| Wczesny przebieg z ALSA null zakończył proces skarbca błędem alokatora, a dwa duże przebiegi nie przeszły | Powtórzono wszystkie dziesięć sesji z zegarowanym wyjściem PulseAudio w izolacji. PASS bez błędów. Przyczyny awarii ALSA nie potwierdzono. Nie traktować tego jak naprawy sterownika ani testu mikrofonu. |

### Co naprawdę zostało porównane

W katalogu jest 11 781 nieuporządkowanych par. Sprawdziłem zgodność opisów czynności, wejścia i wyniku po pominięciu nazw. Nie ma identycznych trójek tekstu. To tylko pomoc przy przeglądzie. Warianty tej samej rodziny dzielą warunki zwycięstwa, np. F4, K12 czy dziewięć dzielnic L. Bliskie pozostają L2/L4, A0/A14 oraz P9/P10. Nie są to niezależne pełne kampanie.

W [pairs27.gd](tests/pairs27.gd) odtwarzane są ruchy i dłonie dla wszystkich 990 par spośród 45 nowych prób, w obu kierunkach, dla końcowej fazy. Uwzględniono ziarna 0, 1, 3, 4, 7, 9, 12 i 17 z wyrównaniem początkowej strony. Brak par zaliczanych zamiennie w obu kierunkach dla wszystkich badanych ziaren. Pozostają dopasowania jednostronne dla 29 źródeł, np. dłuższa sekwencja może zawierać poprawną odpowiedź na krótszą próbę. Wynik nie dowodzi pełnej unikalności. Niezależnie crossing sprawdza 1380 konfiguracji dla ziaren 0–11, w tym brak postępu od starego gestu na środku. W Undertow przeprowadzono 10 × 100 symulowanych przejść i osobno sprawdzono spójność grafów.

Journey wchodzi od dzwonu przez menu do wyników wszystkich 35 tras, z symulowanym krokiem 72 i 90 Hz. Część sterowników czyta bieżący stan celu. W próbach scen, zapisów, przeciwników i pieczęci stosowane są też pozycje testowe, dane wejścia i aktywne profile przygotowane w teście. To odrębne dowody. Nie każdy test jest nieprzerwanym przejściem. Porównanie obrazów obejmowało podgląd desktopowy z Mesa llvmpipe 960 × 540. W trybie graficznym scenes27 714/714, map27 86/86, w trybie bez okna odpowiednio 669/669 i 85/85. W map27 test podaje pozycje pomieszczeń kolejno aż do pierwszego instrumentu w każdym z dziesięciu miejsc. Mierzy liczbę widocznych przejść, ukrycie celu, brak nagrody za samo spojrzenie i reset po powrocie do Portu. Ruch oraz kolejne instrumenty sprawdza osobno undertow22.

## I. Wyniki końcowe i odtworzenie

**PASS** oznacza wykonaną próbę w opisanym środowisku. **FAIL** oznacza niezaliczoną próbę, w tym wcześniejsze przebiegi opisane wyżej. **BLOCKED** oznacza brak wymaganego sprzętu lub dostępu. **NOT RUN** oznacza test niewykonany.

- PASS — czysty import, 46/46 zestawów Godot offline, 23/23 uruchomienia Python, test przeniesienia zapisu, 10/10 lokalnych sesji starszego protokołu, pełny domyślny quest_lab, kontrola zmian git diff --check. Czysta seria trwałości miała 909 pętli w 120,202 s, wzrost odczytu pamięci statycznej 298 580 B. To nie jest pomiar pamięci gogli.
- PASS — profil prywatny z zastępnikami platformy. Meta ID 13/13, A/B 520/520, Recovery24 32/32, Shift24 157168/157168, FIELD26 774645/774645, Audit23 10100/10100. Większość dużej liczby kontroli to pakiety, warianty i kroki symulacji. FIELD26 obejmuje 24 kombinacje plansz i trybów, grupy 2–6 oraz 7200 wirtualnych sekund. Lokalne procesy UDP obejmowały także 5 i 6 osób. Testy C++ objęły miejsca, skład, diagnostykę i cykl głosu na zastępnikach.
- FAIL — brak niezaliczonych testów w ostatniej serii na wybranym wyjściu dźwięku. Wcześniejszy problem z ALSA pozostaje ryzykiem środowiska.
- BLOCKED — podpisany APK 27, kontrola zasobów wewnątrz tego APK, rzeczywiste Meta ID, logowanie i transmisja EOS przez internet, rzeczywiste RTC oraz pomiar na Quest 3 i 3S. Nie używano prywatnych SDK, paneli ani kluczy.
- NOT RUN — ręczne przejście każdego wariantu przez ludzi, pełna kombinacja pauza/błąd/restart/zapis dla każdej pozycji, obserwacja czytelności stereo w każdym języku, opcjonalne 1800 s czasu rzeczywistego i test termiczny. Nie deklaruję gotowości sklepowej.

### Polecenia i dane

Pracuj w kopii repozytorium i na testowym profilu. Zestawienie odtwarza kolejność pracy dla samych źródeł. Wykorzystano Godot 4.8 stable 6b1d9928d, Python 3.12 i kompilator C++. Użyto obecnego banku gry. Zamiast czytać zasoby z APK w laboratorium przekazano katalog świeżo zaimportowanej kopii projektu. Przy testach ruchu lokalnego w tymczasowej kopii quest_traffic.sh pominięto wyłącznie warunek obecności project.binary. Walidator wydania nadal wymaga paczki.

```bash
set -euo pipefail
tmp=$(mktemp -d)
cp -a game "$tmp/game"
export XDG_DATA_HOME="$tmp/data"
mkdir -p "$XDG_DATA_HOME/godot/app_userdata/BagaBoo Ultimate$tmp/game"
qa_game() { godot --headless --path "$tmp/game" --xr-mode off "$@"; }
if [ ! -s "$tmp/game/assets/station_bank.res" ]; then qa_game --script "$PWD/tools/mix.gd"; fi
qa_game --import
for t in crossing pairs27 order27 scenes27 map27 motion_body games22 port22 decisions22 undertow22 night_wire vault metro rites pier harbor_xr quay signal safety age_paths playground pocket whisper gorilla first_install expansion coast ultimate continuity collection check grapple haunt routes arcade session journey tide driving progression editor headset discovery lights languages action_map; do
  qa_game --script "$PWD/tests/$t.gd" 2>&1 | tee "$tmp/$t.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL |leaked at exit' "$tmp/$t.log"; then exit 1; fi
done
for t in languages usb safety vault vault_recovery shelter workshop stream social blackout coast privacy isolation invites port raid night reconnect tls cup network quest/check quest/preflight24; do
  python3 "tests/$t.py"
done
bash tools/quest_lab.sh
qa_game --script "$PWD/tests/endurance.gd" -- 120
sed '/test -s .*project.binary/d' tools/quest_traffic.sh > "$tmp/local-traffic.sh"
for run in '2 vault_peer.gd' '2 social_peer.gd' '2 blackout_peer.gd' '2 invite_peer.gd' '2 city_peer.gd' '2 cup_peer.gd' '30 social_peer.gd' '30 blackout_peer.gd' '30 full_peer.gd' '30 traffic.gd'; do
  read -r count scenario <<< "$run"
  bash "$tmp/local-traffic.sh" "$tmp/game" "$scenario" "$count"
done
```

Po zmianach w kooperacji ponowiono zestawy Godot, Python i quest_lab. Powtórkę map27, order27 i continuity wykonano także po osobnym czystym imporcie. Wyniki dziesięciu sesji starszego protokołu, testu trwałości, migracji i podglądu scenes27 pochodzą z wcześniejszej serii etapu 27.

Dla przeniesienia zapisu użyto tests/upgrade.gd w dwóch izolowanych kopiach z jednym tymczasowym XDG_DATA_HOME, BBU_UPGRADE_QA=temporary oraz BBU_WAVE_QA=1. Najpierw seed na źródłach 26, potem check na 27. W obu komendach oczekiwana wersja project.godot to 20.0.0-alpha.1. Test nie symuluje podpisania ani aktualizacji Androida. Podgląd uruchomiono na lokalnym wirtualnym ekranie z parametrami --xr-mode off --rendering-method gl_compatibility --resolution 960x540 --audio-driver Dummy oraz tests/scenes27.gd i tests/map27.gd z katalogiem wyjściowym.

<details>
<summary>Zestawienie ostatnich zaliczonych prób offline i sesji lokalnych</summary>

```text
crossing OK Crossings 2810/2810
pairs27 OK Pairs27 990 pairs, failures 0
order27 OK Order27 400/400
scenes27 OK Scenes27 669/669
map27 OK Map27 85/85
motion_body OK Motion and body 74/74
games22 OK Games22 4811/4811
port22 OK Port22 536/536
decisions22 OK Decisions22 41/41
undertow22 OK Undertow22 253/253
night_wire OK Nightwire 1414/1414
vault OK Vault 22/22
metro OK Metro 2625/2625
rites OK Rites 389/389
pier OK Pier 66/66
harbor_xr OK Harbor XR 450/450
quay OK Quay 533/533
signal OK Signals 39/39
safety OK Safety 167/167
age_paths OK Age paths 2823/2823
playground OK Social 24/24
pocket OK Pocket 67/67
whisper OK Whisper 211/211
gorilla OK Gorilla 1197/1197
first_install OK First install 51/51
expansion OK Expansion 78/78
coast OK Coast 21603/21603
ultimate OK Ultimate 94/94
continuity OK Continuity 271/271
collection OK Collection 391/391
check OK BagaBoo Ultimate  59/59 checks passed
grapple OK Climbing 4 rates, failures 0
haunt OK 35 chambers, 16 behaviours, failures 0
routes OK Routes & profile 11971/11971
arcade OK Arcade 64/64
session OK Session 102/102
journey OK Journey 98/98
tide OK Six vehicles, garage, six contracts, failures 0
driving OK Driving 12648/12648
progression OK 200 wearable variants, cycles, milestones, shelter and endings • failures 0
editor OK Editor and 24 devices checked, failures 0
headset OK Headset input 27/27
discovery OK Discoveries 188/188
lights OK Lights 458/458
languages OK Languages 20765/20765
action_map OK Touch bindings 12/12
Upgrade ["seed", "20.0.0-alpha.1"] 3/3
Upgrade ["check", "20.0.0-alpha.1"] 8/8
languages OK
usb OK
safety OK
vault OK
vault_recovery OK
shelter OK
workshop OK
stream OK
social OK
blackout OK
coast OK
privacy OK
isolation OK
invites OK
port OK
raid OK
night OK
reconnect OK
tls OK
cup OK
network OK
quest/check OK
quest/preflight24 OK
2 vault_peer.gd
2 full scenes, 0 errors []
2 social_peer.gd
2 full scenes, 0 errors []
2 blackout_peer.gd
2 full scenes, 0 errors []
2 invite_peer.gd
2 full scenes, 0 errors []
2 city_peer.gd
2 full scenes, 0 errors []
2 cup_peer.gd
2 full scenes, 0 errors []
30 social_peer.gd
30 full scenes, 0 errors []
30 blackout_peer.gd
30 full scenes, 0 errors []
30 full_peer.gd
30 full scenes, 0 errors []
30 traffic.gd
30 full scenes, 0 errors []
```

</details>

<details>
<summary>Pliki zmienione względem bety, bez niniejszego raportu</summary>

```text
12	0	README.md
1	4	game/scripts/afterimage.gd
33	3	game/scripts/arcade.gd
12	3	game/scripts/bookmark.gd
716	0	game/scripts/crossing.gd
1	0	game/scripts/crossing.gd.uid
52	0	game/scripts/crossing_words.gd
1	0	game/scripts/crossing_words.gd.uid
53	8	game/scripts/director.gd
10	1	game/scripts/frequency.gd
1	1	game/scripts/grapple.gd
58	1	game/scripts/loft.gd
68	2	game/scripts/playground.gd
15	0	game/scripts/quay.gd
3	1	game/scripts/street.gd
8	0	game/scripts/tide.gd
30	0	game/scripts/undertow.gd
87	1	game/scripts/walk.gd
34	3	game/scripts/watch.gd
240	0	game/scripts/wrist_map.gd
1	0	game/scripts/wrist_map.gd.uid
18	2	integrations/quest/runtime/entry.gd
178	29	integrations/quest/runtime/field26.gd
6	2	integrations/quest/runtime/yard26.gd
2	2	tests/arcade_driver.gd
14	0	tests/continuity.gd
43	0	tests/crossing.gd
89	0	tests/crossing_driver.gd
11	2	tests/expansion.gd
1	0	tests/games22.gd
5	1	tests/harbor_xr.gd
14	2	tests/journey.gd
84	0	tests/map27.gd
20	1	tests/metro.gd
6	0	tests/night_wire.gd
67	0	tests/order27.gd
42	0	tests/pairs27.gd
8	0	tests/quay.gd
164	21	tests/quest/field26.gd
85	0	tests/scenes27.gd
30	0	tests/seal_driver.gd
1	1	tests/session.gd
10	1	tests/tide.gd
17	2	tests/ultimate.gd
3	0	tests/undertow22.gd
1	1	tools/validate_candidate.sh
```

</details>

### Pierwsza sesja na goglach po przygotowaniu prywatnej paczki

1. **Właściciel** — zachowaj dotychczasową betę i zapis. Skorzystaj z [instrukcji dla testerów](docs/QUEST_BETA_26_PL.md) w zakresie dostępu. Stare polecenie pobierania przypina wersję 26. Do próby 27 potrzebny jest odrębnie przygotowany build tej gałęzi na wszystkich urządzeniach. Zweryfikuj podpis i numer przed aktualizacją. Nie ma potrzeby kasować postępu.
2. **Każdy gracz** — sprawdź obszar gry i kontrolery. Po kalibracji wykonaj duet przy dzwonie. W Komfort ustaw język, tempo i zasięg. Rozpocznij Druty nad przepaścią. Przejdź środkiem kładki, odczytaj gesty radia, wyrównaj szale i zaczekaj na przejazd. Przy trudnym sięganiu użyj spustów. Nie trzeba chodzić po pokoju.
3. **Próba mapy** — wybierz Wyprawy → Undertow. Unieś lewy kontroler, przejdź do sąsiedniego pokoju, ponownie sprawdź mapę. Przy trzecim stroiku wykonaj lokalne zadanie przed A i wyborem kanału. W Porcie porównaj wskazania na piechotę i w pojeździe.
4. **Znajomi** — tylko uprawnieni dorośli. W Ekipa i głos → Pokaż moje Meta ID odczytaj własny numer przed logowaniem. Przekaż go właścicielowi prywatnie. Uprawnienie Meta i dopuszczenie do prywatnego testu Epic to oddzielne sprawy. Do zaproszeń używaj EOS ID. Po przyznaniu dostępu wybierz logowanie do multiplayera.
5. **Gospodarz** — zbierz 2–6 osób w jednym pokoju. Zacznij od Eksploracji. Wybierz planszę i trudność, zbierz głosy wszystkich, wybierz Start. Następnie Wspólna ucieczka. Zwiadowca sygnalizuje A, wykonawca używa A przy pokazanej dźwigni. Po zamianie ról kolej na szufladę, nacisk w parze i wyjście całej grupy. Przy bramie sprawdźcie, czy nikt nie został złapany. Jeśli tak, podejdź do tej osoby i użyj A. B wraca z grupą. Głos włączaj dobrowolnie.
6. **Przed szerszym testem** — sprawdź ponowne dołączenie, rozłączenie przewodnika, ukrywanie osób, wyciszanie, działanie po uśpieniu i czytelność gestów na siedząco. Na 3S zmierz czas klatki w pojeździe, z mapą i przy sześciu awatarach. Dla 72 Hz budżet to około 13,89 ms na klatkę. Zanotuj strefę, wersję, liczbę osób, moment spadku i P95/P99, bez identyfikatorów kont.
