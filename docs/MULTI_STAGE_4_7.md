# BagaBoo Ultimate 7.0.0-alpha.1 · raport z etapów 4.0–7.0

23 grudnia 2026 · Android 108 · Godot 4.8 stable · cel Quest 3 i Quest 3S

**Werdykt dla właściciela gry** — gotowy prywatny pakiet do pierwszej próby na goglach. To wciąż zaawansowana alfa. Proponuję zacząć od ruchu w prologu i budowy solo, następnie sprawdzić w dwie osoby widoczność rąk, dźwięk i zmianę ról. Publiczne lobby i całodobowy świat pozostają poza tym wydaniem.

[Instrukcja USB](QUEST_USB.md) · [Podstawy gry](../README.md) · [Zatwierdzony model B](AVATAR_B.md) · [Baza prac](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/192ebe6ee29e41efa2f7e9884225c9c57a596ba1)

![Od lewej u góry motocykl i ślizgacz, duch w galerii, otwarte przejście, piłka z graczami](alpha7/quest7.jpg)

Cztery ujęcia wykonano z zasobów APK w silniku na komputerze. Skrypt [postcards_7.gd](../tests/postcards_7.gd) ustawia kamerę, ukrywa interfejs i rozstawia aktorów do zdjęć. Wygenerowano także piąte ujęcie budowy. Obrazy służą ocenie geometrii oraz kolorów. Widok w goglach i osiągi urządzenia wymagają osobnego sprawdzenia.

## Zakres i ocena postępu

Punktem wyjścia była gałąź z nastroszonym futrem wariantu B po wydaniu 107. Goryl wchodzi do APK 108. Prace są na osobnej gałęzi `feature/bagaboo-multi-stage-7-0`. Zmian nie scalono z `main`. Eksport, podpisanie, testy i zdjęcia wykonano lokalnie. Koszt dodatkowych narzędzi i usług w tej sesji wyniósł 0 €. Nie uruchomiono usług rozliczanych według użycia.

| Etap i kod | Co można sprawdzić | Szacunkowe ukończenie całej gry |
| --- | --- | --- |
| Po 3.1 | Wersja bazowa i goryl B w projekcie | 82% |
| [4.0](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/157e4460c822b4ab543b1ec780a48bd631f34649) | Prywatny pokój i transport głosu. Integracje zewnętrzne otwarte | 83% |
| [5.0](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/8fb94c892dd422023cc2118b8bec424e13e73a56) | Telefon, galerie, sygnały SOS, pogoda i garaż | 86% |
| [6.0](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/607cc83e36ac719fa2ef05c9306f58054f858596) | Dodatkowe przejścia, zjawy i reakcje łowcy | 88% |
| [7.0](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/744eecf0aa3b0db1ab4e179030e57159aec598dd) | Pięć aktywności, gesty, poprawione audio i podpisany pakiet | 90% |

Procenty są oceną projektową względem poprzednich 82%. Uwzględniają dostępność rozgrywki, instalatora i prób integracyjnych. Nie wynikają z liczby zaliczonych asercji. Brak pomiarów sprzętowych i nieukończona infrastruktura mogą znacząco zmienić tę ocenę. Numer 7.0 identyfikuje zakres iteracji.

## 4.0 · prywatny pokój, połączenie i głos

- [Serwer](../server/station.py) i [klient](../game/scripts/room.gd) negocjują rozszerzenie strumienia. Zachowano podstawowy protokół 3 i odbiór wcześniejszych ramek. Nowe tryby wymagają zgodnego serwera 108.
- Widoki stanu są grupowane według strefy, trasy i danych prywatnych. Długie wiadomości mogą używać kompresji Z4. Odbiorca ogranicza deklarowany rozmiar do 65 535 bajtów. W jednym powtarzalnym przykładzie z 30 graczami wiadomość zajęła 357 zamiast 2938 bajtów. To pojedynczy przykład danych stanu.
- V4 grupuje do czterech pobliskich mówców w zasięgu 14 jednostek, z uwzględnieniem wyciszenia, prywatnej trasy i strefy. Numer kolejny umożliwia wykrycie luk i odrzucenie duplikatów. Głos to mono PCM 12 kHz w porcjach po 40 ms. Mikrofon jest domyślnie wyłączony.
- Po wykryciu strat przy nierównych odstępach między pakietami serwer otrzymał kolejkę do trzech porcji na osobę. Odrzuca dane starsze niż 120 ms, ogranicza średnią do 25 porcji na sekundę i czyści kolejkę przy zmianie trasy lub włączeniu ciszy. Zablokowany odbiorca nie zatrzymuje innych. [Test strumienia](../tests/stream.py) sprawdza kolejność, limit, wyciszenia, zmianę strefy i odbiorcę poprzedniego formatu.
- Weryfikacja obejmuje prywatny serwer uruchamiany przez gospodarza, lokalny tunel USB i WSS z tymczasowym certyfikatem na pętli zwrotnej. Zakończenie procesu serwera przerywa pokój. Dotychczasowy mechanizm wznowienia profilu i lokalna baza pozostają dostępne. Jedynym administratorem po parowaniu jest BoyIsGamer.

**Otwarte w 4.0.** Brak biblioteki Android i konfiguracji testowej Epic w projekcie na czas wydania. Nie podłączono EOS, Vivox ani synchronizacji z Cloudflare. Nie działają jeszcze wyszukiwanie publicznych pokojów, migracja gospodarza między goglami ani automatyczne odtwarzanie świata w chmurze. Nie wykorzystano kont właściciela i nie publikowano poświadczeń. Do próby przez internet potrzeba osiągalnego hosta WSS z zaufanym certyfikatem lub przygotowanej integracji. Nie sprawdzono dwóch operatorów, Galaxy S21 Ultra jako hosta ani dostępności 24/7.

## 5.0 · port

1. **Telefon** w menu pauzy miasta obsługuje aparat, patrol SOS i wskazanie garażu albo pozostawionego pojazdu. Aktywność ustępuje transportowi ładunku, pracy lub jeździe pasażera. [Logika telefonu](../game/scripts/pocket.gd)
2. **Galerie**. W dziewięciu istniejących dzielnicach dodano po jednym wnętrzu z duchem obok dotychczasowych dziewięciu latarni. Razem jest 18 punktów z wejściem pieszym. Galerie wykorzystują wspólny plan i różne dekoracje. W aparacie należy utrzymać ducha w centrum widoku przez 0,7 s. Album zapisuje identyfikatory dziewięciu odkryć. Nie korzysta z kamer otoczenia.
3. **Patrol** wybiera sygnał na drodze oddalonej o około 48 m od pobliskiego skrzyżowania. Okno trwa 36 s. Zatrzymanie na sekundę zalicza zgłoszenie. Następny cel losuje się po sukcesie lub po upływie czasu. Trzy rodzaje sygnałów korzystają z tej samej mechaniki.
4. **Światło i pogoda** działają według lokalnego zegara miasta. Cykl oświetlenia trwa 420 s, przyciemnienie i zmiana zamglenia zajmują 49 s z każdych 157 s. To efekt wizualny zależny od czasu sesji.
5. **Garaż** ma osiem pojazdów. Motocykl kosztuje 240 jednostek waluty gry, ślizgacz 650. Oba mają własne bryły i parametry ruchu. Ślizgacz korzysta z zalanego basenu w porcie i jeździ także po ulicach. Granice miasta pozostały takie same. Nie dodano otwartego morza.
6. Dotychczasowe pościgi, aresztowanie, wspólne kontrakty oraz podział nagrody za napad przeszły próby regresji. Rozbudowa portu zachowuje je w grze. Pełna przebudowa policji i dodatkowe wieloetapowe napady pozostają dalszym zakresem.

## 6.0 · wyprawy i horror

- [Whisper](../game/scripts/whisper.gd) wybiera położenie bocznego przejścia na 35 trasach poza prologiem. W trybie lokalnym wybór zależy od profilu i wizyty. W pokoju wszyscy otrzymują zgodne położenie na tej samej trasie. Gra wykorzystuje wolne miejsca przy trasie i zachowuje podstawowy przebieg poziomu.
- Przytrzymanie ręki przy runie przez 0,48 s otwiera przejście. Dotknięcie odłamka daje co najmniej pięć sekund osłony i osobny zapis odkrycia. Dotychczasowa kolekcja 238 elementów ma zachowaną numerację.
- Fałszywy gracz pojawia się przy wybranych zdarzeniach na maksymalnie 2,8 s, w odległości od 2 do 9 jednostek. Porusza głową i dłonią. Łagodne efekty ukrywają zjawę.
- Łowca uwzględnia ruch i przewidywane położenie, osłonę i hałas. Gdy gracz włączy mikrofon, przekroczenie progu energii głosu ustawia sygnał na 360 ms. Tryb ciszy go wyłącza. Reguła korzysta z poziomu głośności bez rozpoznawania słów. Optymalny próg i wpływ własnych słuchawek na mikrofon trzeba ocenić na urządzeniu.

## 7.0 · Salon

[Klient i ruch](../game/scripts/playground.gd) · [Rozstrzyganie meczu](../server/playground.py) · [Testy reguł](../tests/social.py)

Nowe pozycje uzupełniają 16 dotychczasowych prób. Wyniki meczów ustala serwer. Po zebraniu co najmniej dwóch uczestników następuje pięć sekund przygotowania. Runda trwa do 90 s, chyba że wynik zostanie ustalony wcześniej. Spóźnieni gracze obserwują do następnej rundy. Przydział pierwszego gracza rotuje.

| Aktywność | Zasady |
| --- | --- |
| Chowany | Szukający przez 12 s czeka i nie widzi pozostałych postaci. Złapani czekają na koniec rundy. |
| Infekcja | Po 6 s rozpoczyna się pościg. Złapany przechodzi do łowców. Odstęp między złapaniami wynosi co najmniej 1,15 s. |
| Kontrola stref | Dwie drużyny walczą o jedno z trzech pól. Cel zmienia się co 15 s. Obecność obu stron wstrzymuje naliczanie. Próg wygranej wynosi 30 punktów. |
| Wspólna budowa | Na siatce 20 × 20 można zająć 80 pól. A buduje trzy wysokości, a następnie usuwa kolumnę. Zmiany mają numer wersji. Plansza solo zostaje w profilu, wspólna działa w sesji serwera. |
| Piłka portowa | Trening solo albo mecz do trzech goli lub do końca czasu. Strzał z bliska przyciskiem A lub ruchem prawej dłoni. Ruch po podłożu uwzględnia odbicie i hamowanie. |

Gesty wykorzystują położenie dłoni przekazywane w pokoju. Podniesienie obu rąk pokazuje gwiazdę, zbliżenie dłoni serce, a podniesienie jednej ręki kierunek. Łowcy otrzymują dodatkowe oznaczenia. Rozgrywka PvP dotyczy kontroli obszaru. Budowa nie ma publicznego katalogu map, a symulacja piłki nie obejmuje lotu ani obrotu w pełnym 3D.

## Testy i naprawy

### Wykryte problemy

| Objaw | Zmiana | Jak sprawdzono |
| --- | --- | --- |
| Motocykl w ośmiu próbach jazdy nie przechodził poprawnie przez zakręt | Korekta promienia i długości obrysu | 11 880 / 11 880 sprawdzeń jazdy po korekcie |
| Pierwszy cel w edytorze trafiał w chronione miejsce startu | Przesunięcie środka celowania do 2,10 m i kontrola zajętości | Zbudowanie trzech pięter, przeładowanie, kolizja i usunięcie |
| Równoczesna edycja pola mogła powodować podwójny przyrost | Serwer odrzuca zmianę ze starym numerem planszy | Dwa żądania z tą samą wersją, jedna zmiana |
| Przy nierównym dostarczaniu głosu ginęły fragmenty | Ograniczony bufor i kontrola tempa nadawania | Test skokowego dopływu, starszego klienta i próba 30 połączeń |
| Uruchomienie social_peer z PulseAudio kończyło się przed startem klientów | Dodanie scenariusza do listy dozwolonej w skrypcie | Ponowne uruchomienie po poprawce |
| Wersja 107 i jej suma były wpisane w procedurę instalacji | Zaktualizowano znacznik startu, kontrolę wersji, nazwę pliku i SHA-256 | Sprawdzenie całego ZIP i próba odrzucenia zmienionej paczki |

### Zakres sprawdzeń na komputerze

- 26 scenariuszy Godot z zasobów wyjętych z podpisanego APK. Wybrane wyniki to 1197/1197 dla goryla, 51/51 pierwszego startu, 21 603/21 603 wybrzeża, 67/67 telefonu i garażu, 211/211 przejść i zjaw, 24/24 nowych aktywności, 98/98 przebiegu wypraw i 391/391 kolekcji. Symulacja obejmuje wejście na 35 tras, 16 zachowań przeciwników i wspinanie przy czterech częstotliwościach.
- Osiem języków interfejsu. Kontrola 728 komunikatów z sześcioma dodatkowymi tłumaczeniami oprócz angielskiego i polskiego. 19 887/19 887 sprawdzeń w silniku. Automat sprawdza kompletność oraz argumenty formatowania. Jakość przekładu i czytelność w goglach pozostają do oceny.
- Próba powtórnych wejść na trasy i do Salonu trwała 120,054 s. Wykonano 1202 pętle. Zgłoszona przez Godot różnica pamięci statycznej względem 25. pętli wyniosła +301 836 bajtów, poniżej limitu 32 MiB. To krótka próba na komputerze, bez pomiaru pamięci GPU lub temperatury gogli.
- 14 zestawów testów serwera po ostatniej zmianie kolejki. Obejmują reguły pięciu aktywności dla 2 i 30 uczestników, izolację prywatnych tras, wyciszenia, wygasanie zaproszeń po 10 s, utratę części aktualizacji pozycji, powrót profilu, administrację, jazdę i nagrody. Próba 31. połączenia zakończyła się spodziewanym odrzuceniem 4002.
- Oddzielna próba WSS z dwoma procesami Godot potwierdziła wznowienie tożsamości i dwukierunkowe dane syntetycznego głosu. Scenariusz dwóch klientów z zasobów 108 sprawdził wspólną budowlę, zmianę na Infekcję i różne role. Klienci odebrali po 56 skompresowanych aktualizacji w powtórzeniu.
- 15 testów skryptu USB. Symulowana aktualizacja Androida, ścieżka ze spacjami, zgodność argumentów poleceń Windows i Linux, sprawdzanie sum, start i odrzucenie uszkodzonej paczki. Testy korzystają z zastępczego ADB. W czasie pracy żadne fizyczne gogle nie były podłączone.
- Migracja danych z zasobów 107 do 108 w tym samym tymczasowym katalogu profilu. Zapis 3/3, odczyt 8/8, w tym garaż, odblokowania i punkt kontrolny. Osobno uruchomiono prywatny serwer bez pobierania zależności z sieci, po czym dwaj klienci weszli na poziom.

### Pakiet prywatny

| Element | Rozmiar w bajtach | SHA-256 |
| --- | ---: | --- |
| BagaBoo-Ultimate-Quest-7.0.0-alpha.1.apk | 29 105 705 | `8a85d8b3d42f766a55db6dee7c430a7c2221c52f46ac0a06481ab77230e061fc` |
| BagaBoo_7_0_USB.zip | 29 299 496 | `c95e471f2f44a8483695f9838fcb0ca249e034c936999a5fb2263d8e029b27ab` |

APK ma podpis testowy v2 i v3, manifest VR, 46 skryptów i trzy biblioteki ARM64. Sprawdzono wyrównanie 16 KiB, integralność archiwum oraz identyfikatory wydania. ZIP ma 73 pozycje i zawiera APK, skrypty dla Windows i Linuksa, instrukcję oraz serwer z biblioteką websockets 16.0 i licencją. W publicznym repozytorium pozostają źródła, dokumentacja i ujęcia z gry. Klucze, dane graczy i prywatny instalator są poza GitHubem.

### Pełne sesje i osobny pomiar głosu

Po zmianach serwera pięć scenariuszy z dwoma procesami Godot i trzy z trzydziestoma zakończyły się bez błędów. Były to kolejno budowa z Infekcją, Podstacja 13, zaproszenia, port i wyścig dla dwóch osób oraz Podstacja 13, synchronizacja grupy i mieszany ruch z dźwiękiem dla 30 osób. Dodatkowo 30 procesów uruchomiono w budowie z przejściem do Infekcji. Wszystkie potwierdziły obecność pierwszej kolumny. Do meczu przydzielono jednego łowcę i 29 uciekających. Wynik dodatkowego uruchomienia to 30/30, bez błędów.

[Osobny pomiar WSS](../tests/voice_load.py) tworzy 30 klientów Pythona i lokalny serwer TLS. Syntetyczne próbki nie pochodzą z mikrofonu. Liczba oczekiwana uwzględnia wyłączenie własnego głosu i limit czterech źródeł na słuchacza. Raportowana częstotliwość to najniższa średnia wśród klientów. P95 jest 95. percentylem odstępów między kolejnymi stanami zebranych od wszystkich klientów. Nie mierzy opóźnienia od ust do słuchawki.

Przyjęte progi to co najmniej 9 Hz, P95 do 150 ms i co najmniej 95% oczekiwanych porcji audio. Każdy wiersz długiej próby obejmuje 15 s generowania danych i krótki czas na ich odbiór.

| Próba | Mówiący | Najwolniejszy klient | P95 | Porcje odebrane / oczekiwane | Ocena |
| --- | ---: | ---: | ---: | ---: | --- |
| Pierwsza | 0 | 8,29 Hz | 245,1 ms | — | Poniżej wymagań |
| Pierwsza | 4 | 9,79 Hz | 141,3 ms | 41 644 / 43 500 (95,73%) | Spełnia |
| Pierwsza | 30 | 9,98 Hz | 129,4 ms | 44 904 / 45 000 (99,79%) | Spełnia |
| Powtórzenie osobno | 0 | 9,27 Hz | 149,0 ms | — | Spełnia, mały zapas |
| Powtórzenie osobno | 4 | 10,05 Hz | 117,3 ms | 43 384 / 43 500 (99,73%) | Spełnia |
| Powtórzenie osobno | 30 | 9,86 Hz | 126,9 ms | 44 400 / 45 000 (98,67%) | Spełnia |

W pięciosekundowym wariancie rozwojowym z czterema mówiącymi przed poprawką dotarło 11 455 z 14 500 porcji (79%), po zmianie 13 920 (96%). W tej drugiej próbie P95 nadal wynosiło 164,3 ms. Przy równoczesnej wcześniejszej symulacji innych klientów w wariancie bez mówców zanotowano też 7,59 Hz i 273,1 ms. Nie ustalono jednoznacznie źródła wszystkich skoków. Dwie długie próby korzystały z tego samego kodu i niezmienionych progów. Ostatnie powtórzenie przeszło w całości, lecz pierwszy pomiar ujawnił ryzyko nierównych aktualizacji. Wynik nie wystarcza do zapewnienia stabilności sesji internetowej.

## Powtórzenie testów

Użyj środowiska opisanego w [README](../README.md) z Godot 4.8, Pythonem 3.11 lub nowszym, pakietami z `server/requirements.txt` i OpenSSL. Na Linuksie PulseAudio zapewnia osobne wyjście testowe. Podstaw ścieżki do zaufanych pakietów. Walidację klienta, ruch i próbę obciążenia uruchamiaj kolejno.

```bash
bash tools/validate_candidate.sh "$APK_108"
bash tools/validate_upgrade.sh "$APK_107" "$APK_108" 3.1.0-alpha.1
python3 tests/bundle.py "$ZIP_108"
python3 tests/kit_smoke.py "$ZIP_108"
python3 tests/voice_load.py --seconds 15
```

Dodatkowy test współdzielonej budowy na Linuksie można uruchomić po rozpakowaniu katalogu assets z APK do tymczasowego katalogu.

```bash
work=$(mktemp -d)
unzip -q "$APK_108" 'assets/*' -d "$work"
bash tools/quest_traffic.sh "$work/assets" social_peer.gd 30
```

## Warunki kolejnego wydania

1. **Pierwsza instalacja**. Zachować zapis i poprzednie APK. Sprawdzić podpis, uruchomienie, stereoskopię, oba kontrolery, kalibrację, odłożenie gogli i wznowienie. Skrypt nie usuwa automatycznie poprzedniej aplikacji. Jeśli podpis jest inny, przerwać aktualizację i sprawdzić klucz. Nie odinstalowywać gry w celu obejścia błędu.
2. **Wydajność**. Sprawdzić Quest 3 i 3S osobno, szczególnie port przy zmianie pogody, pokój z wieloma gorylami, pole 80 kolumn i dłuższą jazdę. Wyeksportować liczniki z menu Komfort. Porównać odstępy między klatkami z wybraną częstotliwością, temperaturę i komfort. Brak sprzętowego wyniku FPS dla tego wydania.
3. **Głos i Epic**. Po udostępnieniu SDK Android ARM64 oraz konfiguracji testowej wykonać próbę dwóch urządzeń w dwóch sieciach. Użyć oddzielnego środowiska, bez sekretów w historii Git. Sprawdzić odmowę mikrofonu, ponowne dołączenie, ciszę, blokadę, głos przestrzenny, wyjście koordynatora i utratę internetu. Powtórzyć dla 8, 16 i 30 osób. Osobno ocenić koszt oraz limity każdej usługi przed uruchomieniem.
4. **Dostępność i trwałość**. Zmierzyć rzeczywisty transfer, zweryfikować kopie profili, odtworzenie pokoju i wielogodzinne działanie. Dopiero wtedy ocenić gotowość do otwartej bety. Do czasu weryfikacji pozostać przy prywatnym hoście. W przypadku regresji zatrzymać hosta 108, zachować kopię jego danych i uruchomić poprzedni serwer na zgodnej kopii bazy. Nie zakładać, że Android pozwoli wrócić z 108 do 107 bez utraty danych.
