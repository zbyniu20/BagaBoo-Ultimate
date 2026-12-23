# BagaBoo Ultimate 20.0.0-alpha.1 na Quest 3 i 3S

Pakiet prywatny dla osoby testującej. Zawiera APK Android 111, narzędzie do instalacji i lokalny serwer z biblioteką websockets 16.0 w Pythonie. Licencję biblioteki znajdziesz w `server/websockets/LICENSE`. Gra jednoosobowa działa po instalacji bez komputera. To wydanie 13+ do gry solo. APK nie ma uprawnień sieci i mikrofonu. Kod serwera jest do prób na komputerze. Nie uruchamiaj go w celu połączenia z tym APK.

## Zanim zaczniesz

Rozpakuj cały ZIP na komputerze. Potrzebujesz Pythona 3.11 lub nowszego, Android Platform Tools z ADB w PATH lub w Android SDK, trybu programisty w goglach i przewodu USB do transmisji danych. Skrypty nie pobierają narzędzi, nie odinstalowują gry i nie przyznają dostępu do mikrofonu. W razie konfliktu podpisów zachowaj dane starej wersji. Nie usuwaj aplikacji w celu obejścia błędu.

## Instalacja

1. Windows — uruchom `1-Sprawdz.cmd`. Linux — z katalogu paczki uruchom `sh 1-Sprawdz.sh`. Poczekaj na potwierdzenie SHA-256.
2. Podłącz jedno urządzenie, załóż gogle i zaakceptuj debugowanie USB dla zaufanego komputera. Kontrola przed instalacją to `1b-Quest.cmd` lub `sh 1b-Quest.sh`. Sprawdza zgodność i dostępną przestrzeń. Te same kontrole wykonuje instalator. Windows — uruchom `2-Instaluj.cmd`. Linux — wykonaj `sh 2-Instaluj.sh`. Skrypt używa `adb install -r` i próbuje uruchomić grę. Sprawdza wersję i obecność procesu po sześciu sekundach. Obraz VR trzeba ocenić w goglach.
3. Uruchom grę w miejscu z wolną przestrzenią. Trzymaj kontrolery przed sobą, zwolnij gałki i przyciski. Na nowym profilu gra jest po angielsku. Przed startem naciśnij X raz, żeby wybrać polski, albo dwa razy, żeby wybrać niemiecki. W bazie wybierz **Comfort → Language**. Gra zapamiętuje wybór na urządzeniu. Przy braku kategorii wieku obowiązują łagodne efekty. Przycisk A oznacza potwierdzenie wieku co najmniej 13 lat. Nie podawaj daty urodzenia. Po podpowiedzi naciśnij A. W Dzwonnicy użyj lewej gałki, dotknij lewego stroika i po czterech uderzeniach dotknij prawego. Y otwiera menu. W razie dyskomfortu przerwij próbę.

## Pierwsze minuty w 20.0

1. Na ekranie startowym sprawdź oznaczenia L i R. Kreska oznacza brak śledzenia danej ręki. Puść obie gałki i chwyty. Po wyświetleniu podpowiedzi naciśnij A. Jeżeli świat jest zbyt wysoko lub nisko, ustaw głowę w naturalnej pozycji i wybierz **Y → Kalibracja**.
2. Nowy profil ma domyślnie aktywną **Pomoc w duecie**. Przesuń lewą gałkę do przodu. Przy pierwszym stroiku ruch się zatrzyma. Ściśnij lewy chwyt i puść. Jedź dalej do drugiego stroika. Gdy pojawi się sygnał, ściśnij prawy chwyt. Jeżeli się spóźnisz, puść i zaczekaj na kolejne cztery uderzenia. Przejdź przez most lewą gałką. Nadal można dotykać stroików dłońmi. Opcję przełączysz przez Y w Dzwonnicy.
3. Po potwierdzeniu A uruchom `5-Start-VR.cmd` lub `sh 5-Start-VR.sh`. Kontrola szuka sygnałów inicjalizacji OpenXR oraz potwierdzenia sterowania w logu bieżącego procesu. Brak sygnału może oznaczać także wyczyszczenie bufora. Narzędzie nie zapisuje pełnych logów. Widoczność w obu oczach, śledzenie i wygodę sprawdź osobno.
4. Otwórz menu systemowe, wróć, zwolnij kontrolery i ponownie naciśnij A. Upewnij się, że nie ma samoczynnego ruchu. Po ponownym uruchomieniu sprawdź język i odznakę Dzwonnicy. Błąd aktualizacji nie jest powodem do usuwania danych.

## Próba nowej zawartości 14–20

1. **Salon**. Na końcu listy znajdziesz Kręgle na molo, Księżycowe kosze i Ruchome tarcze. Ustaw tor lewą gałką w bok. Naciśnij A albo zbliż dłoń do piłki, zaciśnij chwyt i zwolnij go podczas krótkiego ruchu do przodu. Nie wypuszczaj kontrolera. Sprawdź obie dłonie, pauzę i wznowienie. Po ośmiu rzutach naciśnij A, aby zagrać ponownie.
2. **Wyprawy**. Na zwykłej trasie otwórz pauzę i wybierz Nocny rytuał. Odszukaj krąg z okiem. Wykonaj trzy polecenia. Przy naprzemiennych gestach opuszczaj kolejno lewą, prawą i lewą dłoń, drugą trzymaj wyżej. Przy cofaniu najpierw podejdź pod oko, potem użyj gałki i zachowaj kierunek patrzenia. Rytuał jest opcjonalny. Sprawdź także poprzednią ścieżkę bez tego dodatku.
3. **Port po rozwiązaniu siódmej zagadki**. Zamknij telefon, wyłącz wyścig lub poszukiwanie i zakończ dostawy. Zatrzymaj auto i wybierz Wysiądź. Szukaj drzwi od południa budynku. Podejdź do progu i naciśnij A. Pieczęć jest na wprost, winda po prawej. Na tarasie żółte pole zmienia przystanek, turkusowe przy wagoniku przenosi do dzielnicy. Auto zostaje przy miejscu startu. Do odszukania auta służy Telefon. Powrót bez ładunku przenosi do garażu.
4. **Na ulicy**. Podejdź do przechodnia i wybierz A, gdy pojawi się prośba o odprowadzenie. Trzymaj się blisko niego. Osobno sprawdź pauzę i Zlecenia dzielnicy. Przy handlu koszt jest pobierany od razu. Po zabraniu szyfru zniknij z pola widzenia patrolu na cztery sekundy. Jedno zadanie naraz. Przerwanie nie zwraca opłaty za towar.
5. **Powrót do gry**. Otwórz menu systemowe w trakcie rzutu, w budynku i podczas jazdy. Sprawdź wznowienie bez dodatkowego rzutu lub przyspieszenia. Zamknij grę po zdobyciu pieczęci i rekordu. Uruchom ją ponownie na tym samym profilu. Sprawdź zapis i brak połączenia z pokojem.

## Próba treści 13.0

* Wyprawy → Latarnia migawkowa, Ostatni tramwaj, Szklany przypływ. Lewa gałka porusza, prawa obraca, A działa, B otwiera pauzę. W Zagubionej częstotliwości zmienisz rogi, kolor i oczy strażnika.
* Tropy → siódma zagadka → wybierz sześć cyfr według klucza na własnym profilu. Po wejściu do portu bez aktywnego zlecenia wejdź w pauzę i wybierz Nabrzeże Latarni. A przy drabinie pozwala wejść na dach lub zejść. Można też ściągać dłonie z zaciśniętym chwytem. W sklepie stań na kolorowym polu i naciśnij A. Wróć do portu z pauzy.
* W Salonie sprawdź oba treningi i edytor. W pauzie planszy dostępne są cofanie, obrót i odbicie. W ustawieniach komfortu sprawdź ruch skokowy na trasach, krótszy zasięg, cichszy dźwięk i przyciemnienie brzegów.
* Po aktualizacji sprawdź zapis, język i kalibrację. Migruj tylko na tym samym profilu urządzenia. Nie używaj jednego profilu systemowego dla kilku testerów.

## Zapis wyniku pomiaru na komputerze

W grze wybierz **Komfort → Stan gry** i wyzeruj liczniki. Zagraj w wybrany fragment, po czym w tym samym menu wybierz eksport JSON. Gra zapisuje podsumowanie lokalnie i na Androidzie wysyła osiem liczb do dziennika aplikacji. Bez zamykania gry uruchom na komputerze `4-Raport.cmd` albo `sh 4-Raport.sh`. Zestaw odczytuje ostatni dostępny eksport z bieżącego procesu gry przez ADB. Zapisuje osiem liczników w pliku `BagaBoo-111-*.json` oraz czytelne podsumowanie w `.md`. W tabeli zobaczysz, ile klatek trwało dłużej niż budżet dla 72 i 90 Hz. Nie wysyła pliku do sieci. Nie zapisuje dziennika, numerów urządzeń, danych kontrolerów ani dźwięku.

Porównaj liczbę klatek i czas z wyświetlaczem gry, aby wykluczyć starszy pomiar. Progi dotyczą odstępów między klatkami aplikacji. P95 i P99 są zaokrąglane w górę do pełnej milisekundy, z ostatnim przedziałem od 250 ms. Jeśli Android nie udostępni wpisu, zanotuj wartości na ekranie. Odczyt USB wymaga potwierdzenia na urządzeniu.
