# Pierwsze uruchomienie i pomoc po utknięciu

## Co zmienia się dla gracza

Przy pierwszym wejściu Dzwonnica pokazuje tylko następny ruch, jego kierunek i odległość. Po minięciu właściwego miejsca strzałka wskazuje powrót. Gdy gracz jest blisko celu, widzi odpowiedni chwyt. Sygnał do uderzenia zastępuje odliczanie. Trzymanie chwytu zbyt wcześnie powoduje prośbę o puszczenie. Usunąłem mylącą poradę „4 ×”. Echo wraca po czterech uderzeniach rytmu, lecz gracz naciska raz.

Po około ośmiu sekundach bez postępu w Dzwonnicy wraca wskazówka „Następny krok”. Przy zbliżeniu do celu lub zmianie zadania znika. Siedem lekcji na stacji rozróżnia przytrzymany przycisk i zbyt krótką próbę. Po pięciu sekundach ćwiczenie pokazuje, jak długo trzymać sterowanie. Opcja wyłączenia dodatkowych podpowiedzi pozostaje dostępna. Czas na trafienie, fizyka i wymagania ukończenia pozostają takie same.

## Jak odtworzyć

Po imporcie każdej z dwóch kopii projektu uruchomić z katalogu repozytorium `godot --headless --path "$PROJECT" --xr-mode off --script "$PWD/tests/arrival101.gd"`. Do zapisu obrazów na komputerze z działającym ekranem pominąć `--headless` i dopisać `-- "$OUTPUT/"`. Katalog obrazów musi istnieć.

`arrival101.gd` używa nowego lokalnego profilu, kamery komputerowej i dwóch symulowanych kontrolerów Touch. Podczas gry bot odczytuje widoczne etykiety, wysyła ustawienie drążka, położenie dłoni, chwyt, przyciski i spust. Celowo czeka, przedwcześnie ściska prawą dłoń, puszcza ją, trafia w rytm i przechodzi siedem ćwiczeń. Weryfikuje zapis dopiero po zakończeniu. Nie ustawia etapu, pozycji gracza, czasu echa ani odznak. Wariant angielski pracuje przy 72 Hz symulacji. Wariant polski przy 90 Hz zmienia język lewym przyciskiem X.

## Wyniki na PC

| Test | Podstawowy | itch.io |
| --- | --- | --- |
| `arrival101.gd` | 18/18 | 18/18 |
| `first_install.gd` | 78/78 | 78/78 |
| `guide65.gd` | 28/28 | 28/28 |
| `academy28.gd` | 1872/1872 | 1872/1872 |
| `languages.gd` | 23056/23056 | 23176/23176 |
| `motion101.gd` | 53/53 | 53/53 |

Obejrzałem obrazy z GL Compatibility na Mesa llvmpipe w 1280 × 720. Próba itch z zapisem trzech obrazów dała 21/21. Po obejrzeniu pierwszego ćwiczenia uprościłem powtarzaną wskazówkę czasu przytrzymania. Następnie ponowiłem `arrival101.gd` w obu wariantach bez renderowania, 18/18 w każdym.

Przed przebudową pomocy, po zmianach ruchu, `journey.gd` dał 98/98 w scenie podstawowej. Ten starszy test korzysta z wewnętrznych danych do sterowania i rozwiązania prób. Jego wynik potwierdza przejście ścieżek i zapis, ale nie dowodzi, że gracz odgadnie reguły wszystkich 35 tras.

**WYMAGA GOGLI.** Sprawdzić komfortową wysokość i czytelność napisów, widoczność stroików dla osoby siedzącej, opóźnienie rozpoznawania prawdziwych dłoni, wibracje przy sygnale i wznowienie po zdjęciu gogli. Do oceny zrozumiałości instrukcji oraz frajdy potrzebny jest test z nowymi graczami.
