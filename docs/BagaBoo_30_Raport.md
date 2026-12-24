# BagaBoo Ultimate · Multi-Stage 30 · Zapisy gry

24 grudnia 2026 · Gałąź `feature/ultimate-30-cloud-save` · [baza etapu 29](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/9e1351c8af244654baab328378e1f23caf3d2e9f)

**Stan prac** — zapis lokalny i historia działają w testach Godot 4.8. Integracja Quest jest w kodzie źródłowym. Transfer do usług Epic i odzyskiwanie przez Meta wymagają prywatnej konfiguracji oraz prób na goglach. Nie zmieniano paneli dostawców ani gałęzi main. Koszt prac 0 €. Testy wykonano lokalnie, bez GitHub Actions. Nie zbudowano ani nie opublikowano APK.

## Jak korzysta gracz

W stacji 59 wybierz **Komfort → Zapisy gry**. W angielskiej wersji to **Comfort → Game saves**. Historia pokazuje czas UTC, gwiazdki i XP. Wybierz starszy zapis i potwierdź drugi raz przyciskiem A. B pozwala się wycofać. W wersji skonfigurowanej z EOS możesz też włączyć synchronizację, wymusić odświeżenie albo ją wyłączyć. Wyłączenie zatrzymuje transfery EOS, zachowuje istniejące kopie i powiązanie profilu. Kopie systemowe Meta mają osobne ustawienie w goglach.

Jeśli wersje są różne, menu pokaże **Gogle** i **Chmura**. Sprawdź datę oraz postęp. Wybranie wersji przywraca cały stan łącznie z portfelem i ekwipunkiem. Drugi zapis pozostaje w historii lokalnej. Po zmianie gogli lub ponownej instalacji bez przywróconej kopii Meta, przejdź wprowadzenie do stacji i ponownie włącz EOS. Brak wspólnej historii wymaga świadomego wyboru zapisu.

## Zakres A–I

| Część | Co wdrożono |
|---|---|
| A · Epic | Osobna sesja Meta Entitlement i EOS Connect. Transfer Player Data Storage w porcjach do 64 KiB. Bez zakładania lobby, rozmowy i własnego serwera. |
| B · Zapis | Dziennik gry zatwierdza zmiany lokalnie. Historia obejmuje postęp, punkty kontrolne, odblokowania, XP, sklep, stroje, garaż, zadania, szkolenie i projekty. Synchronizacja następuje w stacji po powrocie do głównego menu, sekcji, zapisów lub po zamknięciu menu. |
| C · Offline | Dziennik i identyfikator ostatniej potwierdzonej wersji stanowią trwałą kolejkę. Kilka szybkich zmian łączy się w najnowszy stan. Po błędzie kolejna próba po ok. 60 s w stacji lub ręcznie. Przy zawieszeniu aplikacji, opuszczeniu stacji lub wejściu do multiplayera sesja ustępuje miejsca grze. |
| D · Konflikty | Odczyt przed zapisem i ponownie po wysłaniu. Przy innej wersji w chmurze gracz wybiera. Potwierdzenie traci ważność po zmianie którejkolwiek wersji. Tylko jawny brak pliku przy pierwszym zapisie pozwala zacząć od zera. |
| E · Historia | Stan bieżący i do trzech wcześniejszych różnych wersji. Limit całej historii 8 MiB, pojedynczego dziennika 4 MiB. Przy przekroczeniu rozmiaru usuwane są najstarsze pozycje historii. Pierwotne pliki awaryjne dziennika pozostają niezależne. |
| F · Meta | Prywatny wariant zawiera reguły Android Auto Backup dla starszego i nowszego Androida. Dozwolony jest tylko plik historii. Przy braku lokalnego dziennika gra odtwarza go z prawidłowej kopii. Harmonogram i dostarczenie pliku zależą od platformy. |
| G · Integralność | Kontrola treści i SHA-256, zapis tymczasowy i zamiana pliku, blokada wysyłki przy zmianie konta. Salda, odznaki i przedmioty są odtwarzane razem. Powtórzenie transferu nie nalicza ponownie nagrody. |
| H · Obsługa | Menu w ośmiu językach. Synchronizacja EOS domyślnie wyłączona. Zapis lokalny i historia działają również w wersji bez SDK. |
| I · Weryfikacja | Testy Godot, C++ i Pythona oraz eksport zasobów opisano poniżej. |

### Granice ochrony

- EOS przechowuje jeden plik `station30.json` na gracza. Mechanizm rozpoznaje rozbieżności podczas odczytu. Nie ma atomowej blokady między dwoma urządzeniami. Dwa niemal równoczesne zapisy mogą się nadpisać. Przed zmianą gogli zaczekaj na potwierdzenie synchronizacji.
- Kontrola spójności wykrywa uszkodzenia. Nie zastępuje niezależnego rozliczania przez serwer. To waluta z rozgrywki. Rozwiązanie nie jest przeznaczone do transakcji za prawdziwe pieniądze.
- Lokalna kopia historii powstaje w stacji i przy zawieszeniu gry. Gwałtowne wyłączenie przed powrotem do stacji może pozostawić starszą kopię w chmurze. Po wznowieniu gra odczytuje ostatni zatwierdzony dziennik. Brak prawidłowego dziennika przy istniejących uszkodzonych plikach wstrzymuje ich nadpisywanie.
- Filtr przenosi określone pola rozgrywki. Język, prywatność, ustawienia urządzenia, powiązanie z kontem, mikrofon, pliki sesji i pamięć podręczna SDK pozostają poza historią. Lokalny plik `station59.json.link` zawiera skrót identyfikatora profilu, stan zgody EOS i punkt odniesienia. Wyłączenie EOS nie usuwa danych u usługodawcy.
- Plik `station59.json.timeline` w katalogu danych aplikacji obejmuje postęp w grze. W wariancie z kopią Meta system może go objąć kopią niezależnie od przełącznika EOS. Przed udostępnieniem gry zaktualizuj opis prywatności o oba przepływy, okres przechowywania i ścieżkę usunięcia danych.

## Uruchomienie na Chromebooku za 0 €

Korzystamy z [bezpłatnej licencji EOS](https://onlineservices.epicgames.com/licensing), [Player Data Storage](https://dev.epicgames.com/docs/epic-online-services/player-and-game-data/player-data-storage-interface/player-data-storage-overview) i [Meta Cloud Backup](https://developers.meta.com/vr/documentation/native/ps-cloud-backup/). Nie jest potrzebny płatny hosting, baza danych, subskrypcja ani karta do usługi chmurowej.

1. Pracuj w kopii tej gałęzi, z lokalnymi narzędziami, SDK i podpisem przygotowanymi według [instrukcji prywatnej bety od kroku 2](QUEST_BETA_26_PL.md). Pomiń pobieranie starej gałęzi. Wymagany jest także nagłówek `eos_playerdatastorage.h`. Zachowano dotychczasowy profil 121. Przed kompilacją potwierdź, czy ten kod jest nadal wolny w kanałach Meta.
2. W Epic Developer Portal sprawdź prywatne wdrożenie BagaBooQuestTest, obowiązek zalogowania gracza oraz uprawnienia Player Data Storage do odczytu i zapisu własnych plików. Zachowaj ograniczenia grupy dorosłych testerów. Nie nadawaj klientowi uprawnień zaufanego serwera.
3. W Meta Developer Dashboard otwórz **Development → Cloud Storage** i sprawdź **Enable Automatic Cloud Backup**. Sprawdź też zgodę użytkownika w goglach. Ręczna instalacja APK nie stanowi dowodu, że usługa kopii działa.
4. W katalogu głównym projektu ustaw poniższe ścieżki poza repozytorium i uruchom przegląd. Zamiast `voice` można używać `online` we wszystkich poleceniach dla wariantu bez głosu.

```bash
export QUEST_CLOUD_FILE="$HOME/.config/bagaboo-quest/station30.cloud.json"
export QUEST_REVIEW_FILE="$HOME/.config/bagaboo-quest/station30.deployment.json"
export QUEST_OUT="$HOME/.config/bagaboo-quest/build30-voice"
bash tools/quest_beta.sh review voice
bash tools/quest_beta.sh check voice
```

Przy pierwszym uruchomieniu PDS kreator po potwierdzeniu tworzy lokalnie losowy klucz o długości 32 bajtów. W kolejnych wersjach używaj **tego samego pliku chmury**. Dla istniejącego wdrożenia z zapisami wskaż dotychczasowy klucz. Zachowaj bezpieczną kopię. Plik przeglądu i katalog wyjściowy muszą mieć nowe nazwy przy kolejnej kompilacji. Dla klienta, przeglądu i klucza zachowaj prywatne uprawnienia 600. Klucz PDS jest dostępny klientowi w prywatnym APK, więc nie może służyć jako sekret serwerowy. Nie publikuj plików konfiguracyjnych ani APK w publicznym repozytorium.

Po pomyślnym sprawdzeniu zależności wykonaj lokalnie poniższe polecenia.

```bash
bash tools/quest_beta.sh build voice
bash tools/quest_beta.sh verify voice
```

Bez zmiennej `QUEST_CLOUD_FILE` i z dotychczasowym zwykłym przeglądem kompilacja zachowuje profil bez chmury. Wariant diagnostyczny nie używa PDS. Weryfikator dla wersji z chmurą porównuje uprawnienia, odwołania w manifeście i dokładną listę dozwolonych plików obu reguł kopii w APK.

## Wyniki lokalne

| Test | Wynik |
|---|---|
| Cloud30 z symulacją transportu EOS | 83/83 |
| Save29, Continuity, pierwsza instalacja | 23/23, 271/271, 78/78 |
| Garderoba i samouczek | 78/78, 1872/1872 |
| Trasy i profil, World29 | 11 971/11 971, 1120/1120 |
| Języki, bezpieczeństwo rozgrywki | 21 033/21 033, 167/167 |
| Crew29, Field26, A/B, polityka grup | 298/298, 774 645/774 645, 520/520, 1178/1178 |
| Python, konfiguracja i kontrola wstępna Chromebooka | 11/11 oraz 4/4 |
| C++17 z UBSan i atrapami funkcji EOS | OK |
| Wyeksportowane zasoby Godot z dołączoną warstwą Quest | Cloud30, Crew29, World29, Academy28 i Style28 przeszły ponownie |

W trakcie prac uzupełniono brakujące tłumaczenia, zabezpieczono sytuację zniknięcia kopii w czasie wyboru, dodano kontrolę powiązania klucza z przeglądem i poprawiono błędne oczekiwanie dotyczące wcześniejszego salda w teście. Sprawdzono rzeczywisty kod sklepu, utratę potwierdzenia, zmianę stanu podczas wysyłania, awarie zapisu, ponowienie, uszkodzone pliki, zmianę konta i odtworzenie z samej historii. Liczby w tabeli oznaczają sprawdzenia wykonywane w testach, w tym powtarzane kroki symulacji.

Testy Pythona i natywnej obsługi porcji można powtórzyć bez kont i sieci.

```bash
python3 tests/quest/check.py
python3 tests/quest/preflight24.py
g++ -std=c++17 -Wall -Wextra -Werror -pedantic -fsanitize=undefined tests/quest/storage30.cpp -o /tmp/bagaboo-storage30
/tmp/bagaboo-storage30
```

Dla Cloud30 użyj kopii projektu z warstwą Quest przygotowaną przez `prepare.wire`, zaimportowanymi zasobami oraz odrębnym katalogiem danych testowych. Przykład po przygotowaniu kopii i ustawieniu zmiennej `QUEST_GAME` na jej katalog z project.godot.

```bash
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path "$QUEST_GAME" --xr-mode off --script "$PWD/tests/quest/cloud30.gd"
```

## Weryfikacja przed udostępnieniem

Nie było tu SDK dostawców, Android NDK, dostępu do prywatnych paneli ani fizycznego Questa. Testy z atrapami nie sprawdzają zgodności binarnej z SDK. Po kompilacji prywatnej zweryfikuj logowanie, zapis oraz odczyt na drugim urządzeniu, faktyczną ścieżkę pliku historii w katalogu files, ograniczenie kopii do tego pliku i odtworzenie Meta na koncie testowym. Sprawdź zakup bez sieci, konflikt po ponownym połączeniu, przerwanie transferu przy wejściu do multiplayera i czas klatki na Quest 3S. Do próby reinstalacji użyj konta testowego z potwierdzoną kopią. Nie usuwaj jedynego zapisu gracza.
