> Archiwum wersji do 116. Dla tej gałęzi użyj [procedury 23](QUEST_BETA_23_PL.md). Nie instaluj starszej wersji w celu odczytu ID.

# BagaBoo Ultimate 116 • prywatny test Quest

**Pierwszy krok** — sprawdź w [Epic Developer Portal](https://dev.epicgames.com/portal/) w produkcie BagaBoo Ultimate, czy w sandboxie Live wciąż istnieje **BagaBooQuestTest (Private)**. Jeśli widzisz jedynie publiczne wdrożenie lub inne ID, zatrzymaj przygotowanie APK. Nie zmieniaj widoczności ani uprawnień produkcji.

Gra zaczyna w języku angielskim. Wybór w **Comfort → Language** pozostaje po restarcie. Polecenia poniżej wykonuj w katalogu głównym gałęzi `feature/ultimate-22-last-run`, w terminalu Linux lub WSL z Pythonem 3.11+. W WSL trzymaj pliki w katalogu domowym Linuksa poza Git i poza synchronizowanym dyskiem. Użyj własnego zaufanego komputera.

## 1. Przygotuj plik bez hasła

**Chromebook z gotowym plikiem 114.** Możesz zachować jego nazwę. Jeśli zawiera pięć ID i puste pole sekretu, nie zastępuj go nowym plikiem. W terminalu w katalogu projektu wykonaj poniższą kontrolę. Po jej powodzeniu przejdź do punktu 2.

```bash
umask 077
export BB="$HOME/.config/bagaboo-quest"
export QUEST_PRIVATE_SDK="$HOME/quest-private-sdk"
export QUEST_CLIENT_FILE="$BB/quest114.client.json"
python3 integrations/quest/prepare.py --check-ids --client "$QUEST_CLIENT_FILE"
```

**Nowa konfiguracja.** Pobierz przekazany prywatnie plik `BagaBooQuestTest.client.json` zawierający pięć ID i puste pole `EOS_CLIENT_SECRET`. Jeśli nie masz pliku, użyj wzoru `integrations/quest/client.example.json` i uzupełnij wyłącznie pięć ID. W pierwszym poleceniu kopiowania dostosuj ścieżkę źródłową do swojego folderu pobierania.

```bash
umask 077
export BB="$HOME/.config/bagaboo-quest"
mkdir -p "$BB"
chmod 700 "$BB"
export QUEST_CLIENT_FILE="$BB/quest116.client.json"
test -e "$QUEST_CLIENT_FILE" || install -m 600 "$HOME/Downloads/BagaBooQuestTest.client.json" "$QUEST_CLIENT_FILE"
python3 integrations/quest/prepare.py --check-ids --client "$QUEST_CLIENT_FILE"
```

Ten test porównuje pięć wartości z odciskami transkrypcji. Nie potwierdza stanu konta. Nie zmieniaj odcisków, by usunąć błąd. W razie rozbieżności najpierw ustal, który identyfikator przepisano błędnie.

## 2. Potwierdź dostęp testerów przed logowaniem EOS

W [panelu Meta](https://developers.meta.com/vr/manage/) sprawdź aplikację Quest, pakiet `com.zbyniu20.bagabooultimate` i aktywne User ID. Do uzyskania identyfikatorów dwóch dorosłych kont służy osobna kompilacja **Quest ID 112**. Nie wymaga sekretu Epic. Wersja solo 111 nie ma tej funkcji.

Po przygotowaniu SDK, narzędzi i podpisu z punktu 4 skopiuj `integrations/quest/diagnostic/meta.example.json` do prywatnego katalogu z prawami 600. Wpisz tylko Meta App ID i zaznacz potwierdzone warunki. Uruchom w oddzielnym procesie, zachowując konfigurację 116.

```bash
QUEST_CLIENT_FILE="$BB/probe.meta.json" QUEST_OUT="$BB/build112" bash tools/quest_private.sh diagnostic
```

Na obu goglach sprawdź **Crew & voice → Meta ID** po kontroli entitlement. Użyj różnych dorosłych kont. Nie transmituj ekranu, nie publikuj numerów. Sprawdź w Epic typ ID wymagany dla Oculus / Quest. W istniejącej grupie testerów potwierdź właściwe konta i wyłącznie BagaBooQuestTest Private. Po ponownym otwarciu sprawdź przypisanie 1/1 i brak dostępu innych kont. Nie zastępuj ID użytkownika identyfikatorem aplikacji, nickiem ani PUID. Bez potwierdzenia nie przechodź do testów online.

## 3. Porównaj konfigurację z bieżącymi panelami

```bash
export QUEST_REVIEW_FILE="$BB/quest116.deployment.json"
python3 integrations/quest/review.py --client "$QUEST_CLIENT_FILE" --review "$QUEST_REVIEW_FILE" --voice
python3 integrations/quest/prepare.py --check-ids --client "$QUEST_CLIENT_FILE" --review "$QUEST_REVIEW_FILE" --voice
```

Kreator pyta **tylko o ID i potwierdzenia**, nigdy o sekret. Wklejaj ID bezpośrednio z aktualnego panelu Meta i Epic. Rozróżnij klienta BagaBooUltimateQuest, jego politykę BagaBooQuestPlayer, produkt, sandbox oraz prywatne wdrożenie. ID publicznego wdrożenia jest wyłącznie lokalną wartością wykluczającą. Nie jest przekazywane do gry. Sprawdź Oculus / Quest oraz User required. Włączone uprawnienia porównaj z listą w kreatorze. Nie używaj Trusted Server ani createRoomToken.

Potwierdzaj tylko sprawdzone fakty. Wpisanie TAK nie nadaje uprawnień w usłudze. Po zmianach w portalu powtórz przegląd pod nową nazwą pliku. Dla próby bez głosu pomiń oba przełączniki `--voice`.

## 4. Przygotuj lokalne narzędzia

- Godot 4.8 stable, szablon Android tej samej wersji, pełny JDK, Android SDK 36, Build Tools 36.1.0, NDK ARM64 z obsługą stron 16 KiB, CMake 3.22+ i narzędzia wiersza poleceń Android.
- Ustaw `ANDROID_HOME` i `ANDROID_NDK_ROOT`. Wskaż `QUEST_PRIVATE_SDK` na zewnętrzny katalog z licencjonowanymi SDK. Musi zawierać `include/OVR_Platform.h` i zależności, `arm64-v8a/libovrplatformloader.so` oraz `godot-android-source.zip`. Dla 116 potrzebne są też nagłówki EOS Android, `arm64-v8a/libEOSSDK.so` oraz `eos-sdk.aar`. Wariant voice wymaga obsługi ręcznego dołączania do RTC i osobnych strumieni. Przy innym układzie dystrybucji sprawdź pakowanie i zgodność API przed zmianą skryptów.
- Ustaw `QUEST_SOLO` na zaufany podpisany APK 111, `GODOT_TEMPLATE` na oficjalny android_release.apk Godot 4.8 i `XR_AAR` na OpenXR 1.1.65. Wskaż dotychczasowe `QUEST_KEY`, `QUEST_ALIAS` i `QUEST_PASSWORD_FILE`. Ostatnia zmienna zawiera wyłącznie ścieżkę do prywatnego pliku hasła podpisu. Nie zastępuj klucza. Zachowaj jego kopię zapasową.

### Dwa warianty archiwum Epic

Skrypt może użyć AAR z klasami Java albo AAR zawierającego również bibliotekę `jni/arm64-v8a/libEOSSDK.so` i opcjonalnie `jni/x86_64/libEOSSDK.so`. W tym drugim przypadku wymaga identycznej kopii ARM64 w zewnętrznym katalogu SDK. Zostawia oryginał bez zmian i pomija obie kopie natywne w tymczasowym AAR. CMake dostarcza jedną bibliotekę ARM64. W przypadku innej architektury, innej biblioteki lub podpisanego AAR z bibliotekami skrypt przerwie przygotowania.

Jeżeli masz już AAR pod właściwą nazwą, poniższa kontrola pokaże jedynie wynik porównania. Niczego nie wypakuje na dysk.

```bash
python3 - <<'PYTHON'
import os, pathlib, sys
sys.path.insert(0,"integrations/quest")
from prepare import java_class, arm64, outside
sdk = outside(pathlib.Path(os.environ["QUEST_PRIVATE_SDK"]))
java_class(sdk/"eos-sdk.aar")
if not arm64((sdk/"arm64-v8a/libEOSSDK.so").read_bytes()):
    raise SystemExit("BLOCKED • ARM64 / 16 KiB")
print("AAR + ARM64 OK")
PYTHON
```

Ten wynik dotyczy jedynie archiwum i biblioteki. Nie sprawdza działania SDK, kompilacji ani uprawnień kont.

## 5. Wprowadź Client Secret tuż przed budowaniem

W Epic wybierz **BagaBoo Ultimate → Product Settings → Clients → BagaBooUltimateQuest**. Sprawdź jeszcze raz powiązanie z polityką gracza. Uruchom wybrany wariant. Katalog wyniku musi być nowy.

```bash
QUEST_OUT="$BB/build116-voice" bash tools/quest_private.sh voice
```

Dla wersji bez mikrofonu użyj `QUEST_OUT="$BB/build116-online" bash tools/quest_private.sh online`. Nie mieszaj tych wersji w jednej próbie.

Dopiero po kontroli SDK, plików i przeglądu pojawi się **BagaBooUltimateQuest Client Secret (EOS only)**. Wpisz lokalnie sekret tego klienta Epic, zatwierdź Enter i powtórz. Terminal nie pokazuje znaków. Nie wpisuj go w polecenie, do JSON, czatu, GitHub ani do zmiennych środowiskowych. Jeśli używasz schowka, wyłącz jego historię i synchronizację oraz wyczyść go po użyciu. Meta App Secret pozostaje wyłącznie po stronie dostawcy. Jeśli pojawi się BLOCKED, usuń przyczynę, nie obchodź kontroli.

## 6. Chroń wynik

Skrypt tworzy tymczasowe pliki Gradle i zasób klienta poza repozytorium. Po zwykłym zakończeniu usuwa folder roboczy. Po przerwaniu zasilania sprawdź folder wyniku pod kątem pozostałości `.build.*`. **Poświadczenie gracza EOS można odczytać z APK**. Nie publikuj pliku ani katalogu roboczego i nie przekazuj kluczy serwerowych. Skrypt nie sprawdza poprawności sekretu w usłudze. Zweryfikuje to dopiero logowanie.

Używaj tylko wyniku po weryfikacji podpisu i manifestu. Instalacja testowa przez USB wymaga tego samego podpisu. Nie wymuszaj obniżenia wersji i nie odinstalowuj gry z zapisem. Najpierw przetestuj połączenie dwóch kont, następnie rozmowę. W **Crew & voice** wybierz **Voice chat**, po przyznaniu dostępu włącz rozmowy ponownie. Poczekaj na połączenie, włącz **Hold left grip to talk**, puść lewy chwyt i dopiero wtedy przytrzymaj go, by mówić. Wyjście, pauza lub utrata sesji powinny zatrzymać audio. Jeśli system przerwie sesję podczas okna zgody, wróć do prywatnego pokoju i potwierdź ten przypadek w teście sprzętowym.

## 7. Sprawdź wspólny Port

Na obu urządzeniach użyj tej samej wersji 116 i tego samego wariantu audio. Klienci 114 i 115 mają inne protokoły. Profil 116 używa protokołu 4. Każdy profil musi najpierw samodzielnie odblokować Port. Po połączeniu w **Crew & voice** obie osoby wybierają **Enter Port together**. Jeśli druga osoba nie potwierdzi, pozostań na stacji albo rozłącz sesję.

- Przejdź do **Crew & voice** z pauzy. Obie osoby włączają **Night relay**. Zatrzymajcie się razem w każdym z czterech punktów na co najmniej sekundę. Obie prędkości muszą być poniżej 0,5 m/s, a odległości od punktu mniejsze niż 5 m. Po czwartym punkcie prowadzący może wybrać **Restart relay**. Otworzenie telefonu przerywa pomiar postoju i pozostawia gracza w sesji.
- Do wspólnego przejazdu potrzebne są dwa wolne auta w odległości do 4 m. W ciągu 10 s kierowca wybiera **Offer ride**, druga osoba wybiera **Request ride**. Każda może wybrać **End ride**. Utrata danych partnera przerywa przejazd.
- Sprawdź utratę śledzenia, odebranie uprawnienia do mikrofonu, zdjęcie gogli i rozłączenie. Nie wchodź do wnętrz solo podczas testu pary. Po zakończeniu sesji dostęp do wnętrz wraca.

### Ostatni kurs w parze

Każdy gracz musi samodzielnie ukończyć prolog na stacji. W odblokowanym Porcie otwórz **Nightwire → Last Run** na każdym profilu i zaznacz udział w parze. Pierwsza pozycja włącza GPS. Dojedźcie do punktu i wysiądźcie. Operator wybiera kanał w telefonie i naciska A przy sygnale. Kierowca potwierdza A, a operator odbiera potwierdzenie, naciskając A jeszcze raz. Powtórzcie wymianę w każdym z trzech miejsc. Jeśli partner odejdzie, wróćcie do ostatniego zapisanego punktu w trybie solo. Nie trzeba włączać mikrofonu.

[Raport 116](MULTI_STAGE_22_PL.md) · [Raport 115](MULTI_STAGE_21_PL.md) · [Raport zmian 114](QUEST_PRIVATE_114.md) · [Raport bazowy v2](BagaBoo_EOS_Meta_Multiplayer_Voice_Report.md)
