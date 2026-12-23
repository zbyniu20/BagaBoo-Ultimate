# BagaBoo Ultimate 22 • Ostatni kurs

**Raport A–O • 23 grudnia 2026 • Godot 4.8 • Quest 3 i 3S**

Wersja do sprawdzania na komputerze. Koszt dodatkowy 0 €. Gra startuje po angielsku. Nie scalano zmian do `main`, nie uruchamiano GitHub Actions, płatnych usług ani wdrożenia produkcyjnego.

| Co identyfikuje wynik | Wartość |
|---|---|
| Gałąź | [feature/ultimate-22-last-run](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/feature/ultimate-22-last-run) |
| Baza 21 | [8d3d1d3](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/8d3d1d34e227f99adb9fd1015b0347ddc3fcb149) |
| Kod badany w ostatnim przebiegu | [17847a3](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/17847a30561b95e3422a51c95aa2e3c4d6b1b232) |
| Drzewo źródeł kodu | `5170ef3b319dc99c9057f9f8e5a630fadba8de31` |
| Quest Online | 22.0.0-alpha.1, kod 116, protokół 4. Oba końce wymagają tej samej wersji |
| Profil bazowy i diagnostyka | Zachowano oznaczenia solo 111 i Quest ID 112 potrzebne do porównania podpisów. Stary APK 111 nie zawiera nowej zawartości |
| Wynik | Źródła, testy, kadry z silnika, instrukcja i raport. Brak nowego podpisanego APK |

**Wynik końcowy.** Przeszło 40 zestawów Godota, 1000 przejść Undertow, 10 sesji z pełnymi klientami i 9 izolowanych pomiarów głosu. Wcześniejsza próba współbieżna przekroczyła progi w dwóch wariantach. Zakres A–O obejmuje także prototypy. W szczególności nie wdrożono podziału instrumentów między konta EOS, oddzielnego sieciowego rankingu ani pełnego podglądu chwytu. Próby na Quest i w prawdziwych usługach pozostają otwarte.

## Jak wypróbować aktualizację

1. Na stacji wybierz **Expeditions → Last Run**. Policz nuty w podpowiedzi. Wybierz pasujący kanał. Rozdział I jest dostępny bez odblokowywania miasta.
2. Po samodzielnym odblokowaniu Portu wróć do **Last Run** albo użyj telefonu. X na lewym kontrolerze, wciśnięcie prawej gałki lub P na komputerze otwiera telefon. Gałka albo strzałki zmieniają wybór. A lub Enter zatwierdza, B lub Esc cofa.
3. **Inbox** przechowuje osiem wiadomości. Wybranie pozycji oznacza ją jako przeczytaną. **Contacts** pozwala przypiąć miejsce rozmówcy. Ostatnie pięć połączeń pozostaje lokalnie. To kontakty fabularne bez dostępu do książki adresowej.
4. W **Case log** sprawdź stan spraw i ostatni trop. Dokładniejsze prowadzenie jest osobną opcją. **Signal scanner** wyłącza spontaniczne sygnały. W parze można na sześć sekund udostępnić wyłącznie kategorię wskazówki. Nadajnik nie przekazuje kodu, celu GPS ani postępów. Udostępnianie jest wyłączone w trakcie koordynowania wspólnej sprawy.
5. W **Last Run** pierwsza pozycja ustawia trasę, a wiersz z nutą zmienia kanał. Przy sygnale wysiądź, zatrzymaj się i naciśnij A lub spację. Rozdział II ma dwa przystanki. W III wybierasz los sygnału. Finał zapisuje zmianę w mieście i 120 monet. Warianty końcowe sprawdzano na odrębnych profilach. [Obsługa duetu i prywatnego klienta](QUEST_PRIVATE_SETUP_PL.md).
6. W **Hideout** przywołaj już posiadany pojazd na miejsce postojowe. Własny biznes otwiera dostawę. Odbierz przesyłkę przy kryjówce i zanieś do klienta. Na Targu Nocnym wejdź do hali i znajdź drogę na dach.
7. W **Undertow** dotrzyj do instrumentu, otwórz go przyciskiem A lub spacją, obróć wybór w lewo albo prawo i zatwierdź. Po trzech zadaniach odszukaj wejście. Wariant z wolniejszym ruchem zmniejsza tempo pogoni. Pauza pozwala wrócić na stację lub opuścić wnętrze.
8. W **Monster lab** dobierz ciało, ruch, zmysł, atak i słabość. Limit wynosi 8 punktów. Przełączaj trzy zapisy i wypróbuj krótki trening. Dwa ostatnie wiersze przywracają warianty sprzed pierwszej edycji.
9. W **Arcade → Frequency keeper** w rundzie solo zaczniesz jako łowca. Po rundzie nastąpi zmiana stron. W **Build together** otwórz pauzę i wybierz **Test track**. W garażu przez **Radio and racing → Three races** rozpoczniesz trzy przejazdy z rzędu.

![Skrzynka Nightwire, droga do szpitala, wejście i wnętrze hali](alpha22/nightwire.jpg)

## Stan etapów

„Sprawdzone” poniżej oznacza wyłącznie opisany test komputerowy. Przy prototypach podano ograniczenie albo część wymagającą dalszej pracy.

| Etap | Zmiana | Dowód i granica weryfikacji |
|---|---|---|
| A | Odtworzenie przejazdu bez zatrzymania i rozjazdu stanu drugiego gracza. Osobne dane sprzed Nightwire, z kompletem 45 znalezisk oraz nowy profil | Macierz 16/40 przed poprawką. Anonimowe zapisy syntetyczne. Bez prywatnych danych i zapisów z gogli |
| B | Wspólny numer przejazdu, zatwierdzenie punktu przez prowadzącego, ponawianie potwierdzenia, komunikaty postoju, oczekiwania i wygaśnięcia, restart po mecie | 40/40 po poprawce. Dwie ukończone trasy, 8 zdarzeń na 8 punktów. Relay nie wypłaca pieniędzy. Przetestowano spóźnienia, przerwę, duplikaty i zmianę kolejności |
| C | Menu telefonu zachowuje grupę. Pauza zatrzymuje zaliczanie postoju. Zniknięcie partnera wyłącza współpracę przy sprawie. Trzecie wygaśnięcie zaproszenia przestało blokować kolejną próbę | 2, 4, 8, 16, 30 uczestników, pięć cykli po 10 s, maksymalnie trzy otwarte oferty, jedna w skrzynce. Wyciszenie zrywa ofertę. Pozostawiono ochronę po kolejnych odmowach. Nazwa BoyIsGamer nie nadaje uprawnień. Realna tożsamość pozostaje do sprawdzenia |
| D | Obsługa telefonu, tras, sprawy, projektu potwora i instrumentów trafiła do osobnych skryptów. Zakup, wypłata, znalezisko i wyjście z wyprawy zapisują powiązane dane razem. Pauza udostępnia ponowienie zapisu | Odrzucony zapis pliku tymczasowego, odzyskanie kopii po uszkodzeniu, brak podwójnego pobrania i wypłaty, osobne profile. Stara kolekcja 238/238, Nightwire 45, Undertow 10. Po wycofaniu zakupu ponów czynność. Trwale uszkodzonej jedynej kopii gra celowo nie nadpisuje |
| E | Pięć nowych stron Nightwire, plan ulic, woda, kładka, wejścia i ślad trasy. Wskazanie w świecie prowadzi do kolejnego odcinka | 71 celów z kryjówki × pieszo lub autem × dwa stany wody. Sprawdzone próbki każdego odcinka. Mapa jest schematyczna, odległość w podglądzie pozostaje linią prostą |
| F | 45 starych ID, zmienione rozmieszczenie, 9 zachowań przy echach, tablica na stacji, wskazówka po pomyłce. Zasięg na ulicach 16–22 m i do 30 m nad wodą. Odstępy 0,5 s, 25 s i 60 s | Krawędź promienia, ściana, wysokość, priorytet listów, wyciszenie, jednokrotna wskazówka i odbiór. Punkty są na ulicach. Widoczność jest liczona na siatce, bez dokładnego rzutu promienia przez wszystkie dekoracje |
| G | Szpital, stadion i akwarium otrzymały odmienne reguły instrumentów i reakcji zagrożenia | Wspólny mechanizm wyboru trzech pozycji. Prototypy. Sprawdzono dwie różne drogi powrotne. Mogą mieć wspólny fragment wejściowy |
| H | Siedem kolejnych mechanik, inne zasięgi nasłuchu, kierunkowy sygnał tekstowy, bezpieczniejszy powrót po trafieniu | 100 układów na każde z 10 miejsc. 1000 przejść po korytarzach z użyciem wejścia ruchu, wyboru i akcji. Bot zna regułę odpowiedzi. Wynik nie mierzy czytelności zagadki dla człowieka |
| I | Wspólne laboratorium na stacji i w telefonie. Trzy projekty, koszt, obrona przez ruch, spojrzenie lub bezruch, trening bez nagrody | Przejrzano 243 kombinacje, sprawdzono kontrę dla legalnych zestawów, nieprawidłowe dane, stare warianty i zmianę zapisów. Balans wymaga ludzkiego gracza |
| J | Stary Port z przejściem nad wodą, hala z rampą i dachem na Targu Nocnym. Cztery bramy z własną sylwetką. Ruch, GPS i patrol korzystają ze wspólnej części danych o przejściu | 21 603/21 603 kontroli wybrzeża, trasa na dach i powrót. Fasady są znakami nad bramami. Kładka pełni funkcję przejścia serwisowego. Brak osobnego tunelu i pełnej przebudowy obu dzielnic |
| K | Pogoda zmienia zasięg patrolu. Świadek reaguje przy utracie kontaktu. Przebranie i ukrycie dają dwie metody ucieczki. Kryjówka, gablota, parking, dostawy | Test zakupu i dywidendy, pojedynczej wypłaty dostawy, ponownego wezwania auta, wejścia i wyjścia. Firmy mają własne cele oraz wypłaty i wspólny przebieg odbioru. Czas pościgu w deszczu wymaga oceny na żywo |
| L | Trzy rozdziały, dwa finały, widoczną figurę wieloryba lub światło nad targiem. Kierowca i operator przekazują kanał i potwierdzenie bez głosu | Oba finały solo i w dwóch procesach Godota po UDP na pętli lokalnej. Każdy klient ma osobny zapis i odblokowanie. W teście pozycji użyto ustawionych przystanków. Tożsamość i lobby są symulowane |
| M | Strażnik z botem i rotacją, lokalny test toru, trzy wyścigi i zapis śladu co 0,2 s | Bot pokonał trasę, role się zmieniły. Ściana odcięła start próby, poprawny tor pozwolił ukończyć przejazd. Duch porusza wyłącznie modelem. W grupie strażnik korzysta z istniejących reguł Substation 13. Brak osobnego sieciowego rankingu i współdzielonego testu budowy |
| N | Skróty opisowe pierwszych trzech sekcji, klik prawej gałki, większy tekst telefonu, światło na dłoni przy interakcji. Katalog ośmiu języków | EN, PL, DE, ES, FR, NL, IT i PT. Testy granic tekstu oraz startu i ponownego uruchomienia. Część wcześniejszych tekstów fabuły i etykiet Nightwire pozostaje angielska. Zmiana koloru dłoni sygnalizuje dostępność interakcji. Brak pełnego modelu przyszłego chwytu |
| O | Testy całej wersji, oddzielne zestawy zasobów, kadry, kontrola danych i instrukcja prywatna | Szczegóły poniżej. Zestawu zasobów nie da się zainstalować jako APK |

![Stacja, projekt potwora i dwa widoki Mercy Hospital](alpha22/undertow.jpg)

## Dziesięć miejsc Undertow

| Miejsce | Co się zmienia | Zakres prototypu |
|---|---|---|
| Terminal Zero | Porównanie dwóch godzin i wybór bagażu, ruch znacznika po taśmie | Brak fizycznego przewozu bagażu przez zamkniętą bramę |
| Floodlight Stadium | Sektor nadaje echo po 1,5 s. Zmiana kanału przesuwa cel pogoni | Puls jest także widoczny na instrumencie |
| Mercy Hospital | Przełączenie światła na obwód pulsu, chwilowe zatrzymanie przeciwnika, zmiana nasłuchu | Pomyłka zwraca uwagę przeciwnika |
| Afterhours Mall | Pominięcie zamykanej rolety. Można zamknąć tylko skrót z inną drogą do celu | Jeśli bezpieczny skrót nie istnieje, przejście pozostaje otwarte |
| The Dry Aquarium | Przelewanie jednostki wody, ruch wskaźników zbiorników, zmiana nasłuchu i skrótu | Wybór zbiornika daje różne stany wody |
| Dead Letter Office | Zgodność pieczęci i decyzja o adresacie | Wybór wraca do wiadomości w telefonie |
| Kiln Nine | Szybki, głośny obieg albo chłodzenie w bezruchu po rozruchu | Wysoka temperatura zmienia wykrywanie |
| The Sunken Choir | Sekwencja trzech nut, sygnał wizualny, dźwięk i opcjonalny chwyt drugą ręką | Gracz może wykonać całość sam. Nie ma podziału instrumentu między dwa konta EOS |
| The Wax Ferry | Wskaż zmienioną pozę jednego z trzech modeli | Rozpoznawanie kształtu bez polegania na kolorze. Brak pełnego cyklu obrotów reflektora |
| Last Transmission | Składanie kanału i wybór końcowej audycji | Dwa warianty powrotnej wiadomości. Pamiętane są ukończenia obu wersji |


## Błędy, nieudane próby i powtórki

| Próba | Obserwacja | Działanie i ponowna próba |
|---|---|---|
| Night Relay | Przed naprawą 16 z 40 wyników zgodnych z regułą. Przejazd przez okrąg mógł wystarczyć do zaliczenia. Drugi gracz mógł utracić postęp po odjeździe | Zatwierdzenie przez prowadzącego, prędkość obu osób poniżej 0,5 m/s, promień 5 m, co najmniej 1000 ms potwierdzonego postoju. Odstęp próbek powyżej 240 ms przerywa pomiar. Macierz 2 częstotliwości × 5 prędkości × 4 opóźnienia dała 40/40 |
| Restart trasy | W pierwszym rozszerzonym teście klient nie dostawał pakietu rozpoczęcia drugiego przejazdu | Poprawiono przekazywanie próbek startu w teście. Potwierdzenie punktu nadal dociera z opóźnieniem. Oba przejazdy po cztery zaliczenia |
| Zaproszenia | Trzeci timeout aktywował dodatkowe oczekiwanie po stronie lokalnego serwera | Zerowanie licznika po trzecim wygaśnięciu. Po 10 s można ponowić zaproszenie. Nie zmieniano blokowania graczy ani wymogów ukrytego poziomu |
| Zapis | Błąd otwarcia pliku tymczasowego mógł zostawić zmienione saldo w pamięci | Przy nowej operacji przywracane są poprzednie dane oraz stan portfela. W testach zablokowano ścieżkę pliku tymczasowego katalogiem. To symulacja odmowy zapisu, bez fizycznego zapełniania pamięci |
| Kładka | Pierwsza wersja blokowała 24 kombinacje skrzyżowania i pojazdu. Wynik 21 579/21 603 | Ograniczenie ruchu pomiędzy skrzyżowaniami. Po poprawce 21 603/21 603 |
| Instrumenty | Pierwsze uruchomienie zatrzymał błąd wnioskowania typu zmiennej. W krótkiej próbie pojawiło się ostrzeżenie o zasobach przy wyjściu | Poprawiono typ i dano silnikowi czas na zwolnienie kończących się obiektów audio po zamknięciu sceny. Wyników z błędami nie zaliczono |
| Pełne przejścia | 989/1000. Jedna seria trafień na stadionie i 10 przerwanych prób obsługi chłodzenia w Kiln Nine | Dwusekundowa ochrona po otwarciu instrumentu i ograniczenie cofania etapu po wielu trafieniach. Powtórka 1000/1000 |
| Dwie drogi | Pierwsza kontrola grafu znalazła dwie różne drogi tylko w 824/1000 rozkładów. Last Transmission miało 0/100 | Rozszerzenie środkowej części planu, sprawdzenie ostatniego celu i blokada zamknięcia skrótu, który zlikwidowałby drugą drogę. Po poprawce 100/100 dla każdego miejsca. Niezależny test tymczasowo usuwa każdą krawędź pierwszej drogi. Test przejścia ponownie sprawdza graf po ostatniej zagadce |
| Duet | Przy pierwszym starcie skrypt drugiego procesu odczytywał argument spoza listy i test się przedawnił | Poprawiono indeks argumentu testowego. Po dwie zgodne odpowiedzi dla obu zakończeń. Wysyłka pomija co piąty takt i dodaje duplikaty co trzeci |
| Grafika | Lokalny serwer X nie otworzył gniazd uniksowych. W pierwszych kadrach szyld szpitala kolidował z HUD | Użyto uwierzytelnionego lokalnego wyświetlacza w środowisku z interfejsem pętli zwrotnej. Zmniejszono i obniżono napis. 9 kadrów w 1152 × 864, 8 umieszczono w dwóch zestawieniach. Renderer zgodności OpenGL, Mesa llvmpipe. Sterownik nie obsługuje zmiany V-Sync |
| Archiwum SDK | Dotychczasowy etap odrzucał AAR zawierające natywne biblioteki | Weryfikacja zgodności kopii ARM64 oraz osobna kopia robocza bez duplikatów. Testy na sztucznych archiwach obejmują rozbieżność plików i niedozwoloną dodatkową bibliotekę. Oryginał pozostaje bez zmian |
| Konfiguracja | Kontrola pliku ID w nadrzędnym katalogu Git odmówiła odczytu. Próba z katalogu prywatnego zakończyła się prawidłowo | Kontrola pięciu wartości względem transkrypcji nie łączy się z portalami. Nie zmieniono odcisków ani warunków kontroli |

## Jak odtworzyć próby

Pracuj na podanym wyżej commicie w środowisku testowym. Wymagane są Godot 4.8, Python 3.11 lub nowszy z zależnościami serwera, kompilator C++17 i OpenSSL. Korzystaj z nowych danych użytkownika. Nie uruchamiaj prób w katalogu prywatnego APK.

```bash
set -euo pipefail
umask 077
qa="$(mktemp -d)"
export XDG_DATA_HOME="$qa/data"
cp -a game "$qa/game"
godot --headless --path "$qa/game" --xr-mode off --script "$PWD/tools/mix.gd"
godot --headless --path "$qa/game" --xr-mode off --import
for suite in $(sed -n 's/^for test in \(games22.*\); do/\1/p' tools/validate_candidate.sh)
do
    godot --headless --path "$qa/game" --xr-mode off --script "$PWD/tests/$suite.gd" 2>&1 | tee "$qa/$suite.log"
    if grep -Eq 'SCRIPT ERROR|^ERROR:|^FAIL |leaked at exit' "$qa/$suite.log"
    then exit 1
    fi
done
godot --headless --path "$qa/game" --xr-mode off --script "$PWD/tests/endurance.gd" -- 120
python3 tests/languages.py
python3 tests/usb.py
for suite in $(sed -n 's/^for test in \(safety.*\); do/\1/p' tools/validate_candidate.sh)
do
    python3 "tests/$suite.py"
done
python3 tests/quest/check.py -v
bash tools/quest_lab.sh safety first_install harbor_xr languages night_wire games22 port22
bash tools/quest_packs.sh
```

Dla pomiaru głosu zakończ importy i pozostałe próby obciążeniowe. Wykonaj trzy pełne przebiegi. Warianty 0, 4 i 30 nadawców uruchamiają się kolejno w każdym przebiegu.

```bash
for run in 1 2 3
do
    python3 tests/voice_load.py --seconds 60 | tee "$qa/voice-$run.log"
done
```

Pełne sceny uruchamiano z zaimportowanej kopii źródeł. Użyto tymczasowej wersji skryptu `tools/quest_traffic.sh` obsługującej katalog źródłowy zamiast wymagania `project.binary` z APK. W repozytorium pozostawiono kontrolę podpisanego kandydata. Poniższe polecenia służą do powtórki na źródłach w Linux z prywatnym, niemym wyjściem PulseAudio.

```bash
sed 's@^test -s .*project.binary.*@test -s "$STATION_QA_ASSETS/project.godot"@' tools/quest_traffic.sh > "$qa/test-source.sh"
for scene in traffic full_peer social_peer blackout_peer
do
    bash "$qa/test-source.sh" "$qa/game" "$scene.gd" 30
done
for scene in vault_peer social_peer blackout_peer invite_peer city_peer cup_peer
do
    bash "$qa/test-source.sh" "$qa/game" "$scene.gd" 2
done
```

Kadry z rzeczywistego renderera na komputerze uzyskasz z aktywnym wyświetlaczem graficznym. Wykorzystano testowy profil i kontrolowane pozycje kamery. Skrypt nie używa danych kont i nie powinien być uruchamiany na zapisach gracza.

```bash
mkdir "$qa/frames"
godot --path "$qa/game" --xr-mode off --audio-driver Dummy --rendering-method gl_compatibility \
    --resolution 1152x864 --script "$PWD/tools/frames22.gd" -- "$qa/frames"
```

## Pełna regresja kodu 17847a3

Testowano w Linux na procesorze, bez fizycznych gogli, kont testerów i ruchu do usług producentów. Użyto tymczasowych profili. Wersja Godota to `4.8.stable.official.6b1d9928d`. Wyniki dotyczą kodu gry oraz izolowanych środowisk testowych.

| Zestaw | Wynik |
|---|---|
| Źródła solo | 40/40 zestawów Godota oraz osobna próba ciągła |
| Próba ciągła | 1240 pętli w 120,068 s. Zmiana licznika pamięci o 298 886 bajtów |
| Serwer i narzędzia | 19/19 skryptów serwera, osobno kontrola tłumaczeń i symulacja instalatora USB. Komunikat testu USB o instalacji pochodzi z atrapy |
| Sceny wieloprocesowe | 10/10 przebiegów, łącznie 132 uruchomienia klientów. Cztery grupy po 30 oraz sześć par. Zero błędów w tych przebiegach |
| Próby klienta prywatnego | 520/520 sprawdzeń A/B, 40/40 prób postoju, 8/8 zaliczeń oraz 4 zgodne stany końcowe dwóch klientów. Stan diagnostyki 20/20. Testy C++ obsługi ID i cyklu głosu działają na atrapach |
| Domyślny język | Dla języków systemu PL i DE osobno. Solo 8/8, diagnostyka 9/9 i online 10/10 dla każdego języka systemu. Testowano ponowne wczytanie wyboru |
| Przygotowanie SDK | 8/8 testów syntetycznych. Sprawdzenie uprawnień, polityki, lokalnego wpisywania sekretu, archiwum, plików i manifestu |
| Zasoby Godota | Meta Quest 168 wpisów · Quest ID 172 wpisów · Quest Online 180 wpisów. Sprawdzono strukturę oraz integralność ZIP i rozdzielenie profili. Zestawy testowe usunięto po kontroli |
| Prywatność publikacji | Przed dokumentacją sprawdzono 47 ścieżek w siedmiu commitach, w tym obrazy. Zweryfikowano brak pięciu pełnych ID, kluczy prywatnych, skonfigurowanych sekretów, paczek SDK i kluczy podpisu. Osobno sprawdzono dokumentację |

### Wyniki zestawów Godota

Liczby podają lokalne asercje danego testu. Różne zestawy mogą badać te same działania, więc nie sumowano ich do jednej liczby funkcji.

| Skrypt w `tests` | Wynik z procesu |
|---|---|
| `games22.gd` | Games22 4796/4796 |
| `port22.gd` | Port22 536/536 |
| `decisions22.gd` | Decisions22 41/41 |
| `undertow22.gd` | Undertow22 253/253 |
| `night_wire.gd` | Nightwire 1393/1393 |
| `vault.gd` | Vault 22/22 |
| `metro.gd` | Metro 2607/2607 |
| `rites.gd` | Rites 389/389 |
| `pier.gd` | Pier 66/66 |
| `harbor_xr.gd` | Harbor XR 342/342 |
| `quay.gd` | Quay 530/530 |
| `signal.gd` | Signals 39/39 |
| `safety.gd` | Safety 167/167 |
| `age_paths.gd` | Age paths 2823/2823 |
| `playground.gd` | Social 24/24 |
| `pocket.gd` | Pocket 67/67 |
| `whisper.gd` | Whisper 211/211 |
| `gorilla.gd` | Gorilla 1197/1197 |
| `first_install.gd` | First install 51/51 |
| `expansion.gd` | Expansion 78/78 |
| `coast.gd` | Coast 21603/21603 |
| `ultimate.gd` | Ultimate 88/88 |
| `continuity.gd` | Continuity 270/270 |
| `collection.gd` | Collection 391/391 |
| `check.gd` | BagaBoo Ultimate  59/59 checks passed |
| `grapple.gd` | Climbing 4 rates, failures 0 |
| `haunt.gd` | 35 chambers, 16 behaviours, failures 0 |
| `routes.gd` | Routes & profile 11971/11971 |
| `arcade.gd` | Arcade 64/64 |
| `session.gd` | Session 102/102 |
| `journey.gd` | Journey 98/98 |
| `tide.gd` | Six vehicles, garage, six contracts, failures 0 |
| `driving.gd` | Driving 12648/12648 |
| `progression.gd` | 200 wearable variants, cycles, milestones, shelter and endings • failures 0 |
| `editor.gd` | Editor and 24 devices checked, failures 0 |
| `headset.gd` | Headset input 27/27 |
| `discovery.gd` | Discoveries 188/188 |
| `lights.gd` | Lights 458/458 |
| `languages.gd` | Languages 20689/20689 |
| `action_map.gd` | Touch bindings 12/12 |

### Serwer lokalny, głos i symulacja EOS

Pełne sceny uruchomiono w procesach Godota z prywatnym, niemym wyjściem audio. Dla 30 klientów badano ruch w Porcie, pełną sesję, aktywności grupowe i Substation 13. Pary sprawdzały skarbiec, aktywności, Substation 13, zaproszenia, miasto i puchar. Osobna próba sieciowa odrzuciła klienta 31. Testy z 2, 4, 8, 16 i 30 uczestnikami obejmują model sesji, zaproszenia i symulację pakietów. Nie są to pokoje w Epic.

W próbach głosu lokalny serwer WSS i 30 klientów pracują na jednym komputerze. Strumienie są syntetyczne. Odbiorca słyszy maksymalnie czterech wybranych nadawców. Każdy wariant trwa 60 sekund. Wymogi to minimum 9 aktualizacji na sekundę u najwolniejszego klienta, p95 odstępów najwyżej 150 ms oraz minimum 95% oczekiwanych ramek audio. P95 to 95. percentyl połączonych odstępów między aktualizacjami stanu. Wynik nie określa FPS gogli ani opóźnienia mowy.

| Próba | Nadawcy | Min. Hz | p95 ms | p99 ms | Ramki odebrane / oczekiwane | Odsetek | Ocena |
|---|---:|---:|---:|---:|---:|---:|---|
| Izolowana 1 | 0 | 9.95 | 123.0 | 230.0 | 0 / 0 | — | OK |
| Izolowana 1 | 4 | 9.96 | 110.4 | 151.2 | 172840 / 174000 | 99.33% | OK |
| Izolowana 1 | 30 | 10.01 | 115.7 | 139.1 | 179880 / 180000 | 99.93% | OK |
| Izolowana 2 | 0 | 10.00 | 113.6 | 154.5 | 0 / 0 | — | OK |
| Izolowana 2 | 4 | 10.00 | 111.0 | 128.2 | 173884 / 174000 | 99.93% | OK |
| Izolowana 2 | 30 | 9.99 | 115.7 | 137.7 | 179400 / 180000 | 99.67% | OK |
| Izolowana 3 | 0 | 10.00 | 111.7 | 130.1 | 0 / 0 | — | OK |
| Izolowana 3 | 4 | 9.99 | 110.1 | 135.1 | 173768 / 174000 | 99.87% | OK |
| Izolowana 3 | 30 | 9.99 | 115.1 | 150.2 | 179400 / 180000 | 99.67% | OK |
| Współbieżna • a102bc4 | 0 | 9.58 | 165.1 | 404.1 | 0 / 0 | — | Poza progiem |
| Współbieżna • a102bc4 | 4 | 9.83 | 146.5 | 279.9 | 166286 / 174000 | 95.57% | OK |
| Współbieżna • a102bc4 | 30 | 9.83 | 157.7 | 352.7 | 169775 / 180000 | 94.32% | Poza progiem |
| Współbieżna • 17847a3 | 0 | 9.96 | 126.2 | 223.0 | 0 / 0 | — | OK |
| Współbieżna • 17847a3 | 4 | 9.83 | 129.9 | 340.6 | 165503 / 174000 | 95.12% | OK |
| Współbieżna • 17847a3 | 30 | 10.00 | 121.7 | 150.5 | 179280 / 180000 | 99.60% | OK |

Wcześniejsza seria kontrolna przy pracy bez innych ciężkich zadań również przeszła dziewięć wariantów. Trzy wiersze współbieżne z a102bc4 obejmują dodatkowe obciążenie m.in. przez równoczesne uruchamianie klientów testów sieciowych. Przy 0 nadawców p95 przekroczyło próg, a przy 30 przekroczono p95 i utracono zbyt dużo ramek. Druga próba współbieżna z 17847a3 zaczęła się później w cyklu testów, podczas pracy nad pakietami i wykonywania regresji. To inne obciążenie. Odróżniamy je od pomiarów izolowanych. Nie obniżono wymagań. Przed zwiększeniem grupy należy niezależnie zmierzyć kolejki audio i odstępy wysyłania stanu przy obciążeniu procesora.

## Warunki przed APK i próbą na goglach

| Obszar | Status i dalsza próba |
|---|---|
| Konfiguracja właściciela | [Instrukcja dla Chromebooka](QUEST_PRIVATE_SETUP_PL.md). Porównać pięć ID z aktualnymi panelami. Użyć wyłącznie BagaBooQuestTest Private w sandboxie Live. Nie używać produkcyjnego wdrożenia. Sprawdzić politykę i dwa dozwolone dorosłe konta |
| Narzędzia lokalne | Ten warsztat nie ma podłączonego zewnętrznego SDK właściciela. Próba kontrolna z pustym SDK zatrzymała diagnostykę na `OVR_Platform.h`, a warianty online i voice na `eos_sdk.h`. Nie świadczy to o stanie plików na Chromebooku. Nadal potrzebne są właściwe SDK, szablony Android, narzędzia i zgodny podpis |
| Sekrety | Sekret testowego klienta EOS wpisuje się lokalnie w terminalu po przeglądzie. Nie publikować binarki ani katalogu roboczego. Meta App Secret nie jest potrzebny w grze |
| Pierwszy Quest | Obraz w obu oczach, wielkość tekstu, wibracje, ruch dłoni, tracking po zdjęciu i założeniu gogli, komfort rampy, temperatura i stabilność klatek po dłuższej sesji |
| Dwa Questy | Tożsamość Meta i EOS, realne zaproszenia, blokowanie, zgoda na mikrofon, brak samoczynnego wznowienia nadawania, cztery postoje i restart, Last Run z rozłączeniem operatora oraz powrót do solo |
| Większe grupy | Prywatny klient działa w modelu pary. Laboratorium na 30 osobach nie potwierdza gotowości grupy 30 w EOS. Brak produkcyjnego odbiorcy zgłoszeń. Zachowano wyciszenie i widoczny brak usługi |

## Historia prac

- [A–C • wspólny przejazd, format pakietu i archiwum](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/2e9f939f2a723aba054ca84257e85ca56dda84cf)
- [D–F i J–L • zapis, telefon, miasto i przygoda](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/a924bd6b28ca9074a29a281ab4bc2dba6b983df7)
- [G–I • lokacje i edytor](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/9431fbfb2a6895297ef75b2945ca40968b2f399e)
- [C i M–O • zaproszenia, role, tory, wyścigi i kontrola](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/e867f391088bb6f6691c6091691db75227a83590)
- [Hala, instrumenty, tropy i dwa procesy gry](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/a102bc4a42283e158adbf70be754eede0356cc8b)
- [Kadry z poprzedzającego poprawkę stanu a102bc4](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/36d2e2ddf72252e7da1346d39b94fc19cff13b17)
- [Dwie drogi powrotne, testy fabuły i pościgu](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/17847a30561b95e3422a51c95aa2e3c4d6b1b232)
