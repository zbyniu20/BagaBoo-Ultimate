# BagaBoo Ultimate • Multi-Stage 23 + 23.1 + 23.2

**Raport techniczny z 23 grudnia 2026 r.** Zakres obejmuje przygotowanie prywatnej próby 2–6 osób, naprawy audytu po wersji 22 oraz optymalizację i regresję bez gogli. Świeży profil startuje po angielsku. Koszt poniesiony 0 €. Bez scalania, uruchamiania GitHub Actions, wysyłania zaproszeń, publikacji APK i zmian w panelach, na serwerach lub w produkcji.

[Gałąź na GitHubie](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/feature/ultimate-23-private-beta) · [Punkt startowy 22](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/a5c5b6087fdcb47fe6422b72b0ee59fd4a8d88ce) · [Kod i testy](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/bd316c2c773d8379cf8080a22941e677afbf171c) · [Profile 117 i 118](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/09d998f8999ab8df723734275638d0bbe461540c)

## Decyzja o wydaniu

| Pytanie | Stan | Wniosek |
|---|---|---|
| Czy kod można przekazać do lokalnej budowy i pierwszej próby? | PASS dla laboratorium, BLOCKED dla instalacji | Zbudować lokalnie, potwierdzić wersje, SDK, prywatny dostęp i podpis. Nie powstał podpisany APK ani jego skrót. |
| Czy można już zapraszać znajomych? | BLOCKED | Najpierw DDA, prywatność, dostęp, rzeczywiste urządzenia i ograniczona próba dwóch kont. |
| Czy grupa 4–6 z głosem została potwierdzona na Quest? | NOT RUN | Wszystkie grupy zakończyły test lokalny. EOS Connect, P2P, RTC, słyszalność i komfort VR są otwarte. |

**Najważniejszy wynik** to dwie ukończone rundy w każdym z pięciu rozmiarów pokoju. Sześć niezależnych procesów gry widziało po pięć pozostałych postaci. Każdy klient odtworzył sygnały testowe przypisane do pięciu postaci. Próba nie używała mikrofonów ani kont Meta i Epic.

[Instrukcja dla Chromebooka i testerów](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/feature/ultimate-23-private-beta/docs/QUEST_BETA_23_PL.md) · [Projekt informacji o danych EN/PL](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/feature/ultimate-23-private-beta/docs/PRIVACY_23_DRAFT.md) · [Cztery kadry z silnika](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/feature/ultimate-23-private-beta/docs/alpha23.jpg)

## 23 • co można razem zagrać

Na stacji prolog **Expeditions → Last Run** można przejść samodzielnie. W prywatnym profilu grupa wchodzi przez **Crew & voice → Private test • adults**. Gospodarz wybiera **Create private room**. Goście pokazują prywatnie swoje identyfikatory produktu EOS. Gospodarz wpisuje EOS ID, goście przyjmują zaproszenie. Po **Ready** wszystkich uczestników gospodarz wybiera **Start**.

Wspólne zadanie na stacji ma 24 sygnały. Każdy uczestnik widzi wskazówkę dla następnej osoby i nadaje własny symbol. Po 12 sekundach dochodzi podpowiedź własnego znaku, więc można skończyć bez mówienia. Termin wynosi 30 sekund na sygnał. Trzeci błąd lub przekroczenie limitu kończy zadanie porażką. Zwycięstwo zapisuje jedną odznakę radio23. Przy rewanżu grupa dostaje nowy przebieg. Czas 10–15 minut to cel projektowy, bez pomiaru dla ludzi. Szybka grupa może skończyć dużo wcześniej.

Port pozostaje osobną aktywnością duetu, wymaga indywidualnych odblokowań oraz obustronnego wyboru. Wspólne zadanie stacji działa też przy różnych zapisach. Nie przeniesiono całego miasta ani dalszych rozdziałów kampanii do sześciu klientów. Laboratorium dla 30 graczy ma osobny protokół i inne warunki.

## A–O • stan prac i dowody

| Etap | Stan i zmienione pliki | Dowód i ograniczenie |
|---|---|---|
| A • wersjonowanie | PASS • osobna gałąź od a5c5b60 | Porównanie drzewa bazowego 284f78c425b7a28407427648e2b7430fe05de13f z kopią roboczą. Kod po drugiej zmianie ma drzewo b60daa1efb69d24e39c2c810dabde97a6d67105f. Zapis tylko na gałęzi zadania. |
| B • konfiguracja | PASS lokalnie, BLOCKED panel • integrations/quest/prepare.py, review.py, deployment.example.json, tools/quest_doctor.py | Zgodne pięć ID z pliku z pustym sekretem. Próba bez SDK zatrzymana przed pytaniem o sekret. Wymagany przegląd dorosłej grupy, aktualnego kodu, prywatnego deploymentu i uprawnień voice. |
| C • identyfikacja | PASS dla logiki, NOT RUN na urządzeniu • diagnostic/profile.json, diagnostic/meta.example.json, android/BagaQuest.kt, native/bridge.cpp | Odczyt Meta ID przed Connect w 118 i osobny profil bez Epic 117. Rozwiązuje zależność między pierwszą listą testerów a budową klienta online. Stary wariant 112 może być zbyt niski do aktualizacji. |
| D • logowanie | BLOCKED dla usług • native/bridge.cpp, runtime/entry.gd, runtime/session.gd | Entitlement, kontrola aktywnego konta, świeży dowód użytkownika, Connect, CreateUser tylko dla InvalidUser z tokenem, wznowienie przez jawne ponowne wejście. Brak dowodu stałości PUID z prawdziwym SDK. |
| E • skład | PASS lokalnie • native/pair.inc, guest_list.hpp, tests/quest/roster.cpp i seats.cpp | Do 6 miejsc. Właściciel na pierwszym miejscu, pozostałe uporządkowane według kanonicznego ID. Do interfejsu trafiają lokalne numery. Test odrzucenia duplikatu, nadmiarowego członka, zmiany właściciela, spóźnionego błędu i nieuprawnionego wejścia. |
| F • zaproszenia | PASS lokalnie, NOT RUN EOS • entry.gd, BagaQuest.kt | Prywatne lobby tylko na zaproszenie. W tej wersji zaprasza gospodarz. Maksymalnie trzy oczekujące, 10 sekund na odpowiedź, anulowanie, ponowienie i sprawdzenie wersji oraz profilu głosu. Wpisywanie 32 znaków i okno Androida wymagają próby w VR. Anulowanie unieważnia lokalną zgodę gospodarza, nie gwarantuje usunięcia już wyświetlonej wiadomości EOS. |
| G • synchronizacja | PASS lokalnie • runtime/arrival.gd, packet.gd, signal_party.gd, entry.gd | Osobne kanały dla pozycji i zdarzeń. Odświeżenie identyfikatora sesji po zmianie składu. Gospodarz rozstrzyga akcje, powtórki i stan rundy. Nowa osoba dostaje bieżący etap, grupa ponawia aktualny sygnał. Odejście gospodarza kończy sesję, bez automatycznej migracji. Utrata kontaktu bez sygnału wyjścia może zakończyć sesję po 12 s gry lub 30 s oczekiwania. |
| H • rozgrywka | PASS dla automatów • signal_party.gd, tests/quest/party23.gd | Wspólny cel, zwycięstwo, porażka, wyświetlanie wskazówek i rewanż. Test starego zapisu oraz kombinacji odblokowanego Portu gospodarza z nowym gościem. Utrzymanie odznaki po utracie sesji. Niezakończona runda nie jest zapisywana po utracie hosta. |
| I • głos | PASS dla próbek, BLOCKED dla RTC • native/voice.inc, BagaQuest.kt, game/scripts/crew.gd, room.gd | Ręczne dołączenie, rozdzielone źródła, głos przy głowie, aktywność mówcy, głośność, wyciszenie pojedyncze i grupowe. Mikrofon początkowo wyłączony. Wymaga zgody, uzbrojenia, zwolnienia i przytrzymania lewego chwytu. Wyjście i zmiana składu wyłączają głos. Brak odsłuchu rzeczywistych osób. |
| J • ochrona graczy | PASS lokalnie, BLOCKED przed udostępnieniem • entry.gd, docs/PRIVACY_23_DRAFT.md | Blokada w prywatnym kliencie kończy połączenie i zatrzymuje dalsze logowanie w bieżącym uruchomieniu. Nie stanowi trwałej blokady konta na serwerze. Zgłoszenie wycisza i wskazuje ręczny kontakt. Doręczenia nie sprawdzano. BoyIsGamer pozostaje jedynym przewidzianym administratorem. Host ani nick nie otrzymują uprawnień. |
| K • testy | PASS • tests/quest/party23.py, party23.gd, party_policy.gd, soak23.gd, tests/audit23.gd, tools/quest_lab.sh | Niezależne procesy, cykle, sieć wirtualna, powrót, odmowa mikrofonu, utrata gospodarza, odrzucenie starego stanu, próba przepełnienia oraz regresja poniżej. |
| L • wydajność i pakowanie | PASS dla zasobów, BLOCKED dla APK • tools/quest_packs.sh, quest_private.sh, frames23.gd, integrations/quest/verify.py | Trzy paczki zasobów, C++ modułów niezależnych, weryfikatory manifestu i testy konfiguracji. Ograniczony Gradle i CMake. Ustawień nie skalibrowano na Chromebooku właściciela. |
| M • Chromebook | PASS w zakresie diagnostyki • docs/QUEST_BETA_23_PL.md | Czysty lokalny klon, kontrola ID, testy profilu, diagnostyka, oczekiwana odmowa bez SDK. Sprawdzono składnię 10 bloków Bash. Nie wykonano interaktywnego podpisu ani instalacji. |
| N • prywatna dystrybucja | PASS plan, NOT RUN dystrybucja • docs/QUEST_BETA_23_PL.md | Próby 1, 2, 4, 5 i 6, osobne konta i sieci, zasady zatrzymania, wycofanie dostępu, instrukcje EN i PL. Bez kontaktowania testerów. |
| O • przekazanie | PASS dokumentacja • README.md, docs/QUEST_PRIVATE_SETUP_PL.md, docs/MULTI_STAGE_23_PL.md, docs/alpha23.jpg | Oddzielna historia na GitHubie. Stara instrukcja oznaczona jako archiwalna. Brak prywatnej konfiguracji, binariów dostawców i APK w zmianach. |

## 23.1 • usunięte błędy z audytu 22

| Obszar | Poprawka | Kontrola |
|---|---|---|
| Undertow | game/scripts/undertow.gd wprowadza zmienność korytarzy w pięciu dotąd stałych miejscach | Dla kolejnych 10 obszarów z 1000 ziaren każdy wykryto 730, 464, 746, 746, 743, 973, 191, 425, 425 i 40 różnych układów. Test dwóch powrotów dla 10 000 przypadków. |
| Choir | frequency_lock.gd rozszerza początki melodii | 18 rozpoznanych sekwencji startowych zamiast 2. |
| Listy w Porcie | night_wire.gd prowadzi do miejsca zatrzymania w zasięgu wskazówki. Można wysiąść i odebrać list. Obraz działa również przy przerwie między dźwiękami. | Przed naprawą 6/9, po naprawie 9/9. Bez automatycznego zaliczenia znajdźki z pojazdu. |
| Wygląd stwora | episodes.gd pobiera zapisany projekt z laboratorium | Zgodność trzech miejsc zapisu i wariantu wejścia do podwodnego odcinka. |
| Telefon i zapis | wire_apps.gd oddziela odczyt poczty od zdobywania oznaczeń | Odczyt ośmiu wiadomości nie zwiększa XP. Dotychczasowe oznaczenia zachowane. Sprawdzono ponowne wczytanie. |
| Język | wire_text.gd, director.gd i night_wire.gd poprawiają zadania, nawigację, dyspozytornię, reputację i skaner | Sprawdzono układy menu dla ośmiu języków i przykładowe polskie teksty. Nowy profil EN przy systemie PL i DE. Część nowego menu online ma warianty EN/PL i angielski tekst zastępczy, okna Androida pozostają po angielsku. |

## 23.2 • testy i wydajność

Środowisko testowe to Debian 13, Godot 4.8 stable 6b1d9928d, Python 3.12.16 i g++ 14.2.0. Renderowanie próbne przez Mesa llvmpipe w OpenGL Compatibility, 1152 × 864, bez XR. Oddzielne katalogi danych i ruch wyłącznie na lokalnej pętli zwrotnej. Poniżej końcowa seria. Pierwsza widoczność oznacza czas od wprowadzenia składu do widoczności wszystkich pozostałych postaci. Podane bajty obejmują ruch wysłany przez pojedynczy adapter w całym teście bez narzutu usług i bez dźwięku.

| Osób | Stan laboratorium | Pierwsza widoczność w ms | Bajty na klienta | Łączny czas ścienny i CPU w s | Quest |
|---|---|---|---|---|---|
| 1 | PASS start, język, solo i odmowa dostępu | — | — | — | NOT RUN |
| 2 | PASS po 1 postaci, 2 wygrane | 396–529 | 7010–8527 | 10,21 / 13,76 | NOT RUN |
| 3 | PASS po 2 postacie, 2 wygrane | 272–1416 | 15 230–20 116 | 12,90 / 28,88 | NOT RUN |
| 4 | PASS po 3 postacie, 2 wygrane | 329–1138 | 21 235–32 319 | 12,18 / 32,63 | NOT RUN |
| 5 | PASS po 4 postacie, 2 wygrane | 291–1963 | 30 645–44 560 | 13,34 / 45,73 | NOT RUN |
| 6 | PASS po 5 postaci, 2 wygrane | 344–1775 | 42 415–70 780 | 15,69 / 74,81 | NOT RUN |
| Próba 7 | PASS osobny proces otrzymał symulowane full. Limity gospodarza sprawdzono niezależnie w C++ i GDScript. | Bez wejścia | 0 | Wliczony w 6 | NOT RUN |

- **Procesy gry.** Wszystkich 20 uczestniczących klientów ukończyło po dwie rundy po 24 sygnały bez pomyłki. Prawdziwe procesy Godot i lokalne UDP przenosiły pozycje i stan zadania. Logowanie, konto i dostawca dźwięku były kontrolowane przez adapter. Automaty znają prawidłowe odpowiedzi.
- **Głos.** Przy sześciu osobach 30 przypisań nadawca–odbiorca. Sygnały o różnych częstotliwościach wstrzyknięto lokalnie po stronie każdego odbiorcy, sprawdzono przypisanie do głowy, liczbę źródeł, wyciszenia i błąd głosu. Test nie mierzył transmisji dźwięku przez UDP, RTC, jakości mowy, echa ani przesłuchu akustycznego.
- **Symulacja sieci.** 1178/1178, 45 wariantów. Dla grup 2–6 testowano 50, 150 i 300 ms, odchylenia do 40 ms, straty 1, 3 i 5%, powtórki i zmianę kolejności. Liczniki generatora to 14 581 komunikatów, 422 utracone, 2016 dodatkowych duplikatów i 5289 zignorowanych dostarczeń. Najdłuższe zakończenie w tej symulacji zajęło 23 s czasu wirtualnego.
- **Cykl życia.** 7724/7724, 20 pełnych cykli połączenie → runda → wyjście na jednej scenie z symulowanymi partnerami. Wyciszenie podąża za osobą po zmianie miejsc. Osobno 20 cykli oczekiwania, anulowania, wygaśnięcia, ponowienia i przepełnienia w C++.
- **Próba ciągła.** PASS po 1800,035 s czasu rzeczywistego. W jednym procesie Godot pracowało sześć instancji logiki sesji i zadania. Zarejestrowano 28 213 kroków, 1128 ukończonych rund gospodarza, 0 wykrytych błędów i 58 400 910 B danych pozycji. Różnica licznika pamięci silnika wyniosła +56 300 B i pozostawała stała w próbkach okresowych. Test nie obejmował renderowania, urządzeń, mikrofonów ani usług. Porównano pliki signal_party.gd, session.gd i packet.gd z końcowym kodem, wszystkie trzy są identyczne.
- **Regresja.** 40 zestawów Godot oraz próba 796 pętli w 120,064 s ze zmianą licznika pamięci o 297 092 B. 21 zestawów Python z istniejącego laboratorium i 8/8 testów konfiguracji Quest. Dziesięć dodatkowych sesji lokalnych bez błędów, w tym cztery z 30 klientami oraz sześć z parą. Nie sumowano nakładających się testów.
- **Prywatny profil.** A/B 520/520, macierz Relay 40/40, zdarzenia 8/8, oba zakończenia Duo22, audyt 10 100/10 100, bezpieczeństwo 167/167, pierwsza instalacja 51/51, Harbor XR 342/342, języki 20 689/20 689, Nightwire 1393/1393, Games22 4811/4811, Port22 536/536 i diagnostyka 20/20. Próby wejścia i XR wykorzystują symulację.
- **Paczki zasobów.** Po zmianie numerów w czystej kopii ponownie uzyskano PASS dla Meta Quest (168 wpisów), Quest ID (172) i Quest Online (184), z kontrolą rozdzielenia skryptów testowych i prywatnych. Rzeczywisty manifest, ELF, 16 KiB, DEX, podpis i zgodność aktualizacji APK pozostają do weryfikacji po lokalnej kompilacji.

### Koszt i ograniczenia pomiarów

Dla sześciu klientów szczyt licznika pamięci silnika na proces wynosił 105 440 420–105 970 446 B. Średni koszt ręcznie wywoływanej funkcji fizyki wynosił 7,894–10,120 ms, największa pojedyncza obserwacja 249,560 ms. CPU jest sumą dla procesów potomnych. Na gospodarzu testowym równolegle działały inne zadania. Wynik nie wyznacza czasu klatki VR. Na stacji widok konta miał 93 wywołania rysowania i 23 048 prymitywów, widok grupy 118 i 79 157, sygnał 126 i 79 269, wyciszanie 124 i 79 297.

Przesył pozycji ograniczono wspólnym budżetem przy zmianie wybranego rozmówcy. Kanał pozycji używa 69 B na pakiet stacji i odstępu 66 ms. Stan zadania zajmuje 28 B. Interfejs grupy sprawdza zmianę treści co 125 ms. Konwersję mono do par zmiennoprzecinkowych przeniesiono do C++ poza blokadę odbioru. Ograniczono wzmocnienie i kolejkę natywną do sześciu ramek na nadawcę. W końcowej próbie adapter miał maksymalnie pięć ramek łącznie. Szerszy format po stronie JNI zwiększa kopiowanie. Potrzebny jest pomiar na Quest 3 i 3S przy pięciu rozmówcach. Cel 72 FPS odpowiada około 13,9 ms na klatkę.

### Usterki podczas prac i powtórki

| Stan początkowy | Naprawa i powtórka |
|---|---|
| Błąd wcięcia skryptu klienta po zmianie obsługi pakietów | Poprawiono blok. Kontrola parsera i 520 testów A/B przeszły. |
| Test sieci odczytywał migawkę po następnej mutacji gospodarza, a jeden skrypt zawierał literówkę | Oddzielono rozsyłanie stanu od kolejnej akcji. Pełne 45 wariantów ponowiono z powodzeniem. |
| Adapter wytwarzał dźwięk przed zgodą na odbiór i zbierał sztuczną kolejkę | Wprowadzono próbki dopiero po włączeniu odsłuchu. Sprawdzono ponownie grupy 2–6. |
| Zlepiony tekst polskiego wyciszenia, słabo widoczne numery graczy | Dodano odstępy. Numer i sygnalizacja mowy są na wysokości klatki piersiowej. Powtórzono renderowanie i kontrolę przypisania postaci do głosu. |
| Stary przegląd nie sprawdzał numeru w panelu. Nowe pytanie przerwało jeden test kreatora | Dodano przypadek odmowy i poprawiono liczbę odpowiedzi. Wynik 8/8. Oddzielono diagnostykę 117 od gry 118. |

### Odtworzenie

Z katalogu repozytorium na komputerze z Godot 4.8, Pythonem 3.11+ i g++ uruchom poniższe polecenia. Pełna próba może być za ciężka dla Chromebooka z małą ilością RAM. Nie uruchamiaj wieloprocesowych prób w trakcie budowania APK.

```bash
python3 tests/quest/check.py -v
bash tools/quest_lab.sh safety first_install harbor_xr languages night_wire games22 port22
bash tools/quest_packs.sh
```

Dłuższa odmiana to `QUEST_SOAK=1 bash tools/quest_lab.sh`. W tym przebiegu długi test uruchomiono osobno w izolowanej kopii tego samego kodu protokołu. Pełną regresję uruchamiano oddzielnymi zestawami z tools/validate_candidate.sh na lokalnych kopiach gry, z osobnym katalogiem danych i kontrolą kodów wyjścia oraz logów. Do kadrów służy tools/frames23.gd w zaimportowanej kopii Quest Online z aktywnym sterownikiem graficznym i osobnym katalogiem wyjścia podanym po `--`. Nie wykonywano instalacji na urządzeniu. Test usb.py posługuje się danymi testowymi.

## Co blokuje dalsze etapy

| Stan | Odpowiedzialność i następna czynność | Test po odblokowaniu |
|---|---|---|
| BLOCKED • SDK i podpis | Właściciel uruchamia diagnostykę na Chromebooku. W środowisku roboczym z wzorcem ID było 32 niespełnionych kontroli, w tym brak nagłówków zaczynając od eos_sdk.h, narzędzi Android, plików podpisu i przeglądu. To wynik środowiska roboczego. | Zbudować wybrany profil, sprawdzić biblioteki, podpis wobec APK 111, SHA-256 i aktualizację z zachowaniem postępu. |
| BLOCKED • wersje i panele | Właściciel sprawdza zajęte numery, pięć ID w panelach, prywatne wdrożenie, uprawnienia, konta dorosłych i widok grupy 1/1. | Prawidłowe konto wchodzi. Konto spoza grupy otrzymuje odmowę. Powrót zachowuje tożsamość. |
| BLOCKED • obowiązki przed dystrybucją | Uprawniona osoba potwierdza DDA, DUC, procesy dostawców, retencję, usunięcie, zasady wieku, politykę oraz odbiór zgłoszeń. | Próbne zgłoszenie bez danych konta, przegląd dostępu i jego odebrania. |
| NOT RUN • EOS i sprzęt | Właściciel i zatwierdzeni testerzy przechodzą procedurę od jednej osoby do sześciu. | Rzeczywisty Connect, relay, gesty, kontrolery, głos w obie strony i cisza po pauzie, powrót, ponowna runda, pomiar wydajności i komfortu. |

Dokumentacja odniesienia obejmuje [grupy i produkt Epic](https://dev.epicgames.com/docs/dev-portal/product-management), [integrację Android](https://dev.epicgames.com/docs/epic-online-services/platforms/android), [zmiany SDK i RTC](https://dev.epicgames.com/docs/epic-online-services/release-notes) oraz [prywatne kanały Meta](https://developers.meta.com/vr/resources/publish-release-channels-add-users/). Przegląd dokumentacji nie potwierdza stanu konta właściciela.
