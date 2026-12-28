# BagaBoo Ultimate · itch.io · 166.0.0-test.1

**Pakiet dla właściciela gry.** Rozpakuj wszystkie pliki folderu razem. W Windows otwórz [Podpisz.cmd](Podpisz.cmd) i wybierz lokalny klucz. Do itch.io wgraj tylko wynik z folderu `DO_ITCH`. Klucza oraz haseł nie umieszczaj w repozytorium.

[Pełna instrukcja po polsku](START_PL.txt) · [Pola formularza](strona/Fields.txt) · [Materiały do strony](strona) · [Raport 166](../docs/trials165/166.md) · [PDF](../docs/trials165/BagaBoo_Ultimate_166.pdf)

![Okładka promocyjna](strona/cover.png)

## Weryfikacja wydania

| Właściwość | Wynik |
|---|---|
| Aplikacja | BagaBoo Ultimate Itch · com.zbyniu20.bagabooultimate.itch |
| Wersja Androida | 166.0.0-test.1 · kod 266 · min SDK 29 · target SDK 36 |
| Gogle | Quest 3 i Quest 3S · OpenXR · ARM64 · 5 bibliotek · wyrównanie 16 KiB |
| Gra | Wprowadzenie i 35 tras · profil itch · protokół sieciowy 100 |
| APK dostarczony w repozytorium | Bez podpisu właściciela · 38 910 851 bajtów · suma SHA-256 w SHA256SUMS.txt |
| Próba podpisu | Oddzielna kopia i jednorazowy klucz QA · weryfikacja v2 i v3 przy min SDK 24 · kontrola zipalign |
| Testy kodu wydobytego z APK | 205/205 mechanik · 162/162 spotkań · 11 073/11 073 układu UI |
| Materiały | Ilustracja promocyjna AI · 5 ujęć Ultimate z silnika na PC · teksty EN i PL |

Pakiet ma osobny identyfikator i zapis. Pozostawiono nieaktywny kanał automatycznych aktualizacji. Android deklaruje m.in. Internet, mikrofon i śledzenie dłoni oraz ciała. Pokoje dla dorosłych wymagają potwierdzenia w grze. Publiczne repozytorium zawiera kod i niepodpisany APK. Tryb Restricted kontroluje dostęp do strony itch.io, nie dostęp do publicznego repozytorium.

Testy uruchomiono w Godot 4.8 na PC i za pomocą Android SDK. Skrypt podpisu przetestowano na JDK 21 w środowisku Linux z plikiem klucza testowego. Do sprawdzenia na komputerze właściciela pozostają okna Windows i właściwy podpis. Przed otwarciem testów na goglach sprawdź uruchomienie, sterowanie, wydajność i zapis. Działania zewnętrznej usługi kont, internetu i rozmów głosowych na goglach nie potwierdzono.

## Powtórzenie budowy

Użyto Godot 4.8 stable z oficjalnym android_release.apk, JDK 21, Android SDK 36, Build-Tools 36.1.0, cmdline-tools, OpenXR 1.1.65, Godot OpenXR Vendors 5.2.1 i webrtc-native 1.2.2. Po skonfigurowaniu ANDROID_HOME, JAVA_HOME, GODOT_TEMPLATE, XR_AAR, BBU_XR_VENDORS_ZIP oraz BBU_RTC_ZIP uruchom z katalogu repozytorium w Bash

```bash
bash tools/itch83.sh ../BBU166-rebuild-unsigned.apk
bash tools/verify83.sh ../BBU166-rebuild-unsigned.apk
```

Skrypt Podpisz.java jest przypisany do sumy oryginalnego APK. Nowy eksport może różnić się bajtami. Dla kolejnego wydania ustal nową sumę po sprawdzeniu artefaktu. Zwiększ kod wersji i zachowaj podpis tego samego wydawcy.
