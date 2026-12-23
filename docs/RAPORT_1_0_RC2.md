# BagaBoo Ultimate 1.0.0-rc.2 · raport kandydata na Quest 3S

23 grudnia 2026 · Gałąź `feature/bagaboo-ultimate-quest` · Budżet dodatkowy 0 €

**Rezultat** — zbudowano prywatny, podpisany APK do instalacji i testów sprzętowych. Weryfikacja programowa zakończona. Nie wykonano instalacji na urządzeniu, pomiaru GPU w goglach ani próby mikrofonów. Nie uruchomiono publicznego serwera. Projekt pozostał na swojej gałęzi.

## Zmiany od RC1

| Obszar | Co można sprawdzić |
| --- | --- |
| [Start i sterowanie](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/1e8653dcc2445e3aa14424ed237b24bbc31bd15f) | Rozpoznanie obu kontrolerów, puszczenie chwytów i gałek, potwierdzenie A, kalibracja, zatrzymanie po przerwaniu sesji. Zmiana języka i łagodniejsze efekty przed startem. Dziewięć stron pomocy, statystyki rozgrywki, szybkie połączenie USB. |
| [Martwa Fala](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/66438c44a5b97b31c4696251e7162b6a61c38ee6) | Liczba misji poza podstawowymi dostawami wzrosła z trzech do sześciu. Na desce jest mapa z celami i położeniem patrolu. Na ulicach pojawiły się bramy, oznakowanie, turbiny, latarnia i kolejka nad drogą. |
| [Wyprawy i odkrycia](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/c6ea8c92064c71900fb9aa7f0943b825e0debb66) | Sześć odrębnych sylwetek przeciwników z ruchomymi elementami i wariantami 16 zachowań. Fonoteka zawiera 35 taśm z wypraw i pięć dodatkowych odkryć. Wpisy to dwujęzyczne krótkie historie i sygnały dźwiękowe. Nie ma nagranego dubbingu. |
| [Kod paczki](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/eb8085b9022f17ac1d57a876c59f6eb510af5ee2) | Wersja Android 101, odzyskiwanie zapisu, wskaźnik mówiącej osoby, wygodniejsze wpisywanie kodów i kontrola obu schematów podpisu. |
| [Instalacja i QA](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/835f2e848294c94748fb122037316369c6da940c) | Instalator ADB sprawdza sumę pliku oraz model i wersję aplikacji. Opcjonalny pokój na komputerze wykorzystuje tunel USB. Dodano weryfikację plików ELF, intencji startowej i mapy kontrolerów. |

## Jak działają nowe misje

- **Czarny przypływ** daje 90 sekund na trzy syreny i powrót. W kooperacji gracze współdzielą stan syren. Serwer rozdziela pulę 900 monet między uczestników spełniających reguły. Limit misji odpowiada długości cyklu wody i zaczyna się przy podjęciu misji. Stan wody w świecie ma własny zegar.
- **Pusty fotel** wskazuje fałszywy adres. Postój przez dwie sekundy odsłania właściwy cel. Inni gracze widzą postać przy aucie i oznaczenie kursu. Pomyłka uruchamia pościg.
- **Dwa konwoje** tworzą dwie drużyny w obrębie tego samego serwera. Gracze zapisują się dobrowolnie. Zlecenie czeka do 45 s na drugą osobę. Po rozpoczęciu wygrywa pierwsza drużyna z sześcioma punktami lub lepszym wynikiem po 90 s. Dostawa daje 1, 2 lub 3 punkty. Gracz, który punktował dla zwycięskiej drużyny, dostaje 700 monet, przy remisie 350. W trybie offline rywal jest symulowany zegarem, bez niezależnej jazdy drugiego kierowcy.

## Paczka

| Kontrola | Wynik |
| --- | --- |
| Plik | `BagaBoo-Ultimate-Quest-1.0.0-rc.2.apk` · 28 032 822 B |
| SHA-256 | `7a813b16208f5e0585dd66dc6624ee10a9180698ddc07c739e45971dfbf1d665` |
| Identyfikator | `com.zbyniu20.bagabooultimate` · 1.0.0-rc.2 (101) |
| Platforma | Godot 4.8 stable · ARM64 · minimum API 29 · target 36 |
| Podpis | Ten sam certyfikat testowy co RC1. V3, osobna walidacja od API 24 potwierdza V2 i V3. Prywatny klucz poza repozytorium. |
| Integralność | Kontrola ZIP, brak zduplikowanych nazw, wyrównanie 16 KiB, trzy biblioteki ELF ARM64, 29 skryptów, biblioteka OpenXR, scena startowa i mapa akcji |
| Manifest | MAIN, LAUNCHER i kategoria VR w tej samej aktywności, wymagane śledzenie głowy, wpisy Quest 3 i 3S, internet i mikrofon, kopia systemowa wyłączona |

Eksport zgłosił brak lokalnego demona ADB. Weryfikacja paczki nie wymagała połączenia z goglami. Instalacja aktualizacji z zachowaniem danych wymaga zgodnego podpisu. Długoterminową ciągłość podpisu kolejnych wydań trzeba zabezpieczyć osobno.

## Testy gry

Wykonano zestawy z projektu i powtórzono je na danych z podpisanego APK. Edytor Godot dla Linuksa ładował skompilowane zasoby. Ta procedura nie uruchamia bibliotek Androida. Liczby oznaczają sprawdzenia automatyczne, w tym przypadki generowane.

| Zestaw | Wynik |
| --- | --- |
| Dzwonnica | 59/59 |
| Wspinaczka | 4 częstotliwości kroków, 0 błędów |
| Pościgi | 35 komnat i 16 wzorców, 0 błędów |
| Profile, kopie, trasy i pocztówki | 11 971/11 971 |
| Salon | 64/64 |
| Sesja | 102/102 |
| Kampania | 74/74, w tym 36 tras przy krokach 1/72 i 1/90 s |
| Miasto | Sześć pojazdów i sześć misji, 0 błędów |
| Rozwój | 200 wariantów stroju, cykle, schron, finały, 0 błędów |
| Edytor | Trasy oraz 24 elementy wyposażenia, 0 błędów |
| Wirtualne kontrolery | 19/19, w tym blokada ruchu, start, pauza, powrót po przerwie i oba wyniki obrotu o 45° |
| Odkrycia | 188/188, w tym 40 zapisanych wpisów po ponownym otwarciu profilu |
| Osobna kontrola mapy akcji | 12/12 przypisań lewej i prawej ręki w projekcie oraz eksporcie |
| Instalator | 8/8 prób z symulowanymi odpowiedziami ADB. Osobno sprawdzono SHA-256 prawdziwego pliku. |

Przy testach wypraw automat zna rozwiązania. Testy odkryć ustawiają też gracza w miejscach kontrolnych. Rozgrywka może wymagać poprawek trudności i czytelności po pierwszej sesji człowieka.

## Sesje wieloosobowe

Testy sieciowe uruchomiono ze źródeł na jednym komputerze z Linuksem. Pełni klienci to osobne procesy Godot z logiką scen, bez obrazu VR, z limitem 30 klatek/s i wirtualnym wyjściem dźwięku. Sygnał kontrolny pozwala sprawdzić przesłanie dźwięku. Nie ocenia zrozumiałości rozmowy, echa ani zachowania mikrofonów na goglach.

| Próba | Wynik |
| --- | --- |
| Baza, 30 klientów | 30/30 bez błędu. Każdy klient potwierdził obecność pozostałych 29 awatarów. Jeden wysyłał sygnał, wszyscy 29 odbiorcy potwierdzili odbiór. Cała grupa zaliczyła koncert. |
| Miasto, 30 klientów | 30/30 bez błędu. Klienci widzieli inne auta. 15 graczy współpracowało przy pierwszej skrzyni bez przedwczesnej wypłaty. Pozostałych 15 dostało po 240 monet za indywidualne kursy. |
| Sieć i uprawnienia | Pokoje dla 2, 4 i 30 klientów, odmowa przyjęcia 31. osoby, indywidualne zamki, jedna rola administratora, odmowa kolejnego parowania, usunięcie gracza. |
| Wspólna jazda | Dwa procesy gry zmieniały tryb, widziały pasażera i zaliczyły pierwszy punkt konwoju 1 do 0. Osobno sprawdzono dwóch klientów w pucharze. |
| Scenariusze serwera | 28 indywidualnych zamków, podział 450 + 450 i niezależna wypłata 90 + 0. W napadzie podział po 600, pościg i wczytanie stanu. Puchar objął 16 turniejów po 30 uczestników. |
| Nowe kontrakty | Cztery symulowane osoby i kontrolowany zegar. Podział 450 + 450 przy przypływie, fałszywy adres, ratunek, zwycięstwo konwoju 6 do 1, brak podwójnej wypłaty, limit czasu i rozłączenie. |
| Zakłócenia i szyfrowane połączenie | Symulowane opóźnienie 35–160 ms i pominięcie 25% aktualizacji pozycji. Sprawdzono powrót do pokoju. Dwa lokalne procesy Godot przesyłały sygnał w obie strony przez WSS z tymczasowym certyfikatem i ponawiały połączenie. |

Każdy pokój wymaga serwera. Opcja USB prowadzi do lokalnego komputera. Połączenia przez internet wymagają dostępnego hosta i konfiguracji WSS. Nie uruchomiono stałej usługi ani płatnej infrastruktury. Jedyny administrator BoyIsGamer wymaga prywatnego sparowania na danej stacji. Sam nick nie przyznaje uprawnień.

## Stabilność i obraz

- W ciągu 60,021 s wykonano 867 cykli przejść między wyprawą, bazą i salonem. Pamięć statyczna silnika wzrosła o 64 500 B względem pomiaru po 25 cyklach. Próg testu wynosi 32 MiB. To krótka próba logiki scen. Nie mierzy pamięci GPU ani nagrzewania urządzenia.
- Po wydobyciu zasobów z paczki wykonano dodatkowe próby z obrazem. Sesja uzyskała 116/116, odkrycia 197/197. Powstały 23 kadry. Użyto Mesa llvmpipe i wyłączono XR. Sterownik zgłosił brak możliwości ustawienia synchronizacji pionowej. Portrety przeciwników powstały przez ustawienie modeli przed kamerą w scenach testowych.
- Testy 72 i 90 kroków na sekundę weryfikują logikę przy zadanym kroku. Nie potwierdzają osiągania 72 lub 90 FPS na urządzeniu.

## Warunki przejścia do wydania 1.0

1. Zainstalować paczkę na Quest 3S. Potwierdzić widok stereoskopowy, start OpenXR, prawidłową skalę i kierunek obu dłoni. Sprawdzić powrót po otwarciu menu systemowego i uśpieniu.
2. Przejść Dzwonnicę, wyprawę oraz grę w salonie bez pomocy automatu. Sprawdzić czytelność podpowiedzi i komfort ruchu. Zamknąć grę i potwierdzić stan zapisu po ponownym starcie.
3. Sprawdzić miasto i pościg podczas dłuższej sesji. Zmierzyć rzeczywistą płynność, opóźnienia, pobór energii, pamięć i wpływ nagrzania. Ustalić, czy mapa i znaczniki są czytelne w obu oczach.
4. Połączyć co najmniej dwa zestawy. Sprawdzić USB i sieć, odmowę zgody na mikrofon, rozmowę, wyciszenie, powrót po rozłączeniu, wspólne i samodzielne kursy. Przed otwarciem dużych pokoi powtórzyć test pod obciążeniem na różnych urządzeniach i łączach.
5. Usunąć ewentualne blokady sprzętowe i powtórzyć dotknięte scenariusze. Przed dystrybucją zabezpieczyć trwały klucz podpisu i zdecydować o sposobie utrzymania usługi sieciowej.

[Instalacja i sterowanie](../README.md) · [Historia napraw](BUGFIX_LOG.md) · [Zakres poprzedniego kandydata i etapy 0.3](RAPORT_1_0_RC1.md)
