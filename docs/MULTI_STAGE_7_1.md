# BagaBoo Ultimate 7.1 · raport z prac bez gogli i usług Epic

23 grudnia 2026 · 7.1.0-alpha.1 · Android 109 · Godot 4.8 · docelowo Quest 3 i 3S

**Werdykt** — prywatna zaawansowana alfa do pierwszej instalacji testowej. Największą zmianą dla gracza jest napad, w którym druga osoba może czekać przy alarmie, gdy pierwsza otwiera skarbiec. Dla gospodarza najważniejsza jest możliwość wznowienia wspólnej budowy po zamknięciu serwera.

[Baza 108](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/21a8ab0861a701ed7299dc8991c22f7cf9d40788) · [Kod i testy 109](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/2a27b37fbcb5c42ad5fe591829e82d8a0b96990c) · [Instrukcja USB](QUEST_USB.md) · [Historia 4.0–7.0](MULTI_STAGE_4_7.md)

Prace wykonano na gałęzi `feature/bagaboo-quest-109`. Nie zmieniano `main`, konfiguracji Epic, Meta ani usług produkcyjnych. Eksport i testy wykonano lokalnie. Koszt dodatkowych narzędzi i usług wyniósł 0 €. Gra i serwer wymagają jednej wersji zestawu. Prywatne pakiety, profile i klucze podpisujące pozostają poza GitHubem.

| Etap | Główny rezultat | Szacunkowe ukończenie gry |
| --- | --- | ---: |
| 7.0 | Baza do porównania | 90% |
| 7.1A | Prywatność w Chowanym, ruch, głos i obsługa wolnych odbiorców | 91% |
| 7.1B | Napad, prowadzenie po mieście, patrol i oznaczenia | 92% |
| 7.1C | Trwałość budowli, migracja profilu i narzędzia instalacyjne | 93% |

Ocena jest szacunkiem zakresu prac. Za samą liczbę testów nie doliczam punktów. Nadal nie wiadomo, czy wydajność i komfort na urządzeniach wystarczą do wydania publicznego. Czas potrzebny na ostatnie etapy może być nieproporcjonalnie duży.

## 7.1A · uczciwa runda i głos

- **Chowany**. W 108 szukający nie widział modeli podczas pierwszych 12 sekund, lecz dostawał ich współrzędne i mógł usłyszeć pozostałych. W 109 serwer usuwa pozycje pozostałych z jego widoku i nie przesyła mu ich głosu w czasie odliczania. Oddzielono też zapamiętane wiadomości zależne od roli. Po upływie czasu widok wraca automatycznie.
- **Unieruchomienie**. Wcześniejsza tolerancja błędu pozycji pozwalała małymi krokami przesuwać złapaną postać. W Chowanym i Podstacji 13 serwer zachowuje ostatnią prawidłową pozycję ciała, nadal przyjmując ruch głowy i dłoni. Ostatnie wyjście z pokoju czyści stan Podstacji.
- **Płynność połączenia**. Serwer utrzymuje najwyżej jedną trwającą wysyłkę stanu na odbiorcę. Jeśli poprzednia wiadomość jeszcze się wysyła, kolejny nieaktualny stan zostaje pominięty. Pozostałe osoby nie czekają na zakończenie tej operacji. Po zamknięciu pętli zadania są anulowane i oczekuje się na ich zakończenie. Klient zachowuje ułamek czasu pozostały między wysyłkami pozycji.
- **Głos**. Włączenie ciszy blokuje ponowny start mikrofonu także przy opóźnionej odpowiedzi Androida. Odbiornik sprawdza, czy odtwarzacz wciąż należy do aktualnego modelu. Po zmianie celu można utworzyć go ponownie. Zalegające próbki głosu nie są dokładane do kolejki przy zapełnieniu bufora wysyłkowego od 8192 bajtów. Wyciszenie przez administratora czyści pakiety oczekujące na wysłanie.

[Serwer](../server/station.py) · [Reguły aren](../server/playground.py) · [Głos](../game/scripts/voice.gd) · [Test roli i blokady pozycji](../tests/shelter.py)

## 7.1B · Skarbiec mgły

![Karta, skarbiec oraz alarm. Zasoby wersji 109 na komputerze.](alpha71/vault.jpg)

Ujęcia powstały w Godot na komputerze z zasobów rozpakowanych z podpisanej aplikacji. [Skrypt](../tests/vault.gd) ukrywa interfejs i ustawia kamerę, aby pokazać trzy obiekty zadania. To pogląd na wygląd geometrii oraz oświetlenia. Obraz stereoskopowy i czytelność z fotela kierowcy wymagają próby w goglach.

**Jak zagrać** — w odblokowanym porcie wróć pustym pojazdem do garażu i wybierz **Pauza → Misje → Skarbiec mgły**. Na ukończenie siódmej misji masz 150 sekund. W grze zespołowej wybierzcie ten sam kontrakt, każdy we własnym samochodzie.

| Cel | Czas postoju | Skutek |
| --- | ---: | --- |
| Karta | 1,0 s | Otwiera drogę do skarbca |
| Skarbiec | 1,8 s | Uruchamia pościg |
| Nadajnik | 1,2 s | Wyłącza alarm i kończy pościg |
| Garaż | Powrót | Rozlicza misję jeden raz |

- Gracz musi zatrzymać pojazd we wnętrzu kręgu. Odjazd zeruje niezakończony postój. Krąg kurczy się w miarę postępu. Modele karty, sejfu i nadajnika powstają przy pierwszym użyciu. Ich elementy połączono w większe siatki.
- Wspólny postęp pozwala podzielić się celami. Do garażu musi wrócić uczestnik, który zaliczył cel. Pula 1800 monet jest dzielona między uprawnionych kierowców. W pojedynkę przypada 1800, w parze 900, w trójkę 600. Osoba tylko obecna w pokoju nie otrzymuje udziału.
- W przypadku odejścia ostatniego uczestnika z zaliczonym celem, jeśli inni nadal wykonują kontrakt, ostatni punkt otwiera się ponownie. Ma to zapobiec sytuacji, w której cała ekipa ma już zaliczone cele, lecz nikt nie może dostarczyć łupu.
- Patrol przyspiesza o 20% przy dystansie powyżej 14 m. Przewaga ponad 24 m utrzymana przez 4 s kończy pościg. Wskaźnik pokazuje pozostały czas do ucieczki albo zatrzymania. Tryb łagodnych efektów usuwa miganie syreny i kołysanie znaków.
- Ujednolicono minimapę, oznakowanie na ulicy i wybór celu. W czasie przypływu ślizgacz oraz amfibia nadal mogą odebrać skrzynię w basenie. Punkty położone poza zalanym obszarem pozostają dostępne. Wskazówka sonaru nie zasłania już aktywnego zlecenia.

[Logika lokalna](../game/scripts/tide.gd) · [Reguły serwera](../server/harbor.py) · [Grafika](../game/scripts/harbour_view.gd) · [Próba trzech kierowców](../tests/vault.py) · [Dwóch klientów w grze](../tests/vault_peer.gd)

## 7.1C · budowa, zapis i pierwsza instalacja

1. **Budowa po restarcie**. Zwykły pokój nadal ma planszę tymczasową. Skrót 3b-Budowa uruchamia zapis w nazwanym warsztacie Port w lokalnej bazie SQLite gospodarza. Układ i numer rewizji przetrwają zmianę kodu połączenia i restart serwera. Opcja `--workshop` umożliwia oddzielne miejsca zapisu różnych grup. Wybór tej samej nazwy na tym samym komputerze i w tej samej bazie udostępnia tę samą planszę. Uczestnicy mogą ją edytować. Nie są zapisywane rozmowy, pozycje ani stan trwającej rundy.
2. **Konflikty edycji**. Serwer sprawdza numer wersji w bazie przed zapisem. Druga kopia hosta nie może nadpisać nowszej planszy starszą. Po błędzie bazy wraca poprzedni układ. Próby objęły równoczesne edycje, wymuszony błąd zapisu, osobne nazwy, sześć uszkodzonych rekordów i przypadek wyjścia ostatniej osoby.
3. **Naprawa po próbie restartu**. Początkowo trwały układ odtwarzał się po ponownym uruchomieniu procesu, ale znikał z pamięci po wyjściu wszystkich osób. Test odtworzył błąd. Teraz serwer zachowuje nazwany warsztat także w pustym pokoju i usuwa tylko planszę tymczasową.
4. **Przeniesienie profilu**. Próba zapisu w 108 zakończyła się wynikiem 3/3, a odczytu w 109 wynikiem 10/10. Obejmuje język, komfort, odblokowania, punkt kontrolny, garaż, latarnię, rekord, album, sekret i budowlę solo. Sprawdzono także, że samo uruchomienie gry nie otwiera mikrofonu ani nie dołącza do pokoju.
5. **Raport z gogli**. Po świadomym eksporcie przez gracza narzędzie 4-Raport tworzy pliki JSON i Markdown z ośmiu liczników. Pokazuje odstępy P95 i P99, odsetek klatek ponad budżet 72 i 90 Hz oraz ostrzeżenia o przerwach i krótkiej próbce. To dwa punkty odniesienia. Skrypt nie odczytuje faktycznej częstotliwości wyświetlacza ani nie kopiuje pełnego dziennika. Pliki zapisuje na komputerze użytkownika bez wysyłki do sieci.

[Baza gospodarza](../server/profiles.py) · [Test warsztatu](../tests/workshop.py) · [Aktualizacja](../tests/upgrade.gd) · [Pakiet USB](../tools/quest_usb.py)

## Weryfikacja wydania

| Sprawdzenie | Wynik |
| --- | --- |
| Testy skryptów Godot na zawartości podpisanego APK | 27 scenariuszy. W tym pierwszy start 51/51, goryl 1197/1197, obsługa kontrolerów 26/26, port 21 603/21 603, jazda 12 648/12 648, nowa misja 22/22 |
| Grafika nowej misji | 25/25 w dodatkowym przebiegu z trzema zapisanymi ujęciami. OpenGL w trybie zgodności, Mesa llvmpipe na Linuksie |
| Interfejs | 733 komunikaty w kontrolowanym katalogu i sześć dodatkowych zestawów tłumaczeń obok PL i EN. W silniku 19 965/19 965 kontroli językowych |
| Serwer | 17 zestawów w przebiegu głównym i osobna próba utraty ostatniego kuriera. Sprawdzono między innymi podział nagrody, odrzucenie 31. osoby, izolację prywatnych tras, wyciszenie, wznowienie profilu i 10 s ważności zaproszenia |
| Dwa procesy Godot na scenariusz | Sześć scenariuszy bez błędów. Napad z podziałem po 900 monet, budowa z Infekcją, Podstacja 13, zaproszenia, port i wyścig |
| Trzydzieści procesów Godot na scenariusz | Cztery scenariusze bez błędów. Wspólna budowa z Infekcją, Podstacja 13, synchronizacja grupy oraz ruch w porcie z dźwiękiem |
| Instalator i diagnostyka | 16 testów jednostkowych. Dodatkowo rozpakowanie ZIP, test bez sieci z dwoma klientami, ścieżka ze spacjami, zgodność argumentów poleceń CMD i SH, pierwszy start i aktualizacja z atrapą ADB oraz odmowa instalowania zmienionego APK |

Dwa procesy w teście napadu samodzielnie wybierały opcje menu, otwierały port i podejmowały misję. Trasa samochodów była sterowana skryptem. Test obejmował realną wymianę wiadomości i przyznanie nagrody obu profilom. [Osobna próba utraty kuriera](../tests/vault_recovery.py) zaczyna się od podstawionego stanu zakończonych celów. Weryfikuje powtórzenie alarmu, brak nagrody dla nieuczestniczącego gracza i rozliczenie dokładnie raz. Po zakończeniu głównej serii testy napadu i odzyskania kuriera dodano do stałej listy w skrypcie kontrolnym.

Wyniki sprzętowe pozostają nieznane. Urządzenia nie było na liście ADB. Komunikaty o udanym uruchomieniu w teście instalatora są symulacją. Windows sprawdzono statycznie przez porównanie argumentów poleceń. Wykonano skrypty powłoki na Linuksie.

## Pliki prywatnej dystrybucji

| Plik | Rozmiar w bajtach | SHA-256 |
| --- | ---: | --- |
| BagaBoo-Ultimate-Quest-7.1.0-alpha.1.apk | 29 105 705 | `1238d075dd129c9cb62c7866491226960b7f1c0d02129dfe8220ee0ff5711edb` |
| BagaBoo_7_1_USB.zip | 29 303 047 | `81626fe6c8f17b2b6a168ec4ee0165d46a8d8a7e83c15ff928eb655a99475b2e` |

APK ma podpis testowy v2 i v3, numer wersji 109, trzy biblioteki ARM64 i 46 skryptów. Przeszły kontrole manifestu VR, wyrównania 16 KiB, integralności ZIP oraz zgodności osadzonego APK, instrukcji, narzędzia USB i plików serwera z tym wydaniem. ZIP ma 75 pozycji. Do aktualizacji należy użyć pakietu podpisanego tym samym kluczem. W razie niezgodności podpisu zachować istniejącą aplikację i dane.

## Stabilność i obciążenie połączenia

Próba 120,03 s na komputerze objęła 1135 pętli przechodzenia między poziomami i Salonem. Przyrost pamięci statycznej zgłoszony przez silnik od 25. pętli wyniósł 300 224 bajty. Próg kontrolny to 32 MiB. Próba nie mierzy pamięci GPU, temperatury czy długotrwałej pracy w goglach.

[Test WSS](../tests/voice_load.py) uruchomiono dwukrotnie po zakończeniu innych prób. W każdej serii 30 klientów Pythona korzystało z lokalnego połączenia TLS. Każdy wariant trwał 15 s plus końcowy czas na odbiór. Głos pochodził z syntetycznych ramek po 40 ms. Serwer wybiera do czterech najbliższych mówców bez głosu samego odbiorcy. Mierzono także kolejność pakietów V4 i sumę rozmiarów danych wychodzących do wszystkich klientów.

| Seria | Mówiący | Najniższa średnia | P95 | P99 | Głos odebrany / oczekiwany | Łączny strumień do klientów |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A | 0 | 9,99 Hz | 119,4 ms | 145,8 ms | — | 0,869 Mbit/s |
| A | 4 | 9,99 Hz | 108,7 ms | 125,1 ms | 43 384 / 43 500 | 11,862 Mbit/s |
| A | 30 | 9,98 Hz | 136,7 ms | 212,8 ms | 44 280 / 45 000 | 12,081 Mbit/s |
| B | 0 | 9,98 Hz | 120,4 ms | 140,6 ms | — | 0,867 Mbit/s |
| B | 4 | 9,98 Hz | 125,9 ms | 144,0 ms | 43 500 / 43 500 | 11,882 Mbit/s |
| B | 30 | 9,99 Hz | 125,5 ms | 144,3 ms | 45 000 / 45 000 | 12,268 Mbit/s |

P95 i P99 opisują odstępy między aktualizacjami świata zebrane dla wszystkich klientów. Nie mierzą czasu rozmowy od mikrofonu do słuchawek. Łączny strumień obejmuje dane aplikacji bez narzutu WebSocket, TLS i sieci. W rzeczywistym połączeniu trzeba uwzględnić też przesyłanie danych od uczestników do hosta.

Wszystkie sześć wariantów spełniło dotychczasowe progi 9 Hz, P95 do 150 ms oraz co najmniej 95% oczekiwanych porcji głosu. Przy 30 mówiących uzyskano 98,4% i 100%. W wersji 108 w jednej serii bez głosu wynik wynosił 8,29 Hz i 245,1 ms P95. W dwóch bieżących pomiarach bez głosu ten problem się nie powtórzył. Zmienność między uruchomieniami i P99 sięgające 212,8 ms w najbardziej obciążonym wariancie uzasadniają dalsze testy na osobnych urządzeniach. Z samych prób lokalnych nie można wyciągnąć wniosku, że usunięto wszystkie skoki opóźnień.

## Jak powtórzyć

Przygotować lokalne środowisko według [README](../README.md). Wskazać zaufane paczki w zmiennych powłoki. Właściwy test głosu uruchamiać po zakończeniu symulacji na 30 procesów. Skrypty nie uruchamiają GitHub Actions.

```bash
bash tools/validate_candidate.sh "$APK_109"
bash tools/validate_upgrade.sh "$APK_108" "$APK_109" 7.0.0-alpha.1
python3 tests/bundle.py "$ZIP_109"
python3 tests/kit_smoke.py "$ZIP_109"
python3 tests/voice_load.py --seconds 15
```

## Co pozostaje do weryfikacji

1. Na fizycznych Quest 3 i 3S sprawdzić pierwszą instalację, kalibrację wysokości, obraz w obu oczach, sterowanie, odmowę mikrofonu, odłożenie gogli i wznowienie. W porcie ocenić syreny i komfort pościgu, a w Chowanym brak głosu podczas odliczania.
2. Zebrać pomiary w identycznych miejscach po krótkiej i długiej sesji. Raport z gry opisuje odstępy klatek aplikacji. Do oceny wydajności sprzętu potrzebne są też obserwacje opóźnienia ruchu, nagrzewania i zachowania dźwięku.
3. Po przygotowaniu osobnego środowiska usług sprawdzić dwa urządzenia w różnych sieciach, potem 8, 16 i 30 osób. Publiczne lobby, EOS, Vivox, synchronizacja w chmurze, przejęcie roli gospodarza i praca przez całą dobę pozostają poza tym wydaniem.
4. Przed szerszym udostępnieniem trzeba przeprowadzić próby z ludźmi, przede wszystkim balansu nagród, dostępności wskazówek, niezawodności mikrofonu i moderacji. Lokalne połączenia i testy syntetyczne nie rozstrzygają tych kwestii.
