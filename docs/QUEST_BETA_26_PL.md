# BagaBoo Ultimate 26.2 • od Chromebooka do pierwszej próby

**Zacznij tylko od kroku 1.** Żaden APK online nie został jeszcze podpisany. Kolumna BLOCKED oznacza brak lub problem na komputerze, na którym wykonano polecenie. Pierwsze uruchomienie może wskazać brak potwierdzenia z paneli. To oczekiwane przed krokiem 4.

## 1. Pobranie i kontrola bez budowania

Dla wersji 26.2.0-rc.1 (proponowany kod 121) w terminalu Linux Chromebooka wklej cały blok. Tworzy nowy katalog, zachowuje dotychczasowe pliki i nie pyta o sekret.

```bash
export QUEST_REVIEW_FILE="$HOME/.config/bagaboo-quest/quest121.deployment.json"
unset QUEST_OUT
cd "$HOME" &&
B26=$(mktemp -d "$HOME/BagaBoo-26.XXXXXXXX") &&
git clone --single-branch --branch feature/ultimate-25-26-beta https://github.com/zbyniu20/BagaBoo-Ultimate.git "$B26/src" &&
cd "$B26/src" &&
CODE26=b92b91dfd0b10d5bbb848eb676dfb92f7cc4fd23 &&
git merge-base --is-ancestor "$CODE26" HEAD &&
git diff --exit-code "$CODE26" HEAD -- game integrations tests tools &&
pwd &&
bash tools/quest_beta.sh check voice
```

Zachowaj ścieżkę wypisaną przez pwd, aby wrócić do katalogu po zamknięciu terminala. Jeżeli potrzebujesz pomocy, wystarczą nazwy pozycji BLOCKED. Nie przesyłaj konfiguracji, danych kont, kluczy ani zdjęć paneli. Po błędzie Git lub różnicach plików zatrzymaj się.

## 2. Przygotowanie narzędzi właściciela

W tym samym terminalu zachowaj działające ustawienia. Skrypt zakłada Linux x86_64, Python 3.11+, Godot 4.8, JDK 21, Android SDK 36, Build Tools 36.1.0, cmdline-tools/latest, CMake 3.22.1 i NDK 29.0.14206865. Domyślne ścieżki są w [quest_beta.sh](../tools/quest_beta.sh). Wskaż inne ścieżki, jeżeli pliki są już gdzie indziej.

```bash
umask 077
export BB="$HOME/.config/bagaboo-quest"
mkdir -p "$BB"
export QUEST_PRIVATE_SDK="${QUEST_PRIVATE_SDK:-$HOME/quest-private-sdk}"
export QUEST_CLIENT_FILE="${QUEST_CLIENT_FILE:-$BB/quest114.client.json}"
export QUEST_REVIEW_FILE="$BB/quest121.deployment.json"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export ANDROID_NDK_ROOT="${ANDROID_NDK_ROOT:-$ANDROID_HOME/ndk/29.0.14206865}"
unset QUEST_OUT
bash tools/quest_beta.sh ids
```

- Zachowaj istniejący plik klienta z pięcioma ID. Nazwa quest114.client.json jest celowa. Gdy pliku brakuje, poza repozytorium utwórz prywatną kopię [wzoru](../integrations/quest/client.example.json) i wpisz pięć ID z paneli. Pole EOS_CLIENT_SECRET musi pozostać pustym ciągiem. Ustaw tryb 600. Zgodność transkrypcji nie potwierdza stanu paneli. Przy różnicy wyjaśnij ją i nie omijaj kontroli.
- QUEST_PRIVATE_SDK musi zawierać godot-android-source.zip z Godot 4.8, pełne include z SDK Meta Platform, arm64-v8a/libovrplatformloader.so, a dla gry online również nagłówki EOS Android, arm64-v8a/libEOSSDK.so i zgodny eos-sdk.aar. Wykorzystaj licencjonowane pakiety poza Git.
- QUEST_SOLO wskazuje oryginalny podpisany APK 111, XR_AAR wskazuje OpenXR 1.1.65. GODOT_TEMPLATE domyślnie wskazuje ~/.local/share/godot/export_templates/4.8.stable/android_release.apk. QUEST_KEY to plik dotychczasowego klucza, QUEST_ALIAS to alias, QUEST_PASSWORD_FILE to ścieżka do prywatnego pliku hasła. Pliki klucza i hasła muszą należeć do właściciela, poza Git, z trybem 600. Wpisuj wyłącznie ścieżki bez cudzysłowów oraz alias. Nie wpisuj haseł w tym kroku.

```bash
for key in QUEST_SOLO XR_AAR QUEST_KEY QUEST_ALIAS QUEST_PASSWORD_FILE
do
  if [ -z "${!key:-}" ]; then read -r -p "$key > " "$key"; fi
  export "$key"
done
bash tools/quest_beta.sh check voice
```

## 3. Dostęp i opcjonalny odczyt Meta ID

W Meta sprawdź pakiet com.zbyniu20.bagabooultimate, uprawnienie do aplikacji, User ID Active, DDA, DUC, odbiorców, treść [informacji o prywatności](PRIVACY_26_DRAFT.md) i zgody. Ustal najwyższy versionCode we wszystkich kanałach i na urządzeniach. 119 i 121 to propozycje, bez rezerwacji. Jeśli potrzebny kod był użyty lub jest zbyt niski, zatrzymaj procedurę i zaktualizuj profile oraz testy. Nie obniżaj wersji i nie odinstalowuj gry w celu obejścia problemu.

**Jeśli masz już zbudowaną betę z tym menu**, tester z dostępem przez Meta może odczytać ID bez logowania do Epic.

1. Na stacji otwórz **Crew & voice → Show my Meta ID** (po polsku **Pokaż moje Meta ID**) i potwierdź przyciskiem A.
2. Przekaż numer wyłącznie gospodarzowi prywatnym kanałem. Okno Androida zamknie się po 20 sekundach. Odczyt można powtórzyć.
3. Po przyznaniu dostępu w Epic wybierz **Multiplayer • sign in**. Numer Meta służy do przyznania dostępu. Zaproszenia do pokoju nadal używają EOS ID.

**Pierwsze budowanie** wymaga potwierdzenia grupy 2–6 dorosłych kont w kroku 4. Jeżeli nie masz jeszcze ID dwóch osób i nie masz gotowej bety, użyj profilu diagnostycznego 119 bez EOS i mikrofonu. W pozostałych przypadkach możesz go pominąć. Pozwala odczytać ID użytkownika właściwe dla tej aplikacji. Pierwsza kontrola może zgłosić brak pliku przeglądu, który utworzy review. Potwierdzaj wyłącznie sprawdzone fakty.

```bash
bash tools/quest_beta.sh check diagnostic
```

```bash
bash tools/quest_beta.sh review diagnostic &&
bash tools/quest_beta.sh check diagnostic &&
bash tools/quest_beta.sh build diagnostic &&
bash tools/quest_beta.sh verify diagnostic
```

Plik przeglądu to domyślnie probe119.meta.json w BB. Po weryfikacji wynik znajdziesz w $BB/build119-diagnostic/Quest-diagnostic.apk. Dostęp tylko dla uprawnionych osób prywatnym kanałem. Każdy przekazuje właścicielowi własny identyfikator Meta prywatnie. Bez zrzutów ekranu.

## 4. Gra z głosem • 121

1. W Epic odczytaj wartości ponownie z BagaBoo Ultimate. Sandbox Live, wyłącznie **BagaBooQuestTest • Private**, aktywne mapowanie Oculus / Quest. Publiczny Live Deployment jest wykluczony. Identyfikator publiczny służy wyłącznie do lokalnego porównania w kreatorze.
2. W grupie BagaBooQuestTesters ogranicz dostęp do tego wdrożenia i właściwych identyfikatorów kont Oculus 2–6 zweryfikowanych dorosłych. Zapisz, otwórz ponownie i sprawdź zarówno członków, jak i przypisane wdrożenie. Nie zastępuj Meta User ID adresem, App ID ani EOS PUID. Dostęp przez Meta i uprawnienie w Epic wymagają osobnego sprawdzenia.
3. Porównaj BagaBooUltimateQuest i BagaBooQuestPlayer z [kreatorem](../integrations/quest/review.py). Wymagany użytkownik, bez Trusted Server, dla głosu createLobbyConference, bez createRoomToken. Sprawdź również dostęp i licencje SDK. Nie potwierdzaj pytań na podstawie samego raportu.
4. W terminalu wykonaj poniższy blok. Jeżeli plik przeglądu 121 już istnieje i jest aktualny, pomiń review. Dla kolejnego przeglądu ustaw nową nazwę w QUEST_REVIEW_FILE. Nie używaj potwierdzeń 118 ani 120.

```bash
bash tools/quest_beta.sh ids &&
bash tools/quest_beta.sh review voice &&
bash tools/quest_beta.sh check voice
```

Dopiero po pomyślnym wyniku uruchom kompilację.

```bash
bash tools/quest_beta.sh build voice &&
bash tools/quest_beta.sh verify voice
```

Podaj EOS Client Secret tego klienta dwukrotnie, tylko w ukrytych pytaniach terminala. Nigdy nie używaj Meta App Secret. Nie korzystaj z historii poleceń, zmiennych środowiska, logowania powłoki ani czatu do podawania sekretu. Skrypt tworzy prywatny katalog roboczy. Przy normalnym wyjściu go usuwa. Po przerwaniu zasilania sprawdź pozostałości .build.*. Poświadczenie klienta zawarte w APK można odczytać. Ogranicz jego uprawnienia i dystrybucję. Nie przesyłaj APK do publicznego repozytorium.

Domyślny wynik to $BB/build121-voice/Quest-voice.apk i SHA256SUMS. Skrypt nie nadpisze istniejącego katalogu. Przy powtórce ustaw QUEST_OUT na nową, nieistniejącą ścieżkę poza Git i zachowaj ją również przy verify. Weryfikacja obejmuje podpis zgodny z 111, manifest, architekturę, biblioteki, konfigurację i sumę pliku.

## 5. Pierwsza instalacja i próba

Po weryfikacji podłącz jedne autoryzowane gogle właściciela. Jeżeli gra jest zainstalowana, sprawdź wersję i zgodność podpisu. Przerwij przy konflikcie.

```bash
adb devices
adb shell dumpsys package com.zbyniu20.bagabooultimate | grep versionCode
```

Po sprawdzeniu wersji i uprawnień uruchom tylko dla właściwego profilu 121.

```bash
bash tools/quest_beta.sh verify voice &&
adb install -r "${QUEST_OUT:-$BB/build121-voice}/Quest-voice.apk"
```

Instalacja lokalna nie nadaje uprawnień Meta. Testuj dostęp właściciela, potem dwóch osób, na końcu całą grupę przez prywatny kanał. Wszyscy używają tej samej wersji. Przerwij przy odmowie uprawnień, wejściu osoby spoza listy albo nieoczekiwanej transmisji głosu.

| Próba | Oczekiwany wynik |
|---|---|
| Właściciel | Start w EN na czystym profilu. Crew & voice → First steps. Dłonie, kalibracja, obie soczewki, zapis języka, odmowa mikrofonu, uśpienie, powrót. |
| Dwa konta, dwie sieci | Po logowaniu gość wybiera Join • my EOS ID. Gospodarz wybiera Create private room i wpisuje prywatnie otrzymany EOS ID w dialogu zaproszenia. Odczekaj 10 sekund, ponów i przyjmij. Sprawdź ruch obu stron. |
| Głos | Za zgodą Local mic test • 5s. Partner nic nie słyszy. Następnie włącz rozmowę, nadawanie i przytrzymaj lewy chwyt. Potwierdź oba kierunki, ciszę po puszczeniu, wyciszenie, pauzę i brak samoczynnego wznowienia nadawania. |
| 3–6 uczestników | Gospodarz wybiera Next mission, wszyscy Ready, gospodarz Start. Cztery zadania, rewanż, utrata Wi-Fi, odtworzenie w nowym pokoju. Po odblokowaniu Portu przez każdego włączcie Port i sprawdźcie wspólny powrót. |
| Arena | Crew & voice → po dołączeniu grupy przejdź za Save local report. Gospodarz wybiera Mode, Route i Difficulty. Wszyscy głosują przy nazwie trybu, gospodarz wybiera Start z nazwą trybu. Zacznijcie od Free Roam i sprawdźcie B na kontrolerze gościa. Następnie Escape Together. |
| Dłuższy test | Na Quest 3 i 3S sprawdź 30 minut, potem dwie godziny. Zanotuj przycięcia, temperaturę, baterię, zapisy i utratę śledzenia. Użyj Save local report na stacji. |

W zgłoszeniu podaj wersję, model gogli, liczbę osób, tryb, kroki, oczekiwany i rzeczywisty wynik. Pomiń ID, rozmowy i dane logowania. [Raport i ograniczenia](MULTI_STAGE_26_PL.md).
