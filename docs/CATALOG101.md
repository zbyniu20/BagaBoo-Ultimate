# Ultimate 101 — miejsca, misje i tryby

Spis według kodu gry z 28 grudnia 2026. Numery na liście zaczynają się od 1. Przy stałych w kodzie indeks pierwszego elementu wynosi 0. Odsyłacze wskazują właściwe próby, również częściowe. Samo występowanie sceny w teście nie potwierdza przejścia od czystego profilu. Warianty, powroty i remiksy pozostają w tej samej rodzinie zadań.

## Stacja 59 i klasyczna kampania

| Świat | Początek lub trasy | Ukryta trasa |
|---|---|---|
| Pasmo Umarłych | Dzwonnica · Druty nad przepaścią · Kabina bez drzwi · Audycja z jutra · Ktoś nadaje | Pokój ujemny |
| Sad Dzwonków | Korzenie nad głową · Owoc z zębami · Prządka · Szklarnia po zmroku · Ostatnie zbiory | Pod korą |
| Miasteczko Ciszy | Wejście dla obsługi · Karuzela bez koni · Stoisko z nagrodami · Próba cienia · Ostatnia parada | Trzynasty wagonik |
| Archiwum Burz | Pismo błyskawic · Czytelnia ciszy · Katalog kroków · Deszcz do góry · Burza pod szkłem | Biała strona |
| Teatr Drugiej Twarzy | Próba generalna · Pod deskami · Fałszywa widownia · Dubler ucieka · Bez aktorów | Garderoba zero |
| Serce Minuty | Pod stacją · Sześć oddechów · Minuta w rozsypce · Ten, który powtarza · Zaginiona sekunda | Jutro o tej samej porze |

Dzwonnica jest początkiem gry. Kolejne 29 zwykłych tras i 6 ukrytych daje 35 tras po wprowadzeniu. Siedem tropów prowadzi do sześciu ukrytych miejsc i do osobno odblokowywanego miasta. Gra obejmuje też próby rytmu, spotkania z przeciwnikami, trzy finały (Cisza, Drugi głos, Ostatni prom), powrót do zapisanego punktu i ściganie własnego rekordu.

Kod — [atlas](../game/scripts/atlas.gd), [director](../game/scripts/director.gd), [locks](../game/scripts/locks.gd), [ritual](../game/scripts/ritual.gd), [academy](../game/scripts/academy.gd), [guide65](../game/scripts/guide65.gd). Próby — [first_install](../tests/first_install.gd), [arrival101](../tests/arrival101.gd), [motion101](../tests/motion101.gd), [persistence101](../tests/persistence101.py), [academy28](../tests/academy28.gd), [journey](../tests/journey.gd), [rites](../tests/rites.gd), [haunt](../tests/haunt.gd), [progression](../tests/progression.gd), [continuity](../tests/continuity.gd), [save29](../tests/save29.gd).

**Salon.** Sztafeta przez czas · Głuchy dyrygent · Czyja to ręka? · Trumna na wynajem · Szept w rurach · Pożyczone plecy · Krawcy przepaści · Nie karm podłogi · Nocna zmiana · Kradzież cienia · Seans przerwany · Kto zatrzymał windę? · Czerwona nić · Pchli targ klątw · Konstruktor koszmarów · Pogrzeb orkiestry.

**Arena ruchu.** Rzut do bramy · Łapacz · Unik · Wspinaczka · Dwie dłonie.

**Pozostałe aktywności stacji.** Orkiestra chmur · Puchar stacji · Podstacja 13 · Chowany · Infekcja · Kontrola stref · Wspólna budowa · Piłka portowa · Ruchoma latarnia · Sztafeta gwiazd · Kręgle na molo · Księżycowe kosze · Ruchome tarcze · Strażnik częstotliwości.

**Przestrzenie i funkcje.** Latarnia migawkowa · Ostatni tramwaj · Szklany przypływ · laboratorium potworów · schron z towarzyszem, motocyklem i rozbudową · lustro · garderoba · rękawice · pamiątki na dłoń · ekwipunek · dziennik z wyzwaniami dziennymi i tygodniowymi · fonoteka · pocztówki · edycja własnej trasy · poradnik · kalibracja · język · komfort · zapisy · ekipa i głos.

Kod — [director](../game/scripts/director.gd), [arcade](../game/scripts/arcade.gd), [arena](../game/scripts/arena.gd), [phrases](../game/scripts/phrases.gd), [course](../game/scripts/course.gd), [menagerie](../game/scripts/menagerie.gd). Próby — [arcade](../tests/arcade.gd), [games22](../tests/games22.gd), [playground](../tests/playground.gd), [sport_driver](../tests/sport_driver.gd), [editor](../tests/editor.gd), [lab_access](../tests/lab_access.gd), [collection](../tests/collection.gd), [style28](../tests/style28.gd).

## Undertow i Ostatni kurs

| Nr | Miejsce z katalogu gry | Zadanie |
|---|---|---|
| 1 | Terminal Zero | Wsiądź do zaginionego samolotu |
| 2 | Floodlight Stadium | Przywróć światło na trybunach |
| 3 | Mercy Hospital | Przywróć puls |
| 4 | Afterhours Mall | Zamknij rolety |
| 5 | The Dry Aquarium | Napełnij zbiorniki |
| 6 | Dead Letter Office | Ostempluj zaginione listy |
| 7 | Kiln Nine | Schłodź piece |
| 8 | The Sunken Choir | Zestrój chór |
| 9 | The Wax Ferry | Wykonaj odlewy pasażerów |
| 10 | Last Transmission | Przerwij nadawanie |

Ostatni kurs łączy trzy rozdziały i cele w porcie. Starszy Nightwire obejmuje 45 sygnałów i dziewięć wiadomości prowadzących do radia.

Kod — [undertow](../game/scripts/undertow.gd), [last_run](../game/scripts/last_run.gd), [night_wire](../game/scripts/night_wire.gd), [wire_apps](../game/scripts/wire_apps.gd). Próby — [undertow22](../tests/undertow22.gd), [port22](../tests/port22.gd), [night_wire](../tests/night_wire.gd), [decisions22](../tests/decisions22.gd).

## Deep Signal

**36 krótkich wypraw przy stanowisku**

- 01 Przekaźnik · 02 Korona · 03 Korzeń fali · 04 Nocne zbiory · 05 Strażnik sadu · 06 Stara szklarnia
- 07 Balast · 08 Suwnica · 09 Prądy · 10 Przemyt światła · 11 Takielunek · 12 Słup światła
- 13 Ślad burzy · 14 Regał · 15 Płomień · 16 Czytelnia ciszy · 17 Uziemienie · 18 Korytarz
- 19 Wybicie godziny · 20 Bezruch · 21 Sortownia · 22 Karillon · 23 Otwarta koperta · 24 Zjazd
- 25 Nurkowanie · 26 Podwójne echo · 27 Obrona promu · 28 Świetliki · 29 Dwie smugi · 30 Śluza
- 31 Po siedmiu sekundach · 32 Świadkowie · 33 Fałszywy rekwizyt · 34 Odważniki · 35 Ostatnia piątka · 36 Most w szybie

**17 prób**

- 01 Impuls · 02 Depozyt · 03 Ciche serca · 04 Pułapka budowniczego · 05 Cień · 06 Sobowtór
- 07 Lotki · 08 Przewodnik · 09 Poprzednie okrążenie · 10 Bramkarz · 11 Pracownia · 12 Snop
- 13 Drabina · 14 Kreślarz · 15 Dyski · 16 Pęknięcie · 17 Polowanie

Polowanie ma siedem układów — Peron · Labirynt · Magazyn · Pasaż · Kominy · Kolumny · Karuzela. Trzy sny to Kurtyna z soli · Negatyw · Głuchy sonar.

Archipelag Deep Signal ma w każdym z ośmiu sektorów pięć typów miejsc — Przekaźnik · Archiwum · Stocznia · Źródło · Przystań. Do tego dochodzą 24 perły, 24 narzędzia, 16 receptur, kolekcja 249 wariantów wyglądu i poszukiwanie 12 kluczy w porcie.

| Sektor | Trzy naprawy |
|---|---|
| Sól | Rozgrzej obwód · Połącz przewody · Napraw maszt |
| Korzenie | Ocal sadzonki · Zszyj korę · Zbierz miód |
| Latarnie | Zapal światła · Wymień lustra · Złap błysk |
| Popiół | Usuń popiół · Zbuduj filtr · Wygaszacz |
| Cisza | Obudź głos · Ocal taśmy · Nastrój dzwon |
| Zegary | Nakręć zegar · Napraw tryby · Zwolnij czas |
| Szron | Rozbij lód · Odmroź linę · Rozwiń żagiel |
| Przypływ | Zamknij śluzę · Odzyskaj listy · Nadaj sygnał |

Kod — [deep52](../game/scripts/deep52.gd), [trials52](../game/scripts/trials52.gd), [valley52](../game/scripts/valley52.gd), [locker52](../game/scripts/locker52.gd), [relay52](../game/scripts/relay52.gd). Próby — [deep52](../tests/deep52.gd), [art53](../tests/art53.gd).

## Archipelag Nightwire i nowa kampania

To osobna mapa. Współrzędne sięgają od −250 do 250 m na obu osiach. Kwadrat graniczny ma 250 000 m² razem z wodą. W [raporcie etapu 80](stage80/Raport.md) wariant 1A zinterpretowano jako bok 500 m. Gdyby obowiązywał dosłowny limit 500 m², mapa go przekracza.

Numery punktów, wypraw i tajemnic odpowiadają kolejności generowania w grze. Wyprawy to pięć serii po 12 pozycji. Każda tajemnica obejmuje trzy etapy i skarbiec.

| Region | Punkty z 80 | Wyprawy z 60 | Tajemnice z 50 |
|---|---|---|---|
| Solna Iglica | 01, 13, 25, 37, 49, 61, 73 | 01, 13, 25, 37, 49 | 01, 13, 25, 37, 49 |
| Świetlisty sad | 02, 14, 26, 38, 50, 62, 74 | 02, 14, 26, 38, 50 | 02, 14, 26, 38, 50 |
| Kościana rafa | 03, 15, 27, 39, 51, 63, 75 | 03, 15, 27, 39, 51 | 03, 15, 27, 39 |
| Szafran | 04, 16, 28, 40, 52, 64, 76 | 04, 16, 28, 40, 52 | 04, 16, 28, 40 |
| Kuźnia | 05, 17, 29, 41, 53, 65, 77 | 05, 17, 29, 41, 53 | 05, 17, 29, 41 |
| Studnia | 06, 18, 30, 42, 54, 66, 78 | 06, 18, 30, 42, 54 | 06, 18, 30, 42 |
| Port nieba | 07, 19, 31, 43, 55, 67, 79 | 07, 19, 31, 43, 55 | 07, 19, 31, 43 |
| Ćmi młyn | 08, 20, 32, 44, 56, 68, 80 | 08, 20, 32, 44, 56 | 08, 20, 32, 44 |
| Błękitny grobowiec | 09, 21, 33, 45, 57, 69 | 09, 21, 33, 45, 57 | 09, 21, 33, 45 |
| Bursztynowy las | 10, 22, 34, 46, 58, 70 | 10, 22, 34, 46, 58 | 10, 22, 34, 46 |
| Zatoka róż | 11, 23, 35, 47, 59, 71 | 11, 23, 35, 47, 59 | 11, 23, 35, 47 |
| Czarna latarnia | 12, 24, 36, 48, 60, 72 | 12, 24, 36, 48, 60 | 12, 24, 36, 48 |

**36 tras**. Można wrócić po rekord, wariant od tyłu lub poziom ekspercki.

- 01 Obudź boje · 02 Przemytnicy · 03 Dryfujący maszt · 04 Bieg do portu · 05 Znaki burzy · 06 Dzwon nurkowy
- 07 Lodowe zbiory · 08 Dwa korzenie · 09 Księżycowe pszczoły · 10 Splątani · 11 Pożar · 12 Żywica
- 13 Kod szeptów · 14 Dwa posągi · 15 Ciche kroki · 16 Zgubiony list · 17 Bibliotekarz · 18 Galeria szkła
- 19 Chór dzwonów · 20 Śluzy · 21 Soczewki · 22 Wahadło · 23 Północ · 24 Złodziej czasu
- 25 Podniebny kurier · 26 Piorunochrony · 27 Oko wiatru · 28 Konstelacja · 29 Słoneczne żagle · 30 Zagubiony pilot
- 31 Lunatyk · 32 Solne lustra · 33 Ostatnia iskra · 34 Bilet powrotny · 35 Cicha przeprawa · 36 Zorza

**Warsztat i dostawy.** Każda z rodzin (Burza · Sól · Lód · Mgła · Noc · Rdza · Księżyc · Mech · Szkło · Słońce) łączy się z każdym przedmiotem (Kotwica · Muszla · Opal · Flaszka · Ogniwo · Lampa · Dzwonek · Pryzmat · Nasiono · Tryb). Daje to 100 kombinacji na wspólnej mechanice dostawy.

**Zdarzenia w katalogu.** Zorza · Wiatr · Mgła · Czarna fala · Iskry · Wrak · Sztafeta latarni · Dryfujące iskry · Przypływ · Nocny targ · Cichy port · Podwójny sygnał.

Kod — [charts80](../game/scripts/charts80.gd), [waves80](../game/scripts/waves80.gd), [voyage80](../game/scripts/voyage80.gd), [isles80](../game/scripts/isles80.gd). Próby — [charts80](../tests/charts80.gd), [loops80](../tests/loops80.gd), [voyage80](../tests/voyage80.gd), [input80](../tests/input80.gd), [pass100](../tests/pass100.gd).

## Areny i Północ

**25 wariantów gier punktowych**

- 01 Gonitwa · 02 Sztafeta · 03 Przeciąganie · 04 Bliźniacy · 05 Latarnik
- 06 Ruchomy cel · 07 Kradzież · 08 Cisza · 09 Łańcuch · 10 Baterie
- 11 Bank czasu · 12 Godzina zero · 13 Mróz · 14 Gorące pięty · 15 Łowca cieni
- 16 Obrona · 17 Trzy klucze · 18 Perkusja · 19 Wir · 20 Zasadzka
- 21 Ostatni pociąg · 22 Targ · 23 Podwójne tempo · 24 Sabotaż · 25 Finał

**Become the Monster.** Tryby — Berek · Infekcja · Ostatnie światło · Bliźnięta. Role — potwór lub uciekinier, również z losowaniem. Dostępne są głosowanie, ratunek, zmiana wyglądu i mocy w Monster Lab.

**Areny.** Obserwatorium · Sad · Wrak · Karnawał · Piec · Planetarium · Lotnisko · Dzwonnica · Krypta · Szklarnia · Kino · Sanktuarium.

**Formy.** Wdowa · Knot · Błazen · Wicher · Wieża · Flecista · Rój · Potop · Omen · Zmierzch.

**Północ.** Zatopiona nawa · Sad oczu · Peron Zero. W każdej historii wybór finału i trzeci wariant po znalezieniu relikwii. Razem dziewięć zakończeń. W pierwotnym pass100 test przestawiał postać i blokował pościg. W wersji 101 sygnały potwora i impuls obronny zmieniają przebieg pościgu. Oddzielny midnight101 służy do sprawdzania przejść.

Kod — [arena80](../game/scripts/arena80.gd), [venues81](../game/scripts/venues81.gd), [mantle85](../game/scripts/mantle85.gd), [monster_lab](../game/scripts/monster_lab.gd), [echo96](../game/scripts/echo96.gd), [pulse101](../game/scripts/pulse101.gd). Próby — [arena80](../tests/arena80.gd), [variety81](../tests/variety81.gd), [pass100](../tests/pass100.gd), [midnight101](../tests/midnight101.gd).

## Scary GTA — Martwa Fala

Miasto ma 720 × 480 m w granicach mapy, dziewięć dzielnic, warsztaty, lokale na wynajem i zaplecza budynków. Wariant zaplecza zależy od adresu. Wnętrza obejmują palmiarnię, archiwum, klub muzyczny, pracownię, wieżę zegarową i oceanarium. Tarasy łączą się z ulicą przez windy, a między przystankami kursuje kolejka linowa. W garażu jest 30 pozycji, część dzieli modele bazowe.

| Dzielnica | Trasa specjalna | Podziemie |
|---|---|---|
| Solniska | Wąż solny | Kopalnia kryształów |
| Stocznia | Śluzy stoczni | Suchy dok |
| Targ Nocny | Aleja lampionów | Herbaciarnia |
| Spalarnia | Tunel pieców | Kotłownia |
| Cytadela | Wiadukt w chmurach | Serwerownia |
| Katedra Mgły | Tunel echa | Krypta |
| Zachodni Falochron | Most przypływu | Dzwon nurkowy |
| Stary Port | Sprint portowy | Archiwum |
| Szklane Ogrody | Szklany kanał | Ogród zimowy |

**Port i zadania kierowcy.** Dostawy · Nocny kurier · Widmowy kurier · Napad na wczoraj · Czarny przypływ · Pusty fotel · Dwa konwoje · Skarbiec mgły.

**Odkrycia i wyścigi.** Sieć dziewięciu latarni, aparat widm w dziewięciu dzielnicach, Patrol SOS i trzy puchary — Nadmorski sprint · Ognisty łuk · Północna korona. Sklepy — Anchor Café · Radio Repair · Night Ferries.

**Fabuła i zlecenia dyspozytorni.** Zaginiony rejestr · Świadek z portu · Miasto po północy · Włamanie do skarbca · Łowca widm · Przewóz świadka · Kruchy ładunek.

**Zgłoszenia uliczne.** Awaria prądu · Pierwsza pomoc · Próba prędkości · Zgubiony ładunek · Trop widma. Można też podjąć eskortę, dostawę dnia i zlecenia kurierów na dachach.

**Napady w duecie.** Lustrzany skarbiec · Ostatni prom · Czarny sygnał.

Kod — [coast](../game/scripts/coast.gd), [tide](../game/scripts/tide.gd), [frequency](../game/scripts/frequency.gd), [dispatch33](../game/scripts/dispatch33.gd), [streets34](../game/scripts/streets34.gd), [wing33](../game/scripts/wing33.gd), [loft](../game/scripts/loft.gd), [pocket](../game/scripts/pocket.gd), [drive35](../game/scripts/drive35.gd), [cellar35](../game/scripts/cellar35.gd), [heist35](../game/scripts/heist35.gd), [fleet81](../game/scripts/fleet81.gd). Próby — [driving](../tests/driving.gd), [port22](../tests/port22.gd), [city33](../tests/city33.gd), [contracts33](../tests/contracts33.gd), [streets34](../tests/streets34.gd), [life34](../tests/life34.gd), [pocket](../tests/pocket.gd), [routes35](../tests/routes35.gd), [cellars35](../tests/cellars35.gd), [approach35](../tests/approach35.gd), [city81](../tests/city81.gd).

**Fabuła Nightwire — 20 rozdziałów**

- 01 Zaginiony nurek · 02 Ślady soli · 03 Ostatni tramwaj · 04 Błękitny płaszcz · 05 Informator
- 06 Zepsuty zamek · 07 Bez powrotu · 08 Czerwona latarnia · 09 Dwaj świadkowie · 10 Wymiana
- 11 Zakopany film · 12 Odpływ · 13 Tylne światła · 14 Cichy kanał · 15 Fałszerz
- 16 Fałszywy alarm · 17 Pod szkłem · 18 Na żywo · 19 Jego głos · 20 Świt

**Kontrakty.** Paczka · Dowód · Przechwycenie · Wyścig · Ratunek · Skaner · Eskorta · Ucieczka. Każdy typ występuje w pięciu edycjach. Łącznie 40 kontraktów. Dwanaście napadów w menu Nightwire nosi kolejno nazwy 12 regionów archipelagu wypisanych wyżej. Cele znajdują się w mieście.

**Akcje specjalne**

- 01 Dok do tyłu · 02 Szklany ładunek · 03 Częstotliwość widma · 04 Podwójny sejf · 05 Ostatnia karetka · 06 Nocny rajd
- 07 Ciemnia · 08 Cichy kilometr · 09 Awaria sieci · 10 Martwa skrzynka · 11 Czerwony przypływ · 12 Ucieczka ze skarbca


Kod — [waves80](../game/scripts/waves80.gd), [charts80](../game/scripts/charts80.gd), [voyage80](../game/scripts/voyage80.gd), [cases81](../game/scripts/cases81.gd), [city81](../game/scripts/city81.gd). Próby — [variety81](../tests/variety81.gd), [city81](../tests/city81.gd), [loops80](../tests/loops80.gd), [play80](../tests/play80.gd).

## Telefon i wspólna gra

**Nightwire 3.0.** Mapa · Szybka podróż · Misje · Ekipa · GPS · Monster Lab · Skaner · Tajemnice · Wyzwania · Ustawienia · Aparat · Galeria · Portfel · Statystyki · Latarka · Osiągnięcia · Garaż · Nieruchomości · Kontrakty · Rynek · Radio · Wiadomości · Połączenia · Kontakty · Wydarzenia · Ratunek. Część pozycji otwiera starsze ekrany lub wymaga wejścia do portu.

Szybka podróż do odkrytych miejsc, głosowanie grupy, minimapa, ekipa, ruch w mieście, role na arenach, wyciszanie i przejęcie pokoju po utracie gospodarza korzystają z odrębnych prób. Profil itch obsługuje LAN i WebRTC. Wyniki tego profilu nie potwierdzają działania odrębnej integracji Epic.

Kod — [waves80](../game/scripts/waves80.gd), [screen80](../game/scripts/screen80.gd), [city81](../game/scripts/city81.gd), [wrist_map](../game/scripts/wrist_map.gd). Próby — [room82](../tests/room82.gd), [identity82](../tests/identity82.gd), [cloud83](../tests/cloud83.gd), [speech83](../tests/speech83.gd), [rotation84](../tests/rotation84.gd), [web84](../tests/web84.gd).

## Granice weryfikacji

To spis funkcji i scen z kodu. Nie potwierdzono przejścia wszystkich pozycji od nowego profilu bez skrótów. Przyjmować jako dowód przejścia dopiero przebieg z normalnymi wejściami, działającym zagrożeniem, wynikiem i odczytanym po wznowieniu zapisem. Komfort i płynność w VR oraz odbiór głosu między dwoma urządzeniami — **WYMAGA GOGLI**.

## Uzupełnienia 101

- [Kampania od nowego profilu](TRAVELLER101.md) obejmuje wszystkie 36 ukończeń klasycznych. Robot zna stan trasy, ale rozwiązuje zamki na podstawie wyświetlanych etykiet.
- [Wyprawy](COURIER101.md) obejmują 60 podstawowych zleceń i pięć dodatkowych sposobów zdobycia odznaki. To nadal 60 zleceń.
- [Napady](HEIST101.md) obejmują 12 wyborów drogi lub obwodu pieszego. Obwód składa się z czterech mechanicznych zamków. Wspólny znacznik ukończenia, osobne rekordy L oraz R.
- [Północ](MIDNIGHT101.md), [odznaki miejskie](MASTERY101.md), [kontrast napisów](LEGIBLE101.md) i [ruch postaci](MOTION101.md).
