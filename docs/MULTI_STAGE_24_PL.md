# BagaBoo Ultimate • Multi-Stage 24.0, 24.1 i 24.2

**Decyzja o wydaniu** — kod można przekazać do lokalnej kompilacji po uzupełnieniu zależności i weryfikacji paneli. Na tym etapie nie ma podpisanego APK 119 ani 120 i nie ma zgody technicznej na dystrybucję w grupie. Główny nierozstrzygnięty test to dwa prawdziwe konta na dwóch urządzeniach z dwukierunkowym głosem.

[Instrukcja dla Chromebooka](QUEST_BETA_24_PL.md) · [Prywatność EN i PL](PRIVACY_24_DRAFT.md) · [Historia 23](MULTI_STAGE_23_PL.md)

Gałąź `feature/ultimate-24-beta-rc` bazuje na [23.2](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/d2e0bdda33ea1b55965f2666e9a5301a4c7340ed). [Kod 24](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/895f4ffb766c2f7925bf0ad9df200036178bdf0d) oraz [poprawka menu](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/2b27343136e116526e5d94ab0b16c5c22bbda581) obejmują 29 plików. Koszt dodatkowy 0 €. Bez zmian w main, uruchamiania Actions, wysyłania zaproszeń, zmian w usługach ani użycia produkcyjnego wdrożenia.

## 24.0 • przygotowanie prywatnego wydania

| Etap | Co zostało zrobione | Co pozostaje |
|---|---|---|
| A. Wersje | Proponowane kody 119 dla odczytu Meta ID oraz 120 dla gry. Prywatne lobby BagaQuest24Night i gniazdo BagaParty24 oddzielają starsze klienty mimo pozostawienia numeru protokołu 5. | Sprawdzić zajęte numery i spójność wersji wszystkich uczestników. |
| B. Chromebook | Jeden skrypt [quest_beta.sh](../tools/quest_beta.sh) obsługuje check, ids, review, build i verify. Sprawdza pliki przed pytaniem o sekret. Build korzysta z jednego procesu roboczego Gradle i ograniczonej równoległości CMake. | Uruchomić kontrolę na komputerze właściciela i sprawdzić dostępne miejsce. |
| C. Tożsamość | Osobny kreator diagnostyki bez EOS. Pięć pól pustego pod względem sekretu pliku klienta zgadza się z transkrypcją. | Zweryfikować w panelach wszystkie ID, Oculus / Quest, User ID, dostęp do aplikacji i grupę dorosłych. |
| D. Konfiguracja | Kreator dla 120 wymaga potwierdzenia BagaBooQuestTest Private w sandboxie Live, uprawnień klienta i wykluczenia publicznego wdrożenia. Sekret EOS wyłącznie w lokalnym ukrytym pytaniu. Bez Meta App Secret. | Potwierdzenia wpisuje operator. Narzędzia nie odczytują paneli. Poświadczenie klienta zawarte w APK można odczytać. |
| E. Kompilacja | Kontrola C++ ARM64 przed budową z nagłówkami właściciela, podpis zgodny z 111, kontrola manifestu, bibliotek, wyrównania 16 KiB, artefaktów i SHA-256. Istniejący katalog wynikowy jest chroniony. | Brakuje tu kompletu prywatnych SDK, narzędzi Android, referencyjnego podpisanego APK i materiałów podpisu. Pełny Gradle, linkowanie i instalacja pozostają otwarte. |

## 24.1 • pierwsza wspólna sesja

| Etap | Zmiana | Granica weryfikacji |
|---|---|---|
| F. Start | Nowy profil EN także na systemie PL i DE. Cztery kroki w Crew & voice → First steps, dłonie, wysokość, nawigacja, przycisk nadawania. Nowe podpowiedzi misji dostępne po angielsku i polsku. | Kalibracja XR wymaga śledzenia obu rąk. Pozostałe języki mogą wyświetlać nowe komunikaty po angielsku. |
| G. Zaproszenia | Maksymalnie trzy oczekujące, 10 sekund na odpowiedź. Dodatkowe 2 sekundy służą rozpoznaniu spóźnionego potwierdzenia członkostwa u gospodarza. Do pięciu skrótów Retry w pamięci wtyczki. | Po pierwszym wpisaniu ID można ponowić próbę w tej sesji. Rzeczywiste opóźnienie Epic i klawiatura Quest wymagają testu. |
| H. Głos | Domyślnie wyłączony. Lokalny miernik mikrofonu do 5 sekund po zgodzie. Rozłącza grę głosową na czas próby. Ścieżka próbna pomija wysyłkę ramek. Przejście do rozmowy usuwa oznaczenie Local only. | Sprawdzić zgodę, odmowę, wyciszenie, puszczenie chwytu, uśpienie, echo i faktyczne zachowanie RTC. |
| I. Zadania | Cztery nowe wyzwania przy stanowisku w Station 59 obok Last Run. Gospodarz wybiera, każdy potwierdza gotowość. Runda ma 24 sekwencje. | Są to wyzwania symboliczne przy wspólnym stanowisku. Nie dodano czterech osobnych map z poruszaniem się po korytarzach. |
| J. Port | Poza rundą 3–6 uczestników może wspólnie przejść do Portu. Każdy musi odblokować lock6 i zagłosować. Własne pojazdy, widoczni uczestnicy, wspólny powrót na polecenie gospodarza. | Wspólna jazda grupy obejmuje swobodną eksplorację. Night Relay i wspólny przejazd pozostają w wariancie dwuosobowym. |

![Godot 4.8 na komputerze, cztery zadania z widokiem gospodarza](quest24.jpg)

Kolejno od lewej u góry **Cold Corridor** wymaga wyboru oznaczonego wyjścia, **Rescue** uwalnia wskazanego gracza po pomocy reszty, **Hide & Survive** zmienia łowcę i wymaga unikania przeszukanego sektora, **Blackout** uruchamia obwody w kolejności. Zmieniono położenie sylwetki potwora i dodano widoczną ramkę oraz wskaźniki obwodów. Kadry pochodzą z renderowania komputerowego. Nie przedstawiają obrazu ze soczewek Quest.

## 24.2 • stabilizacja i diagnostyka

| Etap | Wynik |
|---|---|
| K. Przerwa w połączeniu | Po luce powyżej 2 s gra wyłącza głos. Po powrocie pakietów w istniejącym pokoju nadal wymaga świadomego włączenia. Po ponad 12 s podczas rundy albo 30 s poza rundą kończy połączenie. Brak migracji gospodarza i gwarancji odtworzenia sesji po wygaśnięciu konta. |
| L. Wznowienie | Lokalny punkt po 6, 12 lub 18 sekwencjach. Przez godzinę gospodarz może wybrać Restore, również po zebraniu nowej grupy. Ponownie wymagana gotowość. Wygaśnięcie nie przesuwa opcji pod kursorem. |
| M. Zapisy | Dodatkowa sprawdzana kopia .reserve, kontrola odczytu do 4 MiB i ochrona uszkodzonego zapisu przed zastąpieniem pustym. Zmiana dotyczy również profilu solo. S01 oznacza odtworzenie, S02 uszkodzony zapis. |
| N. Pomiary | Save local report tworzy lokalnie user://beta24.json, m.in. liczbę graczy, przerwy, czasy klatek p95 i p99, stan zapisu i śledzenia. Bez automatycznej wysyłki, ID i nagrań. Statystyki silnika nie zastępują danych kompozytora XR. |
| O. Wydanie | Sprawdzono zasoby wszystkich trzech profili, kolejność instalacji i blokady skryptu. Wydanie dla znajomych czeka na weryfikację paneli, podpis, próbę właściciela i dwie różne sieci. |

## Wyniki laboratorium

| Sprawdzenie | Wynik |
|---|---|
| Godot 4.8, logika misji | 375 rund dla 2–6 graczy. 157 176 / 157 176 kontroli w przebiegu zbiorczym. 11 298 000 ms czasu symulowanego, czyli 3 h 8 min 18 s. Liczba sprawdzeń zależy od przebiegu. |
| Pełne sceny i lokalne adaptery | 2, 3, 4, 5 i 6 klientów w próbie bazowej. Po ostatniej poprawce ponownie grupy 3 i 6, odpowiednio 25,34 i 37,19 s przy automatycznych wejściach. Każdy ukończył 4 × 24 sekwencje, zobaczył grupę w Porcie i wrócił na stację. Symulowana próba siódmego gracza odrzucona. |
| Sesja i odtwarzanie | 20 cykli, końcowe 7732/7732. Testy uszkodzeń, zapisu, wznowienia, zgody na Port i raportu 32/32. Reguły pokoju 1178/1178, kontrola poprzedniej zawartości 10 100/10 100. |
| Zaproszenia i głos | C++ z atrapami usług. 20 cykli zaproszeń oraz 25 kombinacji opóźnienia i czasu odpowiedzi. Testy listy członków, utraty gospodarza, diagnostyki i cyklu głosu przeszły. |
| Kompilacja Kotlin | BagaQuest i BagaProbe skompilowane do klas JVM przy użyciu Kotlin 2.2.21, target 17, klas Godot i klas Android 14 z Robolectric. Bez zbudowania DEX i natywnych bibliotek producentów. |
| Weryfikacja narzędzi | 8/8 testów konfiguracji, 4/4 testów wejścia Chromebooka. Tryb bez terminala, brak zależności i istniejący wynik zatrzymują działanie. |
| Regresja | 40 zestawów Godot oraz 21 skryptów Python. Próba 120,02 s zakończyła 1158 pętli ze zmianą pamięci silnika +296 350 B. Nie jest to dowód braku wycieków. |
| Oddzielne próby lokalnej sieci | 4 uruchomienia po 30 procesów i 6 po dwa, bez wykrytych błędów. To starszy lokalny mechanizm gry. Limit tej prywatnej bety pozostaje równy 6. |
| Eksport zasobów | Meta Quest 168, Quest ID 172, Quest Online 190 wpisów w archiwach. Powtórzone po ostatniej zmianie. Są to kontrolne eksporty zasobów Godot, bez APK. |
| Renderowanie | Mesa llvmpipe, 1152 × 864, sześć postaci. Cztery kadry mają odpowiednio 121, 121, 121 i 123 wywołania rysowania. Nie wyznaczają FPS, temperatury ani baterii na urządzeniu. |

## Błędy wykryte w trakcie prac

- Potwierdzenie uczestnika po 9,6 s i opóźnieniu 300 ms w każdą stronę mogło dotrzeć po usunięciu zaproszenia. Rozdzielono aktywne zaproszenia i potwierdzanie dołączenia.
- Budowanie menu z tymczasowych liczb powodowało błąd łączenia wartości z tekstem. Przeliczanie używa teraz rzeczywistej listy opcji. Powtórzono testy cykli i grup.
- Po przejściu z próby mikrofonu do rozmowy mógł pozostać mylący opis. Dodano sprawdzenie przełączenia. Osobny test wymusza wygaśnięcie punktu wznowienia w otwartym menu.
- Poprawiono zasłoniętą sylwetkę oraz łączenie elementów dekoracji. Komunikat weryfikatora diagnostyki pobiera teraz faktyczny numer profilu.

## Jak powtórzyć główne testy bez kont

Linux z Godot 4.8 w PATH, Pythonem 3.11+ i g++ obsługującym C++17. Z katalogu głównego repozytorium wykonaj poniższe polecenia. Testy tworzą tymczasowe kopie gry.

```bash
python3 tests/quest/check.py -v &&
bash tools/quest_lab.sh safety first_install harbor_xr languages night_wire games22 port22 &&
bash tools/quest_packs.sh
```

Nie przeprowadzono fizycznej próby na Quest 3 ani 3S, wielogodzinnej sesji w czasie rzeczywistym, rejestracji użytkownika w usługach, sprawdzenia zewnętrznej listy dostępu ani transmisji głosu w EOS. [Kolejność prób i warunki zatrzymania](QUEST_BETA_24_PL.md) prowadzą od kontroli lokalnej do testu grupowego.
