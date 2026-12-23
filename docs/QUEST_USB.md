# BagaBoo Ultimate 3.1.0-alpha.1 na Quest 3 i 3S

Pakiet prywatny dla osoby testującej. Zawiera APK Android 107, narzędzie do instalacji i lokalny serwer z biblioteką websockets 16.0 w Pythonie. Licencję biblioteki znajdziesz w `server/websockets/LICENSE`. Gra jednoosobowa działa po instalacji bez komputera. Serwer przyda się do testów grupy.

## Zanim zaczniesz

Rozpakuj cały ZIP na komputerze. Potrzebujesz Pythona 3.11 lub nowszego, Android Platform Tools z ADB w PATH lub w Android SDK, trybu programisty w goglach i przewodu USB do transmisji danych. Skrypty nie pobierają narzędzi, nie odinstalowują gry i nie przyznają dostępu do mikrofonu. W razie konfliktu podpisów zachowaj dane starej wersji. Nie usuwaj aplikacji w celu obejścia błędu.

## Instalacja

1. Windows — uruchom `1-Sprawdz.cmd`. Linux — z katalogu paczki uruchom `sh 1-Sprawdz.sh`. Poczekaj na potwierdzenie SHA-256.
2. Podłącz jedno urządzenie, załóż gogle i zaakceptuj debugowanie USB dla zaufanego komputera. Kontrola przed instalacją to `1b-Quest.cmd` lub `sh 1b-Quest.sh`. Sprawdza zgodność i dostępną przestrzeń. Te same kontrole wykonuje instalator. Windows — uruchom `2-Instaluj.cmd`. Linux — wykonaj `sh 2-Instaluj.sh`. Skrypt używa `adb install -r` i próbuje uruchomić grę. Sprawdza wersję i obecność procesu po sześciu sekundach. Obraz VR trzeba ocenić w goglach.
3. Uruchom grę w miejscu z wolną przestrzenią. Trzymaj kontrolery przed sobą, zwolnij gałki i przyciski. Na nowym profilu gra jest po angielsku. Przed startem naciśnij X raz, żeby wybrać polski, albo dwa razy, żeby wybrać niemiecki. W bazie wybierz **Comfort → Language**. Gra zapamiętuje wybór na urządzeniu. B przełącza łagodniejszy ruch i efekty. Po podpowiedzi naciśnij A. W Dzwonnicy użyj lewej gałki, dotknij lewego stroika i po czterech uderzeniach dotknij prawego. Y otwiera menu. W razie dyskomfortu przerwij próbę.

## Pierwsze minuty w 3.1

1. Na ekranie startowym sprawdź oznaczenia L i R. Kreska oznacza brak śledzenia danej ręki. Puść obie gałki i chwyty. Po wyświetleniu podpowiedzi naciśnij A. Jeżeli świat jest zbyt wysoko lub nisko, ustaw głowę w naturalnej pozycji i wybierz **Y → Kalibracja**.
2. Nowy profil ma domyślnie aktywną **Pomoc w duecie**. Przesuń lewą gałkę do przodu. Przy pierwszym stroiku ruch się zatrzyma. Ściśnij lewy chwyt i puść. Jedź dalej do drugiego stroika. Gdy pojawi się sygnał, ściśnij prawy chwyt. Jeżeli się spóźnisz, puść i zaczekaj na kolejne cztery uderzenia. Przejdź przez most lewą gałką. Nadal można dotykać stroików dłońmi. Opcję przełączysz przez Y w Dzwonnicy.
3. Po potwierdzeniu A uruchom `5-Start-VR.cmd` lub `sh 5-Start-VR.sh`. Kontrola szuka sygnałów inicjalizacji OpenXR oraz potwierdzenia sterowania w logu bieżącego procesu. Brak sygnału może oznaczać także wyczyszczenie bufora. Narzędzie nie zapisuje pełnych logów. Widoczność w obu oczach, śledzenie i wygodę sprawdź osobno.
4. Otwórz menu systemowe, wróć, zwolnij kontrolery i ponownie naciśnij A. Upewnij się, że nie ma samoczynnego ruchu. Po ponownym uruchomieniu sprawdź język i odznakę Dzwonnicy. Błąd aktualizacji nie jest powodem do usuwania danych.

## Wspólny pokój bez publicznego hostingu

Zainstaluj tę samą wersję na każdym urządzeniu osobno. Do próby połączenia z jednym zestawem użyj `3-Pokoj.cmd` lub `sh 3-Pokoj.sh`. Okno musi zostać otwarte. Do wspólnej gry przez USB podłącz oba zestawy do tego samego komputera. Odczytaj ich numery lokalnie poleceniem `adb devices`, następnie użyj obu numerów w jednym poleceniu, zastępując NUMER1 i NUMER2.

```sh
python3 tools/quest_usb.py --room --serial NUMER1 --serial NUMER2
```

Na Windows zamiast `python3` użyj `py -3`. Na stacji w obu grach wybierz **Crew & voice → Room over USB** (po polsku **Ekipa i głos → Pokój przez USB**), wpisz te same sześć cyfr z konsoli i zatwierdź OK. Głos i mikrofon są domyślnie wyłączone. Aby rozmawiać, świadomie włącz je w menu. Po oknie zgody Androida sprawdź stan MIC. Serwer nie zapisuje nagrań. Ctrl+C kończy pokój i usuwa tunele utworzone przez ten skrypt. Pliki profili pozostają w katalogu użytkownika komputera.

## Zaproszenie na poziom

Na wybranym poziomie naciśnij Y i wybierz **Crew & voice → Invite to this level** (po polsku **Ekipa i głos → Zaproś na ten poziom**), a potem numer gracza. Drugi gracz widzi numer nadawcy, nazwę poziomu, numer próby i czas. Przytrzymuje X, a następnie naciska A, aby dołączyć, lub B, aby odrzucić. Na komputerze służą do tego J i N. Po 10 sekundach serwer odrzuca zaproszenie. Jednocześnie może czekać jedno zaproszenie przychodzące i jedno wychodzące. Trzy nieprzyjęte próby blokują kolejną dla tej pary w danym kierunku do końca sesji serwera. Akceptacja zeruje licznik. Zmiana mapy przez zapraszającego anuluje oczekujące zaproszenie i zużywa próbę. Zaproszenie na ukryty poziom wymaga osobistego odblokowania u obu graczy. Po dołączeniu do miasta samodzielnie wybierz współpracę lub własne zlecenia.

## Zarządzanie

Skrypt pokoju USB nie przydziela administratora. BoyIsGamer wymaga prywatnego sparowania z bazą hosta. Chroń dane gry i katalog `.station59`. Utrata danych może pozbawić dostępu do profilu. Nie publikuj kodów, identyfikatorów urządzeń, plików profilu ani prywatnych kluczy. Dla niezależnych sieci potrzebny jest host WSS z zaufanym certyfikatem. Zobacz [instrukcję serwera](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/feature/bagaboo-ultimate-quest).

## Zapis wyniku pomiaru na komputerze

W grze wybierz **Komfort → Stan gry** i wyzeruj liczniki. Zagraj w wybrany fragment, po czym w tym samym menu wybierz eksport JSON. Gra zapisuje podsumowanie lokalnie i na Androidzie wysyła osiem liczb do dziennika aplikacji. Bez zamykania gry uruchom na komputerze `4-Raport.cmd` albo `sh 4-Raport.sh`. Zestaw odczytuje ostatni dostępny eksport z bieżącego procesu gry przez ADB. Zachowuje wyłącznie liczniki w nowym pliku `BagaBoo-107-*.json`. Nie wysyła pliku do sieci. Nie zapisuje dziennika, numerów urządzeń, danych kontrolerów ani dźwięku.

Porównaj liczbę klatek i czas z wyświetlaczem gry, aby wykluczyć starszy pomiar. Progi dotyczą odstępów między klatkami aplikacji. P95 i P99 są zaokrąglane w górę do pełnej milisekundy, z ostatnim przedziałem od 250 ms. Jeśli Android nie udostępni wpisu, zanotuj wartości na ekranie. Odczyt USB wymaga potwierdzenia na urządzeniu.

## Co sprawdzić w 3.0

Użyj serwera i gry z tego samego pakietu. Zamknij poprzedni pokój przed uruchomieniem nowego.

- W drugiej kategorii stacji wybierz Podstację 13. Bez połączenia to trening. W pokoju wejdźcie tam minimum we dwójkę. Ekipa musi kolejno zasilić trzy złote pola. Po pięciu sekundach łowca może łapać. Dotknij zbliżeniem sojusznika oznaczonego na niebiesko, gdy łowca odejdzie.
- Po odblokowaniu miasta otwórz pauzę i wybierz **Radio i wyścigi**. Do latarni wchodź pieszo od południa. Przytrzymaj dłoń przy lampie. Próby na czas zaczynaj w garażu w zatrzymanym aucie bez ładunku.
- Sprawdź widoczność paneli na obu oczach. Porównaj grę z łagodnymi efektami i bez nich. Przerwij, jeśli odczuwasz dyskomfort.
