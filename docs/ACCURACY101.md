# Dokładność ruchu gracza nr 30

Godot 4.8, wersja itch, jeden proces na Linuksie, 30 uczestników ENet przez 127.0.0.1. Dwie sceny gry obsługują gospodarza i obserwatora, 28 pieszych otrzymuje syntetyczne dane. Profil testowy ma odblokowane miasto. Uczestnicy głosują za wspólnym wejściem. Sygnał gracza 30 przechodzi przez gospodarza i trafia do sceny obserwatora. Test nie zmienia kodu gry.

Gracz nr 30 zaczyna przy północno-wschodniej granicy miasta, w punkcie (359,673 m, 0 m, −431,633 m). Odległość od obserwatora wynosi 561,85 m. Test kontroluje legalność pozycji pieszego, odległość najdalszego modelu i użycie siatki głowy z wariantu sylwetki. Po rozgrzewce mierzy 1,65 s postoju, 4,5 s chodu z prędkością 2,8 m/s z niezależnym ruchem obu dłoni i głowy, a potem 1 s postoju od 1,05 s po zatrzymaniu.

## Jak odczytać pomiar

- Dla każdej nowej odebranej próbki test porównuje pozycję zdekodowaną u obserwatora z oryginalną pozycją nadawcy przy danym numerze sekwencyjnym. Tak mierzy precyzję współrzędnych w pakiecie.
- Przy każdym wywołaniu obserwatora porównuje globalną pozycję węzła głowy i obu dłoni w scenie z bieżącym położeniem źródła. Ta różnica obejmuje czas między pakietami, interpolację oraz predykcję. Wynik w centymetrach jest odległością euklidesową.
- Wiek próbki to czas od wysłania najnowszego znanego pakietu do odczytu stanu modelu. Obejmuje także czas oczekiwania na następny pakiet. W pełnym pokoju kod wysyła pozycje co najmniej 125 ms po poprzednim nadaniu, czyli do 8 aktualizacji na sekundę.

## Pomiar bazowy przed korektą predykcji

33/33 kontrole, 506 pomiarów pozy, 59 odrębnych pakietów, w tym 36 podczas chodu. Najdłuższy odstęp między kolejnymi aktualizacjami w obrębie fazy wyniósł 140 ms. Podczas chodu mediana wieku próbki wyniosła 56 ms, P95 wyniósł 111 ms, maksimum 124 ms.

| Punkt | Maks. błąd pakietu | Postój | Chód P50 | Chód P95 | Chód maks. | Po zatrzymaniu |
|---|---:|---:|---:|---:|---:|---:|
| Pozycja bazowa | 1,20 cm | 0,99 cm | 16,26 cm | 21,19 cm | 30,45 cm | 0,90 cm |
| Głowa | 1,47 cm | 0,64 cm | 16,70 cm | 20,00 cm | 28,52 cm | 0,52 cm |
| Lewa dłoń | 1,47 cm | 1,47 cm | 18,72 cm | 23,32 cm | 31,90 cm | 1,29 cm |
| Prawa dłoń | 1,67 cm | 1,33 cm | 18,90 cm | 23,50 cm | 32,13 cm | 1,19 cm |

W poprzednim przejściu tego samego scenariusza kroczącym modelem P95 dla głowy wyniósł 19,24 cm, dla obu dłoni 21,10 i 21,13 cm. Wyniki zależą od rozkładu czasu obliczeń. Kryteria regresji obejmują maksymalnie 2,31 cm dla kwantyzacji, poniżej 3 cm po ustabilizowaniu modelu, progi szczegółowości, obecność wszystkich graczy, poprawność liczb i ciągłość odbioru. Błąd ruchu podajemy jako pomiar. Nie ustalono progu akceptacji dla rozgrywki.

## Porównanie algorytmu przed zmianą i po niej

W drugim pomiarze dodaliśmy oddzielne okno pierwszych 1,05 s od zatrzymania i nagły przeskok 15,4 → 12,5 m. Wersja wyjściowa przeszła wówczas przedwcześnie na model uproszczony. Po zmianie wszystkie 52 kontrole zaliczone. Próg statyczny 3 cm i próg kwantyzacji 2,31 cm pozostały bez zmian. Poniżej P95 błędu w centymetrach, przed → po.

| Punkt | Chód | Pierwsze 1,05 s od zatrzymania | Ustabilizowany postój |
|---|---:|---:|---:|
| Pozycja bazowa | 21,13 → 10,76 | 9,74 → 0,99 | 0,79 → 0,99 |
| Głowa | 19,93 → 11,54 | 9,84 → 1,09 | 0,42 → 0,61 |
| Lewa dłoń | 22,72 → 15,14 | 9,55 → 5,27 | 1,19 → 1,37 |
| Prawa dłoń | 23,04 → 15,06 | 10,55 → 6,22 | 1,01 → 1,30 |

Dla odległych pieszych (od 8 m) kierunek wynika z różnicy dwóch pozycji, a prędkość z już dostępnych danych. Kompensacja wygładzania wynosi do 45 ms. Łączny horyzont ograniczono do 100 ms i 28 cm. Starsze próbki, pierwszy odczyt, duży skok, pojazd lub informacja o zatrzymaniu wyłączają przewidywanie. Ostatni centymetr przy zerowej prędkości domyka się do współrzędnej z pakietu. Częstotliwość nadawania i format danych pozostały takie same. Próby są niezależne, zatem faza nadejścia ostatniej próbki względem chwili zatrzymania może się różnić. Przed nadejściem informacji o zatrzymaniu klient nadal widzi ostatnią prędkość.

W oknie zatrzymania poprawa P95 jest widoczna we wszystkich punktach. Po ustabilizowaniu model trafia w zdekodowaną pozycję. Względem idealnej trajektorii pozostaje różnica wynikająca z rozdzielczości pakietu. W tej próbie było to o 1,8–2,9 mm więcej niż przy wcześniejszym zatrzymaniu interpolacji tuż przed końcowym punktem, przy niezmienionym maksymalnym błędzie spoczynkowym całego przebiegu (1,47 cm).

Wariant z horyzontem do 175 ms dał podczas chodu P95 3,55 cm głowy, ale aż 14,03 cm w pierwszej fazie zatrzymania. Ten wariant odrzucono.

## Progi szczegółowości

Przy oddalaniu piechur przechodzi na model uproszczony od 7 m, a na sylwetkę od 15 m. W drodze powrotnej granice wynoszą 12 i 5 m. Po rozgrzaniu w punkcie startowym test prowadzi pieszego przez kolejne odległości z prędkością 2,8 m/s. W każdym miejscu pozwala modelowi ustabilizować się przez 750 ms.

| Odległość w m | 4 | 6,5 | 7,3 | 14,5 | 15,4 | 12,5 | 11,7 | 5,5 | 4,5 |
|---|---|---|---|---|---|---|---|---|---|
| Odczyt | pełny | pełny | uproszczony | uproszczony | sylwetka | sylwetka | uproszczony | uproszczony | pełny |

Ten sam węzeł postaci przetrwał wszystkie przejścia. W osobnej próbie diagnostycznej natychmiastowy skok z 15,4 do 12,5 m wywołał przedwczesne przejście na model uproszczony. Predykcja może na krótko przekroczyć próg 12 m. Przy dojściu pieszo tej anomalii nie było. Wersja po korekcie zalicza też próbę skokową.

## Odtworzenie

Przygotuj wersję itch jak w `docs/MIDNIGHT101.md`. Poniższe polecenie ogranicza częstotliwość symulacji na komputerze.

```bash
godot --headless --path "$STAGE/game" --xr-mode off --max-fps 72 --script "$PWD/tests/accuracy101.gd"
```

WYMAGA GOGLI. Pomiar dotyczy węzłów sceny, bez renderowania obrazu, oceny przesłonięcia przez budynki, śledzenia sprzętowego, WAN i rozgrzania urządzenia. Limit 72 nie jest potwierdzeniem wydajności Quest 3S. Do oceny rozgrywki z bliska potrzeba osobnego pomiaru interakcji. Sama dokładność pakietu nie opisuje błędu widocznej pozy w ruchu.
