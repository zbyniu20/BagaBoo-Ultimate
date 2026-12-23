# BagaBoo Ultimate · Zaginiona sekunda

**Raport prac od 0.2.0 do 1.0.0-rc.1**
23 grudnia 2026 · Godot 4.8 stable · gałąź `feature/bagaboo-ultimate-quest`

Kandydat służy do sprawdzenia gry na Quest 3S. Prace i próby przeprowadzono bez urządzenia. Nie poniesiono dodatkowych kosztów, nie uruchomiono płatnego hostingu ani publicznego pokoju. Testy korzystały z lokalnych procesów. Nie scalono gałęzi z główną.

## Co się zmieniło

| Etap i źródła | Funkcje dostępne w tej wersji | Granica zakresu |
| --- | --- | --- |
| [0.3 A](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/43b202310cfaf3acf96a8ac5f400450fbbe1506c) | Chwyt dwiema rękami, lina, soczewka i gniazdo, odbicie od poręczy, mniejsze kroki obliczania ruchu. | Ruch jest ograniczony geometrią tras. Nie ma pełnej symulacji masy całego ciała. |
| [0.3 B](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/ef2044b4db584691ead2e9be1c100e02ccad8871) | Spacer po stacji, siedem stanowisk, animacja chwytu i łokci, materiały, lampa, mgła. | Stanowiska otwierają funkcje i menu w jednej bazie. |
| [0.3 C](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/0afa4eb98d03eb8c46925ccba0ad0262496ea79f) | Rozwinięcie 35 tras po prologu, boczne komnaty, pieczęcie, 16 zachowań prześladowcy i cztery odmiany efektów. | Trasy mają wspólne moduły. Przeciwnicy współdzielą model i reagują na hałas z mechaniki gry. Mikrofon służy rozmowie. |
| [0.3 D](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/b3b2cceeca827f1739b1f720a971620ed2772341) | Trwałe profile na hoście, ponowne dołączenie, zgłoszenia i ograniczenie głosu. Wspólny cel pościgu, wabiki oraz ochrona latarni przez 25 s. | Serwer synchronizuje część zagrożeń. Poszczególne cele wypraw, niektóre zdarzenia i pozycja po powrocie pozostają lokalne. |
| [0.3 E](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/e8a5005422b137197b9fb1586e23b3dad037589c) | Sześć aut, garaż, trzy ulepszenia, parkowanie, ruch pieszo, dostawy, dwaj kurierzy i napad. Patrol podąża śladem pojazdu. | Miasto ma kompaktowy układ ulic. Kontrakty, przypływ i pościg są uproszczone. |
| [0.3 F](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/9c42b6a06c9e31d76a299a2bff3a06a3a9870449) | XP, rangi, osiągnięcia, rozwój schronu, znaleziska, garderoba, trzy zakończenia. | 200 wariantów powstaje z 10 modeli i 20 kolorów. Finały mają postać krótkich komunikatów z dźwiękiem. |
| [0.4](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/856a8613c1817b06fb0885440ad2ddf41a6df73f) | Stacje gestów, sześć wątków radiowych, wskazówki i generowane tło dźwiękowe. | Teksty i synteza dźwięków bez dubbingu. |
| [0.5](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/bdb60c26e6c09dacb5c8a2f15b63b16de8580a28) | Puchar Stacji, wspólny start i układ próby, wyniki, test szyfrowanego połączenia i powrotu do pokoju. | 16 gier korzysta z dwóch celów. Wyniki turnieju zależą częściowo od klienta i nie przyznają waluty serwera. |
| [0.6](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/fbc134463ae11b1f5e3dfee6d24915231d4c79fe) | 24 elementy wyposażenia na dwa miejsca. Montażownia z cofaniem, próbą przejścia i kodem do przekazania. | Edytor składa trasy z kierunków, bez wspólnej edycji na żywo. |
| [0.9](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/009d9a7964072f7d9d5b919d25911683873f426e) | Łączenie nieruchomych części awatarów i aut, ponowne użycie siatek, ustawienia komfortu, hamowanie po utracie aktywności, lewa gałka w prologu. | Cienie lampy w XR są domyślnie wyłączone. Brakuje pomiarów wydajności GPU gogli. |
| [RC1](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/87fc45113843a8329af5c48e333cb494f8412466) | Wersja Android 100, walidacja zawartości pakietu, poprawka pozycji pojazdu po opóźnieniu. | Paczka testowa, do sprawdzenia po instalacji. |

## Zasady rozgrywki

- W sześciu światach jest po pięć tras podstawowych oraz jedna ukryta. W sumie to 36 tras z Dzwonnicą, a poza nimi jest jeszcze osobne miasto. Dziennik nagradza trzy aktywności dzienne we wskazanej kategorii oraz siedem różnych aktywności w tygodniu. Zegar korzysta z UTC.
- Każde z siedmiu ukrytych wejść ma krótką wskazówkę i sześć kroków. Serwer przydziela graczom różne pełne sekwencje i weryfikuje kolejne odpowiedzi. Konkretna cyfra może się powtórzyć. W grze offline wyniki zależą od lokalnego profilu, więc osobne instalacje mogą mieć identyczne zadanie. Gracze mogą wyjaśnić sobie metodę. Brakuje próby czytelności i trudności z grupą docelową.
- W mieście swobodna gra i współpraca są dostępne w jednym pokoju. Można jechać z pasażerem, rozdzielać się, wracać do garażu i zmieniać kontrakt. Wspólny cykl wody trwa 90 s, ostatnie 24 s to przypływ. Wspólny napad ma limit 150 s. Indywidualne i grupowe rozliczenia prowadzi serwer, w trybie offline stan prowadzi gra.
- Głos jest opcjonalny. Serwer przekazuje ramki mono 12 kHz po 40 ms, maksymalnie od czterech pobliskich mówców. Uczestnik może wyciszyć i zgłosić osobę. Po utracie aktywności aplikacja wyłącza nadawanie. Nie zmierzono zrozumiałości rozmów i echa z mikrofonów gogli.
- Operator może jednorazowo przypisać profilowi rolę BoyIsGamer. Kod z prywatnego terminala ma dziesięć cyfr, 120 s ważności i limit pięciu prób. Rola jest trwała w bazie danego serwera. Dostęp obejmuje wyróżnienie, zmianę rozmiaru, ukrycie, podwójną szybkość na trasie, usuwanie z pokoju, ograniczenie głosu i wgląd w zgłoszenia. Faktyczne urządzenie właściciela nie było parowane.
- Dane lokalne i dane pokoju są odrębne. Dostęp do serwera opiera się na losowym identyfikatorze uwierzytelniającym przechowywanym w danych aplikacji. Baza SQLite zawiera jego skrót oraz stan gracza. Po powrocie w ciągu 120 s na ten sam działający serwer można odzyskać rozwiązane bramki. Ustawienia pokoju, wszystkie pozycje i trwające misje nie są zapisywane jako pełna migawka gry.

## Kompilacja

| Pozycja | Wynik |
| --- | --- |
| Punkt kontrolny 0.3.0 | 27 978 656 B, SHA-256 `71284c4d9b6ea06b7a3327890f6c49ef2c76bbbc694942c3d6f0af041bc0b0cb` |
| APK RC1 | 27 995 340 B, SHA-256 `1d8f14d8a3d12f5f2561f4192c6b0ff438aa9f494f97c39071dad01ebacb6a18` |
| Android | `com.zbyniu20.bagabooultimate` · 1.0.0-rc.1 (100) · arm64-v8a · min. 29 · target 36 |
| Pakowanie | Godot 4.8 stable 6b1d9928d, OpenXR Loader 1.1.65, kontrola ZIP i wyrównania 16 KiB |
| Podpis | Weryfikacja V3, dodatkowa kontrola od API 24 potwierdza V2 i V3. Klucz testowy poza repozytorium. |
| Manifest i pliki | Kategoria VR, śledzenie głowy, wpisy Quest 3 i 3S, internet i mikrofon, biblioteki Godota i OpenXR, mapa akcji, model, sceny i skrypty |

Podczas eksportu edytor zgłosił brak połączenia z lokalnym ADB. Kompilacja i sprawdzenie pliku zakończyły się poprawnie. Nie wykonano instalacji. Podpis testowy nie zapewnia możliwości podpisywania przyszłych wersji po utracie klucza.

## Testy powtarzalne

Dziesięć zestawów wykonano z projektu przed eksportem oraz z zasobów rozpakowanych z podpisanego APK. Drugi przebieg uruchamia skrypty w Godocie na Linuksie. Nie wykonuje natywnego kodu Androida. Liczby odnoszą się do asercji, część z nich to automatycznie generowane przypadki.

| Próba | Wynik | Co sprawdzono |
| --- | --- | --- |
| check | 59/59 | Dzwonnica, echo i odznaka |
| grapple | 0 błędów | Chwyty, ruch, utrata śledzenia, kroki 45, 72, 90 i 120 Hz |
| haunt | 0 błędów | 35 komnat i 16 wzorców zachowania |
| routes | 11 969/11 969 | Trasy, profil, 10 000 kodów pocztówek i zadania bramek |
| arcade | 64/64 | 16 gier, reguły i wyniki |
| session | 102/102 | Sceny, menu, zdalne awatary, głos syntetyczny, komfort, utrata aktywności |
| journey | 74/74 | Przejście od świeżego profilu, po 36 tras przy krokach 1/72 i 1/90 s |
| tide | 0 błędów | Sześć aut, modyfikacje, trzy zlecenia oraz garaż |
| progression | 0 błędów | Ubrania, cykle nagród, schron, zakończenia |
| editor | 0 błędów | Budowanie, cofanie, błędne układy, odtworzenie i 24 elementy wyposażenia |

Automat przejścia podaje ruchy dłoni, chwyty i odpowiedzi, które zna z logiki zadania. Potwierdza możliwość ukończenia tras w tym modelu. Nie mierzy liczby klatek ani wygody i zrozumiałości instrukcji.

## Integracja sieciowa

Pomiary dotyczą jednego komputera z Linuksem. Próby z pełnymi scenami używają procesów Godota bez grafiki i z limitem 30 FPS na proces. W grze fizyka jest skonfigurowana na 90 Hz. Żadna z tych wartości nie opisuje rzeczywistej płynności w goglach.

| Test | Przebieg i wynik |
| --- | --- |
| network.py | 2, 4 i 30 niezależnych procesów z transportem gry. Potwierdzono indywidualne bramki, pozycje, koncert, uprawnienia, odrzucenie ponownego użycia PIN-u i odmowę 31. miejsca. |
| port.py | Symulowany zegar, czterej gracze, 28 bramek. Zaproszenie pasażera, wyjście i rozłączenie. Wspólny kurs dał 450 + 450, samodzielny 90 + 0. Dodana próba opóźnienia pozycji o 600 ms. |
| raid.py | Trzy profile, zakup, zapis i ponowne wczytanie, pościg i przechwycenie. Wypłata 600 + 600 za wspólny napad. |
| reconnect.py | Wznowienie, trwały jedyny właściciel, ograniczenia uczestnika i wspólne zagrożenie. Syntetyczne opóźnienia 35–160 ms i pominięcie 25% aktualizacji pozycji w teście logiki. |
| tls.py | Dwaj klienci Godota przez lokalny WSS, tymczasowy certyfikat w środowisku testowym, powrót do pokoju i dwukierunkowe ramki głosu. |
| cup.py | 16 prób po 30 zgłoszeń, odliczanie, odrzucenie przedwczesnego wyniku i duplikatu, wygaśnięcie. |
| city_peer i cup_peer | Po dwa pełne procesy. Sprawdzono wspólny pojazd, zmianę kontraktu oraz wynik tej samej próby w pucharze. |
| full_peer, 30 graczy | Po poprawie synchronizacji scenariusza 30/30 procesów potwierdziło wspólny koncert. Każdy klient miał 29 zdalnych awatarów. Jeden wysyłał sygnał testowy, pozostali potwierdzili odbiór. Sprawdzono usunięcie postaci po wyjściu. |
| traffic, 30 graczy | 30/30 procesów otworzyło bramkę, zobaczyło pozostałe auta i pokonało drogę do ładunku oraz z powrotem. 15 niezależnych kierowców otrzymało po 240. W kooperacji grupa zaliczyła pierwszą z trzech skrzyń, bez przedwczesnej wypłaty. |

Pierwszy przebieg zestawu zatrzymał się na próbie 30 pełnych scen. Kolejne uruchomienia ujawniły błędy wątków silnika, a po zmianie sterownika dźwięku na Dummy wszystkie procesy zgłosiły synchronizację, lecz 11 nie przeszło kontroli zamknięcia. Przy kolejnej próbie jeden z graczy nie zdążył sprawdzić liczby postaci przed wyjściem pozostałych. [Zmiana scenariusza](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/59828e1ffb359e79e120fdba5861c6f7b94b9e27) synchronizuje rozpoczęcie i koniec próby oraz rejestruje wynik każdego klienta. Powyżej podano wyniki poszczególnych prób i powtórek na wirtualnym wyjściu ALSA. Pozostaje ryzyko niestabilności przy równoczesnym starcie i zamykaniu wielu procesów. Szczegóły w [historii usterek](BUGFIX_LOG.md).

## Obraz i zmiany scen

Wykonano dodatkowe 116/116 kontroli z aktywnym renderowaniem, w tym zapis 14 kadrów. Użyto plików z APK i programowego OpenGL Mesa llvmpipe. Sterownik zgłosił brak możliwości zmiany V-Sync. Wersja komputerowa pokazuje klawisze. Widok zespołu na zdjęciu pochodzi z ustawienia sztucznych pozycji awatarów, niezależnie od testu sieciowego.

Test `endurance.gd` przeprowadził 787 cykli wyprawa → baza → salon w ciągu 60,134 s. Różnica od pomiaru po 25. cyklu wyniosła +600 bajtów według licznika pamięci statycznej silnika. To krótka próba bez grafiki. Nie obejmuje pamięci GPU, temperatury ani zużycia energii.

## Pozostałe różnice względem koncepcji

Kandydat obejmuje podstawową pętlę gry. Kampania korzysta z powtarzalnych elementów scenografii, celów i zachowań. Opowieść, animacje i finały są krótsze niż w koncepcji. Zakres nie obejmuje wszystkich planowanych scen fabularnych, unikatowych stworów i interakcji. Miasto ma sześć nazwanych stref na wspólnej siatce ulic. Brakuje rozbudowanych wnętrz, wielopoziomowych dróg, osobnych sesji „Dwa konwoje” i „Pusty fotel” oraz pełnego podziału ról w napadzie. Publiczne udostępnienie wymaga dalszej ochrony młodszych graczy, kontroli klienta i testów obciążenia na różnych łączach. Zadeklarowany koszt 0 € dotyczy wykonanych prac. Dostępność całodobowego hosta dla 30 uczestników bez kosztów nie została potwierdzona.

## Warunki po otrzymaniu Quest 3S

1. Potwierdzić instalację, pierwsze uruchomienie, obraz w obu oczach, pozycję głowy i mapowanie Touch. Sprawdzić nowy profil i zapis po ponownym uruchomieniu.
2. Przejść Dzwonnicę, wykonać kalibrację, spróbować ruchu dłońmi, gałką i na linie. Sprawdzić czytelność gestów, tropu oraz działanie po uśpieniu i utracie śledzenia.
3. Zmierzyć rzeczywistą płynność, opóźnienie, czas klatki CPU i GPU, pamięć i temperaturę podczas dłuższej gry w bazie, na trasach i w mieście. Ocenić komfort skrętu i pościgu.
4. Na dwóch urządzeniach w różnych sieciach przetestować prywatny pokój WSS, pozycje, zasięg głosu, wyciszenie, zgodę i odmowę mikrofonu, powrót do pokoju, osobne bramki i przejazd pasażera. Potem zwiększać liczbę uczestników do 30.
5. Udokumentować problemy, wprowadzić poprawki i powtórzyć próby przed uznaniem wersji za stabilną.

[Budowa i sterowanie](../README.md) · [Stan projektu](PROJECT_STATE.md) · [Skrypt walidacyjny](../tools/validate_candidate.sh)
