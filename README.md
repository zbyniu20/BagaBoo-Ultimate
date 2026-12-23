# BagaBoo Ultimate

**Zaginiona sekunda** · Autorska przygoda na Meta Quest 3 i 3S

W Dzwonnicy nad chmurami możesz zagrać w duecie z własnym echem. Dotknij lewego stroika. Po czterech uderzeniach dłoń z przeszłości powtórzy twój gest. W tym samym momencie uderz prawy stroik. Most rozwinie się w stronę Strażnika. Kto zagrał trzeci dźwięk?

Wersja 0.2.0 to prototyp z lokalnym profilem, bazą, wyprawami, salonem prób i prywatnymi pokojami do 30 osób. Nie ma uruchomionej usługi online. Otwórz [stan projektu i wyniki testów](docs/PROJECT_STATE.md). [Historia napraw](docs/BUGFIX_LOG.md) opisuje odtworzone usterki.

## Uruchamianie w Godot 4.8 stable

Otwórz `game/project.godot`. Do testu bez gogli uruchom z katalogu repozytorium poniższe polecenia w środowisku z edytorem Godot w PATH.

```sh
godot --headless --xr-mode off --path game --import
godot --xr-mode off --path game
```

| Akcja | Komputer, wersja z edytora | Kontrolery Touch, do sprawdzenia na urządzeniu |
| --- | --- | --- |
| Ruch | W / S | Chwyć poręcz i pociągnij do siebie |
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

## Prywatny pokój
Serwer wymaga Pythona 3.11+ i biblioteki websockets. W katalogu głównym projektu na Linuksie można uruchomić pokój testowy na tym samym komputerze.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r server/requirements.txt
.venv/bin/python server/station.py
```

Wybierz w bazie **Ekipa i głos → Dołącz do pokoju**. Wpisz 127.0.0.1, potem sześć cyfr z konsoli. Pod tym adresem dwa procesy gry muszą działać na tym samym komputerze. Każdy klient testowy powinien mieć osobny profil.

Dla niezależnych urządzeń potrzebny jest osiągalny host WSS i zaufany certyfikat dla jego nazwy. Operator ustawia parametry --bind, --cert i --key poza repozytorium. Klient przyjmuje samą nazwę hosta i używa portu 18559. Nikt nie musi otwierać portów do gry solo. Ten serwer jest przeznaczony dla zaufanej grupy. Zasady dostępu i ograniczenia wersji są w [opisie prototypu](docs/PROJECT_STATE.md).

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

## Eksperymentalna kompilacja Quest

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
