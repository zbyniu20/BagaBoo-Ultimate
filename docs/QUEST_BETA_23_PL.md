> Archiwum. Na tej gałęzi użyj [instrukcji dla wersji 24](QUEST_BETA_24_PL.md). Nie instaluj niższego kodu w celu odczytu ID.

# BagaBoo Ultimate 23 • prywatna próba na Quest 3 i 3S

**Status z 23 grudnia 2026 r.** Kod i próby laboratoryjne są dostępne. APK, dostęp do usług i dystrybucja pozostają do sprawdzenia. Właściciel wykonuje poniższe czynności na swoim Chromebooku. Testerom wystarczą własne konta, gogle i prywatny kanał Meta.

## 1. Pobranie bez naruszania wcześniejszych katalogów

W terminalu Linux na Chromebooku wykonaj ten blok. Katalog jest za każdym razem nowy. Kontrola sprawdza, czy historia gałęzi zawiera końcowy commit kodu i czy pliki wykonywalne są z nim zgodne. Po błędzie przerwij.

```bash
cd "$HOME" &&
B23=$(mktemp -d "$HOME/BagaBoo-23.XXXXXXXX") &&
git clone --single-branch --branch feature/ultimate-23-private-beta https://github.com/zbyniu20/BagaBoo-Ultimate.git "$B23/src" &&
cd "$B23/src" &&
CODE23=09d998f8999ab8df723734275638d0bbe461540c &&
git merge-base --is-ancestor "$CODE23" HEAD &&
git diff --exit-code "$CODE23" HEAD -- game integrations tests tools &&
git rev-parse HEAD &&
python3 tools/quest_doctor.py
```

Sama kontrola to `python3 tools/quest_doctor.py`. Kod wyjścia 2 oznacza listę braków. Program nie loguje się do paneli. Jeśli ustawiono pliki do podpisu, porównuje publiczny certyfikat klucza z APK 111. Nie wpisuj sekretu EOS. Przy pierwszym podejściu blokada Review jest oczekiwana. Nie instaluj ponownie składników z wynikiem PASS.

## 2. Ścieżki i identyfikatory

W tym samym terminalu ustaw brakujące ścieżki. Zostaw działające wartości. Przykład zakłada standardowy katalog Android SDK. Użyj własnego, jeśli jest inny.

```bash
umask 077
export BB="$HOME/.config/bagaboo-quest"
mkdir -p "$BB"
export QUEST_PRIVATE_SDK="${QUEST_PRIVATE_SDK:-$HOME/quest-private-sdk}"
export QUEST_CLIENT_FILE="${QUEST_CLIENT_FILE:-$BB/quest114.client.json}"
export QUEST_REVIEW_FILE="$BB/quest118.deployment.json"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export ANDROID_NDK_ROOT="${ANDROID_NDK_ROOT:-$ANDROID_HOME/ndk/29.0.14206865}"
python3 integrations/quest/prepare.py --check-ids --client "$QUEST_CLIENT_FILE"
```

Nazwa `quest114.client.json` jest zamierzona. To zewnętrzny plik właściciela z pięcioma ID i pustą wartością EOS_CLIENT_SECRET. Nie zastępuj go, nie wysyłaj na GitHub. Pliki konfiguracyjne powinny mieć tryb 600. Zgodność transkrypcji nie potwierdza stanu paneli. Jeśli ID się różnią, zatrzymaj budowę i wyjaśnij różnicę. Nie usuwaj kontroli w prepare.py.

W katalogu prywatnym SDK sprawdź pełne nagłówki Meta Platform i Epic Android w `include`, biblioteki `arm64-v8a/libovrplatformloader.so` i `arm64-v8a/libEOSSDK.so`, zgodny `eos-sdk.aar` oraz `godot-android-source.zip`. Wersje zgłoszone przez właściciela to Meta 210.0 i EOS Android 1.20.1.3 static-stdc++. Wymagają próby z właściwymi nagłówkami. Sprawdź Godot 4.8, JDK 21, SDK 36, Build Tools 36.1.0, NDK 29 i CMake 3.22.1. Dla podpisu uzupełnij lokalnie tylko puste zmienne. Wpisuj ścieżki bez cudzysłowów.

```bash
for key in QUEST_SOLO GODOT_TEMPLATE XR_AAR QUEST_KEY QUEST_ALIAS QUEST_PASSWORD_FILE
do
  if [ -z "${!key:-}" ]; then read -r -p "$key > " "$key"; fi
  export "$key"
done
python3 tools/quest_doctor.py
```

Kolejno podaj ścieżkę do zaufanego podpisanego APK 111, oficjalnego android_release.apk 4.8, AAR OpenXR 1.1.65, istniejącego keystore, nazwę aliasu i **ścieżkę** do prywatnego pliku jego hasła. Nie wpisuj samego hasła. Klucz i plik hasła trzymaj poza Git z uprawnieniami 600, zachowaj kopię klucza. Przy różnych hasłach klucza i magazynu zweryfikuj lokalnie obsługę podpisu przed budową. Brak zgodności certyfikatu zatrzymuje aktualizację.

## 3. Zanim udostępnisz komukolwiek build

- Sprawdź w Meta wszystkie kanały i najwyższy versionCode. W tej gałęzi 117 jest kandydatem Meta ID, a 118 kandydatem gry z głosem. Oba muszą być wolne i wyższe od użytych. Jeśli którykolwiek jest zajęty, zmień profile, odpowiedni test wersji i ponów walidację, zanim przejdziesz dalej.
- Sprawdź DDA. Ostatni dostępny opis wskazywał niepodpisaną umowę i puste kanały. Tylko uprawniona osoba podpisuje. Potwierdź dostęp aplikacji, pakiet, uprawnienie User ID Active, DUC, odbiorców, politykę prywatności i zgodę dorosłych. [Projekt EN/PL](PRIVACY_23_DRAFT.md) wymaga uzupełnienia. Wstrzymaj zaproszenia do czasu zamknięcia braków.
- Używaj tylko kont zweryfikowanych dorosłych. Wyklucz konta młodzieżowe. Dziedziczenie roli w organizacji nie dowodzi uprawnienia do aplikacji. Sprawdź entitlement każdego konta.
- W Epic wybierz BagaBoo Ultimate, sandbox Live, wdrożenie **BagaBooQuestTest / Private / Active**. Nigdy nie wybieraj publicznego Live Deployment. Potwierdź dostawcę Oculus, środowisko Quest, klienta BagaBooUltimateQuest i politykę BagaBooQuestPlayer z wymaganym użytkownikiem, bez Trusted Server. Sprawdź faktycznie zapisane akcje z review.py, w tym createLobbyConference. Nie nadawaj createRoomToken.

## 4. Pierwsze identyfikatory bez logowania do EOS

Jeśli grupa jest już prawidłowo skonfigurowana, przejdź do punktu 5. W bieżącej aplikacji 118 pozycja **Crew & voice → Meta ID / Private** służy do odczytu ID dodatkowej osoby przed Connect. Ta aplikacja nadal wymaga zbudowania z pełnymi zależnościami.

Jeśli brakuje pierwszych dwóch ID, właściciel może osobno zbudować profil **Quest ID 117**. Nie wymaga sekretu, uprawnień Epic ani mikrofonu. Wymaga Meta SDK, zgodnego podpisu i zatwierdzenia warunków diagnostyki. Nie wgrywaj starego 112 ani 117 na urządzenie z nowszą wersją. Wewnętrzny podgląd ID dla tego wariantu trwa 20 sekund.

```bash
META_REVIEW="$BB/probe117.meta.json"
test -e "$META_REVIEW" || install -m 600 integrations/quest/diagnostic/meta.example.json "$META_REVIEW"
nano "$META_REVIEW"
```

Wpisz lokalny Meta App ID i po sprawdzeniu wersji ustaw approved_version_code na liczbę 117. Potwierdź wyłącznie warunki zgodne ze stanem faktycznym. Pozostaw false i przerwij, jeśli dowolny warunek wymaga wyjaśnienia. Przed podpisem sprawdź wyniki części Meta, narzędzi Android i certyfikatu w diagnostyce.

```bash
QUEST_CLIENT_FILE="$META_REVIEW" QUEST_OUT="$BB/build117-id" bash tools/quest_private.sh diagnostic
```

Dostęp do aplikacji zapewnij dopiero po formalnościach, prywatnie. Każdy odczytuje własny app-scoped Meta User ID z menu ekipy i przekazuje go wyłącznie właścicielowi uzgodnioną prywatną drogą. Bez zdjęć ekranu w raportach.

W Epic w grupie **BagaBooQuestTesters** wybierz typ konta Oculus odpowiadający integracji Quest i wprowadź identyfikator tego użytkownika. Jeśli panel nie udostępnia właściwego typu, zatrzymaj próbę. Nie używaj adresu e-mail, nicku, App ID ani EOS PUID zamiast ID Meta. Zaznacz tylko prywatne wdrożenie, zapisz, otwórz ponownie i sprawdź **1/1** oraz listę dozwolonych kont. Poprzedni opis 0/1 i brak Account IDs nie potwierdzają dostępu. Sprawdź odmowę dla kontrolnego konta spoza grupy.

## 5. Kontrola wdrożenia i właściwy build

Wybierz nową nazwę pliku przeglądu, jeśli istnieje już wcześniejsza wersja. Uruchom po ponownym sprawdzeniu obu paneli. Program pyta również o ID publicznego wdrożenia do wykluczenia. Nie używa go do połączeń.

```bash
python3 integrations/quest/review.py --voice --client "$QUEST_CLIENT_FILE" --review "$QUEST_REVIEW_FILE" &&
python3 integrations/quest/prepare.py --check-ids --client "$QUEST_CLIENT_FILE" --review "$QUEST_REVIEW_FILE" --voice &&
python3 tools/quest_doctor.py
```

Po pełnym PASS zamknij zbędne programy. Sprawdź wolne miejsce i RAM. Kompilacja używa jednego pracownika Gradle, Kotlin w procesie i limitu CMake. Ustawienia są wstępne. Pamięć Chromebooka i zachowanie Gradle wymagają pomiaru. Jeśli system przerwie proces z braku RAM, zachowaj dane, usuń wyłącznie prywatne pozostałości nieudanej kompilacji po ich sprawdzeniu i użyj dostępnego mocniejszego komputera. Nie usuwaj środowiska ani klucza.

```bash
export QUEST_OUT="$BB/build118-voice"
bash tools/quest_private.sh voice
```

Wpisz EOS Client Secret tylko w dwóch ukrytych pytaniach terminala. Nie zapisuj go w pliku klienta, zmiennych, czacie, historii ani logach. Nie używaj śledzenia powłoki. Narzędzia eksportu tworzą prywatną konfigurację w katalogu roboczym i pakują ją do APK. Po zwykłym zakończeniu usuwają katalog tymczasowy. Po awarii sprawdź go ręcznie. Poświadczenie klienta w APK jest możliwe do odczytania. Ogranicz jego uprawnienia. Nigdy nie używaj Meta App Secret ani poświadczeń serwera. Nie udostępniaj APK publicznie.

## 6. Weryfikacja i instalacja u właściciela

```bash
APK="$QUEST_OUT/Quest-voice.apk"
python3 integrations/quest/verify.py "$QUEST_SOLO" --online "$APK" --review "$QUEST_REVIEW_FILE" --voice &&
(cd "$QUEST_OUT" && sha256sum Quest-voice.apk > SHA256SUMS && sha256sum -c SHA256SUMS)
```

Porównaj skrót także z wynikiem samej kompilacji. Przy problemie z podpisem, wersją lub manifestem zatrzymaj się. Dla jednego podłączonego i autoryzowanego urządzenia sprawdź wersję przed aktualizacją.

```bash
adb devices
adb shell dumpsys package com.zbyniu20.bagabooultimate | grep versionCode
```

Jeśli kontrola wersji i podpisu jest prawidłowa, wykonaj instalację właściciela.

```bash
adb install -r "$APK"
```

Nie wymuszaj obniżenia wersji. Nie odinstalowuj gry i nie czyść danych. Do odwrotu zatrzymaj dystrybucję, odbierz dostęp online i przygotuj poprzedni sprawdzony kod z odczytem nowych zapisów, wyższym wolnym numerem i tym samym podpisem. Sprawdź najpierw kopię profilu testowego. Obsługa aktualizacji na urządzeniu pozostaje do sprawdzenia.

## 7. Kanał prywatny i kolejność prób

Właściciel wybiera **Meta Distribution → Release channels → Beta → Users → Email Invite Users**. Sprawdza przed każdą turą przypisany APK, odbiorców i własność kont. Najpierw dostęp właściciela. Jeżeli potrzeba wariantu ID, udostępnij wyłącznie zatwierdzoną diagnostykę małej grupie, potem tę samą aplikację z wyższym numerem. Nie publikuj w sklepie. Użycie poczty Meta i dopisanie do grupy Epic to dwa odrębne kroki. Testerzy instalują grę z biblioteki Meta. Nie potrzebują ADB ani osobnego konta Epic w planowanym przepływie Connect.

| Etap | Czas próby | Warunki przejścia dalej |
|---|---|---|
| 1 właściciel | 15 min | Pierwszy start EN, zapis PL po restarcie, solo, ID, entitlement, Connect, odmowa mikrofonu, utrata Wi-Fi, ponowne wejście. Sprawdź PUID po ponownym logowaniu bez wpisywania go do raportu. |
| 2 różne konta i sieci | 20–30 min | Oddzielne tożsamości, zaproszenie i odrzucenie po 10 s, później przyjęcie. Obustronny ruch, dźwięk, cisza po puszczeniu chwytu, wyciszenie, pauza, powrót, wynik i rewanż. Zamień gospodarza w nowej sesji. |
| 4, następnie 5 | po 25 min | Każdy widzi 3, potem 4 osoby. Wyciszenie jednej nie wycisza innych. Sprawdź wyjście, ponowne zaproszenie, utratę gospodarza, zmianę pokoju i różne odblokowania. |
| 6 i kontrola limitu | co najmniej 30 min | Każdy widzi 5 postaci. Sprawdź 30 kierunków mowy, 2 rundy, limit ofert, próbę zajęcia 7. miejsca bez rozszerzania uprawnień, zużycie pamięci i temperaturę na obu modelach. |

Przy każdej turze jedna osoba prowadzi, druga zapisuje anomalie. Sprawdź gogle pod kątem komfortu, prawidłowej skali, dwóch oczu, kontrolerów i celu 72 FPS. Przerwij przy wycieku głosu, utracie zapisu, obcym graczu, błędnej tożsamości, niepożądanym nadawaniu, awarii albo dyskomforcie. Po zakończeniu usuń adresy z kanału, identyfikatory z grupy Epic i roboczej listy, zakończ pokoje, sprawdź odmowę po świeżym logowaniu. Odbierz skompromitowane poświadczenia.

### Tester • EN

Start at Station 59. Try **Expeditions → Last Run** for the solo prologue. Return to **Crew & voice → Private test • adults**. One player selects **Create private room**. Guests choose **Join • my EOS ID**, share the number privately with the host and close the dialog. The host invites each guest using their EOS player ID. Accept within 10 seconds. Everyone selects **Ready**. The host selects **Start**.

Tell the next player their symbol and transmit yours. Your number is on the HUD. If you play silently, your own symbol appears after 12 seconds. Restore 24 signals before three mistakes or missed deadlines. Choose Rematch after the result. Voice is optional. Enable Voice chat, approve access and select it again. Enable push to talk, release the left grip, then hold it to talk. Use Select player before Mute. Leave if you feel uncomfortable.

### Tester • PL

Zacznij na stacji. Prolog Last Run przejdziesz samodzielnie w Wyprawach. Wróć do **Ekipa i głos → Test prywatny • dorośli**. Gospodarz tworzy pokój. Goście wyświetlają swój EOS ID, przekazują go prywatnie gospodarzowi i zamykają okno. Gospodarz wprowadza EOS ID gościa, który ma 10 sekund na przyjęcie. Wszyscy wybierają Gotowy, gospodarz Start.

Przekaż sąsiadowi jego znak i nadaj własny. Twój numer jest na ekranie. Po 12 sekundach zobaczysz własny znak. Odtwórzcie 24 sygnały, zanim popełnicie trzy błędy lub przegapicie terminy. Po wyniku jest rewanż. Głos jest opcjonalny. Włącz czat, po zgodzie wybierz go ponownie. Włącz mówienie chwytem, puść i przytrzymaj lewy chwyt. Przed wyciszeniem wybierz numer gracza. Po zmianie składu sprawdź ponownie stan głosu.

### Wzór zgłoszenia

Wersja, model gogli, język, godzina i strefa, liczba graczy, rola, numer rundy i sygnału, czynności, oczekiwany efekt, wynik, powtarzalność, działanie po powrocie. Przekaż prywatnie właścicielowi. Bez identyfikatorów kont, tokenów, rozmów, surowych logów ani zrzutów okien prywatnych. Polecenie zgłoszenia w grze wycisza i wskazuje kontakt. Samo nie wysyła wiadomości.

[Dokumentacja Epic](https://dev.epicgames.com/docs/dev-portal/product-management) · [Android](https://dev.epicgames.com/docs/epic-online-services/platforms/android) · [Kanały Meta](https://developers.meta.com/vr/resources/publish-release-channels-add-users/) · [Dane w Meta](https://developers.meta.com/vr/resources/publish-data-use/)
