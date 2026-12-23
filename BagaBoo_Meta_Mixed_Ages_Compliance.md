# BagaBoo Ultimate 13.0.0-alpha.1 · plan 8–13 i odbiór A–O

**23 grudnia 2026 · Android 110 · Quest 3 / 3S · Teens and Adults (13+) · dodatkowy koszt 0 €**

**Decyzja o wydaniu — BLOCKED.** Podpisana alfa jest przeznaczona do pierwszej prywatnej próby solo. Nie ma wyników instalacji na urządzeniu, pomiarów VR, potwierdzonych uprawnień usług ani zatwierdzonej polityki prywatności. Nie wysłano aplikacji do sklepu. Nie zmieniano paneli Meta ani Epic. Nie korzystano z Oracle, nie uruchamiano GitHub Actions i nie scalano z main.

Nazwa pliku pozostała zgodna z pierwotnym zleceniem. W trakcie prac właściciel wybrał **13+**. Nowy zakres zastępuje plan dystrybucji dla dzieci 10–12. Wariant CHILD kończy dostęp do rozgrywki, gdy taka kategoria jest znana. UNKNOWN nie oznacza dziecka. W APK 110 działa lokalne potwierdzenie progu 13+ na ekranie kontrolerów i ostrożne solo. Nie ma odczytu konta ani niezależnego dowodu wieku. Nie należy traktować tego przycisku jako weryfikacji tożsamości albo zgody rodzica.

| Punkt kontroli | Wynik |
| --- | --- |
| Baza 7.1 | [a096ed1f7932fb6bbd0f9dd34ad361ba20916103](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/a096ed1f7932fb6bbd0f9dd34ad361ba20916103), feature/bagaboo-quest-109 |
| Kod odpowiadający APK 110 | [c16b70594a1b03fd4892386a3b672685e091b056](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/c16b70594a1b03fd4892386a3b672685e091b056) |
| Po zmianach kodu i testów | [41d0386d9055d0202ff7a6f164499c69ccd9bb1e](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/41d0386d9055d0202ff7a6f164499c69ccd9bb1e) |
| Gałąź i pełna różnica wraz z dokumentacją | [feature/bagaboo-multi-stage-13](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/feature/bagaboo-multi-stage-13) · [porównanie](https://github.com/zbyniu20/BagaBoo-Ultimate/compare/a096ed1f7932fb6bbd0f9dd34ad361ba20916103...feature/bagaboo-multi-stage-13) |
| APK ARM64 · 29 155 524 B | SHA-256 `433a43e46096c41d3b00825d4e9653d612521a07fd4fed0285128c9177d942d3` |
| Prywatny ZIP USB · 29 351 494 B | SHA-256 `d4493e047de4e801e466d82113ab97f863e1c74240829b80ac9b147795f9dc1e` |

Przegląd drzewa przed pracą i przed publikacją nie wykazał repozytoryjnego AGENTS.md ani plików .github/workflows. Zweryfikowano bazę względem historii i raportów 7.1. Katalog roboczy był czysty. Archiwum instalacyjne, podpis, pliki kont, bazy i logi pozostają poza repozytorium. Ujęcia poniżej pochodzą z silnika na komputerze z zasobami wypakowanymi z podpisanego APK, bez zestawu VR.

![Nabrzeże, latarnia, tramwaj i dzwony](https://raw.githubusercontent.com/zbyniu20/BagaBoo-Ultimate/feature/bagaboo-multi-stage-13/docs/alpha13/worlds.jpg)

## Rozgrywka i ograniczenia

| Etap PROJEKT | Realizacja i dowód | Granica oceny | Szacunek gry |
| --- | --- | --- | ---: |
| 8.0 | Nabrzeże Latarni, sześć dostępnych wnętrz, przechodnie, zatrzymujące się auta, drabiny i kładki. quay.gd i test quay | Dodatkowa lokacja dostępna z portu. Ruch oparty na trasach, bez pełnej symulacji całego miasta | 72% |
| 9.0 | Kurier, ratownik, dwa gangi, dwie reputacje, patrol naziemny i śmigłowiec. Trzy punkty na kurs, ryzyko wykrycia i osłona we wnętrzach. Buty na powódź i poddasze wznawiające wizytę | Lokalna gospodarka i jeden lokal mieszkalny. Reputacja liczy wykonane kursy, bez wojny frakcji | 74% |
| 10.0 | Trzy osobne próby połączone historią. Zatrzymanie na czerwonym, ustawienie zwrotnicy pod presją czasu, spust wody przy dzwonach. episodes.gd i signal | Krótkie rozdziały dodatkowe, 35 dotychczasowych tras pozostaje | 76% |
| 11.0 | Ruchoma latarnia i sztafeta gwiazd. Serwer liczy obecność w strefie i przyznaje punkty. Treningi solo. 27 kombinacji rogów, upierzenia i oczu jednego strażnika. Obrót, odbicie i 24 ostatnie zmiany planszy solo | Bez edycji siatki modelu. Sieć wyłącznie w laboratorium. Transformacje planszy nie są rozsyłane do grupy | 78% |
| 12.0 | Naprzemienne okresy spokoju i losowa powódź spowalniająca ulicę albo wiatr utrudniający bieg po dachach. Ślad na dachu i trzy sygnały zmieniają zakończenie | Zdarzenia obejmują nową dzielnicę, bez trwałego niszczenia świata | 79% |
| 13.0 | Oświetlenie, detale architektury, połączone siatki, ruch kończyn i wirnika, kontrola kroku, głośności, zasięgu i brzegów obrazu. Sceny sprawdzone w Godot | Optyka, dyskomfort i wydajność wymagają gogli. Nadal alfa | 80% |

Procenty są oceną projektową dla rozszerzonego celu, bez przeliczenia na szanse akceptacji sklepu. Wcześniejsze 93% dotyczyło węższego zakresu 7.1. Nie przyznano punktów za same liczby asercji. Stare 238 celów nie zostało zastąpionych nowymi.

### Przewodnik po zmianach w repozytorium

* [Główny sterownik](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/c16b70594a1b03fd4892386a3b672685e091b056/game/scripts/director.gd) obsługuje start, bazę, menu, przejścia, pauzę, kontrolery i utratę aktywności. station.tscn jest sceną startową. director rozszerza logikę Dzwonnicy, a świat i tryby tworzy w czasie gry. Samodzielna scena bell.tscn jest zasobem projektu, bez osobnej ikony startowej Android.
* [Dzielnica](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/c16b70594a1b03fd4892386a3b672685e091b056/game/scripts/quay.gd) i [nowe próby](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/c16b70594a1b03fd4892386a3b672685e091b056/game/scripts/episodes.gd) używają figur proceduralnych i palety gry. Wygląd gracza B i dotychczasowe zasoby zachowano. Kontroler VR i klawiatura przechodzą przez ten sam wybór lokacji. Tryby 49–52 odmawiają wejścia podczas aktywnego połączenia, a 49 wymaga siódmego odblokowania. Lokalne dane nie są walidacją uprawnień.
* [Polityka dostępu](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/c16b70594a1b03fd4892386a3b672685e091b056/game/scripts/access.gd) rozdziela decyzje o pokoju, audio i łagodnych efektach. Nie zawiera mechanizmu przyznawania kontaktów z lokalnego profilu. Celowo zamknięto również starszy skrót USB. Ścieżki otwarte w testach mają jawny adapter z katalogu tests. Kod do budowy mostu opisano w [instrukcji integracji](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/c16b70594a1b03fd4892386a3b672685e091b056/integrations/horizon).
* [Serwer laboratoryjny](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/c16b70594a1b03fd4892386a3b672685e091b056/server/station.py) zarządza widocznością, rolami i wynikami. Nie jest usługą Meta ani Epic. Narzędzia testujące przesyłają sztuczne próbki zamiast odczytu mikrofonu. Własne dźwięki gry pozostają aktywne. Opcja obniżenia głośności zmienia poziom głównej magistrali, bez ingerencji w systemowy poziom głośności urządzenia.
* [Instrukcja USB](https://github.com/zbyniu20/BagaBoo-Ultimate/blob/feature/bagaboo-multi-stage-13/docs/QUEST_USB.md) opisuje start, aktualizację, wejście do nowych lokacji, eksport pomiarów i granice działania.

## Macierz odbioru A–L

W kolumnie podstawy **META** oznacza wymóg platformy, chyba że wyraźnie zaznaczono rekomendację. **PRAWO DO WERYFIKACJI** wymaga potwierdzenia dla rynków dystrybucji. **PROJEKT** oznacza własne kryterium gry. Numery w nawiasach prowadzą do wykazu źródeł na końcu. PASS dotyczy wyłącznie nazwanej próby. Ścieżki skryptów .gd są w game/scripts, pliki .py serwera w server, testy w tests.

| ID i podstawa | Zakres i stan | Pliki, próba i dowód | Ryzyko i dalsza czynność |
| --- | --- | --- | --- |
| A1 PRAWO DO WERYFIKACJI [14–19,21] | BLOCKED · dystrybucja | Analiza poniżej, nieznana lista rynków | Właściciel z prawnikiem ustala podstawy, progi i zakres dla każdego kraju |
| A2 META [1,2,8,9] | PASS · lokalna treść i brak reklam. BLOCKED · deklaracja | director, access, release_privacy, M09. Zmieniono ekran wejścia, komunikat dla właściciela poniżej | Sprawdzić realną publiczność, jawnie opisać społeczność. Deklaracja nie wyznacza ratingu |
| A3 META [2,3] | PASS · sprawdzenie terminu. BLOCKED · stan panelu | Sekcja terminów poniżej | Gdy istnieje poprzednia deklaracja Mixed Ages, odczytać datę i uzyskać potwierdzenie zmiany |
| A4 META [1,2,8] | PASS · analiza zawartości. NOT TESTED · sklep | Sceny, materiały i decyzja poniżej | Ocenić stronę sklepu i marketing przed wysyłką |
| B1 PROJEKT | PASS · audyt statyczny | station.tscn, bell.tscn, director, crew, voice, journal, room, station.py, manifest. Rejestr przepływów poniżej | Nie wykonano inspekcji ruchu systemu Quest |
| B2 PROJEKT | PASS · punkt odniesienia | Przed edycją first_install 51/51, vault 22/22, playground 24/24, invites i privacy | Osobno sprawdzić ścieżki kont i urządzenia |
| B3 PROJEKT | PASS · regresje lokalne | Rejestr usterek i M01–M14 | P1 pozostają otwarte |
| C1 PROJEKT [2,3,20] | PASS · kompilacja adaptera. BLOCKED · wywołanie na koncie | integrations/horizon/BagaAge.kt, access.gd, Kotlin 2.2.21, Godot 4.8, Meta core i user-age-category 0.2.2, Android 36 | Kod poza APK. Konieczna decyzja regionalna, rejestracja pluginu, App ID i autoryzacja |
| C2 PROJEKT [3] | PASS · model sesji. NOT TESTED · usługa | safety.gd, access.gd. Limit 6 s, ponowienie po 5 s po przekroczeniu czasu lub 30 s przy UNKNOWN, unieważnienie opóźnionej odpowiedzi | To odpytywanie okresowe, bez nasłuchu zmiany sieci. Sprawdzić odzyskanie sieci i wznowienie na urządzeniu |
| C3 PROJEKT [3] | PASS · mapowanie | CH, TN, AD, UNKNOWN, null, nowa wartość, dwie grupy nastolatków, konflikt sygnałów. TN nie nadaje uprawnień dorosłego | SDK 0.2.2 dostarcza ageCategory i JSON. Rzeczywiste detailed_age_category do ponownej próby |
| C4 PROJEKT | PASS · granica APK 110 | access, room, voice, director, AndroidManifest. M01, M04, M05 | Potwierdzenie przyciskiem nie zastępuje zabezpieczeń sklepu. Brak konta utrzymuje ograniczone solo |
| C5 PROJEKT | BLOCKED · izolacja według tożsamości platformowej | end_session, room.revoke, safety, age_paths. Czyszczenie stanu pokoju, uprawnień, uczestników i dźwięku | Lokalny zapis przypisany do katalogu danych aplikacji. Brak selektora lub potwierdzonej migracji między kontami Meta |
| D1 PROJEKT | PASS · migracja i dotychczasowe cele solo | collection 238/238, discovery 40 taśm, journey, upgrade | Nie wszystkie aktywności grupowe mają odpowiednik solo |
| D2 PROJEKT | PASS · łagodne solo i odmowa CHILD w modelu | works, director, safety, discovery, whisper. Statyczny złoty znak zachowuje sekret. Brak realistycznej krwi, śmierci i egzekucji w dodanych scenach | Plan profilu dla dzieci zastąpiono decyzją 13+. Potwierdzić kontrolę dystrybucji |
| D3 PROJEKT | PASS · przełączniki i limit UNKNOWN. NOT TESTED · odbiór przez nastolatków | bell, director, front, session. Zmniejszenie głośności o 12 dB i łagodne efekty | W APK wszyscy pozostają w wariancie ostrożnym. Docelowe natężenie horroru wymaga oceny |
| D4 PROJEKT | NOT TESTED · pełna kombinacja zmian scen | journey, age_paths, headset. Brak nagłego cienia i jego sygnału dźwiękowego w profilu spokojnym. Ograniczono wibracje | Sprawdzić odczucia po wznowieniu, wejściu w trakcie, złapaniu i wibracje fizyczne |
| E1 PROJEKT | PASS · odmowa kontaktu w APK | access.social, room.join_room, release_privacy. Brak publicznego lobby i tekstu | Zgody, relacje i autoryzacja uczestników nie są dostępne |
| E2 PROJEKT | BLOCKED · dostęp uprawnionych | director.network_choices, headset. Widoczna alternatywa solo, brak Friends | Uzyskać wiarygodny sygnał ograniczeń także dla nastolatków |
| E3 PROJEKT | PASS · odcięcie sieci APK. BLOCKED · serwer produkcyjny | room.gd, station.py, safety.gd. Brak głębokich linków i P2P. Serwer przyjmuje wyłącznie lokalny ruch bez nagłówka Origin | Lokalna pętla nie potwierdza tożsamości. Nie wystawiać serwera ani tunelu. Brak migracji hosta |
| E4 PROJEKT | PASS · testy czasu, limitu i powtórek | invitations.py, invites.py, safety.py. Trzy oferty łącznie, jedna przychodząca, wygaśnięcie po 10 s, limit pary odnawiany po 30 s od ostatniej próby po osiągnięciu limitu | Klient wyświetla ostatni rezultat, bez skrzynki historii |
| F1 PROJEKT | PASS · manifest i test logiczny. NOT TESTED · przechwytywanie ruchu sprzętu | project.godot, export_presets.cfg, voice, room, M04 i M11. Brak RTC, żądania tokenu, mikrofonu i odbioru | Sprawdzić system przed dopuszczeniem integracji |
| F2 PROJEKT | BLOCKED · głos docelowy | voice, crew. Odsłuch przestrzenny, wyciszenie i kontrola cofniętego prawa w kodzie. TLS laboratoryjny | Test syntetyczny nie obejmuje mikrofonu Android ani Epic |
| F3 PROJEKT | PASS · słownik i gesty laboratorium | phrases, crew, station.py, safety.py. Kody 0–9, odstęp 2,5 s, tłumaczenie po stronie odbiorcy. Gesty z rąk | Sprawdzić czytelność etykiet w VR |
| G1 META [4,6] | PASS · lokalny odbiór. BLOCKED · VRC.Content.3 dla treści użytkowników | Formularz powód + osoba, odpowiedź po zapisie, błąd lub brak potwierdzenia. profiles.py, moderate.py, safety.py | Potrzebny dostęp z przycisku Meta, działający odbiorca i weryfikacja systemowa |
| G2 META [5] rekomendacja, PROJEKT wymóg | PASS · test blokady na serwerze. NOT TESTED · komplet interakcji | Trwałe wykluczenia obu kierunków, wyciszenie, ukrycie sesyjne, strefa ok. 0,81 m i wyjście. crew, station, profiles | Brak przenoszenia blokad na inną bazę lub nową tożsamość. Wspólny wynik może ujawniać aktywność |
| G3 PROJEKT | PASS · syntetyczny obieg. BLOCKED · obsada | safety.py, kolejka i zamknięcie incydentu | Właściciel wyznacza upoważnionego moderatora i zastępstwo |
| H1 PROJEKT | PASS · jedno miejsce właściciela w bazie. BLOCKED · wiarygodna tożsamość | network, reconnect, safety.py, profiles.owner. Laboratoryjne parowanie, brak uprawnień z nicku | Nie potwierdzono przypisania BoyIsGamer do zweryfikowanego konta |
| H2 PROJEKT | PASS · zakres poleceń | station.handle, M08. Administrator może ograniczyć głos, usunąć gracza i użyć zdolności. Brak komendy zmiany wieku lub włączenia cudzego mikrofonu | Zweryfikować ponownie przy integracji |
| I1 PROJEKT | PASS · port solo i laboratorium | tide, harbour_view, coast, quay, vault, driving, port. Własne pojazdy i zasoby. Bez prawdziwych pieniędzy lub realistycznych obrażeń | Ujawnić pościgi, fikcyjny napad i frakcje w IARC |
| I2 PROJEKT | PASS · lokalna separacja sekretów i uprawnień | locks, age_paths, safety, invites. Siedem własnych sekwencji i siedem cudzych prób | Skopiowany postęp może odblokować mapę lokalną. Nie nadaje prawa do kontaktów. Nie gwarantujemy globalnej unikatowości kodów |
| J1 PROJEKT [7,10–12] | PASS · inwentaryzacja statyczna | Rejestr poniżej, manifest i release_privacy | Brak obserwacji ruchu systemowego OS |
| J2 PROJEKT | PASS · minimalizacja w APK | Tylko uprawnienia OPENXR i OPENXR_SYSTEM, bez reklam i własnej telemetrii zdalnej. Brak pól imienia, daty urodzenia i GPS | Nie obejmuje zbierania danych przez system lub przyszłe SDK |
| J3 PRAWO DO WERYFIKACJI [7,10,16,17] | PASS · kasowanie w bazie testowej. BLOCKED · pełny proces | profiles.erase, moderate, safety.py i projekt poniżej | Uzupełnić kontakt, zatwierdzić retencję, potwierdzić usuwanie kopii i danych dostawców |
| K1 PROJEKT | PASS · funkcje i symulacja. NOT TESTED · fizyczny zasięg | director, walk, front, comfort.gdshader, headset i first_install. Kalibracja, skok do 0,74 m na trasach solo z kontrolą kolizji, wolny chód, obrót 30°/45°, przypomnienie co 20 min czasu aktywnego | Skok nie obejmuje pojazdów ani wszystkich trybów. Sprawdzić siedząc i stojąc oba kontrolery oraz ciasne przestrzenie |
| K2 PROJEKT [13] | NOT TESTED · oba urządzenia | flight_check, quest_usb, lokalny eksport ośmiu liczników. Cel projektu 72 Hz i budżet 13,89 ms | Wykonać dwie oddzielne serie sprzętowe według procedury poniżej |
| L PROJEKT | PASS · katalogi i pomiar tekstu | EN domyślny, PL, DE, ES, FR, NL, IT, PT. locale_book, phrases, i18n, languages i age_paths | Redakcja native speakerów i ostrość w goglach pozostają otwarte |

## Polityka odbiorców i terminy

**META [1–3].** Meta oddziela deklarację odbiorców, klasyfikację IARC i uprawnienia DUC. Dla kategorii Teens and Adults 13+ aktualne wytyczne samocertyfikacji nie nakładają ogólnego wymogu Get Age Category API. W przypadku Mixed Ages trzeba wdrożyć API w ciągu 30 dni od samocertyfikacji pod ryzykiem usunięcia z dystrybucji. Po 60 dniach bez wdrożenia traci się dostęp do części funkcji SDK. Nie znamy daty ani statusu poprzedniej deklaracji. Nie wyliczono terminu i nie założono, że sama zmiana projektu wycofuje zgłoszenie. Zasady zabraniają użytkowników poniżej 10 lat, gra celuje w próg 13+ lub właściwy regionalny. Ujawnić funkcje społeczne również przy zewnętrznym dostawcy. Nie dodano reklam.

**PRAWO DO WERYFIKACJI.** Meta zapowiada od 1 stycznia 2027 zmiany sygnału wieku w związku z regulacją Kalifornii. Przy planowanej dostępności w tym stanie potwierdzić zakres CDAAA, wymagane momenty zapytania i użycie sygnału. Nie zakładać automatycznego zwolnienia gry 13+. Przed uruchomieniem w USA ocenić COPPA, kierowanie treści do osób poniżej 13 lat i rzeczywistą wiedzę o takich użytkownikach. Przy objętym regułą przetwarzaniu ustalić obowiązek powiadomienia i weryfikowalnej zgody rodzica przed zbiorem, wyjątki, minimalizację, retencję, dostęp i usuwanie.

W UE sprawdzić w szczególności art. 5, 6, 8, 12–17, 25, 28, 32, 35 i rozdział V RODO. Art. 8 dotyczy usługi społeczeństwa informacyjnego oferowanej bezpośrednio dziecku, jeżeli podstawą jest zgoda. Domyślna granica to 16 lat, kraje mogą obniżyć ją do minimum 13. W Niderlandach uwzględnić 16 lat przy zgodzie, w Polsce przyjąć do weryfikacji 16 lat w tym zakresie. Osoby 13–15 mogą wymagać zgody rodzica. To nie jest automatyczny wiek dopuszczenia do gry. Sprawdzić rynki, możliwości wycofania zgody, umowy z podmiotami przetwarzającymi, transfery i potrzebę DPIA przed aktywacją sieci. Brak informacji o wszystkich rynkach, administratorze i relacjach umownych uniemożliwia ostateczny wybór podstaw.

**PROJEKT.** Stylizowany goryl, kolorowe przedmioty, krótkie zasady, proste komunikaty, dźwięki dzwonów, zwierzak i nagrody mogą przyciągać młodszych graczy. Pościgi, niepokojące odbicia, ciemne korytarze, fikcyjne frakcje, groźba schwytania, skarbiec i stres czasowy przemawiają za świadomym kierowaniem do nastolatków i dorosłych. Ukrycie treści nie wyłącza jej z oceny. Nie kierować marketingu do dzieci, nie obiecywać PEGI ani akceptacji sklepu. Właściciel powinien ocenić rzeczywiste materiały marketingowe i strukturę odbiorców.

Proponowana informacja dla gracza — „BagaBoo Ultimate jest przeznaczone dla osób od 13 lat. Gra zawiera ciemne miejsca, pościgi i elementy grozy. W tej wersji grasz samodzielnie. Mikrofon i kontakty z innymi graczami są wyłączone. Zrób przerwę, jeśli pojawi się dyskomfort.”

## Audyt funkcji i rejestr danych J

Poniższe podstawy są hipotezami do zatwierdzenia, nie decyzją prawną. Osobno ocenić niezbędność umowną (art. 6 ust. 1 lit. b), zgodę (a), obowiązki prawne (c) i prawnie uzasadniony interes (f) z testem równowagi dla osób małoletnich. Każda aktywacja nowego przepływu wymaga aktualizacji rejestru.

| Wejścia i funkcja | Stan, dane i odbiorca | Cel i możliwa podstawa | Retencja, usunięcie i zabezpieczenie |
| --- | --- | --- | --- |
| Start station.tscn, logika bell.tscn, tutorial, kalibracja, menu, pauza, powrót | Po potwierdzeniu 13+, ruch głowy, rąk i przyciski w procesie Godot i OpenXR | Sterowanie lokalne, ocenić b | Bieżące klatki i krótka historia w pamięci, bez własnego eksportu pozycji. OS osobno |
| Baza, 35 tras, salon, sekrety, bossowie, przejścia, garaż, dachy, rozdziały i edytory | Wyniki, język, ekwipunek, losowe ziarno, odblokowania, plansza i lokalna waluta. Katalog aplikacji | Wznowienie, ocenić b | station59.json, .new i .bak, bell_v1.cfg oraz plik tymczasowy. Do usunięcia danych lokalnych. Android allowBackup wyłączone. Zachować kopię przed testem usunięcia |
| Ustawienia → Stan gry → eksport | Zbiorcze czasy klatek i utrata skupienia do frame-times.json oraz lokalnego dziennika. Na żądanie operatora ADB tworzy JSON i MD | Diagnostyka, ocenić f lub dobrowolną a | Usunąć pliki po teście, kontrolować komputer. Bez pełnego eksportu logcat. System zarządza buforem logów |
| Połączenie, ponowienie, zaproszenie, podążanie, zmiana trybu lub roli | APK blokuje. Laboratorium WebSocket na loopback, IP lokalne, profil, identyfikator sesji, token w .pass, skrót w SQLite, postęp portu, skład drużyny, wskazówki. Bez P2P | Identyfikacja i synchronizacja prób, przyszłe b do oceny | .pass lokalnie do usunięcia dostępu, SQLite do usunięcia profilu. Ograniczyć uprawnienia plików. Nie przekazywać tokenu ani bazy. Zaproszenia wygasają po 10 s, metadane prób w pamięci hosta |
| Pozycja, pojazd, współpraca, gesty i sygnały | Tylko laboratorium. Serwer przyjmuje pozycje i gesty, filtruje widoczność. Odbiorcy widzą awatar i kody, bez kategorii wieku | Wspólna gra, ocenić b | Pamięć sesji, ślady wznowienia na hoście. Plansze warsztatu mogą pozostać w oddzielnej tabeli. Brak identyfikacji autora klocka, usuwać cały testowy slot po uzgodnieniu |
| Głos i moderacja | Brak mikrofonu APK. W laboratorium syntetyczne ramki mono 12 kHz po 40 ms, maks. cztery pobliskie źródła, wyciszenia i blokady w SQLite | Bezpieczeństwo i komunikacja, ocenić a, f lub c | Dźwięk w pamięci, kolejka do trzech ramek, bez nagrywania. Blokada do usunięcia profilu lub bazy |
| Formularz osoby lub treści | Laboratorium. Dwa lokalne klucze profilu, czas, powód, strefa, numer i stan sprawy. Upoważniony operator bazy | Moderacja, ocenić c lub f | 30 dni od utworzenia. Czyszczenie przy otwarciu bazy, dodaniu sprawy lub ręcznym purge. Brak automatycznego harmonogramu dla uśpionej bazy |
| Meta, Epic i inne SDK | W APK systemowy OpenXR. Brak opcjonalnego adaptera wieku i klienta EOS. Przyszłe identyfikatory kont, dane urządzeń, IP, tokeny, ograniczenia i możliwa diagnostyka dostawcy do ustalenia | Przed zalogowaniem ocenić każde wywołanie, dostawcę i wymagane zgody | Nie ustalono retencji dostawców. Uzyskać wykaz, ścieżkę kasowania i wynik testu przed aktywacją. Brak dowodu co do ruchu systemowego |

Dostęp do sesji zablokowany jest w kodzie pokoju i mikrofonu oraz w manifeście. Testy z adapterem zewnętrznym nie stanowią alternatywnej ścieżki wejścia z APK. Dane map nie nadają roli. Określenie „zapomnij dostęp” oznacza usunięcie lokalnego poświadczenia, a nie kasowanie rekordu serwera.

### Procedura moderacji i usunięcia

1. **PROJEKT G3.** Właściciel odpowiada za wyznaczenie operatora. Dostęp wyłącznie na kontrolowanym komputerze, ograniczony do tej osoby. Na komputerze laboratoryjnym zatrzymać hosta, nie eksportować bazy. Zgłoszenie ma trzy powody. Operator weryfikuje kontekst i powtarzalność, nie nakłada automatycznej kary wyłącznie na podstawie liczby zgłoszeń. Przy zagrożeniu natychmiast ograniczyć kontakt i uruchomić zatwierdzoną procedurę bezpieczeństwa.
2. Odczytać kolejkę lokalnie przez `python3 server/moderate.py BAZA --queue`. Kolumny to sprawa, czas, cel, powód (0 nękanie, 1 treść, 2 oszustwo) i strefa. Po rozpatrzeniu użyć `--close NUMER_SPRAWY`. Zamknięcie nie usuwa rekordu. Wymusić cykliczne `--purge` oraz kontrolę kopii. Zapewnić odwołanie i kontakt przed publikacją. Brak obsadzonego kanału publicznego.
3. **PRAWO DO WERYFIKACJI J3.** Przyjąć żądanie prywatnie, potwierdzić uprawnienie osoby proporcjonalną metodą, bez proszenia o hasło, nagranie, datę urodzenia lub dokument w repozytorium. Ustalić zakres, podstawę i ewentualny obowiązek zachowania części danych. W UE uwzględnić termin odpowiedzi z art. 12 ust. 3 RODO. Przypisać odpowiedzialnego i kontrolować termin.
4. Odłączyć profil i unieważnić sesje. Zweryfikować właściwą bazę oraz rekord, zatrzymać hosta. Dopiero po autoryzacji wykonać `python3 server/moderate.py BAZA --erase NUMER_PROFILU`. Sprawdzić brak rekordu, zgłoszeń, powiązań wyciszeń, blokad i własności. Potwierdzić odrzucenie starego poświadczenia oraz zachowanie drugiego konta. Test wykonano na odrębnej tymczasowej bazie.
5. Oddzielnie usunąć za zgodą właściwego użytkownika lokalne pliki, dane aplikacji, tokeny, diagnostykę, kopie i dane współdzielone, których żądanie dotyczy. Wyczyszczenie danych aplikacji usuwa również postęp. Skierować dyspozycje do aktywnych dostawców przez chronione kanały, udokumentować odpowiedzi i poinformować zgłaszającego o wykonaniu lub zgodnych z prawem wyjątkach. Nie deklarować usunięcia u dostawcy bez potwierdzenia.

### Projekt polityki prywatności dla wersji 110 · do uzupełnienia przed publikacją

> BagaBoo Ultimate jest grą VR dla osób od 13 lat. Administratorem jest [pełna nazwa i adres do uzupełnienia]. Kontakt w sprawach prywatności i usuwania danych [prywatny kanał do uzupełnienia]. Do sterowania gra wykorzystuje położenie gogli i kontrolerów. Na urządzeniu zapisujemy ustawienia, postęp, odznaki i stworzone plansze do czasu usunięcia danych aplikacji. Jeśli wybierzesz eksport diagnostyki, na urządzeniu powstanie podsumowanie płynności gry. Tester może skopiować podsumowanie przez USB. Usuwamy kopie po zakończeniu próby. Ta wersja nie włącza rozmów, mikrofonu, reklam ani publicznych pokoi. Nie prosimy o imię, datę urodzenia ani położenie GPS. System gogli może przetwarzać dane zgodnie z osobnymi zasadami dostawcy. Aby uzyskać dostęp, sprostowanie, ograniczenie, przeniesienie lub usunięcie danych albo zgłosić sprzeciw, napisz na podany kontakt. Gdy przetwarzanie opiera się na zgodzie, możesz ją wycofać. Możesz złożyć skargę do właściwego organu ochrony danych.

Uzupełnić podstawy, imiennych odbiorców, retencję diagnostyki i kopii, transfery poza EOG, ewentualny kontakt inspektora oraz dostępny publicznie adres polityki. Zapewnić wersje dla odbiorców i zachować historię. Przed aktywacją społeczności opublikować zaktualizowany opis kontaktów, głosu, zgłoszeń i retencji. Nie zamieszczać projektu z pustymi polami jako finalnej polityki.

## M · weryfikacja

**PROJEKT.** Linux x86-64, Godot 4.8 stable 6b1d9928d, Python 3.12, websockets 16.0, OpenSSL, PulseAudio z wirtualnym wyjściem, Android SDK 36, Build Tools 36.1.0, OpenJDK 21, OpenXR Loader 1.1.65. Próby Godot wykorzystują wypakowane zasoby ARM64 APK uruchomione przez komputerowy silnik. Skrypty testów i adapter laboratoryjny są poza aplikacją. Wejścia syntetyczne, odrębne katalogi, bez kont dzieci, nagrywania i rzeczywistych usług. Zestaw uruchomiono partiami, po poprawkach powtarzano odpowiednie części. Dowodem są odtwarzalne testy i zestawienie wyników, bez surowych logów.

| ID i zakres PROJEKT | Wejście i oczekiwany wynik | Wynik, plik testu i ograniczenie |
| --- | --- | --- |
| M01 | Kategorie stare i szczegółowe, nieznana, null, sprzeczność. Brak podniesienia praw | PASS · safety.gd, age_paths.gd. Nieznane i konflikt dają UNKNOWN. P1-02 |
| M02 | Brak pluginu, przerwanie, timeout, późna odpowiedź, kolejna próba | PASS · symulacja safety.gd. Spóźniona odpowiedź odrzucona. NOT TESTED · przełączenie Wi-Fi w goglach |
| M03 | Zakończenie sztucznej sesji z odbiorem audio, rolą i oczekującym mikrofonem. Oczekiwane wyzerowanie | PASS · safety.gd. BLOCKED · pełny cykl dorosły–dziecko–dorosły i izolacja kont. P1-02 |
| M04 | Próba włączenia odsłuchu i nadawania we wszystkich kategoriach. Brak aktywacji | PASS · safety.gd oraz manifest. NOT TESTED · cofnięcie fizycznego mikrofonu podczas rozmowy i ruch SDK. P1-01 |
| M05 | Ponowne połączenie, wstrzyknięta oferta i wejście przez URL. Oczekiwana odmowa | PASS · safety, age_paths, release_privacy, bez filtra URL. BLOCKED · przeniesienie hosta. P1-01 |
| M06 | Równoległe żądania, próba numer cztery, 9,999 s i 10 s, ponowienie, dwukrotna odpowiedź, wyjście | PASS · safety.py, invites.py, invite_peer.gd. Trzy oczekujące, czwarta odrzucona, po czasie miejsce wolne. Równoczesne próby do jednej skrzynki mają jednego zwycięzcę |
| M07 | Błąd bazy, zgłoszenie, odbiór, restart, próba odciszenia po blokadzie, zamknięcie i usunięcie | PASS · safety.py, isolation.py, session.gd. Blokada usuwa wzajemną widoczność i zaproszenia dla tych samych profili. NOT TESTED · pełna obsługa przez przycisk Meta. P1-03 |
| M08 | Próba nadania roli nickiem, sfałszowanym zapisem i ponownym kodem | PASS · safety.py, age_paths, network i reconnect. Jeden lokalny właściciel, brak samodzielnego przejęcia przez użytkownika. BLOCKED · powiązanie zweryfikowanej tożsamości |
| M09 | Obce i własne sekwencje, import flag, 7 ukrytych map i 4 nowe strefy w 6 stanach wieku | PASS · age_paths 1671/1671 łącznie z etykietami. Syntetyczny CHILD nie wchodzi. Odblokowanie nie nadaje uprawnień. Dodatkowo odrzucenie skoku na serwerze i zaproszenia bez klucza. NOT TESTED · wszystkie kombinacje z komendami admina |
| M10 | Pusty profil, kampania, cele, taśmy i aktualizacja 109→110 | PASS · first_install 51/51, journey 98/98, collection 391/391 w tym 238/238 celów, discovery 188/188 w tym 40/40 taśm. Upgrade 3/3 zapis i 10/10 odczyt. P2-01 |
| M11 | Usunięcie syntetycznego konta, próba użycia starego tokenu, skan APK i zmian | PASS · safety.py, release_privacy.py. Przejrzano 252 wpisy archiwum. Siedem sygnatur nagłówków PEM w bibliotece Godot to znaczniki parsera. Biblioteka identyczna bajtowo z oficjalnym szablonem. Skan wzorców nie dowodzi braku wszystkich możliwych sekretów. BLOCKED · usuwanie u dostawców |
| M12 | 2, 4 i 30 klientów lokalnych, 31. próba, 35–160 ms opóźnienia i pominięcie 25% aktualizacji pozycji, rozłączenie | PASS · network, reconnect, port, full_session. Nadmiarowy klient odrzucony. Pominięcie pozycji nie modeluje pełnej utraty pakietów IP. NOT TESTED · WAN i ciągłość po awarii hosta |
| M13 | Rzeczywiste logowanie i zasady Meta → EOS, lobby, uprawniony głos | BLOCKED · brak autoryzacji i wdrożenia SDK w APK. Bez użycia produkcji. P1-01 |
| M14 | Podpis, tamper test, symulacja USB, instalacja oraz wydajność | PASS · android_artifact, usb 16 prób, bundle i kit_smoke. 3 biblioteki ARM64, 16 KiB, min API 29, target 36, podpis v2 i v3, brak debuggable i backup. NOT TESTED · instalacja, obraz, ręce, wydajność i temperatura na obu modelach. P1-04 |

### Wyniki szczegółowe

* Wykonano 30 zestawów Godot na końcowych zasobach oraz dodatkowy age_paths. Poza wymienionymi w tabeli przeszły vault 22/22, quay 530/530, signal 39/39, safety 119/119, playground 24/24, pocket 67/67, whisper 211/211, gorilla 1197/1197, expansion 78/78, coast 21603/21603, ultimate 88/88, continuity 270/270, check 59/59, routes 11971/11971, arcade 64/64, session 102/102, driving 12648/12648, headset 27/27, lights 458/458, languages 20369/20369 i action_map 12/12. Grapple w czterech częstotliwościach, haunt w 35 komorach, tide, progression i editor zgłosiły po zero błędów.
* Kontrola słowników wykazała 735 unikatowych kluczy języka bazowego z sześcioma dodatkowymi tłumaczeniami oprócz polskiego. Nowy katalog phrases zawiera 66 wierszy w ośmiu językach. age_paths sprawdził również dopasowanie tych wierszy do HUD. Zrzuty renderowane przez Mesa llvmpipe pochodzą z oddzielnego przebiegu, quay 531/531, signal 42/42. To nie jest pomiar wydajności Quest.
* PASS · 19 testów serwera w Pythonie. safety, vault, vault_recovery, shelter, workshop, stream, social, blackout, coast, privacy, isolation, invites, port, raid, night, reconnect, tls, cup i network. W tym ramki audio dla 30 syntetycznych nadawców, cztery najbliższe źródła, ograniczenie liczby wiadomości, odmowa tekstu i 10 prawidłowych kodów.
* PASS · w dziesięciu sesjach pełnych klientów każdy scenariusz zgłosił zero błędów. Po dwóch klientów dla skarbca, Salonu, Podstacji, zaproszeń, portu i pucharu. Po 30 klientów dla Salonu, Podstacji, wspólnego koncertu i ruchu w porcie. Nowe gry 44–45 przeszły oddzielny test logiki 2/30 z pozycjami syntetycznymi. Nie ma podstaw do twierdzenia, że 30 fizycznych gogli rozegrało te mecze.
* PASS · endurance.gd, 1324 cykle przełączania trasy i Salonu w 120,025 s. Różnica statycznej pamięci silnika względem 25. cyklu wyniosła +299 062 B przy limicie testowym 32 MiB. To nie jest pomiar pamięci całej aplikacji na urządzeniu ani dowód braku długoterminowych wycieków.

#### Dodatkowa próba WSS · 30 lokalnych połączeń

Test voice_load.py korzysta z własnego, tymczasowego certyfikatu lokalnego i sztucznych ramek. Nie używa mikrofonu. P95 i P99 opisują odstępy między aktualizacjami stanu serwera. Nie mierzą czasu klatki VR ani opóźnienia głosu. Wymagane co najmniej 9 Hz dla najwolniejszego klienta, P95 do 150 ms i 95–100% oczekiwanych ramek. Nie poluzowano progów.

| Czas na wariant | Nadawcy | Minimum Hz | P95 / P99 ms | Dostarczone ramki | Status |
| --- | ---: | ---: | --- | --- | --- |
| 15 s | 0 | 9,81 | 150,1 / 350,8 | 0/0 | FAIL |
| 15 s | 4 | 10,05 | 136,9 / 191,3 | 42 804/43 500 | PASS |
| 15 s | 30 | 9,98 | 126,7 / 199,3 | 44 400/45 000 | PASS |
| 30 s | 0 | 9,99 | 132,5 / 151,9 | 0/0 | PASS |
| 30 s | 4 | 9,99 | 125,8 / 156,5 | 86 884/87 000 | PASS |
| 30 s | 30 | 9,99 | 137,4 / 186,3 | 88 200/90 000 | PASS |

**P2-06 · zmienność odstępów sieciowych.** Pierwsza próba bez mówców przekroczyła próg o 0,1 ms. Po wydłużeniu okna do 30 sekund na wariant wszystkie trzy pomiary przeszły. Nie ustalono jednoznacznej przyczyny odchylenia. Bez zmian parametrów testu poza czasem. Przed włączeniem sieci powtórzyć na docelowym serwerze i dwóch niezależnych łączach.

### Rejestr usterek i ryzyka

| ID | Obserwacja i naprawa | Pozostały stan |
| --- | --- | --- |
| P0-01 | Wersja bazowa mogła wejść do pokoju po kodzie bez weryfikacji. APK 110 ma odmowę w kliencie i brak uprawnień sieci i mikrofonu. Testy safety i manifest | PASS · droga zamknięta w tej paczce. Nie przywracać sieci bez P1-01 |
| P0-02 | Po utracie aktywności brakowało pełnego zerowania stanu sesji. Dodano end_session i revoke. M03 | PASS · model. Weryfikacja zmian profilu na urządzeniu otwarta |
| P1-01 | Brak zaufanego ustalenia uprawnień, realnego EOS i zabezpieczenia przed nowym profilem po blokadzie | BLOCKED · potrzebne uwierzytelnienie i kontrola kontaktów po stronie zaufanej usługi |
| P1-02 | Nieznane zatwierdzenie grupy, brak udowodnionej izolacji kont, administratora danych, retencji dostawców i rozstrzygnięcia rynków | BLOCKED · właściciel, obsługa prawna i prywatne konta testowe |
| P1-03 | Zgłoszenie znikało po wyjściu gościa. Dodano zapis do SQLite i odrębny odbiór. M07 | PASS · laboratorium. BLOCKED · obsada, kanał systemowy i procedura publiczna |
| P1-04 | Brak informacji o instalacji, renderowaniu stereoskopowym i komfortowym czasie klatki | NOT TESTED · wymagane gogle |
| P2-01 | Profil spokojny wykluczał zdobycie taśmy obserwatora. Zastąpiono zaskoczenie stałym znacznikiem. discovery | PASS · 188/188 |
| P2-02 | Rozdziały wywoływały wyszukiwanie sześciu nieistniejących sklepów. Ograniczono iterację do rzeczywistych punktów. signal | PASS · 39/39 i brak SCRIPT ERROR |
| P2-03 | Testy wymagały starej liczby pozycji komfortu oraz USB w stanie bez uprawnień. Sprawdzają oddzielnie odmowę i skrót testowy. session i headset | PASS · 102/102 i 27/27 |
| P2-04 | Niejednoznaczna kolejność pakietu głosu i aktualizacji świata w shelter. Test sprawdza dokładną treść i liczbę nowych ramek po zwolnieniu blokady. Test koncertu utrzymuje klientów przez krótki czas na końcu synchronizacji | PASS · powtórzenie shelter i network 2/4/30 |
| P2-05 | Nie ma migracji hosta ani kontroli powrotu po pełnej zmianie tożsamości. Wiele danych modów wspólnych pozostaje w pamięci | BLOCKED · projekt usługi, test pełnego restartu i ponownego złączenia |
| P3-01 | Nowa dzielnica, wydarzenia i sterowanie wymagają oceny tempa, treści i oprawy | NOT TESTED · zewnętrzne próby po testach urządzeń |

### Jak powtórzyć

Z głównego katalogu repozytorium po przygotowaniu zależności opisanych w README i ustawieniu zmiennych na lokalne pliki. Nigdy nie zapisuj kluczy w repozytorium. Dla niezależnej kompilacji aktualizuj oczekiwany hash prywatnego zestawu wyłącznie po sprawdzeniu podpisu. Nie gwarantujemy bitowo identycznego wyniku.

```sh
python3 -m pip install -r server/requirements.txt
godot --headless --path game --xr-mode off --import
python3 tests/safety.py
godot --headless --path game --xr-mode off --script "$PWD/tests/age_paths.gd"
bash tools/quest.sh
bash tools/validate_upgrade.sh "$PREVIOUS_APK" "$APK" 7.1.0-alpha.1
bash tools/validate_candidate.sh "$APK"
python3 tests/release_privacy.py "$APK" a096ed1f7932fb6bbd0f9dd34ad361ba20916103
python3 tools/quest_bundle.py "$APK" "$NEW_ZIP"
python3 tests/voice_load.py --seconds 30
python3 tests/bundle.py "$NEW_ZIP"
python3 tests/kit_smoke.py "$NEW_ZIP"
```

Weryfikacja prywatności wymaga zdekodowanego manifestu obok APK generowanego przez tools/quest.sh. Podczas tej sesji rozdzielono eksport i walidację, aby testy korzystały bezpośrednio z finalnej zawartości. Pierwszą paczkę odrzucono po teście obserwatora. Ponownie zbudowano APK, wykonano zestawy na jego plikach i osobno ponowiono część serwerową po korekcie shelter. APK nie zmieniło się po dodatkowych zmianach testów.

## N · pakiet do paneli

**N1 META [2,3,12] — PASS dla listy roboczej, BLOCKED dla decyzji panelu.** APK 110 nie korzysta z poniższych funkcji Meta. Nie zaznaczać opcjonalnych uprawnień na zapas. Sprawdzić zależności wskazane w panelu po wyborze faktycznego zakresu. Poniższe angielskie uzasadnienia są propozycją wyłącznie dla późniejszej aktywnej implementacji.

| Funkcja | Wywołanie, dane i odmowa | Uzasadnienie EN |
| --- | --- | --- |
| User age group | Poza APK. BagaAge.request_age → UserAgeCategory().get(). Kod przedziału w pamięci, odmowa daje UNKNOWN i solo. Wystąpić tylko przy uzasadnionej potrzebie, np. po ocenie regionalnej | We use the account age category to restrict access and choose an appropriate experience. We do not request birth dates or share the category with players. |
| User ID | Brak wywołania w APK. Sprawdzić wymagania DUC dla faktycznego logowania, powiązania EOS i zależności wybranych API. Bez tożsamości pozostaje profil lokalny | If required for verified sign-in, we use an app-scoped identifier to separate player progress and enforce access controls. |
| User profile, Friends, Blocked users | Nie występować. Awatary są własne, lista lokalna nie jest blokadą platformową. Bez danych zaufanych brak kontaktów | Not used in this build. |
| Invites, Deep linking, Parties, Avatars, Challenges, Device ban, zakupy, DLC i subskrypcje | Nie występować. Nie ma połączenia z tymi usługami Meta. Lokalne scenariusze używają własnego protokołu, bez przejścia z URL | Not used in this build. |

**N2 META [1,4–9,12–14] — PASS dla opisu, NOT TESTED dla recenzji.**

* Deklaracja odbiorców Teens and Adults 13+ po potwierdzeniu faktycznej grupy. Jeśli wcześniej wybrano Mixed Ages, sprawdzić status zmiany i ewentualne zobowiązania poprzedniej deklaracji. Bez reklam. W IARC uwzględnić mroczny nastrój, nagłe bodźce w pełnym profilu, stylizowane potwory, napad na skarbiec, pościgi, rywalizację i frakcje. Odpowiadać dla faktycznie dostępnej treści, również ukrytej.
* VRC. Odbiór uruchamiania, poprawnego powrotu do systemu, kontrolerów, renderowania obu oczu, komfortu, wydajności i prywatności pozostaje przed właścicielem. Dla buildów społecznościowych i treści użytkowników VRC.Content.3 wymaga zgłaszania dostępnego z przycisku Meta. VRC.Content.4 zaleca natychmiastową ochronę. Potwierdzić z Meta zastosowanie do lokalnego edytora i wymiany kodów tras także w wersji bez sieci.
* Opis społeczności do recenzji — „APK 110 is a single-player test build. It has no network or microphone permission. Players can create local layouts and manually exchange route codes. Separate desktop QA code tests private sessions for up to 30 participants, proximity voice, preset signals, co-op, invitations, moderation and shared building. No Epic service is connected to this APK.” Zaktualizować przy każdej aktywacji funkcji.
* Recenzent. Po przejściu tutorialu wybrać bazę i Tropy, następnie siódmą kartę. W każdym z sześciu kroków dopasować pokazany znak do cyfry na własnej tablicy. Nie ma uniwersalnego kodu. W porcie wypróbować pojazdy, wyścigi, misje i Skarbiec mgły. Po ukończeniu zadania wrócić i wybrać w pauzie Nabrzeże Latarni. Wejść po drabinie na zachodni dach, przejść na północny koniec i nacisnąć A przy środku ostatniego dachu. Ukończyć trzy rozdziały w Wyprawach. W razie odwrotnej kolejności odnalezienie śladu także aktywuje wpis. Tryb miejski nie zmienia wieku ani uprawnień.
* Zgody. Potwierdzić wymagane podstawy oddzielnie dla konta, danych wieku, niezbędnej synchronizacji, diagnostyki, moderacji i głosu. Przy wymaganej zgodzie rodzica zapewnić jej weryfikację, zapis i wycofanie. Uprawnienie Android do mikrofonu nie zastępuje zgody prawnej ani uprawnień społecznych.

**N3 PROJEKT — PASS dla procedury, BLOCKED dla wykonania sprzętowego i kont.**

1. W Meta sprawdzić aplikację, organizację, rzeczywisty stan samocertyfikacji, daty, kraje, uprawnienia DUC, ograniczenia i status zgłoszeń. Nie zatwierdzać automatycznie formularzy.
2. Uzupełnić i zatwierdzić politykę, operatora zgłoszeń, właściwy kanał usuwania danych i rejestr zgód. W razie włączenia UGC sprawdzić systemowe zgłoszenie przyciskiem Meta aż do faktycznego odbiorcy.
3. Zainstalować prywatnie APK 110 z zestawu USB według docs/QUEST_USB.md. Na Quest 3 i na Quest 3S wykonać osobne próby po czystej instalacji i po aktualizacji z 109, na oddzielnych profilach testowych. Przerwać przy konflikcie podpisów lub dyskomforcie. Sprawdzić przyciski L/R, ekran 13+, język, poprawne dźwięki, wycentrowanie siedząc i stojąc, utratę śledzenia, krótszy zasięg, ręce przy każdym obowiązkowym przedmiocie, HUD i powrót z uśpienia. W APK 110 nie powinno być prośby o mikrofon ani połączenia z pokojem.
4. Dla każdego modelu odnotować wersję OS, APK i odświeżanie. Po rozgrzewce wykonać co najmniej 20 minut gry z pościgiem, gęstą dzielnicą, dzwonami, wizytą w edytorze i powrotem do stacji. Osobno po aktywacji usług powtórzyć w pokoju 30 osób. Zapisać P50/P95/P99 czasu klatek, CPU i GPU, szczyt pamięci, zgubione klatki i temperaturę na początku i końcu. Eksport gry dostarcza jedynie podzbiór. Pozostałe wartości zebrać narzędziem profilującym urządzenia. Nie zastępować temperatury liczbą FPS. Cel 72 Hz na 3S to kryterium projektu.
5. Dopiero przy osobno dopuszczonym teście Epic sprawdzić w prywatnym wdrożeniu powiązanie platformy Quest, sandbox, listę testerów i minimalne uprawnienia klienta. Potwierdzić na kontach testowych logowanie Meta, EOS Connect, ograniczenia rodzicielskie, decyzję zaufanego serwera, Lobbies i przestrzenny Voice. Sprawdzić odmowę, odnowienie tokenu, cofnięcie mikrofonu, ponowne wejście, zmianę profilu podczas rozmowy, blokady i usuwanie. Nie używać publicznego wdrożenia ani Trusted Server w kliencie.

## O · publikacja i wycofanie

**PROJEKT O — PASS dla kodu, raportu, testów lokalnych i prywatnego zestawu. BLOCKED dla wydania sklepowego.** Kontrolę instalatora wykonano na mocku. Kod i testy są na osobnej gałęzi. Raport jest osobnym commitem po kodzie, dlatego powyżej podano niezmienne SHA implementacji i testów oraz link do pełnej różnicy. Podpis APK jest testowy. Klucza nie ma w repozytorium.

Powrót do bazy na komputerze można wykonać w osobnym katalogu bez zmiany bieżącej gałęzi przez `git worktree add --detach ../bagaboo-109 a096ed1f7932fb6bbd0f9dd34ad361ba20916103`. Baza 109 oferuje starsze ścieżki sieciowe, więc nie należy otwierać jej publicznie. Dla testów użyć odrębnej kopii bazy danych. Nie obniżać numeru APK na urządzeniu z ważnym zapisem. W razie problemu wstrzymać test i przygotować aktualizację naprawczą z tym samym podpisem, wyższym numerem i zachowaniem blokad. Nie usuwać danych użytkownika bez osobnej decyzji.

## Źródła i zakres weryfikacji

Przegląd dokumentacji 23.12.2026. Strony są aktualizowane przez dostawców. Dla stron bez numeru wydania punktem odniesienia są data kontroli i wskazana sekcja. Lista dotyczy rodziny Quest 3 oraz testów planowanych dla 3S. Nie potwierdza ustawień prywatnych paneli.

1. [Meta · Age group self-certification policy, kategorie i właściwy wiek regionalny](https://developers.meta.com/vr/policy/age-groups/)
2. [Meta · Age groups, tabela wymagań, Implement the Get Age Category API, terminy i aktualizacja CDAAA](https://developers.meta.com/vr/resources/age-groups/)
3. [Meta · Get Age Category API, odpowiedzi i API usage requirements](https://developers.meta.com/vr/documentation/android-apps/ps-get-age-category-api/)
4. [Meta · User Reporting Service, Dashboard i odbiór](https://developers.meta.com/vr/resources/reporting-service/)
5. [Meta · VRC.Content.4, rekomendacja ochrony](https://developers.meta.com/vr/resources/vrc-content-4/)
6. [Meta · VRC.Content.3, obowiązek formularza i dostęp systemowy](https://developers.meta.com/vr/resources/vrc-content-3/)
7. [Meta · Privacy Policy Requirements, ujawnienia i usuwanie](https://developers.meta.com/vr/policy/privacy-policy/)
8. [Meta · Content Guidelines, treści i odpowiedzialność moderacyjna](https://developers.meta.com/vr/policy/content-guidelines/)
9. [Meta · App policies, ograniczenia dystrybucji i reklamy](https://developers.meta.com/vr/policy/app-policies/)
10. [Meta · Developer Data Use Policy, warunki dostępu](https://developers.meta.com/vr/policy/data-use/)
11. [Meta · Data Protection and Privacy Guidelines, przygotowanie wydania](https://developers.meta.com/vr/resources/publish-app-requirements/)
12. [Meta · Complete data use checkup, przyznawanie dostępu i User Age Group](https://developers.meta.com/vr/resources/publish-data-use/)
13. [Meta · VRC, wymogi i rekomendacje kanału Store](https://developers.meta.com/vr/resources/publish-quest-req/)
14. [IARC · kwestionariusz klasyfikacji](https://globalratings.com/faq/)
15. [Epic · Using the Voice Interface](https://dev.epicgames.com/docs/epic-online-services/multiplayer/voice-and-rtc-interface/voice-interface/using-voice)
16. [FTC · COPPA, Six-Step Compliance Plan](https://www.ftc.gov/business-guidance/resources/childrens-online-privacy-protection-rule-six-step-compliance-plan-your-business)
17. [EUR-Lex · rozporządzenie 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj)
18. [Autoriteit Persoonsgegevens · Grondslag toestemming](https://autoriteitpersoonsgegevens.nl/themas/basis-avg/avg-algemeen/grondslag-toestemming)
19. [UODO · ochrona dzieci](https://www.uodo.gov.pl/pl/493/2261)
20. [Meta · konfiguracja Kotlin Android, Import VR Platform SDK](https://developers.meta.com/vr/documentation/android-apps/ps-setup-kotlin/)
21. [Epic · Kids Web Services, obszar weryfikacji rodzica](https://dev.epicgames.com/docs/kids-web-services/kws-overview)

## Kolejność dla właściciela

1. Potwierdź 13+, daty i rynki w Meta, w tym ewentualną wcześniejszą deklarację Mixed Ages.
2. Ustal kwestie prawne i kontakt do prywatności, zatwierdź politykę i obsadę moderacji.
3. Sprawdź najpierw APK solo na Quest 3S, potem na Quest 3.
4. Przed przywróceniem sieci doprowadź do zamknięcia blokad P1 i przeprowadź testy usług prywatnych. Dopiero potem oceń zgłoszenie do sklepu.
