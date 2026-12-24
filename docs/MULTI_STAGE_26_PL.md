# BagaBoo Ultimate 26.0–26.2 • raport przed instalacją

**24 grudnia 2026 • kod kandydata 26.2.0-rc.1 • Quest Online, proponowany versionCode 121**

Na komputerze sprawdzono fizykę, symulację aren, lokalne sesje i procedurę kontroli przed kompilacją. **Podpisany APK i gra głosowa przez internet pozostają do sprawdzenia.** Testów na urządzeniu nie wykonano.

| Punkt odniesienia | Kod |
|---|---|
| Baza 24 | [c3acd14](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/c3acd14c6d7941b14f84e0469b78829476b46e86) |
| Wersja 25 | [c86947f](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/c86947fe6a06814a53613ed81ff681b029d097e5) i [raport](MULTI_STAGE_25_PL.md) |
| Wersja 26 | [Kod sprawdzony przed publikacją](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/be25c98e176e5f45f2a92916d0c8d0ccdb8e386e) |
| Przygotowanie | [Chromebook i pierwszy test](QUEST_BETA_26_PL.md) · [Prywatność EN i PL](PRIVACY_26_DRAFT.md) |

Praca na gałęzi `feature/ultimate-25-26-beta`. Bez scalania, uruchamiania GitHub Actions, płatnych zasobów, zmian na serwerze i w panelach dostawców. Koszt tych prac 0 €. Do repozytorium nie dodano kluczy, prywatnego SDK, konfiguracji właściciela ani nowych zrzutów obrazu. Raport 25 opublikowano w wersji tekstowej.

## 26.0 • sterowanie

- Ruch wykorzystuje kontakt wirtualnej dłoni z podłożem i zarejestrowanymi powierzchniami. Przesunięcie jej do tyłu napędza postać, szybkie odepchnięcie w dół daje skok. Puszczenie zachowuje część prędkości. Można odbijać się od ścian i nabierać wysokości kolejnymi ruchami. Na arenach szybki ruch wzdłuż przyczepnej ściany krótko ogranicza opadanie.
- W arenach brązowy pas oznacza drewno, szary stal, jasnoniebieski lód, turkusowy mokrą nawierzchnię. W tej kolejności współczynniki przenoszenia ruchu stycznego wynoszą 1,00 / 0,83 / 0,24 / 0,55. Lód daje najmniejszą przyczepność i najdłuższy poślizg. Lewa gałka pozostaje pomocą, prawa umożliwia obrót skokowy.
- Osobne oszacowanie długości ramion przy wyciągnięciu rąk, praca barków i łokci, pochylenie tułowia, wygładzanie stóp, odzyskiwanie pozy i niezależne zginanie palca wskazującego spustem. Przy dostępnych danych XRBodyTracker model uwzględnia rzeczywiste pozycje stawów. Bez dostawcy szkieletu gra wylicza pozę z głowy i kontrolerów. Obsługa całego szkieletu w konkretnym środowisku Quest wymaga weryfikacji.
- W arenach pozycja głowy i linia od głowy do dłoni są sprawdzane względem ścian i bramy. Dekoracje i cienkie podesty nie mają pełnej bryły kolizyjnej. Zastosowano własną mechanikę ruchu. Podobieństwo odczuć do Gorilla Tag wymaga porównania w goglach.

## 26.1 • gra w grupie

W prywatnym profilu online wszyscy uczestnicy zajmują tę samą przestrzeń. Pozycje są przesyłane kanałem ruchu. Gospodarz rozstrzyga wynik i rozsyła stan areny. Klienci wysyłają własną pozycję, więc to rozwiązanie do zaufanej grupy. Pozostawiono starsze zadania radiowe, Port i oddzielny wariant laboratoryjny. Nowe areny obsługują 2–6 osób.

Wybierzcie **Crew & voice** i dołączcie do prywatnego pokoju. Po pozycji **Save local report** gospodarz wybiera tryb, trasę i trudność. Wszyscy zatwierdzają nazwę trybu, gospodarz wybiera Start z jego nazwą. Zmiana parametrów zeruje głosy. B lub Y kończy wyprawę dla całej grupy. Głos domyślnie wyłączony, po włączeniu rozmowy i nadawania używa lewego chwytu.

Radar ma długie przegrody, Foundry poprzeczne korytarze, Prism filary. Ziarno rundy zmienia rozmieszczenie przeszkód lub stronę celów. Są boczne tunele, dwie górne trasy, winda i cyklicznie opadający podest. Na trasie samochodowej usunięto część przeszkód. Warianty trudności zmieniają limit, zachowanie przeciwników lub okno lawy. Trasy mają wspólną podstawę i podobne cele. Czas pierwszego przejścia 5–15 minut pozostaje założeniem do pomiaru z graczami.

| Tryb | Cel i obsługa |
|---|---|
| Free Roam | Ruch bez limitu czasu, ćwiczenie wskoków i gestów. |
| Hide & Seek | Losowy szukający czeka 15 s. Złapani obserwują do końca. |
| Infection | Złapana osoba również zaraża. Bliskość po przeciwnych stronach ściany nie wystarcza. |
| Escape Together | A przy I i II, potem przy szufladzie III na piętrze. Dwie osoby trzymają A przy ×2 przez 2 s. Wszyscy przechodzą przez bramę. A przy schwytanym graczu go uwalnia. |
| Floor is Lava | Przetrwaj 120 s. W czasie zagrożenia utrzymuj się ponad powierzchnią lawy. |
| Monster Hunt | Uruchom I i II, potem używaj A przy przeciwnikach. Cel to sześć trafień. |
| Rescue | Uwolnij oznaczone osoby przyciskiem A, uruchom I, II i ×2, wyprowadź grupę. |
| Scary GTA | Wymaga osobistego odblokowania Portu przez każdego. A uruchamia samochód lub pozwala wysiąść po zatrzymaniu poza aktywnym punktem. Lewa gałka steruje. Jedź między I i II, przy celu użyj A. Grupa wykonuje sześć dostaw, patrol odbiera postęp. |

Przeciwnicy reagują na widoczność i znacznik hałasu wywołany szybkim ruchem lub aktywnym nadawaniem. Krótko pamiętają miejsce, rozchodzą się podczas przeszukiwania, przecinają trasę do wyjścia, czekają lub wycofują się. Efekt nawiedzenia zmienia sylwetkę. Zachowanie jest regułowe. Podczas testów sprawdźcie utknięcia przy narożnikach i czytelność zasadzki. Brak analizy treści rozmów. Gesty uniesienia rąk mają znacznik nad awatarem.

## 26.2 • wydajność i kontrola wydania

Budowniczy łączy nieruchome elementy w MultiMesh. Przy powtarzających się długich klatkach redukuje nieobowiązkowe detale, potem zasięg rysowania części rekwizytów. Po poprawie płynności przywraca je stopniowo. Punkty odniesienia to 90 lub 72 Hz w zależności od wykrytego odświeżania. Gra nie wymusza zmiany częstotliwości. Nie potwierdzono wydajności GPU, obciążenia cieplnego ani czasu pracy baterii.

Menu **Save local report** tworzy lokalnie `beta26.json`. Pole arena zawiera kolejno numery trybu, mapy i trudności liczone od zera, maksymalny stopień redukcji detali i cel odświeżania. Nie wysyła raportu. Oddzielono identyfikatory pokoi i transportu od wydania 24. Wszyscy testerzy powinni mieć tę samą kompilację. Profil offline pozostaje 111, diagnostyczny 119.

## Wyniki i granice testów

| Próba | Wynik |
|---|---|
| Godot 4.8, standardowy projekt, źródła | 40 zestawów regresji oraz Motion and body 74/74. Między innymi Journey 98/98, Routes & profile 11 971/11 971 i obsługa Touch 12/12. Po kolejnych poprawkach powtórzono testy ruchu, trasy, pierwszego uruchomienia, wejścia i powiązań przycisków. |
| Field26 | 576 855/576 855 sprawdzeń, w tym 24 kombinacje układu i trybu. Większość licznika stanowią powtarzane kontrole pakietów. Scenariusze podstawiają pozycje przy celach, nie mierzą czasu ręcznego przejścia. |
| Długotrwała wymiana stanu | 57 600 cykli po 125 ms dla sześciu instancji logiki. Dwie godziny czasu symulowanego w jednym procesie, bez renderowania w goglach. |
| Oddzielne procesy Godota i lokalne UDP | 2, 3, 4, 5 i 6 graczy. Wszyscy weszli, widzieli grupę, odebrali ruch gospodarza i wrócili po żądaniu gościa. Osobny test symulowanej odmowy przy pełnym pokoju. |
| Starsza kampania grupowa | Pięciu klientów ukończyło cztery zadania i wróciło z Portu. Shift24 157 177/157 177, Recovery24 32/32. |
| Kontrole przed kompilacją | 8 testów konfiguracji i 4 testy procedury Chromebooka zaliczone. `check voice` odczytał 121 i zgłosił 34 lokalne blokady. |

Podczas prac usunięto błędy parsowania skryptów, reset pozy na każdej klatce areny, rozbieżność wysokości po kalibracji, wymuszone rozsuwanie bliskich awatarów, przechodzenie przez cienkie ściany i konflikt między wysiadaniem a dostawą. Podgląd w Godocie na komputerze wykorzystano do poprawy widoczności bramy i celów.

Do powtórzenia testów lokalnych służą poniższe polecenia. Pełny skrypt laboratoryjny zawiera również starsze scenariusze. Tabela obejmuje tylko próby faktycznie przeprowadzone podczas tych prac.

```bash
python3 tests/quest/check.py
python3 tests/quest/preflight24.py
bash tools/quest_lab.sh motion_body journey
```

**Przed przekazaniem testerom** trzeba skontrolować prywatne narzędzia Android i Meta/EOS, przegląd wdrożenia, wersję, klucz i podpis. Potem na dwóch goglach należy sprawdzić logowanie, zaproszenia, opóźnienie pozy, głos w obie strony, wyciszanie, odmowę mikrofonu, utratę śledzenia i ponowne dołączenie. Na końcu rozegrajcie rundę w 4–5 osób. Nie wykonano testu Meta/Epic w internecie ani instalacji. Wykaz braków tego środowiska nie przesądza o stanie Chromebooka właściciela.
