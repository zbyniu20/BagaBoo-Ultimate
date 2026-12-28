# BagaBoo Ultimate 166 · Quest 3 i 3S

[Pakiet itch.io](itch166/README.md) · [Podpis i wgrywanie APK](itch166/START_PL.txt) · [Raport](docs/trials165/166.md) · [Kadry i lista poziomów](docs/trials165/BagaBoo_Ultimate_166.pdf) · [Porównanie z Next](docs/trials165/porownanie166.md)

Wydanie itch ma numer 166.0.0-test.1 i kod 266. Przed wysłaniem na itch.io podpisz je własnym kluczem. Wersja Meta pozostała bez zmian. Poniżej znajduje się archiwum poprzednich etapów.

---

# BagaBoo Ultimate • trzy próby 102–115

Gałąź `feature/ultimate-102-115` • Godot 4.8 • Solo i itch • kod do prób na komputerze.

| Wydanie | Gdzie zacząć | Raport |
|---|---|---|
| I • 102–106 | Nightwire → Misje → Północ → Ostatni pociąg | [Bilet, zwrotnica i Mira](docs/TRIAL106.md) |
| II • 107–111 | Północ → Echo, Sztafeta lub Pilot. Po odblokowaniu miasta także Awaria i Napad + | [Światy i miasto](docs/TRIAL111.md) · [Mapa 36 tras](docs/ROUTES115.md) |
| III • 112, 114–115 | Ustawienia komfortu → krótki zasięg. Po przerwaniu sztafety wybierz ponownie ten sam kod | [Testy, ograniczenia i porównanie](docs/TRIAL115.md) |

Próby działają na bazie 101. Zachowano numery aplikacji i rozdzielenie zapisów. Zestaw testowy uruchom przez `bash tools/regression115.sh`. Etap 113 pominięto. Nie budowano APK. Poniższe informacje o wydaniu 101 są archiwalne.

## BagaBoo Ultimate 101

**28 grudnia 2026 · Godot 4.8 · Android 201 · Quest 3 i Quest 3S · alfa do testów**

Pracujemy na `feature/ultimate-36-surpass-next`. Aktualny stan zawiera etapy 36–100 oraz poprawki 101. Do testów w goglach potrzeba podpisu właściciela. Wydanie sklepowe i wydajność na sprzęcie pozostają otwarte. Koszt prac 0 €.

| Wariant | Wersja i identyfikator | Funkcje |
|---|---|---|
| Solo | 101.0.0-alpha.1 · com.zbyniu20.bagabooultimate | Tryb lokalny 13+, bez uprawnień sieci i mikrofonu |
| itch | 101.0.0-test.1 · com.zbyniu20.bagabooultimate.itch | Prywatne testy dorosłych, osobny zapis, LAN i WebRTC, głos za zgodą, protokół 100 |

Wszyscy w pokoju powinni mieć to samo wydanie itch. Profile Ultimate i Next mają osobne identyfikatory aplikacji. Nie odinstalowuj starszej wersji w celu ominięcia komunikatu o niezgodnym podpisie.

[Instalacja](docs/INSTALL101.md) · [Próba 20 minut](docs/QUEST101.md) · [Testy i budowa](docs/TEST101.md) · [Spis zawartości](docs/CATALOG101.md) · [Porównanie](docs/ULTIMATE_VS_NEXT.md) · [Audyt Meta](docs/META101.md)

Najważniejsze dodatki to widoczne wskazówki w Dzwonnicy, Puls w Północy, osobne rekordy dróg i pieszych napadów, wyzwania na wyspach oraz dziewięć odznak jazdy. Zapis chroni ostatnią poprawną kopię po przerwaniu. Po utracie śledzenia gra zeruje nieaktualny ruch dłoni.

## Archiwum

Poniższe numery, nazwy plików, instrukcje i wcześniejsze wyniki przedstawiają historię projektu.

### BagaBoo Ultimate

**Stage 100 · Private itch test · Godot 4.8 · 100.0.0-test.1 · Android 200**

[Raport i porównanie](docs/stage100/Raport.md) · [Testy i dystrybucja](docs/stage100/Testy.md) · [Próba 30 procesów](docs/stage100/web100.csv)

Use the same protocol 100 on every headset. This local test build has no public update feed. Run `bash tools/check82.sh` and `bash tests/channel99.sh`. With the Android and RTC prerequisites installed, run `bash tools/itch83.sh ../Ultimate100.apk` followed by `bash tools/verify83.sh ../Ultimate100.apk`. Verification signs a disposable copy. The distributable still needs the owner's signature.

### Historical builds

**Stage 84 · Automatic host migration and party voice · Godot 4.8**

[Raport](docs/stage84/Raport.md) · [Test instructions](docs/stage84/Testy.md) · [Results](docs/stage84/wyniki.txt)

Use the standalone itch profile for the new protocol. All participants need version 84. Joining the replacement room is automatic for surviving peers. New invitations need the replacement PIN. Build with `bash tools/itch83.sh ../Ultimate84-unsigned.apk`. Test with `bash tools/check82.sh` and `bash tools/net83.sh 30 360 migration`. See the report for remaining limits and headset validation.

**Stage 83 · BagaBoo accounts, WebRTC rooms and group audio · Godot 4.8**

[Raport](docs/stage83/Raport.md) · [Test instructions](docs/stage83/Testy.md) · [Results](docs/stage83/wyniki.txt)

For the full standalone edition prepare a fresh project with `python3 tools/itch82.py ../Ultimate83-itch --rtc-zip "$BBU_RTC_ZIP"`. The APK build script `tools/itch83.sh` includes the Android Keystore bridge. The default game directory uses the existing profile. Run `bash tools/check82.sh` for the base regression suite and `python3 tests/cloud83.py` for the isolated account service. Stages 82 and 83 describe previous releases.

**Stage 81 · Nightwire · Godot 4.8 · source preview**

[Misje, areny, pojazdy i wspólny port (PL)](docs/stage81/Raport.md) · [Testy](docs/stage81/testy.txt)

In the port, open Missions → Scary GTA → Special operations. Use the same revision on all Quest peers for shared traffic and events. Run `bash tools/check81.sh` for the stage 80–81 checks.


[Zakres, sterowanie, testy i ograniczenia (PL)](docs/stage80/Raport.md) · [Wyniki](docs/stage80/testy.txt)

Station 59 → Expeditions → Nightwire 80. Press V in desktop simulation or hold the left stick click in VR. To run the new local checks without exporting, use `bash tools/check80.sh`.

**Stages 65–66**

[City, visual changes and measurements (PL)](docs/stage65/Grafika.md) · [Touch, hand gestures and body tracking (PL)](docs/stage66/Sledzenie.md)

Quest scripts install the pinned Godot OpenXR Vendors extension in their staging folder. For offline use set BBU_XR_VENDORS_ZIP to the verified godotopenxrvendorsaddon.zip from 5.2.1-stable. Choose Body tracking from Stats to request access on the headset. The lower body influences balance, while the avatar stays waist-up. The base pose format remains compatible. The shared city adds extended crew packets and coordinator snapshots.

**Multi-Stage 35 • Rozdroża • Godot 4.8**

[Etap 35 · Trasy, podziemia i napady w duecie](docs/stage35/BagaBoo35.md) · [Etap 34 · Życie miasta](docs/stage34/BagaBoo34.md) · [Etap 33 · Nocna zmiana](docs/stage33/BagaBoo33.md)

![Most przypływu w Scary GTA](docs/stage35/Span6.jpg)

## Stage 32 · Skyline

[Raport i zrzuty ekranu](docs/BagaBoo_32_Raport.md) · [35 tras i ich zadania](docs/stage32/Kampania.md)

Each campaign approach has a distinct layout and gesture code. Eight missions use the upper deck as an objective. Nightwire uses four columns. Quest 3S performance still requires device testing.

## Stage 31

**Multi-Stage 31 • Nightfall • Godot 4.8**

[Raport, pomiary i 14 ujęć z gry (PL)](docs/BagaBoo_31_Raport.md)

In Scary GTA open Nightwire with X or the right stick click (P on desktop). Choose the star to save a route, find an entrance or return to base. Desktop render counters improved in 12 matched frames. Quest 3S frame times are pending device tests.

## Stage 30

**Multi-Stage 30 • Godot 4.8 • save history and optional Quest cloud sync**

[Raport i konfiguracja chmury (PL)](docs/BagaBoo_30_Raport.md) · [Etap 29 (PL)](docs/BagaBoo_29_Raport.md)

At Station 59 open **Comfort → Game saves**. Offline history works without an account. The private Quest build can add Epic Player Data Storage and a restricted Meta backup. EOS sync requires a configured private build and explicit player opt-in. Live platform checks and a signed headset build are still pending. The older checkout instructions below target earlier branches.

## Archived stage 27

[Polski raport z testów i lista zadań](BagaBoo_Ultimate_27_Raport.md)

Follow the route in order. Cross the middle of each span and solve the three physical challenges. Touch and withdraw your hands, or use the corresponding trigger (Q/E on desktop). Use the stick to change lanes. Secrets grant separate rewards. An unfinished checkpoint from 26 may restart before an unverified task. Permanent unlocks remain.

Raise the left controller in front of you to read the wrist map in the Port, Undertow and cooperative arenas. Hold M on desktop. Toggle **Comfort → Wrist map**. Undertow only maps visited rooms. In Escape the scout can reveal a destination with A.

This is a source review branch. Build the same revision for every participant. The arena packets differ from 26. The older build numbers and pinned Chromebook checkout below refer to the archived beta. There is no 27 APK or device acceptance here.

## Archived beta 26

**26.2.0-rc.1 • Quest private test sources • proposed Android code 121**

[Changes and test results (PL)](docs/MULTI_STAGE_26_PL.md) · [Chromebook guide (PL)](docs/QUEST_BETA_26_PL.md) · [Privacy draft (EN/PL)](docs/PRIVACY_26_DRAFT.md) · [Movement and body tracking in 25 (PL)](docs/MULTI_STAGE_25_PL.md)

The online profile includes three spatial arenas for groups of 2–6 authorized adults. Join the same private room, then move past **Save local report**. The host selects mode, route and difficulty. Everyone votes on the mode name. The host picks **Start** with the corresponding name. Try Free Roam first. B returns the whole party. Voice starts off. The experimental arena controls and hints are in English and Polish.

Use the same release on every headset. Building the default offline Godot project alone omits the private multiplayer integration. A signed APK, portal checks, real RTC and headset validation are pending.

## Archived release 24

**Multi-Stage 24.0 + 24.1 + 24.2 • Private Quest beta preparation**

This branch contains source code and desktop tests. A signed 120 APK, Epic and Meta dashboard checks, headset acceptance and real voice calls are still pending. For a fresh install the language is English. Use **Crew & voice → First steps** in the online profile. The private test targets 2–6 authorized adults. Voice starts off. Do not mix builds 23 and 24.

[Raport A–O](docs/MULTI_STAGE_24_PL.md) · [Chromebook i pierwszy test](docs/QUEST_BETA_24_PL.md) · [Privacy draft EN/PL](docs/PRIVACY_24_DRAFT.md)

![Four station challenges in desktop Godot with simulated clients](docs/quest24.jpg)

## Earlier releases • archived instructions

**Multi-Stage 23 + 23.1 + 23.2 • Station 59 • private Quest test candidate**

New profiles start in English. On the station, try **Expeditions → Last Run** solo. In a reviewed private online build choose **Crew & voice → Private test • adults** for the 2–6 player radio challenge. Voice is optional and off by default. The private online protocol is v5. Port co-op remains a separate two-player activity.

[Raport i wyniki](docs/MULTI_STAGE_23_PL.md) · [Chromebook, prywatny build i próby](docs/QUEST_BETA_23_PL.md) · [Privacy draft EN/PL](docs/PRIVACY_23_DRAFT.md) · [Godot preview](docs/alpha23.jpg)

No signed online APK or headset acceptance yet. Codes 117 (Meta ID) and 118 (voice) require dashboard review. Use only the private test deployment.

## Previous milestone • historical instructions

**Multi-Stage 22 • Last Run • Quest Online 116 • protokół 4**

[Raport A–O i wyniki](docs/MULTI_STAGE_22_PL.md) · [Konfiguracja prywatna i Client Secret](docs/QUEST_PRIVATE_SETUP_PL.md)

Nowy profil startuje po angielsku. Na stacji wybierz **Expeditions → Last Run**. Do prologu wystarczy stacja. Dalsza część wymaga własnego odblokowania Portu. W **Undertow** podejdź do instrumentu, naciśnij A lub spację, wybierz kanał w lewo albo w prawo i potwierdź. W **Monster lab** są trzy miejsca na projekty i trening.

W Porcie otwórz **Nightwire** przyciskiem X, wciśnięciem prawej gałki lub klawiszem P. Sprawdź **Inbox**, **Case log** i **Last Run**. Dwa profile testowe EOS wymagają lokalnych SDK, potwierdzonych uprawnień oraz osobnego podpisania. Wyniki na 30 klientach dotyczą lokalnego laboratorium.

![Nightwire i Undertow w Godot na komputerze](docs/alpha22/nightwire.jpg)

## Wcześniejsze wersje

**Multi-Stage 21 • Night Signals • Quest Online 115**

[Raport zmian i testów](docs/MULTI_STAGE_21_PL.md) · [Prywatna konfiguracja Quest i wprowadzanie Client Secret](docs/QUEST_PRIVATE_SETUP_PL.md)

Nowy profil startuje po angielsku. Wybór w **Comfort → Language** zostaje po restarcie. Wybierz **Expeditions → Undertow** na stacji, żeby zagrać w dziesięć nowych scenariuszy solo. W odblokowanym Porcie otwórz **Nightwire** przyciskiem X albo klawiszem P. Sprawdź **Dead letters** i **Signal scanner**.

Gałąź zawiera kod gry i testy. Prywatny klient 115 obsługuje próbę dwóch kont. Wyniki dla 30 graczy dotyczą laboratorium lokalnego. Brakuje weryfikacji na goglach i w usługach Meta/Epic. Starszy APK 111 nie zawiera tych zmian.

**20.0.0-alpha.1 · Android 111 · Quest 3 / 3S · dla osób od 13 lat**

[Multi-Stage 14–20](docs/MULTI_STAGE_14_20.md) · [Archiwum 8–13 i A–O](BagaBoo_Meta_Mixed_Ages_Compliance.md) · [Instalacja prywatna](docs/QUEST_USB.md) · [Model gracza](docs/AVATAR_B.md) · [Archiwum 7.1](docs/MULTI_STAGE_7_1.md)

To kandydat do prób jednoosobowych. Plik APK 111 działa bez serwera i nie ma uprawnień internetu ani nagrywania dźwięku. Nie można z niego dołączyć do pokoju, nawet przez USB. Kod współpracy i głosu pozostaje w oddzielnym środowisku testowym na komputerze. Przed przywróceniem połączeń potrzebne są wiarygodne uprawnienia, moderacja i próby usług na kontach testowych. Próg 13+ opisuje odbiorców. Klasyfikacja IARC pozostaje do ustalenia.

![Nabrzeże Latarni, latarnia migawkowa, ostatni tramwaj i szklany przypływ. Obraz z zasobów APK w Godot na komputerze.](docs/alpha13/worlds.jpg)

## Nowości w 20.0

![Port, palmiarnia, kolejka, rytuały i gry na molo. Kadry z zasobów APK na komputerze.](docs/alpha20/visual.jpg)

* **Wyprawy → pauza → Nocny rytuał**. Na każdej z 35 tras czeka inna kolejność trzech zadań. Rytuały można wyłączyć. Nie zmieniają licznika 238 pierwotnych celów.
* **Salon**. Kręgle na molo, Księżycowe kosze i Ruchome tarcze. Przesuń celownik w bok lewą gałką albo klawiszami A i D. Rzuć przyciskiem A na kontrolerze, spacją lub gestem chwytu i puszczenia.
* **Odblokowany port**. Wysiądź po zakończeniu zleceń. Przy drzwiach od południa użyj A lub spacji. Odkrywaj sześć typów wnętrz, zbierz 54 pieczęcie, skorzystaj z windy i kolejki. Spotkaj mieszkańców lub wybierz zlecenie dzielnicy w pauzie.
* [Jak sprawdzić nowe mechaniki](docs/QUEST_USB.md) · [Zakres testów i ograniczenia](docs/MULTI_STAGE_14_20.md)

## Co odkryć w poprzednich rozdziałach

* **Wyprawy** mają trzy dodatkowe rozdziały. Przy latarni zatrzymaj się na czerwone. W tramwaju przełączaj tor przyciskiem A, dopóki numer po lewej nie będzie pasował do prawego. Przy szklanej fali dotrzyj do kolejnych dzwonów i użyj A. Na komputerze rolę A pełni spacja.
* **Zagubiona częstotliwość** w Wyprawach pozwala zmieniać wygląd strażnika. Każdy wybór widać po wejściu do nowego rozdziału. Aby poznać jego tajemnicę, odnajdź na zachodnim dachu ślad i ukończ trzy rozdziały.
* **Nabrzeże Latarni** otwiera się w pauzie odblokowanego portu. Zakończ kurs lub poszukiwanie rozbitków. Wejdź do punktów po obu stronach ulicy. A przyjmuje zadanie, przekazuje przesyłkę lub obsługuje drabinę. Dachy są połączone kładkami. Po dwóch dobrze dobranych zleceniach możesz kupić poddasze. W warsztacie gromadzisz osobno monety za jazdę.
* **Salon** ma treningi ruchomej latarni i sztafety. W pauzie planszy solo można teraz cofnąć ostatnie zmiany, wykonać obrót albo odbicie.
* **Komfort** obejmuje kalibrację, krótszy zasięg, skok na trasie, cichszy dźwięk, wolniejszy chód i opcjonalne przyciemnienie brzegów w VR. W spokojnym wariancie w miejscu obserwatora szukaj złotego znaku.
* Dotychczasowe wyprawy, ślady, odznaki, zagadki, port, pojazdy, Skarbiec mgły i kolekcja pozostają dostępne. Do testów tej wersji używaj jednego użytkownika na osobny profil systemowy. Nie udostępniaj zapisów innym osobom.

## Pierwszy duet w Podstacji 13

W Dzwonnicy nowy profil oferuje **Pomoc w duecie**. Przesuń lewą gałkę do przodu. Ruch zwolni przy pierwszym stroiku i zatrzyma się w zasięgu gry. Ściśnij i zwolnij lewy chwyt. Przy drugim stroiku poczekaj na sygnał i ściśnij prawy chwyt. Po udanym duecie przejdź przez most. Można również dotknąć obu stroików dłońmi. Opcję zmienisz w menu Y podczas prologu. Stan gry grupowej może się zmieniać również w trakcie pauzy.

[Podgląd modelu gracza z APK](docs/alpha31/player.jpg) · [Ekran startowy i Dzwonnica](docs/alpha31/start.jpg)

## Języki

W menu dostępne są English, Polski, Deutsch, Español, Français, Nederlands, Italiano i Português. Na komputerze klawisz L zmienia język. Każda osoba w pokoju może grać w swoim języku. Tłumaczenia tekstu są częścią APK. Czat głosowy przekazuje dźwięk bez tłumaczenia.

## Uruchamianie w Godot 4.8 stable

Otwórz `game/project.godot`. Do testu bez gogli uruchom z katalogu repozytorium poniższe polecenia w środowisku z edytorem Godot w PATH.

```sh
godot --headless --xr-mode off --path game --import
godot --xr-mode off --path game
```

| Akcja | Komputer, wersja z edytora | Kontrolery Touch, do sprawdzenia na urządzeniu |
| --- | --- | --- |
| Ruch | W / S | Chwyć poręcz i pociągnij do siebie lub użyj lewej gałki |
| Uderzenie | Q lewa, E prawa | Dotknij stroika dłonią |
| Anulowanie echa | C | A |
| Powtórka | R | B |
| Pauza | P | X |
| Menu i powrót | Tab lub Esc | Y, także B poza Dzwonnicą |
| Wybór i zatwierdzenie | Strzałki i Enter | Prawa gałka i A |
| Baza i ustawienia języka | Tab → Baza → Comfort → Language | Y → Baza → Comfort → Language |
| Trasy poza Dzwonnicą | WASD, strzałki w bok, spacja | Chwyt i ruch rąk lub lewa gałka, obrót prawą, A uruchamia wabik |
| Prowadzenie i hamowanie | WASD i spacja | Lewa gałka i A |

Na komputerze zbliż się do lewego stroika, przytrzymaj Q w ruchu i puść po rozpoczęciu odliczania. Zatrzymaj się przy prawym stroiku i naciśnij E, kiedy pojawi się „TERAZ!”. Gdy miniesz cel, wróć klawiszem S. Echo powtarza się co trzy sekundy. Odznaka zostaje po ponownym uruchomieniu.

**Komfort** znajdziesz na końcu menu stacji i pauzy. Wejdź w **Stan gry**, aby zobaczyć czasy klatek i zapisać lokalne podsumowanie JSON. Eksport na Androidzie dopisuje te same osiem liczb do dziennika aplikacji. Opcjonalny skrypt 4-Raport odczytuje ostatni eksport bieżącego procesu przez USB. Możesz zmienić skok obrotu z 30° na 45°, ograniczyć sterowanie autem, wyciszyć część efektów wizualnych i przełączyć cienie lampy. Licznik FPS w tym menu dotyczy bieżącej sceny z menu. Podana obok częstotliwość dotyczy fizyki.

## Sieć tylko do testów lokalnych

Środowisko testowe wymaga Python 3.11+ i pakietów z pliku server/requirements.txt. Testy serwerowe korzystają z lokalnych danych syntetycznych. Scenariusze wieloprocesowe wczytują adapter z katalogu tests poza aplikacją. Rejestracja użytkownika laboratoryjnego nie uwierzytelnia konta Meta. Nie przekazuj portów, nie wystawiaj serwera publicznie i nie wpisuj prawdziwych danych graczy.

## Testy i model

W powłoce Bash po imporcie uruchom następujące polecenie.

```sh
godot --headless --xr-mode off --path game --script "$PWD/tests/check.gd"
```

Test zapisuje odznakę do osobnego pliku tymczasowego. Po imporcie modelu gotowy plik GLB wystarcza do gry. Jego edytowalne źródło znajduje się w [tools/guardian.py](tools/guardian.py). Regeneracja w Blenderze 4.3.2 nadpisze lokalny model.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/guardian.py
```

[Licencje i pochodzenie zasobów](THIRD_PARTY.md)

## Kompilacja testowa Quest

Na Linuksie potrzebny jest Godot 4.8 stable z oficjalnym szablonem Android Release, OpenJDK 21, Python 3, Android SDK 36, Build Tools 36.1.0, Platform Tools i Command-line Tools w katalogu latest. Skonfiguruj ścieżki JDK i SDK w edytorze Godota. Ustaw ANDROID_HOME i JAVA_HOME. Przygotuj poza repozytorium klucz instalacji lokalnych i chroniony plik hasła. Hasło klucza i magazynu w tym wariancie musi być takie samo.

Pobierz [OpenXR Loader 1.1.65](https://repo.maven.apache.org/maven2/org/khronos/openxr/openxr_loader_for_android/1.1.65/openxr_loader_for_android-1.1.65.aar). Skrypt sprawdza jego SHA-256 i sumę oficjalnego szablonu Android z [Godota 4.8](https://godotengine.org/download/archive/4.8-stable/).

| Zmienna środowiskowa | Zawartość |
| --- | --- |
| GODOT_TEMPLATE | Pełna ścieżka do android_release.apk z zainstalowanych szablonów 4.8 stable |
| XR_AAR | Pełna ścieżka do pobranego AAR |
| QUEST_KEY | Ścieżka do keystore poza projektem |
| QUEST_ALIAS | Alias klucza |
| QUEST_PASSWORD_FILE | Ścieżka do prywatnego pliku z hasłem |

Uruchom z katalogu repozytorium `bash tools/quest.sh`. Wynikiem jest podpisany plik w nowym podkatalogu build. Zwykły eksport z menu edytora daje tylko pośredni, niepodpisany plik bazowy. Nie instaluj go. Skrypt dodaje bibliotekę ARM64, wymagania dotyczące śledzenia głowy, wpisy OpenXR i kategorię VR przed wyrównaniem i podpisaniem. Sprawdza też podpis, zawartość ZIP, zasoby i manifest. Tego wariantu pakowania nie zweryfikowano na urządzeniu.

[Dokumentacja eksportu Godota](https://docs.godotengine.org/en/stable/tutorials/xr/deploying_to_android.html) · [Manifest Meta](https://developers.meta.com/vr/documentation/native/android/mobile-native-manifest/)


## Powtórzenie walidacji kandydata

Skrypt budowy generuje także bank dźwięków przez `tools/mix.gd`. Po imporcie projektu, aktywacji środowiska Pythona i kompilacji uruchom `bash tools/validate_candidate.sh ścieżka/do/podpisanego.apk` na Linuksie. Potrzebne są także OpenSSL, unzip, timeout, obsługa ALSA, wolny lokalny port 18559 i zasoby na 30 procesów Godota. Uruchamiaj testy po kolei. Pierwsza część korzysta z zasobów APK w edytorze na Linuksie, druga z projektu i serwera w repozytorium. Próby na sprzęcie są osobnym etapem. Test logiki instalatora bez dostępu do urządzeń uruchamia się poleceniem `python3 tests/usb.py`.

Pełne sceny sieciowe również korzystają z plików APK. Do symulacji 30 procesów zalecane są PulseAudio i pactl. Narzędzie uruchamia tymczasowe wyjście dźwięku na lokalnym interfejsie zwrotnym i wyłącza je po próbie. Wariant ALSA na komputerze bez urządzenia dźwiękowego jest wrażliwy na obciążenie i przekraczał limit czasu. Aby osobno powtórzyć test ruchu miejskiego, uruchom `bash tools/quest_traffic.sh KATALOG_WALIDACJI/assets traffic.gd` z katalogu głównego projektu. Użyj ścieżki wypisanej przez skrypt walidacji.
