# BagaBoo Ultimate • uzupełnienie Master Prompt v2

23 grudnia 2026 · [Instrukcja dla właściciela](QUEST_PRIVATE_SETUP_PL.md) · [Raport poprzedniej wersji](BagaBoo_EOS_Meta_Multiplayer_Voice_Report.md)

**Wynik** — kod testowy Quest Online 20.1.1-alpha.1, Android 114, protokół 2. Wersja solo 111 i diagnostyczna 112 zachowują swoje profile. 114 zastępuje eksperyment 113. Kod 114 nie jest instalatorem. Liczba podłączonych gogli, rzeczywistych klientów EOS i sprawdzonych mikrofonów wyniosła zero.

- [Baza c5436aa](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/c5436aaf625994f962e11a9866c7abd4523e030e) z gałęzi feature/quest-eos-multiplayer-voice. Zweryfikowane drzewo eea1425d0569a4820193c245d575bae592f350c5.
- [Kod i testy 20776d9](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/20776d9bc66f1f035c71cc4c86e6b5bc501ed8d2) · [wszystkie pliki](https://github.com/zbyniu20/BagaBoo-Ultimate/compare/c5436aaf625994f962e11a9866c7abd4523e030e...feature/quest-eos-private-114) · [historia z ostatnim commitem dokumentacji](https://github.com/zbyniu20/BagaBoo-Ultimate/commits/feature/quest-eos-private-114).
- Dodatkowy koszt 0 €. Bez zmian w game/, main, gh-pages, CI, Oracle, panelach lub produkcji. Brak workflow w drzewie źródłowym. Nie uruchomiono Actions.

## Konfiguracja i testy

| Obszar | Wynik | Co sprawdzono |
|---|---|---|
| Język gry | PASS lokalnie | Nowy profil uruchamia samouczek i stację po angielsku. Sprawdzono osobno solo, Quest ID i Online z ustawieniami językowymi Godot pl i de. Sześć uruchomień, razem 54/54. Wybór PL lub DE zachowany po restarcie. Brak tłumaczenia w panelu online powoduje powrót do angielskiego |
| Identyfikatory | PASS względem transkrypcji | Pięć referencyjnych skrótów SHA-256 bez sekretu. Kontrola wejścia i ustawień odczytanych z APK. Polski kreator prosi o niezależnie odczytane wartości i potwierdzenia. Rozbieżność zatrzymuje proces |
| Panel Epic | BLOCKED | Przeglądarka pokazała ekran Sign in. Nie potwierdzono poprawności przepisanych ID, stanu Private, polityki, grupy ani przypisania testerów. Sandbox Live i publiczny Live Deployment mają różne znaczenie. Nie wykonano połączeń z wdrożeniami |
| Sekret gracza | PASS lokalnie | Testy Python 8/8. Dodatkowe trzy próby terminala z losowymi danymi sprawdziły wyłączone echo, zgodność, pomyłkę i odrzucenie zastępnika. Plik klienta pozostał pusty w polu sekretu. Podczas kompilacji sekret trafia do prywatnego zasobu APK. Nie chroni przed odczytem APK. Bez Meta App Secret |
| Kotlin | PASS na hoście | BagaProbe i BagaQuest do klas JVM 17. Kotlin 2.2.21, Godot 4.8.0.stable classes.jar, zależność android-all 14-robolectric-10818077. Ten test nie obejmuje DEX ani linkowania SDK w wersji 114 |
| Godot 4.8 | PASS na hoście | A/B 360/360, diagnostyka Meta 20/20, Safety 167/167, pierwsza instalacja 51/51, Harbor XR 342/342, Languages 20 529/20 529. Paczki zasobów diagnostyki i online mają 148 oraz 154 wpisy |
| C++17 | PASS z atrapami | Próba ID oraz logika z voice.inc. Sprawdzono anulowanie, spóźniony callback, błędną osobę, pokój, stereo, kolejkę o limicie 6, bramkę mikrofonu, wyjście i timeout. Uruchomiono też ASan i UBSan bez detekcji wycieków. LeakSanitizer nie działa w dostępnym środowisku ptrace |
| Meta, Connect, lobby, P2P, RTC, przestrzenność | BLOCKED dla usług | Brak licencjonowanych bibliotek i nagłówków Android, właściwego NDK, potwierdzeń portalu oraz lokalnego sekretu. User ID Active według właściciela. Bez próby logowania, weryfikacji entitlement, relay, mikrofonu i osobnych strumieni |
| APK 112 i 114 | BLOCKED | Pierwsze błędy z kontrolą pustego katalogu SDK to odpowiednio missing OVR_Platform.h i missing eos_sdk.h dla obu wersji online. Brak nowych plików APK, certyfikatu, manifestu końcowego i pomiarów sprzętowych |
| Moderacja i 30 graczy | PASS lokalnie, NOT TESTED w EOS | tests/safety.py potwierdził lokalne zaproszenia, blokowanie i usuwanie. Brak zaufanego odbiorcy zgłoszeń online. Próba natywna ma limit 2 dorosłych kont, mechanizm w stacji i stany sesji. Pełna synchronizacja światów, migracja i 30 graczy w grze pozostają otwarte |

## Co zmieniło się w grze

**Multiplayer.** Oba stanowiska mają przeciwne kierunki i dzieli je 2,2 m przy początkowym położeniu. Usuwa to przypadek ukrycia drugiej osoby od razu po starcie przez strefę osobistą. Przesyłane są pozycje i trzy pełne orientacje głowy i dłoni z interpolacją. Stary format i nieprawidłowe obroty są odrzucane. Zmieniono identyfikatory protokołu, pokoju i gniazda, więc oba urządzenia wymagają tej samej wersji. Ograniczono dołączanie do zaproszeń oraz jawnej akceptacji połączeń znanych uczestników. Wyłączono migrację w próbie dwuosobowej. Po odnowieniu logowania zerowane są też oczekujące zdarzenia i stan przełącznika partnera.

**Głos.** Obie strony wybierają ręczne dołączenie do pokoju RTC. Oddzielono zgodę Android, wynik asynchronicznego dołączenia, włączenie nadawania oraz przytrzymanie chwytu. Wciśnięty wcześniej chwyt nie uruchamia mikrofonu. Utrata poprawnego śledzenia przerywa PTT. Anulowanie i późna odpowiedź nie wznawiają odsłuchu. Wyciszenie, utrata dostępu i wyjście czyszczą odtwarzanie. Błąd RTC w testach logiki nie zamyka świata gry. Wymaga sprawdzenia na urządzeniu, zwłaszcza gdy okno Android powoduje pauzę całej aplikacji.

### Symulacja ruchu pozycji po zmianie protokołu

10 sekund modelu na rozmiar, 15 Hz, pakiet 69 B oraz dodatkowy bajt przy przekazaniu, straty 4% i opóźnienie 35–160 ms na odcinek. Pomiar obejmuje sumę wysyłki i odbioru z wyłączeniem głosu, sterowania i narzutu usług. Opóźnienia pochodzą z symulacji. Model z koordynatorem różni się od natywnej pary.

| Klienci | Średnio B/s na osobę | Koordynator B/s | p50 / p95 ms | Pamięć Godot MB |
|---:|---:|---:|---:|---:|
| 2 | 2 029 | 2 023 | 91 / 151 | 54,1 |
| 4 | 4 806 | 9 728 | 124 / 262 | 54,5 |
| 8 | 8 242 | 33 317 | 158 / 270 | 55,6 |
| 16 | 13 772 | 111 806 | 185 / 278 | 59,3 |
| 30 | 19 687 | 300 142 | 189 / 280 | 68,0 |

Dla 30 klientów koszt koordynatora wzrósł z około 206 do 300 kB/s względem poprzedniego pakietu 47 B. Należy zmierzyć obciążenie i jakość ruchu w goglach przed zwiększaniem limitu. Brak podstaw do deklarowania 30 równoczesnych mówców.

## Odtworzenie i odbiór

```bash
python3 tests/quest/check.py -v
bash tools/quest_lab.sh safety first_install harbor_xr languages
bash tools/quest_packs.sh
python3 tests/safety.py
```

Dalsze kroki opisuje [procedura kompilacji](QUEST_PRIVATE_SETUP_PL.md). Przed kompilacją wymagane są sprawdzenie nagłówków, zgodności klas i bibliotek oraz potwierdzenia operatora. Rzeczywiste T1–T6 z raportu v2 pozostają NOT TESTED. Na obu urządzeniach po diagnostyce 112 użyj tego samego wariantu 114. Sprawdź stabilność PUID, odrzucenie trzeciej osoby, przełączniki, słyszalność w obie strony i odłączenie po wyjściu. Następnie sprawdź różne sieci, utratę śledzenia, uśpienie, odnowienie, odmowę zgody i zachowanie solo.

Wycofanie przed instalacją polega na powrocie do bazy c5436aa. Po instalacji zachowaj podpis i dane. Powrót do solo wymaga podpisanego wydania o wyższym kodzie. Nie wymuszaj downgrade. Usuń dostęp testerów po zakończeniu próby zgodnie z ustaleniami właściciela.

Podstawy techniczne — [uwagi Epic dla wersji mobilnych](https://dev.epicgames.com/docs/epic-online-services/release-notes), [tworzenie lobby](https://dev.epicgames.com/docs/api-ref/structs/eos-lobby-create-lobby-options), [ręczne dołączanie do RTC](https://dev.epicgames.com/docs/api-ref/functions/eos-lobby-join-rtc-room), [oddzielne strumienie](https://dev.epicgames.com/docs/api-ref/structs/eos-rtc-audio-audio-before-render-callback-info) i [Android](https://dev.epicgames.com/docs/epic-online-services/platforms/android). Uzupełniająco porównano pola lobby z [publicznym opisem powiązań API](https://docs.rs/eos-sys/latest/eos_sys/type.EOS_Lobby_JoinRTCRoomOptions.html). Wersję i limity należy potwierdzić na pakiecie SDK właściciela.
