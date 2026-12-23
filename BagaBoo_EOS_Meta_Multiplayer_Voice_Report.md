# BagaBoo Ultimate · Meta Quest i Epic Online Services · Master Prompt v2

23 grudnia 2026 · Teens and Adults 13+ z uwzględnieniem progów regionalnych · 0 € dodatkowych wydatków

**Werdykt.** Powstał osobny wariant diagnostyczny do uzyskania identyfikatorów przed Epic oraz kod prywatnej próby dwóch graczy. Przeszły kompilacja Kotlin do DEX, kontrola stanu odczytu ID w C++ na komputerze, eksport zasobów i testy lokalne. Brak nagłówków i bibliotek dostawców blokuje APK 112 i 113. Liczba podłączonych gogli, rzeczywistych klientów EOS i sprawdzonych mikrofonów wynosi 0. Dostępny do instalacji pozostaje podpisany wariant solo 111.

[Gałąź robocza](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/feature/quest-eos-multiplayer-voice) · [Historia i końcowy commit raportu](https://github.com/zbyniu20/BagaBoo-Ultimate/commits/feature/quest-eos-multiplayer-voice) · [Pełna różnica](https://github.com/zbyniu20/BagaBoo-Ultimate/compare/feature/bagaboo-multi-stage-20...feature/quest-eos-multiplayer-voice)

- Bazą jest [87d8e6c7ae577f4b05c73a79a96d9652b987fba1](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/87d8e6c7ae577f4b05c73a79a96d9652b987fba1), najnowsza potwierdzona wersja 20.0.0-alpha.1, Android 111. Drzewo 1d933cd1b9e2007e79ad2705b07f802345bd201f. Zachowano wszystkie zmiany 14–20 oraz prace integracyjne sprzed v2.
- Końcowy SHA kodu wraz z testami to [60fbdf3bfdc13438bbc467b4f13bb0acbe894415](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/60fbdf3bfdc13438bbc467b4f13bb0acbe894415). Następny commit dodaje dwie identyczne kopie raportu. SHA zawierającego go commitu można odczytać z historii gałęzi.
- Nie ma zmian w game/, main, gh-pages ani CI. Sprawdzono drzewo .github przed publikacją. Brak workflow w bazie i w zmianach. Nie uruchomiono Actions, nie użyto Oracle, nie otwarto laboratorium na internet, nie wysyłano wniosków, zaproszeń ani wiadomości. Bez podpisywania umów i publikacji sklepowej.
- **Szacunek całej gry po każdym etapie A–J wynosi 90%**. To dotychczasowa ocena projektowa zaawansowanej alfy. Bez odbioru na urządzeniach nie ma podstawy do zwiększenia wyniku. Nie oznacza to 90% sprawności EOS.

## Stan paneli i zależności

Źródłem dla bieżącego stanu jest potwierdzenie właściciela z v2. Próby sprawdzenia prywatnych paneli w dostępnym środowisku zatrzymały się na logowaniu. Nie stwierdzono błędu selektora grupy. Nie było dostępu do formularza po uwierzytelnieniu.

| Obszar | Stan | Znaczenie |
|---|---|---|
| Meta User ID | ACTIVE według właściciela | Decyzja DUC już zapadła. Nie składać duplikatu. Odczyt w APK pozostaje NOT TESTED |
| Meta Platform i entitlement | BLOCKED | Brak SDK natywnego i urządzenia. Dziedziczenie uprawnień obu dorosłych kont jest zaznaczone. Test w aplikacji pozostaje konieczny |
| Epic | Potwierdzenie właściciela | Klient ma politykę Custom. Pięć akcji Lobbies oraz Voice createLobbyConference zaznaczone. Po ponownym otwarciu Live widoczny Oculus Quest. User required, faktyczny zakres i wynik logowania do sprawdzenia |
| Player Groups | BLOCKED | Formularz rozpoczęty, puste Account IDs, 0/1. Utrwalenie grupy i dostęp obu osób niepotwierdzone. Nie utworzono duplikatu |
| Connect | BLOCKED | Brak SDK, prywatnego zestawu danych i potwierdzonych testerów. Lobbies connect nie dowodzi poprawności Connect |
| Lobby i P2P | BLOCKED | Kod A/B, wymuszenie relay i filtrowanie członkostwa. Żadnego potwierdzonego połączenia EOS |
| RTC i przestrzenność | BLOCKED | Brak wersji SDK Android, eksperymentu unmixed i pomiarów sprzętowych. Kod manualnego audio jest eksperymentalny |
| Moderacja | PASS lokalnie, BLOCKED online | Sprawdzono lokalny obieg. Brak zaufanego odbiorcy EOS |
| 30 osób | PASS w symulacji, NOT TESTED w EOS | Natywny pokój próbny ma limit 2. Brak wdrożenia całej gry dla 30 osób |
| Dane | PASS dla sprawdzonych plików i APK 111 | Ocena rzeczywistych przepływów, zgód, retencji dostawców i DUC dla wersji online pozostaje otwarta |
| Quest 3 i 3S | NOT TESTED | Brak pomiarów komfortu, wydajności i rozmów |

## A · Audyt

Sprawdzono README, docs/QUEST_USB.md, historyczny BagaBoo_Meta_Mixed_Ages_Compliance.md, project.godot, export_presets.cfg, station i bell, skrypty director, access, room, crew i voice, tests/safety.gd, BagaAge.kt oraz station.py, profiles.py, invitations.py, relay.py i moderate.py. Brak pliku AGENTS.md w drzewie. Uwzględniono instrukcję projektu z rozmowy.

Godot 4.8.stable.official.6b1d9928d, GL Compatibility, OpenXR Loader 1.1.65, Android 36, Build Tools 36.1.0, arm64-v8a, Java 21.0.13.1, Kotlin 2.2.21, JVM target 17. Dostępny runtime Java bez pełnego zestawu nagłówków JDK. Brak NDK, systemowego Gradle i odpowiednich dystrybucji SDK. BagaAge jest osobnym adapterem kategorii wieku. Brak zweryfikowanego gotowego mostu obu dostawców dla tej konfiguracji. Wybrano Godot Android v2, Kotlin i JNI. Nie potwierdzono zgodności bibliotek dostawców z Quest ani nie umieszczono ich w Git.

## B · Profile, kompilacja i bezpieczeństwo

| Profil | Kod | INTERNET | RECORD_AUDIO | Wynik |
|---|---|---|---|---|
| 20.0.0-alpha.1 solo | 111 | brak | brak | PASS na podpisanym APK |
| 20.0.1-diag.1 Quest ID | 112 | tak | brak | PASS dla zasobów i Kotlin, BLOCKED dla APK |
| 20.1.0-alpha.1 Quest Online | 113 | tak | tylko opcja voice | PASS dla zasobów i Kotlin, BLOCKED dla APK |

Pakiet com.zbyniu20.bagabooultimate. Wymagany dotychczasowy podpis. Pierwsze błędy rzeczywistych prób kompilacji to `BLOCKED: missing OVR_Platform.h` dla diagnostic i `BLOCKED: missing eos_sdk.h` dla online oraz voice, kod wyjścia 2. Próba kompilacji natywnej na hoście zgłosiła także `jni.h: No such file or directory`. Nie zbudowano ani nie podpisano żadnego APK z atrapą SDK.

Kontrola 111 obejmuje rzeczywisty manifest, brak kopii zapasowej, deep linków i nieoczekiwanych uprawnień, certyfikat, v2/v3, ABI, ELF, wyrównanie ZIP i OpenXR. SHA-256 APK 111 to `3c57b8808b1a79a65c350ecbf82fc5741ddd317ad4e66bd524d41ecca5e57c5f`. Archiwum USB solo ma SHA-256 `1722de6656b0ea544c58460c51a9691aad18fa4c2ea7fecbcf7ca45a765b6869`. Kontrole 112/113 przygotowano na przyszłe pliki. Ich manifestów i podpisów nie dało się jeszcze porównać.

Walidator dopuszcza wyłącznie określone pola, odrzuca zduplikowane klucze, błędne środowisko, publiczny deployment, dodatkowe uprawnienia serwera i nieprywatne pliki. Porównuje dane z osobnym lokalnym przeglądem operatora. Nie odczytuje samodzielnie portalu. Klient gracza w APK jest możliwy do odczytania. Sekret aplikacji Meta, klucze serwerowe, prywatne dane testerów i materiał podpisujący nie trafiają do konfiguracji klienta.

## C · Tożsamość i diagnostyka

Ścieżka 112 działa w kodzie przed jakąkolwiek integracją Epic. W prywatnym menu Ekipa i głos operator wybiera Meta ID. Natywny kod inicjalizuje Platform SDK, sprawdza uprawnienie do aplikacji, pobiera zalogowanego użytkownika i przekazuje app-scoped ID jako tekst dziesiętny. Limit oczekiwania 10 s, ekspozycja do 20 s, ponowne sprawdzenie konta co 2 s. Wyjście, pauza, błąd lub wykrycie innego użytkownika usuwają numer. Widok nie używa historii menu ani profilu gracza. Zastosowano FLAG_SECURE. Ochrona przed transmisją obrazu na Quest wymaga sprawdzenia. Testować bez udostępniania ekranu.

W 113 login następuje dopiero po wyborze użytkownika. Przygotowano EOS_Initialize, Platform Create/Tick/Release, entitlement i świeży dowód Meta, typ EOS_ECT_OCULUS_USERID_NONCE oraz kolejność dziesiętne ID aplikacyjne, znak pionowej kreski i nonce. Nowy użytkownik wymaga EOS_InvalidUser i prawidłowego ContinuanceToken. Odnowienie sprawdza zgodność tożsamości i wymaga ponownego wejścia. Przewidziano odrzucanie spóźnionych odpowiedzi, utraty sesji i zmiany konta. Trwałość PUID po ponownym logowaniu w prawdziwej usłudze wymaga testu.

## D–E · Pokój i wspólna rozgrywka

Wariant 113 jest przeznaczony wyłącznie dla zamkniętego testu dwóch dorosłych osób na prywatnym wdrożeniu. Klient sprawdza stan Connect. Nie odczytuje administracyjnej listy Player Groups. Przed próbą trzeba potwierdzić jej wyłączność po stronie usługi i odmowę dla nieuprawnionego klienta. Pomyślne logowanie nie weryfikuje wieku. Trybu nie wolno udostępniać ogółowi graczy.

A tworzy pokój INVITEONLY. B może na żądanie pokazać swój PUID w prywatnym oknie, A wprowadza go lokalnie. To inny krok niż wpisywanie ID Meta do Player Groups. Parowanie nie pobiera listy znajomych. Odrzucenie jest domyślną pozycją menu. Sprawdzane są właściciel, wersja, stacja, pojemność, RTC, deadline i dokładny skład. Wariant A/B przyjmuje jedno zaproszenie naraz. Model ogólny pilnuje limitu trzech, 10 s i przerwy 500 ms. Po upływie terminu nadawca zamyka próbę, aby stare zaproszenie nie przywróciło uprawnień.

Kod używa ForceRelays bez powrotu do łącza bezpośredniego, osobnych kanałów pozycji i zdarzeń, 47 bajtów na próbkę, docelowo 15 Hz, kwantyzacji centymetrowej, numeru sekwencji, generacji i limitów odległości. Wykorzystano interpolację goryla, położenie głowy i dłoni, obrót wokół osi pionowej, gesty oraz bramę uruchamianą przez dwóch różnych graczy. Po 5 s bez poprawnych póz sesja kończy się. Zmiana właściciela i utrata koordynatora mają osobne ścieżki. Brak zaufanego punktu odzyskiwania powoduje wycofanie do lobby lub zamknięcie próby bez przyznania trwałych nagród.

**Pozostały zakres.** Zestaw stanów dla przedmiotów, drzwi, przeciwników, zagadek, misji, gier, pojazdów i sekretów wraz ze snapshotem jest modelem lokalnym. Pełne podłączenie wszystkich scen, obroty obu kontrolerów, migracja stanu na żywo, synchronizacja kolejnych graczy oraz sieciowa rozgrywka 30 osób wymagają dalszej implementacji i prób. Obecna demonstracja A/B działa w panelu stacji.

## F · Głos

Opcja voice przygotowuje tworzenie i dołączanie do lobby z ręcznym wejściem i wyjściem RTC. Dopiero świadomy wybór użytkownika może otworzyć pytanie o mikrofon. Po udzieleniu zgody potrzebne jest ponowne uzbrojenie i przytrzymanie lewego chwytu. Przygotowano AudioRecord 48 kHz mono po 10 ms, ograniczone kolejki, kontrolę cofnięcia uprawnień, osobny odsłuch, wskaźnik mówcy, głośność, gesty i wyciszenie. Odbiornik oczekuje osobnych ramek z identyfikatorem uczestnika, sprawdza częstotliwość i przypina odtwarzacz do głowy awatara. Wspólnego miksu nie przyjmuje. Lokalna regulacja natężenia nie izoluje odbiorców.

Oficjalny interfejs opisuje bUnmixedAudio i ParticipantId. Brak eksperymentu na Android ARM64. Konkretne limity lobby, pokoju RTC, jednoczesnych mówców i odbieranych strumieni dla dostępnej konfiguracji nie zostały potwierdzone. Walidator wymaga sprawdzenia co najmniej 30 miejsc w nagłówku lobby. Sam limit nagłówka nie potwierdza pojemności RTC. Wymagane próby AEC, szumów, konfliktu z czatem systemowym, podwójnego odsłuchu, cofnięcia zgody, zmiany profilu, przejścia w tło i całkowitego odłączenia po wyjściu. Przy braku oddzielnych strumieni wariant 0 € to gesty i wyłączony głos przestrzenny. Nie wdrażano innego dostawcy.

## G · Prywatność i moderacja

[Szkic EN/PL do zatwierdzenia](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/feature/quest-eos-multiplayer-voice/docs/QUEST_PRIVACY_DRAFT.md) pozostaje dokumentem roboczym. Publiczna polityka nadal opisuje dotychczasowe wydanie. Nie zmieniano gh-pages.

| Przepływ | Dane i ograniczenie |
|---|---|
| Meta → urządzenie | Entitlement, app-scoped ID, jednorazowy dowód w wariancie Connect. Bez profilu, e-maila, znajomych i awatara Meta |
| Operator → Epic | Ręczne przypisanie właściwych identyfikatorów w grupie. Po teście usunąć dostęp i potwierdzić skutki usunięcia u dostawcy |
| Urządzenie → Epic | Dowód i ID do Connect, PUID, członkostwo, zaproszenia, metadane połączeń, IP widoczny dla dostawców. Zakres logów SDK do sprawdzenia |
| Uczestnicy | Pseudonimy sesji, ruchy VR, gesty, akcje i opcjonalnie strumień głosu. Bez funkcji zapisu nagrań. Ręczne parowanie ujawnia PUID operatorowi |
| Moderacja | Lokalne laboratorium SQLite, kolejka, zamknięcie, usunięcie i czyszczenie incydentów starszych niż 30 dni. Nie przypisuje się tego terminu Epic |
| Bezpieczeństwo | Brak roli za nick, lokalny plik lub hostowanie. Administrator gry pozostaje wyłączony. Zgłoszenie bez odbiorcy informuje o braku usługi i lokalnie wycisza. Block kończy próbę do restartu. Hide i Personal Space są lokalne |

Lista podwykonawców z 11 maja 2026 wymienia podmioty w USA, w tym dostawców chmury, CDN, baz, monitoringu i analityki. Umowa oraz postanowienia o danych dopuszczają także inne miejsca przetwarzania. Nie ma podstaw do zamknięcia listy krajów na USA. Przed próbą ocenić DPA, faktycznych odbiorców, lokalizacje, mechanizmy transferu, retencję, podstawę przetwarzania, ścieżkę usunięcia, wymagane zgody i zakres DUC. Nie potwierdzono pozostałych API Meta. Teens and Adults 13+ zależy od regionu. Nie przyjęto automatycznie dostępu do kategorii wieku ani wyniku IARC. Pierwszy test obejmuje wyłącznie dwa wskazane dorosłe konta.

## H · Wyniki lokalne

- PASS · C++17, maszyna stanów próby odczytu ID bez JNI. Sprawdzono odmowę, zerowy wynik, błędny numer zapytania, zmianę profilu, przekroczenie czasu, dokładność ponad 2⁵³ i pełny zakres uint64.
- PASS · Godot, ekran diagnostyczny 20/20 oraz A/B i symulacja 342/342. Testowano m.in. nowego i powracającego gracza, wygasanie, błędy dowodu, odnowienie, brak dostępu, zmianę właściciela, ponowienie zaproszeń, odmowę dla 31. klienta, utratę hosta, gesty, widoczność awatara, wspólną bramę, duplikaty, nieuprawnionego klienta, zmianę mówcy, lewo/prawo, odległość, mute, wyjście i cofnięcie zgody. Użyto atrap odpowiedzi i syntetycznych pozycji.
- PASS · W kopii projektu online Safety 167/167, First install 51/51, Harbor XR 342/342, Languages 20 529/20 529. Osiem języków, domyślny angielski. Dodatkowe napisy sprawdzono pod kątem liczby wersji. Brak oceny językowej przez użytkowników.
- PASS · Cztery zestawy Python dla wzorów, uprawnień, archiwów testowych i rozdzielenia profili. Ponadto test lokalnego moderatora w tests/safety.py i kontrola 266 ścieżek podpisanego APK 111.
- PASS · Kotlin i D8 rozdzielnie dla BagaProbe i BagaQuest, odpowiednio 4408 i 15 900 bajtów DEX. Eksport zasobów Godot do tymczasowych ZIP obejmuje 148 wpisów Quest ID oraz 154 Quest Online. Żaden ZIP zasobów nie jest instalatorem.

### Symulacja transportu

Po 10 sekund czasu symulacji na rozmiar, 150 kroków, ziarno 1804 + N, losowe 35–160 ms na jeden odcinek, prawdopodobieństwo straty 4% na odcinek, dodatkowy bajt nadawcy przy przekazaniu. Koordynator ogranicza częstotliwość dla dystansu 8 i 25 m. Zliczono bajty aplikacyjne wysłane i odebrane, bez nagłówków transportu, sterowania i głosu. Percentyle wynikają z modelu opóźnień dla zaakceptowanych pakietów. Czas na hoście zależy od obciążenia komputera.

| Klienci | Średnio B/s na osobę | Koordynator B/s | p50 / p95 ms | Utrata / wysyłki | Odrzucone stare | Pamięć Godot MB |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 1387 | 1383 | 91 / 151 | 16 / 300 | 34 | 54,0 |
| 4 | 3289 | 6657 | 124 / 262 | 61 / 1410 | 104 | 54,4 |
| 8 | 5644 | 22814 | 158 / 270 | 173 / 4811 | 224 | 55,5 |
| 16 | 9435 | 76600 | 185 / 278 | 670 / 16106 | 400 | 59,2 |
| 30 | 13491 | 205681 | 189 / 280 | 1736 / 43116 | 816 | 67,7 |

W jednym uruchomieniu całego quest_lab.sh bez dodatkowych zestawów, łącznie z kopiowaniem, Godotem i kompilacją próby C++, Linux getrusage(RUSAGE_CHILDREN) wykazał 7,801 s CPU użytkownika, 2,932 s systemowego i 166 080 KiB maksymalnego RSS. Wartości pamięci w tabeli pochodzą z OS.get_static_memory_usage w procesie symulacji. Duża asymetria obciążenia koordynatora wymaga pomiaru na sprzęcie przed zwiększeniem pokoju.

### Osobna próba głosu WSS na loopback

30 klientów, 10 s na wariant, syntetyczne ramki mono 12 kHz co 40 ms, maksymalnie cztery źródła dla odbiorcy. Bez EOS i bez sprzętu. Percentyle dotyczą przerw pomiędzy aktualizacjami stanu gry.

| Źródła | Odebrane / oczekiwane ramki | p95 / p99 ms | Ruch wychodzący Mbit/s |
|---:|---:|---:|---:|
| 0 | 0 / 0 | 116,0 / 122,8 | 0,873 |
| 4 | 28 652 / 29 000 | 131,2 / 175,1 | 11,641 |
| 30 | 30 000 / 30 000 | 123,6 / 165,4 | 12,161 |

Przy czterech źródłach brakowało 348 ramek, czyli 1,2%. Test przekroczył wymagane minimum 95% dostarczonych ramek. Nie ustalono przyczyny ubytku. Oddzielny pomiar powinien rozróżnić pomijanie w kolejce od strat transportu.

### Naprawy podczas pracy

Rozdzielono uzyskanie ID od warunków dostępu EOS. Uniknięto utraty precyzji numeru oraz pozostawiania go w historii HUD. Poprawiono sprawdzanie pojemności konkretnego pokoju, odrzucanie pakietów z poprzedniej generacji, rozdzielenie kolejnych sesji i jednorazowe zaliczenie mechanizmu. Wprowadzono bezpieczne odrzucenie zaproszenia jako pierwszą pozycję. Przeniesiono wysłanie zaproszenia z okna Android do pompy gry. Ograniczono kopiowanie bibliotek do wymaganych nazw, dodano weryfikację klasy z AAR oraz usunięto podwójną ścieżkę pakowania bibliotek. Poprawiono walidację polityki z uprawnieniem Voice przy wyłączonej funkcji głosu w APK. Wyłączony mikrofon nie uzyskuje prawa do nadawania przez samo członkostwo w RTC.

## I · Odbiór rzeczywisty

| Test | Wynik | Warunek odbioru |
|---|---|---|
| T1 | NOT TESTED | Dwa urządzenia lub oficjalnie obsługiwane niezależne klienty, dwa dorosłe konta. Najpierw 112, uprawnienie i dwa różne ID. Po konfiguracji grupy identyczne 113 i prywatne wdrożenie. Dwa różne PUID zachowane po ponownym logowaniu. W raporcie wyłącznie wyniki porównania |
| T2 | NOT TESTED | A tworzy, B przyjmuje, obie osoby widzą głowę i obie dłonie, naciskają przełączniki i widzą tę samą bramę. Trzeci klient bez stanu. Wyjście i powrót |
| T3 | NOT TESTED | Każdy po kolei mówi i słucha. Sprawdzić orientację, odległość, echo, mute, blokadę, odmowę i cofnięcie zgody oraz brak audio po wyjściu |
| T4 | NOT TESTED | Dwie różne sieci, potwierdzony relay, uśpienie, zmiana profilu, zerwanie i powrót bez powtórzenia nagród |
| T5 | NOT TESTED | Po rozszerzeniu klienta osobna próba 30 osób i głosu. Minimum 20 min na każdym modelu, 72 Hz, 72 FPS, 13,89 ms, CPU/GPU, p50/p95/p99, pominięte klatki, RAM, temperatura, awarie, liczby urządzeń, klientów EOS, botów i mówców |
| T6 | NOT TESTED | Solo przy braku usług, po aktualizacji i zmianie użytkownika. Zweryfikować izolację zapisów i ciągłość certyfikatu |

### Kolejność dla właściciela · jeden ekran na krok

1. **Najpierw na komputerze z licencjonowanym SDK Meta** sprawdź dostępność natywnego pakietu Platform SDK dla Android ARM64. Do zbudowania 112 nie potrzeba klienta ani sekretów Epic. Nie wysyłaj danych kont ani sekretów do czatu. APK 111 nie ma ekranu odczytu ID.
2. **Meta Horizon → aplikacja** porównaj App ID i nazwę pakietu z właściwą aplikacją Quest. Przed użyciem potwierdź zgodność diagnostyki z DUC i zasadami danych. Po przygotowaniu 112 przejdź do gogli.
3. **Quest ID → Ekipa i głos → Meta ID** uruchom na pierwszym dorosłym koncie. Sprawdź pełną liczbę wyświetloną po entitlement. Przy odmowie sprawdź konto, uprawnienie, podpis, pakiet oraz wymagany kanał. Nie omijaj kontroli.
4. **Ten sam ekran na drugim koncie** sprawdź, czy wyświetlił się inny numer. Nie używaj kont dziecięcych, identyfikatora aplikacji, aliasu, adresu e-mail ani PUID. Bez udostępniania ekranu i zapisywania wartości w logach.
5. **Epic → Product Settings → Player Groups** sprawdź, czy BagaBooQuestTesters już istnieje. Otwórz istniejący wpis lub niedokończony formularz. Wybierz Oculus i Quest. Dokumentacja wskazuje identyfikator zewnętrzny dostawcy. Nie udało się potwierdzić dokładnego opisu pola w panelu. Porównaj wymagany typ z app-scoped ID Quest przed wpisaniem obu wartości. Przy niezgodności zatrzymaj przypisywanie.
6. **Player Groups → Live** wybierz wyłącznie BagaBooQuestTest Private. Oczekiwany stan 1/1. Jeśli wybór jest zablokowany, sprawdź rolę, komplet pól i edycję wdrożenia. Zachowaj treść błędu bez identyfikatorów. Nie przełączaj na Public.
7. **Ponownie otwarta grupa** potwierdź zapis, 1/1, oba konta i brak niezamierzonego dostępu. Przy braku wsparcia dostawcy pozostaw test lokalny i rozważ do zatwierdzenia inną oficjalnie wspieraną ścieżkę prywatną. Nie zmieniaj produkcji.
8. **Epic → Client Policies** sprawdź User required i zapis zakresu klienta. Potem na ekranie powiązania sandboxa porównaj aplikację Quest. Nie przyznawaj Trusted Server ani createRoomToken.
9. **Quest Online → Ekipa i głos** dopiero po dopuszczeniu danych i kompilacji 113 rozpocznij T1–T6. Do testu głosowego użyj tego samego wariantu voice na obu urządzeniach. Nie publikuj APK.

## J · Odtworzenie, pliki i wycofanie

Wymagany Linux, Python 3.11+, g++ 17, Godot 4.8 i zależności lokalnego serwera z projektu. Uruchom z katalogu repozytorium.

```bash
python3 tests/quest/check.py -v
bash tools/quest_lab.sh safety first_install harbor_xr languages
bash tools/quest_packs.sh
python3 tests/safety.py
python3 tests/voice_load.py --seconds 10
python3 integrations/quest/verify.py "$QUEST_SOLO"
python3 tests/release_privacy.py "$QUEST_SOLO" 87d8e6c7ae577f4b05c73a79a96d9652b987fba1
```

Ostatnie polecenie zakłada zachowanie manifest.xml obok APK 111 z oryginalnego procesu budowania. Dla niezależnego pomiaru CPU i pamięci użyj poniższego skryptu.

```python
import resource, subprocess
subprocess.run(["bash","tools/quest_lab.sh"],check=True)
print(resource.getrusage(resource.RUSAGE_CHILDREN))
```

Do powtórzenia kompilacji Kotlin użyj oficjalnej biblioteki Godot 4.8.0.stable z Maven Central, wypakuj classes.jar jako godot.jar i ustaw GODOT_JAR na ten plik. KOTLIN_STDLIB wskazuje jar 2.2.21. OUT jest prywatnym katalogiem poza repozytorium. W tym środowisku użyto org.jetbrains.kotlin.cli.jvm.K2JVMCompiler z opcjami -no-stdlib -no-reflect i jawną biblioteką standardową.

```bash
for src in integrations/quest/android/BagaQuest.kt integrations/quest/diagnostic/BagaProbe.kt; do
  module=$(basename "$src" .kt)
  mkdir -p "$OUT/$module"
  api="$ANDROID_HOME/platforms/android-36/android.jar"
  kotlinc -no-stdlib -no-reflect -jvm-target 17 -classpath "$api:$GODOT_JAR:$KOTLIN_STDLIB" -d "$OUT/$module.jar" "$src"
  "$ANDROID_HOME/build-tools/36.1.0/d8" --min-api 29 --lib "$api" --classpath "$GODOT_JAR" --classpath "$KOTLIN_STDLIB" --output "$OUT/$module" "$OUT/$module.jar"
done
```

### Przygotowanie rzeczywistej kompilacji

1. Uprawniony operator korzysta z [Meta Platform SDK](https://developers.meta.com/horizon/downloads/) dla natywnego Androida i dla wariantu 113 z [Epic Developer Portal](https://dev.epicgames.com/portal/) → SDK & Tools → EOS SDK Android z RTC. Przed pobraniem sprawdza istniejące uprawnienia licencyjne. Nie przyjęto warunków w imieniu właściciela. Ustal i zachowaj dokładną wersję pobranych pakietów i ich skróty w prywatnym wykazie kompilacji.
2. Zainstaluj pełny JDK zgodny z szablonem, Android 36, Build Tools 36.1.0, NDK z obsługą stron 16 KiB, CMake co najmniej 3.22 oraz szablony Android zgodne z Godot 4.8. Korzystaj z wrappera wersji dostarczonej z szablonem. Ustaw ANDROID_HOME i ANDROID_NDK_ROOT.
3. W prywatnym QUEST_PRIVATE_SDK przygotuj include/ z nagłówkami producenta, arm64-v8a/libovrplatformloader.so i godot-android-source.zip z oficjalnego szablonu android_source.zip. W 113 wymagane są także nagłówki EOS, arm64-v8a/libEOSSDK.so i eos-sdk.aar. W razie innych nazw, pakowania bibliotek w AAR, dodatkowych bibliotek RTC lub innego układu należy najpierw sprawdzić dystrybucję i dostosować integrację. Nie zamieniaj brakujących plików pustymi atrapami. Wymagane sprawdzenie sygnatur C API, konfiguracji Android i manifestu Gradle na konkretnym SDK.
4. Poza repozytorium użyj prywatnego katalogu 0700 i plików 0600. Dla 112 skopiuj diagnostic/meta.example.json. Dla 113 użyj client.example.json i niezależnego deployment.example.json. MASTER nie jest źródłem sekretów. Wypełnij tylko lokalnie na podstawie aktualnych paneli. Potwierdzenia wymagają faktycznego sprawdzenia, w tym ograniczenia dostępu próby do dwóch dorosłych kont. Akcje do oceny to connect, readLobby, findLobbies, findLobbiesByUserId, findInvitesByUserId i dla głosu createLobbyConference.
5. Ustaw QUEST_CLIENT_FILE na ścieżkę do właściwego prywatnego pliku i dla 113 QUEST_REVIEW_FILE na przegląd. Ustaw QUEST_SOLO na zaufany APK 111, QUEST_OUT na nowy zewnętrzny katalog dla każdej próby. Zachowaj GODOT_TEMPLATE, XR_AAR, QUEST_KEY, QUEST_ALIAS i QUEST_PASSWORD_FILE z procesu 111. Hasła i dane klienta nie są argumentami poleceń. Wyjście zawiera dane prywatne. Nie archiwizuj katalogu roboczego w Git.

```bash
bash tools/quest_private.sh diagnostic
# Po kontroli uprawnień, zmianie plików wejściowych i katalogu wyjścia
bash tools/quest_private.sh online
# Oddzielna kompilacja z obsługą mikrofonu w nowym katalogu
bash tools/quest_private.sh voice
```

Te ścieżki kompilacji dochodzą obecnie do kontroli brakujących zależności. Nie ma gwarancji udanego linkowania ani zgodności ponownego złożenia manifestu Gradle przez tools/quest.py. Jeżeli weryfikacja końcowa nie przejdzie, nie instaluj wyniku. Nie wypuszczaj dwóch różnych APK o kodzie 113 jako kolejnych aktualizacji sklepowych.

**Wycofanie.** Przed instalacją wystarczy wrócić do gałęzi feature/bagaboo-multi-stage-20. Projekt solo i klucz nie były zmieniane. Po ewentualnej instalacji nowszego wariantu wyjdź z sesji i zachowaj dane. Przygotuj podpisaną kompilację solo z tej bazy z kodem wyższym od zainstalowanego, zweryfikuj certyfikat, manifest i migrację. Nie wymuszaj downgrade, nie odinstalowuj i nie czyść danych. Usuń dostęp testerów zgodnie z uzgodnionym zakończeniem testu. Zachowaj oryginalny klucz.

### Pliki w zmianie

- `.gitignore`
- `docs/QUEST_PRIVACY_DRAFT.md`
- `integrations/quest/android/BagaQuest.kt`
- `integrations/quest/android/profile.gradle`
- `integrations/quest/client.example.json`
- `integrations/quest/deployment.example.json`
- `integrations/quest/diagnostic/BagaProbe.kt`
- `integrations/quest/diagnostic/CMakeLists.txt`
- `integrations/quest/diagnostic/entry.gd`
- `integrations/quest/diagnostic/meta.example.json`
- `integrations/quest/diagnostic/probe.cpp`
- `integrations/quest/diagnostic/probe.hpp`
- `integrations/quest/diagnostic/profile.json`
- `integrations/quest/native/CMakeLists.txt`
- `integrations/quest/native/bridge.cpp`
- `integrations/quest/native/pair.inc`
- `integrations/quest/native/voice.inc`
- `integrations/quest/prepare.py`
- `integrations/quest/profile.json`
- `integrations/quest/runtime/entry.gd`
- `integrations/quest/runtime/labels.gd`
- `integrations/quest/runtime/link.gd`
- `integrations/quest/runtime/packet.gd`
- `integrations/quest/runtime/session.gd`
- `integrations/quest/verify.py`
- `tests/quest/ab.gd`
- `tests/quest/check.py`
- `tests/quest/diagnostic.gd`
- `tests/quest/probe.cpp`
- `tools/quest_lab.sh`
- `tools/quest_packs.sh`
- `tools/quest_private.sh`
- `BagaBoo_EOS_Meta_Multiplayer_Voice_Report.md`
- `docs/BagaBoo_EOS_Meta_Multiplayer_Voice_Report.md`

### Podstawy techniczne i licencyjne

- [Entitlement Meta](https://developers.meta.com/vr/reference/platform/v209/function_o_v_r_requests_entitlement_8h_ovr_entitlement_get_is_viewer_entitled/) · [GetLoggedInUser](https://developers.meta.com/vr/reference/platform/v207/function_o_v_r_requests_user_8h_ovr_user_get_logged_in_user/) · [DUC](https://developers.meta.com/vr/resources/publish-data-use/) · [Kanały](https://developers.meta.com/vr/resources/publish-release-channels/) · [Grupy wiekowe](https://developers.meta.com/vr/policy/age-groups/) · [Licencja Meta](https://developers.meta.com/vr/licenses/oculussdk/)
- [EOS Android](https://dev.epicgames.com/docs/epic-online-services/platforms/android) · [Oculus i dostawcy tożsamości](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/identity-provider-management) · [Player Groups](https://dev.epicgames.com/docs/dev-portal/product-management) · [Typy poświadczeń](https://dev.epicgames.com/docs/api-ref/enums/eos-e-external-credential-type)
- [Tworzenie lobby](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-create-lobby-options) · [Relay](https://dev.epicgames.com/docs/api-ref/enums/eos-e-relay-control) · [Głos](https://dev.epicgames.com/docs/epic-online-services/multiplayer/voice-and-rtc-interface/voice-interface/using-voice) · [Dane przed odtworzeniem](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-audio-before-render-callback-info)
- [Licencjonowanie EOS](https://onlineservices.epicgames.com/licensing) · [Umowy i przetwarzanie danych](https://onlineservices.epicgames.com/services/terms/agreements?lang=en-US) · [Podwykonawcy](https://onlineservices.epicgames.com/services/terms/subprocessors?lang=en-US). Budżet pracy wyniósł 0 €. Nie zakłada się gwarancji darmowej infrastruktury 24/7.
