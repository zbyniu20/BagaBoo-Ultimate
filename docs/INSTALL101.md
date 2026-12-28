# Instalacja 101 na Quest 3S lub Quest 3 z Chromebooka

**Oba pliki czekają na podpis właściciela.** Nie wysyłaj nikomu klucza ani hasła. Na komputerze musi być dostępny oryginalny plik klucza i jego hasło. Użyj aliasu, którym podpisano poprzednią wersję danego wariantu. Klucz tymczasowy wykorzystany podczas kontroli nie służy do aktualizacji. Nie kasuj poprzedniej instalacji ani danych, jeśli Android zgłosi konflikt podpisów.

| Plik | Przeznaczenie | Pakiet |
|---|---|---|
| Ultimate-101-Solo-unsigned.apk | Gra lokalna bez internetu i mikrofonu, aktualizacja linii podstawowej | com.zbyniu20.bagabooultimate |
| Ultimate-101-Itch-unsigned.apk | Osobny profil testowy z pokojami prywatnymi dla dorosłych, WebRTC i głosem | com.zbyniu20.bagabooultimate.itch |

Obie wersje mają kod 201. Różne identyfikatory oznaczają osobne zapisy. Wariant itch nie przenosi postępu z Solo. Wersja Next ma jeszcze inny identyfikator. Przed aktualizacją upewnij się, że nie zastępujesz potrzebnej wersji diagnostycznej Meta lub innego wariantu o tym samym identyfikatorze i innych funkcjach.

## 1. Przygotuj Linux

1. Pobierz ZIP na Chromebooka. W aplikacji Pliki otwórz archiwum.
2. Utwórz katalog `Ultimate101` w sekcji **Pliki systemu Linux**. Skopiuj do niego zawartość ZIP, włącznie ze skryptem `sign52.sh` oraz plikiem SHA256SUMS.
3. Uruchom Terminal → Linux. Wklej po jednej linii. Jeżeli SDK jest w innym miejscu, ustaw właściwy katalog w ANDROID_HOME.

```bash
cd "$HOME/Ultimate101"
sha256sum -c SHA256SUMS
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/build-tools/36.1.0:$PATH"
command -v adb apksigner zipalign keytool
```

Weryfikacja powinna zwrócić OK i ścieżki czterech narzędzi. Przy braku programu sprawdź Platform Tools, Build Tools 36.1.0 i JDK 21.

## 2. Podpisz wybrany plik

1. Wskaż nazwę wariantu. Do gry solo zostaw pierwszą linię. Do prywatnej sieci wpisz zamiast niej `WARIANT=Itch`.
2. Polecenie read poprosi o pełną ścieżkę do własnego klucza, np. zaczynającą się od /home/. Nie wpisuj cudzysłowów w odpowiedzi.
3. Polecenie keytool poprosi lokalnie o hasło i wyświetli alias. Wpisz ten alias po następnym pytaniu. Jeśli odcisk certyfikatu różni się od poprzedniego, przerwij.
4. Uruchom skrypt. Nazwa skryptu pochodzi z etapu 52. Przyjmuje ścieżkę do dowolnego wyrównanego APK. Przy wpisywaniu hasła terminal może nie wyświetlać znaków.

```bash
WARIANT=Solo
read -r -p "Ścieżka do pliku klucza > " KLUCZ
keytool -list -keystore "$KLUCZ"
read -r -p "Alias > " ALIAS
bash sign52.sh "Ultimate-101-$WARIANT-unsigned.apk" "$KLUCZ" "$ALIAS"
apksigner verify --verbose --print-certs "Ultimate-101-$WARIANT-signed.apk"
```

Sprawdź, że podpis v2 i v3 ma wartość true. Jeżeli plik wynikowy już istnieje, skrypt nie zapisze na nim kolejnej wersji. Brak klucza poprzedniej wersji lub hasła blokuje zgodną aktualizację.

## 3. Podłącz i zainstaluj

1. Na telefonie w Meta Horizon otwórz sparowane gogle, ich ustawienia i włącz tryb deweloperski. Użyj konta z dostępem deweloperskim.
2. Podłącz włączone gogle do Chromebooka kablem USB-C do danych. Udostępnij urządzenie USB środowisku Linux w ChromeOS, jeśli pojawi się pytanie.
3. Załóż gogle i zezwól na debugowanie USB z tego komputera. Zdejmij je i w tym samym terminalu uruchom pierwszą komendę. Przy jednym urządzeniu z napisem `device` wykonaj drugą.

```bash
adb devices -l
adb install -r "Ultimate-101-$WARIANT-signed.apk"
```

4. Przejdź dalej tylko po `Success`. Przy `unauthorized` wróć do zgody w goglach. Przy pustej liście sprawdź kabel i udostępnienie USB do Linux. Przy `INSTALL_FAILED_UPDATE_INCOMPATIBLE` sprawdź użyty certyfikat, przy `VERSION_DOWNGRADE` numer obecnej instalacji. Nie wymuszaj obniżenia wersji.
5. W goglach otwórz Bibliotekę → Nieznane źródła → BagaBoo Ultimate lub BagaBoo Ultimate Itch. Wypełnij arkusz QUEST101.md. Do gry w pokoju wszyscy testerzy powinni mieć ten sam wariant itch i wydanie.
6. Jeśli masz już autoryzowany kanał Meta i chcesz testować drogę przez sklep, to osobny proces. Ten pakiet nie został opublikowany.

Instrukcje producentów — [Meta ADB](https://developers.meta.com/vr/documentation/native/android/ts-adb/), [Android apksigner](https://developer.android.com/tools/apksigner), [podpis aktualizacji](https://developer.android.com/studio/publish/app-signing).
