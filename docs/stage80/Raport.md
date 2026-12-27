# BagaBoo Ultimate 67–80 · Nightwire

Wersja robocza do oceny rozgrywki. Bazą jest lokalny commit 798acd1 z etapu 66. Koszt prac i dodatkowych usług wyniósł 0 €. Bez eksportu Androida, publikacji, scalania i uruchamiania GitHub Actions.

## Pierwsze uruchomienie

Po samouczku wybierz na Stacji 59 pozycję **Wyprawy → Nightwire • 80**. Z telefonu wybierz **Misje**. Scary GTA nadal wymaga osobistego odblokowania. W porcie otwórz **Misje → Scary GTA**, aby wybrać fabułę, kontrakt lub napad. Klasyczne wyprawy, Deep Signal i dotychczasowe aplikacje pozostają dostępne osobno.

- W VR przytrzymaj kliknięcie lewej gałki przez około pół sekundy. W trybie optycznym odpowiada mu połączenie kciuka z małym palcem. Prawą gałką przechodzisz po kafelkach, A wybiera, B wraca. Możesz także wskazać kafelek dłonią. Rozstaw obu chwytów zmienia powiększenie mapy.
- W symulacji na komputerze V otwiera telefon, strzałki zmieniają pozycję, Enter wybiera, Esc wraca. Na wyspach poruszasz się klawiszami WASD, skręcasz strzałkami, spacja odpowiada A, a Q i E chwytom.
- Szybka podróż jest dostępna do odkrytych miejsc. Polowanie, aktywna misja i pościg blokują podróż. W połączonej ekipie gospodarz wskazuje cel, pozostali wybierają ten sam cel lub głosują w telefonie. W ciągu 15 sekund trzeba potwierdzić wybór po zebraniu głosów. Żaden przychodzący pakiet sam nie teleportuje gracza.
- W Become the Monster wybierz rolę, postać, zasady i mapę. Przytrzymaj chwyt, żeby złapać gracza. Drugi chwyt i rozsunięcie rąk wykonują atak. Widoczność utraty części postaci jest domyślnie wyłączona. Nie ma krwi. Sojusznik może uratować powalonego gracza, pozostając przy nim przez 3 sekundy poza zasięgiem potwora.
- W działającym lobby Quest gospodarz zaczyna rundę, a pozostali wybierają **Runda hosta** podczas początkowego odliczania. W porcie można wybrać **Ekipa → Dołącz do akcji** na pierwszym etapie zlecenia. Każdy wykonuje lokalną czynność przy punkcie zbiórki.

## Zakres zmian i granice wersji

| Etap | Co można sprawdzić | Ograniczenia |
| --- | --- | --- |
| 67 | 36 tras z 4–6 zadaniami, 18 czynności, rekordy, medale i odblokowywany wariant od tyłu z innymi czynnościami i krótszym czasem | Trasy wykorzystują wspólne regiony. Nie są 36 osobno zaprojektowanymi światami. |
| 68 | Archipelag, drogi, bramy i mosty. Wariant 1A zinterpretowano jako kwadrat o boku do 500 m, czyli do 250 000 m² wraz z wodą | To granice współrzędnych. Nie oznaczają 500 m² ani powierzchni lądu. |
| 69 | 12 regionów, 80 punktów, 60 wypraw i 6 zmieniających się warunków | Punkty i przebiegi generowane z reguł. Część warunków zmienia parametry tej samej rozgrywki. |
| 70 | 100 kombinacji przedmiotów. Chwyt, upuszczenie, rzut, odbicie, odzyskanie po utracie śledzenia | Jeden aktywny przedmiot, uproszczona fizyka, wspólny cel dostawy. |
| 71 | 50 trzyczęściowych łańcuchów i skarbiec z jednorazową nagrodą | Powtarzalny układ skarbca. |
| 72 | 25 wariantów gier punktowych, w tym sztafeta, wspólne cele i pogoń. Boty uzupełniają samotną grę | Wspólny system celów i punktacji. Boty mają prostą logikę. |
| 73 | 12 układów aren, 10 form potwora, chwyt, rzut, ratunek, widok po eliminacji, zarażanie, dwa potwory, głosowanie, ulepszenia i niszczalne osłony | Część zdolności to pasywne różnice parametrów. Widok eliminacji i odrzut przez sieć wymagają dalszych prób w goglach. |
| 74 | 20 kolejnych rozdziałów w Scary GTA, notatki fabularne, cele piesze i za kierownicą | Krótkie zadania w istniejącym mieście wykorzystujące sześć rodzajów czynności. |
| 75 | 30 pozycji garażu, 40 kontraktów i 12 pięcioetapowych napadów | 18 nowych wariantów korzysta z istniejących nadwozi. Wybór pojazdu w starym lobby pozostaje ograniczony do ośmiu modeli. |
| 76 | Kurierzy na dachach i dostawa dnia między dzielnicami. Rozwój nieruchomości zwiększa stawkę | Rozszerzenie starych wnętrz i ekonomii, bez pełnej symulacji życia mieszkańców. |
| 77 | Synchronizacja punktów zbiórki, ról, części stanu rundy, głosów, znaczników i pozycji w obecnej sesji Quest | Port nadal korzysta z lokalnego ruchu i ekonomii. Brak pełnego wspólnego stanu wszystkich NPC, pojazdów i przedmiotów. |
| 78 | Odwiedzający z modelem C bez nóg, śledzenie dłoni z wersji 66 i uproszczone zgięcie 10 palców widoczne z bliska | Sieć przesyła cztery stopnie zgięcia na palec. Nie przesyła szkieletu całego ciała. |
| 79 | Nightwire 2.0, 26 kafelków, mapa z projekcją wysokości, GPS, znaczniki, trzy tryby minimapy, aparat, selfie, dzienne i tygodniowe wyzwania | Część kafelków otwiera starsze funkcje zależne od miejsca. Album zachowuje ostatnie zdjęcie. Nowe teksty głównie po polsku i angielsku. |
| 80 | Kontrole w Godot 4.8, testy łączności, czysta kopia źródeł i zdjęcia z gry | Brakuje weryfikacji Quest 3S, pomiaru temperatury i rozgrywki przez prawdziwe konta Epic. |

## Jak sprawdzono

Wyniki są w [testy.txt](testy.txt). Polecenie `bash tools/check80.sh` uruchamia siedem nowych zestawów na tymczasowej kopii gry. Potrzebne są Godot 4.8, Python 3 i standardowe narzędzia Linuksa. Pełne lokalne laboratorium integracji uruchamia `bash tools/quest_lab.sh`, które wymaga również kompilatora C++. Żadne z tych poleceń nie eksportuje APK.

- 69 wcześniejszych zestawów i sześć nowych zestawów headless zakończyło się pomyślnie. Dodatkowy test integracyjny na kopii z modułem Quest wykonał 1083 kontrole, w tym rozesłanie stanu do 30 symulowanych miejsc, odrzucanie powtórzeń, zmianę strefy i kodowanie 30 pojazdów.
- Testy przebiegów ustawiają gracza przy celu i podają wymagane sygnały. Osobny test wejścia wykorzystuje klawisze do przejścia przez telefon, ruchu i obrotu oraz sprawdzenia blokady podróży. Nie wykonano każdej trasy od początku do końca ręcznie w VR.
- Laboratorium Quest sprawdziło m.in. sesje lokalne 2–6 procesów, ponowienia, utratę gospodarza i obsługę głosu na lokalnych atrapach. Nie nawiązywano połączeń z usługami produkcyjnymi.
- Test obrazu w Godot z Mesa llvmpipe zakończył się wynikiem 36/36. Folder docelowy dla skryptu tests/play80.gd wskazuje zmienna BBU_SHOTS. Zdjęcia mają 1280 × 720 pikseli. Scenariusz ustawia kamerę, wywołuje zdarzenia i symuluje drugiego gracza. W kadrze z potworem działa bot.
- Po rozbiciu osłony stała sceneria areny znikała wraz z nią. Rozdzielono grupy geometrii i dodano regresję dla 37 rund. Poprawiono też zapis garażu, zgodność pakietów, przełączanie mapy, brakujące nazwy w katalogach językowych i niezależność profili testowych.

## Co zweryfikować w becie

Na Quest 3S sprawdzić utrzymanie 72 Hz przez 30 minut, CPU i GPU względem 13,89 ms na klatkę, pamięć, przełączanie kontrolerów na dłonie i komfort skrętu. Powtórzyć na granicy wysp, podczas pościgu, w arenie z kilkoma graczami i przy otwieraniu mapy. Pomiary wywołań rysowania w komputerowej symulacji nie rozstrzygają wydajności VR.

W grupie 4–5 osób odnotować bez zbierania identyfikatorów, ilu uczestników samodzielnie wybierze rewanż lub zmianę roli i ilu wróci następnego dnia oraz po tygodniu. Osobno sprawdzić, czy samotny gracz zauważa wariant odwróconej trasy i powód powrotu do kuriera. Przy tak małej próbie liczą się konkretne powody przerwania gry. Nie ma jeszcze danych o przewadze nad Next.
