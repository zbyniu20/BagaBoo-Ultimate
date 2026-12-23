# BagaBoo Ultimate

**Zaginiona sekunda** · Autorska przygoda na Meta Quest 3 i 3S

W Dzwonnicy nad chmurami możesz zagrać w duecie z własnym echem. Dotknij lewego stroika. Po czterech uderzeniach dłoń z przeszłości powtórzy twój gest. W tym samym momencie uderz prawy stroik. Most rozwinie się w stronę Strażnika. Kto zagrał trzeci dźwięk?

**1.0.0-rc.2** to kandydat do prób na Quest 3 i 3S. Zawiera 36 tras w sześciu światach, ukryte miasto, 16 prób w salonie, puchar, Montażownię i prywatne pokoje do 30 uczestników. Na Quest 3S pozostaje potwierdzić uruchomienie, sterowanie, płynność i głos. [Zmiany, zakres testów i ryzyka RC2](docs/RAPORT_1_0_RC2.md) · [Raport RC1](docs/RAPORT_1_0_RC1.md).

Solo działa lokalnie. Nie ma uruchomionej usługi online. Otwórz [stan projektu i wyniki testów](docs/PROJECT_STATE.md). [Historia napraw](docs/BUGFIX_LOG.md) opisuje odtworzone usterki.

## Pierwsze uruchomienie na goglach

Prywatną paczkę RC2 można zainstalować samodzielnie lub jako aktualizację RC1 podpisanego tym samym kluczem. Wersja Android ma numer 101. Po uruchomieniu skieruj kontrolery przed siebie, puść gałki i przyciski, poczekaj na podpowiedź i naciśnij A. X zmienia język. B przed startem przełącza łagodniejsze efekty i spokojniejszą jazdę. Po utracie śledzenia obu rąk albo zasłonięciu sesji VR gra wymaga ponownego potwierdzenia. W pokoju online czas nadal płynie.

Przydatne są trzy opcje na końcu menu stacji. **Jak grać** zawiera dziewięć porad. **Stan gry** pokazuje statystyki czasu klatki w trakcie rozgrywki, wykrycie obu rąk oraz stan pokoju. **Fonoteka** przechowuje 40 krótkich historii z dźwiękowymi sygnałami. Przy wpisywaniu numeru pokoju po szóstej cyfrze zaznaczy się OK.

## USB na komputerze

Skrypt wymaga Pythona 3.11+ i ADB z Android Platform Tools. Szuka ADB w ANDROID_HOME, ANDROID_SDK_ROOT oraz PATH. Używa sumy kontrolnej tego prywatnego wydania RC2. Dla własnej kompilacji użyj bezpośrednio ADB. Z katalogu głównego projektu wykonaj kolejno poniższe polecenia, podając właściwą ścieżkę do APK. Pierwsze sprawdza sam plik. Drugie instaluje go na autoryzowanych goglach i uruchamia grę.

```sh
python3 tools/quest_usb.py --verify BagaBoo-Ultimate-Quest-1.0.0-rc.2.apk
python3 tools/quest_usb.py --install BagaBoo-Ultimate-Quest-1.0.0-rc.2.apk --launch
```

Skrypt nie odinstalowuje gry, nie usuwa zapisu i nie przyznaje uprawnień mikrofonu. Pozostawienie procesu przez sześć sekund nie potwierdza jeszcze poprawnego obrazu VR. Przy kilku urządzeniach wskaż każde przez osobne `--serial NUMER`. Na Windows możesz użyć `py -3` zamiast `python3`.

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
| Baza i ustawienia języka | Tab → Baza → PL / EN | Y → Baza → PL / EN |
| Trasy poza Dzwonnicą | WASD, strzałki w bok, spacja | Chwyt i ruch rąk lub lewa gałka, obrót prawą, A uruchamia wabik |
| Prowadzenie i hamowanie | WASD i spacja | Lewa gałka i A |

Na komputerze zbliż się do lewego stroika, przytrzymaj Q w ruchu i puść po rozpoczęciu odliczania. Zatrzymaj się przy prawym stroiku i naciśnij E, kiedy pojawi się „TERAZ!”. Gdy miniesz cel, wróć klawiszem S. Echo powtarza się co trzy sekundy. Odznaka zostaje po ponownym uruchomieniu.

**Komfort** znajdziesz na końcu menu stacji i pauzy. Możesz zmienić skok obrotu z 30° na 45°, ograniczyć sterowanie autem, wyciszyć część efektów wizualnych i przełączyć cienie lampy. Licznik FPS w tym menu dotyczy bieżącej sceny z menu. Podana obok częstotliwość dotyczy fizyki.

## Prywatny pokój

Serwer wymaga Pythona 3.11+ i biblioteki websockets. W katalogu głównym projektu na Linuksie można uruchomić pokój testowy na tym samym komputerze.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r server/requirements.txt
.venv/bin/python server/station.py
```

Wybierz w bazie **Ekipa i głos → Dołącz do pokoju**. Wpisz 127.0.0.1, potem sześć cyfr z konsoli. Pod tym adresem dwa procesy gry muszą działać na tym samym komputerze. Każdy klient testowy powinien mieć osobny profil.

**Wariant USB** działa przez lokalną pętlę zwrotną. Po zainstalowaniu zależności serwera, zamiast osobno uruchamiać station.py, wykonaj `.venv/bin/python tools/quest_usb.py --room`. Na stacji wybierz **Ekipa i głos → Pokój przez USB**, a potem sześć cyfr z konsoli. Komputer musi pozostać połączony. Ctrl+C zatrzymuje proces i usuwa tunele utworzone przez ten skrypt. Serwer nasłuchuje na 127.0.0.1. Przy teście z dwoma goglami użyj dwóch parametrów --serial. Jedna osoba może sprawdzić połączenie z hostem, do sprawdzenia rozmowy potrzebny jest drugi uczestnik.

Dla niezależnych urządzeń bez tunelu USB potrzebny jest osiągalny host WSS i zaufany certyfikat dla jego nazwy. Operator ustawia parametry --bind, --cert i --key poza repozytorium. Klient przyjmuje samą nazwę hosta i używa portu 18559. Nikt nie musi otwierać portów do gry solo. Ten serwer jest przeznaczony dla zaufanej grupy. Zasady dostępu i ograniczenia wersji są w [stanie projektu](docs/PROJECT_STATE.md).

Profile pokoju zapisują się w bazie SQLite na komputerze operatora. Opcja `--database` pozwala wskazać inny plik. Przed pierwszym przypisaniem roli BoyIsGamer operator może dodać `--pair` w prywatnym terminalu. Tylko właściwy gracz powinien otrzymać jednorazowy kod i wpisać go w menu Ekipa i głos → BoyIsGamer. Dostęp jest związany z lokalnym profilem urządzenia i bazą hosta. Utrata danych aplikacji może oznaczać utratę dostępu. Chroń bazę i pliki profili.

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

Po imporcie projektu, aktywacji środowiska Pythona i kompilacji uruchom `bash tools/validate_candidate.sh ścieżka/do/podpisanego.apk` na Linuksie. Potrzebne są także OpenSSL, unzip, timeout, obsługa ALSA, wolny lokalny port 18559 i zasoby na 30 procesów Godota. Uruchamiaj testy po kolei. Pierwsza część korzysta z zasobów APK w edytorze na Linuksie, druga z projektu i serwera w repozytorium. Próby na sprzęcie są osobnym etapem. Test logiki instalatora bez dostępu do urządzeń uruchamia się poleceniem `python3 tests/usb.py`.
