# Next — niezależna próba odniesienia

**28 grudnia 2026. Gra wystartowała na komputerze.** Uruchomiono odizolowaną kopię źródeł `feature/bagaboo-next-itch-edition` z `53b2508` bez plików OGG. Użyto Godot 4.8, a projekt odniesienia powstawał w 4.7.2. Tryb bez obrazu, oddzielne katalogi użytkownika, brak dostępu do kont graczy. Bez zmian źródeł Next i bez wysyłania czegokolwiek na jego serwery. Nie dołączam prywatnych plików ani surowych dzienników.

## Co odtworzyłem

| Próba | Wynik i ograniczenie |
|---|---|
| Start bez przełącznika testowego | `godot --headless --fixed-fps 90 --quit-after 450` zakończył się kodem 0. OpenXR niedostępny, brak muzyki i dzwonka. Przebieg nie sprawdza widoczności pierwszej klatki. |
| Pierwsza seria `n-*.log` | `save` 164/164. `input`, `pauza`, `reach` i `cat` miały błędy odczytu terenu. `odkrywca` wymaga argumentu `lv`. Pierwszych prób z błędami nie zaliczam. |
| Odtworzenie zasobów | `n2-vbake.log` potwierdza przygotowanie terenu przez 40,723 s. To czas narzędzia. `n2-cat.log` potwierdza 36 poziomów i 17 gier, z siedmioma brakującymi dźwiękami. Bez lokalnych scen miejsc test Doliny zgłosił 27 niedostępnych interakcji na 232. Po `test=vbake pl=1` przygotowano 40 miejsc w kopii. Powtórka `reach w=dolina` dała 0/232 niedostępnych. Pozostały komunikaty o zwolnionym obiekcie w funkcji anonimowej i zasobach przy zamykaniu. |
| Sterowanie i wznowienie | `move` 14/14, w tym 6 minut symulowanego ruchu, chwyt mimo krótkiej utraty śledzenia i testy przy 60–120 Hz. `input` 40, `pauza` 176 w 15 miejscach. `save` ponownie 164/164. `mic` sprawdził odmowę, wyjście z pokoju i opóźnione pakiety bez uwag. To symulacja mikrofonu. |
| Przejścia | `odkrywca lv=port1` ukończył etap w 91 s czasu gry, po 3 upadkach. `play lv=port1,sady4,zegar3 niedb=1 z=3` przeszedł 3/3. `reach` dla tej trójki uzyskał 40/40. `ergo` sprawdził 9 interakcji w porcie i 358 w bazie. `div` wykazał 36 zasad, maksymalne podobieństwo według miary testu 0,50. `lang` sprawdził 2350 przycisków, lecz przy zamykaniu zgłosił pozostawione zasoby. |

Próby uruchomiono przez `godot --headless --fixed-fps 90 -- test=NAZWA` z wymienionymi argumentami. Część scen wywołuje ładowanie nagrań także przy wyłączonym odsłuchu. Dodatni wynik asercji nie oznacza czystego dziennika. Próby nie potwierdzają przejścia całej gry.

## Pomiary CPU i błąd 84

W `test=cost n=30` jeden proces podstawiał pozy 29 postaci obok miejscowego gracza przez 400 mierzonych kroków. W bazie mediana, 99. percentyl i maksimum kroku logiki wyniosły **1,11 / 1,52 / 1,66 ms**, w mieście **2,00 / 3,62 / 4,38 ms**. W mieście brakowało dźwięku. W `test=load` czas wywołania wejścia do miasta wyniósł 1984 ms, do bazy 548 ms, do Doliny 280 ms. Pomiar wykonano przed odtworzeniem kompletu scen miejsc. Inny silnik, niepełne zasoby, obciążenie komputera i brak renderowania wykluczają porównanie tych liczb z wydaniem mobilnym. Nie mierzono 30 połączeń ani GPU.

Według `docs/BUGFIX_LOG.md` Next, wpis 84, na Quest 3S działał dźwięk przy czarnym ekranie. Po wyłączeniu foweacji właściciel potwierdził uruchomienie wersji 31. Ustawienia w kopii nadal wyłączają foweację. Odpowiedzialność samego poziomu 3 pod mobilnym Vulkanem jest hipotezą. **WYMAGA GOGLI.** W Ultimate porównać zimny start, powrót z uśpienia, obraz w obu oczach i koszt CPU/GPU pod GL i mobilnym Vulkanem, z takim samym odświeżaniem oraz rozdzielczością. Zacząć z wyłączoną foweacją. Tego testu nie wolno zastąpić pomiarem logiki bez obrazu.
