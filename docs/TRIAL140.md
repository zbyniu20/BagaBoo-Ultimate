# BagaBoo Ultimate • Próba V • 136–140

**Decyzja**. Wersja źródłowa do dalszych prób na komputerze. Pełny odbiór planu pozostaje otwarty. Brak danych do stwierdzenia przewagi nad Next w ośmiu kategoriach. Bez niezależnych uczestników i pomiaru na goglach.

| Wydanie | Stan źródeł | Raport |
|---|---|---|
| I • 116–120 | [e566868](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/e5668682513eaea81dd51f97a7e98786f5b5b6b5) | [Sygnał, Dzwonnica i pomiar logiki](TRIAL120.md) |
| II • 121–125 | [5f8fea7](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/5f8fea7c5abc1fb8d24d0c1efdb786b991fe3236) | [Sześć światów i audyt par](TRIAL125.md) |
| III • 126–130 | [d1ff148](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/d1ff148b9f1f8c91efb9376cf46511f0dae4d510) | [Łowcy i połączenie LAN](TRIAL130.md) |
| IV • 131–135 | [12cf53b](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/12cf53b1101b915d63c3ae1fd79fd1846a752c49) | [Port po zmroku](TRIAL135.md) |
| V • 136–140 | Rewizja z tym raportem | [Kontrole, obrazy, film i odtwarzanie testów](trials140/field-notes.md) • [10 kategorii](trials140/comparison140.md) |

Praca na feature/ultimate-116-140 od stanu 115. Pięć kolejnych rewizji, brak zmian w głównej gałęzi, brak Actions, APK, zewnętrznych usług gry i wydatków. Nie zmieniano identyfikatorów dystrybucji. Bez prób obciążeniowych 113. Kod Next pozostał bez zmian.

## 136 • Model C

Zachowana górna część sylwetki. Dwanaście profili chwytu opisuje średnicę i ułożenie palców, m.in. dla liny, maski i kierownicy. W grze wybór zależy od kontekstu. Pulpit korzysta także z korekty wizualnej do 34 mm, ograniczenia kontaktu od tyłu i utraty śledzenia. Kontroler i obserwowane stawy mają pierwszeństwo. Podparcie przedramienia przy bransolecie nie zmienia ruchu gracza.

W 576 symulacjach dłoni (12 × 2 wysokości × 3 zasięgi × 2 strony × 4 częstotliwości) po utracie śledzenia maksymalna różnica położenia łokcia między klatkami spadła z 206,16 do 39,17 mm. P95 maksymalnej zmiany na przebieg spadło z 186,31 do 39,17 mm. Dodano limit prędkości powrotu wyliczanego łokcia 2,35 m/s i test regresji. Końcowy błąd sztucznego celu przy przesunięciu 26 mm wyniósł 0 mm po ustaleniu pozycji. To sprawdzenie modelu punktowego. Nie dowodzi fizycznej dokładności na Quest ani styku siatek na wszystkich obiektach.

## 137 • Obraz i ruch

Przy przejściu 25 przeciwnik czekał na pierwszy krok szlaku w początku układu współrzędnych. Zasłaniał pulpit i gracza. Model pozostaje ukryty do rozpoczęcia ruchu na szlaku. Zlikwidowano podwójny tekst na pulpicie oraz wyświetlenie brył przed wyborem strony. Po poprawce ponownie wyrenderowano 12 par i 6 sekwencji. W układzie poniżej z lewej 115, z prawej wariant Sygnału w 140. To porównanie zmian w Ultimate, bez głosowania graczy.

![Trasy 15, 20, 25](trials140/stills-1.jpg)

[Film • 12 sekund](trials140/motion.mp4) · [Pozostałe obrazy i warunki](trials140/field-notes.md)

## 138 • Nightwire

Ostatnia strona ekranu głównego zawiera dostępne skróty. Wznowienie kontynuuje aktywną misję, odszukuje rozpoczętą dzielnicę lub proponuje zapisany pulpit. Przy kilku otwartych pulpitach pierwszeństwo ma najniższy dostępny numer. Wybór właściwej strony wczytuje punkt operacji. Po ukończeniu pulpitu skrót pozwala zagrać ponownie. Pokaz gestu działa przed wyborem strony. Nazwa zablokowanego miasta jest ukryta w menu misji.

Dodano 42 zestawy tłumaczeń w sześciu językach poza EN i PL. Pełna lokalizacja całej gry wymaga dalszej kontroli, zwłaszcza opisów pulpitu. W próbie 30 ekranów × 8 języków × 2 rozmiary wykryto sześć przekroczeń szerokości (trzy napisy w dwóch ustawieniach). Skrócono niemiecki, hiszpański i włoski. Po powtórce 0 przekroczeń w 9536 pozycjach Solo i 9616 itch. Minimalny kontrast badanych par kolorów 8,23:1. Duży rozmiar dotyczy podpisów. Układ telefonu jest stały. Sprawdzono szerokość tekstu, wymiary, trafienie w środek kafli oraz paletę. To nie jest kontrola wszystkich pikseli i warunków oświetlenia.

## 139 • Regresja i zapis

Na każdym profilu przeszło 89 zestawów podstawowych, 17 dodatkowych i osobny layout140. [Solo](trials140/solo140.txt) · [itch](trials140/itch140.txt). Po ostatnim skróceniu trzech etykiet powtórzono właściwe testy językowe i układu. Porównano wszystkie pliki skryptów obu testowanych projektów z gałęzią. Test LAN wyłącznie w itch ponownie dał 7/7. Sterowanie z jednej osi i przycisku sprawdzono na 35 pulpitach w obu kierunkach, 412/412 łącznie z kontrolą widoczności. Zestawy stanowią odrębne procesy, ich liczby nie sumują się do liczby graczy lub nowych funkcji.

- Każdy profil przeszedł 1000 zapisów z odczytem, 20 kontrolowanych stanów plików po awarii oraz 3 rzeczywiste przerwania procesu podczas zapisu. Sprawdzono odczyt migrowanych danych z 101 i 115, po 8/8 asercji. Brak utraty sprawdzanych sald i podwójnej wypłaty w tych przypadkach.
- [500 powrotów do stacji](trials140/memory140.csv) na każdym profilu. Po cyklach 20 i 500 liczba węzłów wynosiła odpowiednio 236 i 236 w Solo oraz 240 i 240 w itch. Różnice statycznej pamięci Godota wyniosły +400 B i −1552 B. W teście nie widać stałego przyrostu.
- Próba pod obciążeniem równoległych procesów wykazała wzrost median P95 na pierwszym szlaku, w pojeździe i na ulicy. [Pierwsza seria](trials140/load140.csv) pozostaje w dokumentacji. W celu oddzielenia wpływu obciążenia wykonano także serię bez równoległej regresji.

## Pomiar po regresji

Godot 4.8, GL Compatibility, llvmpipe 640 × 360, V-Sync wyłączony, pięć par ze zmianą kolejności. Dla każdej sceny 45 klatek rozgrzewki, 150 klatek obrazu przy stałej kamerze i osobno 1000 kroków logiki po 200 próbnych. Liczby w nawiasach podają minimum i maksimum P95 z pięciu przebiegów. Dodatnia zmiana czasu oznacza wolniejszą klatkę.

| Scena | 115 P95 ms | 140 P95 ms | Zmiana | P95 logiki 115 → 140 w µs |
|---|---|---|---|---|
|Stacja|48,56 (41,36–54,75)|41,68 (37,82–56,28)|-14,2%|131 → 85|
|Trasa 01|37,88 (32,14–86,42)|39,31 (32,40–55,96)|3,8%|444 → 479|
|Peron|21,99 (18,15–31,03)|28,37 (17,96–36,19)|29,0%|6766 → 112|
|Pojazd|34,56 (30,71–42,64)|39,15 (34,57–53,44)|13,3%|612 → 746|
|Ulica|33,77 (25,73–41,77)|29,62 (26,16–38,24)|-12,3%|687 → 728|

Pierwsza klatka stacji od początku tworzenia sceny w ms, 115 → 140. 680,73 (554,40–892,63) → 855,12 (578,26–1063,26).

Obsługa pierwszego V od początku tworzenia sceny w ms, 115 → 140. 697,59 (560,63–900,66) → 861,56 (583,76–1096,40).

[Wszystkie próbki zbiorcze](trials140/perf140.csv). V wstrzyknięto po pierwszej klatce. W każdej próbie otworzył się ekran główny. Zegar nie obejmuje startu procesu i pobierania projektu. W obu wersjach sterownik nie obsługiwał zmiany V-Sync i silnik zgłosił brak pamięci podręcznej shaderów. Nie wystąpił błąd skryptu. Liczby wywołań rysowania i prymitywów w odpowiadających scenach były takie same. Pomiar nie obejmuje aktywnego pościgu, w jego miejscu oceniono peron.

**Cel maksymalnie +5% nie został potwierdzony.** Licząc zmianę median z pięciu przebiegów, P95 obrazu na peronie wzrosło o 29,0%, w pojeździe o 13,3%, czas do obsługi V o 23,5%. Dla porównania, licząc najpierw procent zmiany w każdej sąsiedniej parze i biorąc medianę tych pięciu zmian, wyniki wynoszą +12,3%, 0,0% oraz +4,1%. Te dwie metody reagują inaczej na zmienne obciążenie i nie należy mieszać ich w jednym rankingu.

Kontrola przyczyny. We wszystkich pięciu parach logika peronu przyspieszyła, redukcja P95 wyniosła 96,7–98,8%. To odrębny pomiar od obrazu. Podczas rejestrowania klatek automatyczne kroki fizyki były wyłączone. Sprawdzono także kontrolne obrazy z pierwszej serii. We wszystkich pięciu scenach średnia bezwzględna różnica pikseli między odpowiadającymi kadrami wyniosła zero. Liczba wywołań rysowania i trójkątów nie wzrosła. Źródło skoków czasu renderowania pozostaje nierozstrzygnięte. Nie można obiecać poprawy FPS ani przypisać całej różnicy komputerowi.

## 140 • Granice wykonania

**Status częściowy**. Wszystkie pięć rewizji ma działające zmiany i testy PC. Nadal otwarte są poniższe punkty.

1. Pulpity są opcjonalną warstwą 36 tras. Część scenariuszy jest symboliczna, osiem śladów nadal pasuje do innej trasy. Test nawigacji zna położenie celu. Nie potwierdzono 36 pełnych, odmiennych rozwiązań przez gracza widzącego jedynie ekran.
2. Sześć bodźców łowców korzysta ze wspólnych reakcji. W porcie pozostają uproszczenia promu, zadań mieszkańców, własności i fizycznej eskorty. Brakuje dwuosobowego odbioru napadów. Dwie instancje LAN dotyczą pociągu.
3. Brak pełnego odbioru zasięgu, geometrii dłoni, odsłuchu i kontrastu w goglach. Pozostaje ryzyko wydajności, kompletność języków oraz niezależny test A/B z pełną kopią Next. [Ocena dziesięciu kategorii i kolejne priorytety](trials140/comparison140.md).

Wyniki dotyczą wyłącznie warunków powyższych prób. Nie uruchamiano publikacji sklepowej.
