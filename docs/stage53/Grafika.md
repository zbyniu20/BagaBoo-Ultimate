# BagaBoo Ultimate · etap graficzny 53

27 grudnia 2026 • gałąź lokalna `feature/ultimate-53-art-direction` • podstawa `abd44f9` (Deep Signal 52)

Etap 53 jest zmianą projektu Godot. Numer kompilacji pozostał bez zmian. Nie wykonano eksportu Android, podpisu, publikacji, uruchomienia GitHub Actions ani scalenia do main. Koszt dodatkowy 0 €. Wszystkie nowe modele powstały z geometrii i materiałów projektu. Nie przenoszono zasobów z Next.

## Co obejmuje zmiana

| Obszar | Zmiana widoczna dla gracza |
|---|---|
| Stacja 59 | Hala z żebrowanym sklepieniem, łuki, zegar wskazujący 23:59, mosiężne detale i siedem różnych urządzeń. Podświetlenie reaguje na podejście do jednego stanowiska. |
| Samouczek i dłonie | Proporce, podparcie dzwonu, oznaczenia pomostu i nitowane mankiety. Pierwotne punkty chwytu i indeksy palców pozostały na miejscu. |
| 35 tras kampanii | Sześć panoram regionalnych z kratownicami, drzewami, namiotami, kopułami, lożami i tarczami. Nowe detale podpór i ramion przeciwników. Zmiany wspólne dla regionu, bez projektowania od zera każdej trasy. |
| Deep Signal | Osiem rodzin scenografii dla 55 prób stanowiskowych. Osobne sylwetki chwytów, pulpitów i kulis. W Polowaniu jest siedem układów, trzy latarnie z obręczami, łuk wyjścia i nowy model przeciwnika. |
| Archipelag | Osiem typów obiektów na obrzeżach wysp. Promieniste ścieżki łączą stanowiska zamiast nakładać kwadratową siatkę na całą wyspę. |
| Undertow | Dziesięć motywów nad przejściami. Detale mieszczą się poza światłem otworów, według istniejącego grafu sal. |
| Port i wnętrza | Wiata serwisowa z dwustronnym emblematem, pasma odbić na wodzie, detale karoserii, przeszklenia loftów, zadaszenia i stragany targu. |
| Pozostałe tryby | Galerie aren, obrzeża torów rzutowych, szyldy nabrzeża i oprawa trzech epizodów. |
| Telefon i mapa na ręku | Strzałka gracza, romb celu, czytelniejsze zaznaczenie i kontrast znaczników. Zachowano reguły widoczności. |
| Model C | Nowy daleki wariant sylwetki z ośmioma częściami. Bliski model ma osobne oznaczenia powiek, źrenic i ust. Shader symuluje spojrzenie w stronę widza, mruganie i ruch ust na podstawie istniejącego stanu mowy. Brak danych z eye trackingu i analizy dźwięku. Wyciszenie, tryb ciszy i ukrycie w strefie osobistej wyłączają sygnalizację mówienia. |

## Kontrola kosztu

Daleki wariant Modelu C ma 496 trójkątów wobec 3888 w pośrednim i 10 681 w bliskim. Oznacza to spadek o 87,2% względem pośredniego modelu na pojedynczą daleką postać, bez akcesoriów. Zmiana następuje przy 7 i 15 m, powrót przy 12 i 5 m. Dla powiększonego gracza dystans jest skalowany jak dotychczas. Przejście nie dodaje kończyn ani danych sieciowych.

Poniższe wyniki pochodzą z ostatniego uruchomienia testu art53. Zliczano wyłącznie statyczne węzły MultiMesh bezpośrednio pod badanym korzeniem Works. Liczby nie obejmują całego kadru, napisów, efektów, osobnych węzłów ruchomych, dodatkowych wysp ani drugiego oka. Wyniki zależą od losowania sceny. To pomiar złożoności geometrii, bez pomiarów FPS.

| Próbka | Grupy statyczne | Maks. elementów | Maks. trójkątów |
|---|---:|---:|---:|
| Stacja | 8 | 1520 | 26 012 |
| Stanowiska prób | 5–7 | 1804 | 23 824 |
| Polowanie | 6–7 | 1505 | 26 748 |
| Jedna wyspa | 6 | 1227 | 31 504 |
| Kampania | 6–8 | 1830 | 32 852 |
| Areny, nabrzeże, epizody i rzuty | 3–7 | 793 | 14 164 |
| Undertow | 4–5 | 1144 | 14 368 |

Grupowanie stacji po przebudowie zmniejszyło liczbę statycznych grup z 12 do 8. Nowe detale zwiększają ilość geometrii. Ścieranie krawędzi wykorzystuje istniejącą teksturę. Woda nie wymaga dodatkowej kamery. Nie dodano świateł dynamicznych do dekoracji.

## Wyniki i ograniczenia

- Godot 4.8, tryb headless, OpenXR wyłączony. Ostatni pełny przebieg obejmował 64 z 64 zestawów z wynikiem pozytywnym. Wykaz zawiera plik testy.txt. Art53 1182/1182, Gorilla 1522/1522, Deep52 1127/1127, Journey 98/98. Undertow 100 przebiegów na lokację w 10 lokacjach. Testy ruchu symulują krok czasu i nie mierzą częstotliwości wyświetlania.
- Wcześniejszy Journey zatrzymał się na trasie 21 przy symulowanym kroku 1/72 s i ziarnie 2090345905. To samo zachowanie odtworzono w 52 i 53 po przejściu przez punkt 12, przed punktem 13. Test samymi dłońmi zatrzymał się w pobliżu (14.83, 0, −24.36). Próba z dołączeniem sterowania gałką zaliczyła trasę. Pozostałe pełne przebiegi Journey przeszły także przy 1/90 s. Przyczyna w sterowaniu dłońmi pozostaje do wyjaśnienia. Nie zmieniano fizyki ani kryteriów Journey.
- Dodatkowy test Mesa OpenGL ES 3.2 skompilował i połączył kod czterech shaderów w pomocniczych opakowaniach GLSL. Nie sprawdza to translacji Godot na sterowniku Questa. Nie wykonano testu na fizycznych goglach, głosowego z drugą osobą ani pomiarów wydajności VR.
- Galeria jest rekonstrukcją układów scen z pozycji i geometrii wyeksportowanych z Godot do Blendera. Zastępcze materiały, światło i tło różnią się od silnika gry, szczególnie w zakresie mgły, ciemności, emisji i odbić. Tekst i HUD są pominięte. Wiata jest pokazana osobno. Sprawdzono poprawność 26 obrazów JPEG i obsługę 36 zmian kontrolek w teście skryptowym. Pełnego widoku galerii w przeglądarce nie zweryfikowano.

## Co sprawdzić w goglach przy kolejnym zamówionym wydaniu

1. W stacji przejść między wszystkimi stanowiskami. Sprawdzić tablice w różnych językach, ruch wskazówki i komfort w trybie łagodnym.
2. Obejrzeć uchwyty w archiwum, teatrze i porcie z wysokości gracza siedzącego i stojącego. Sprawdzić kontrast, migotanie cienkich krawędzi i oba obrazy stereo.
3. Na trasie 21 odtworzyć podane ziarno i sprawdzić wyjście z sali samymi rękami. Nie uznawać tej ścieżki za naprawioną w ramach zmian grafiki.
4. Sprawdzić lustro, zmianę stroju, mowę, wyciszenie i widoczność oczu oraz przejścia LOD w tłumie. Porównać obciążenie CPU i GPU przy widocznych 29 pozostałych postaciach, przy przejściu między wyspami i na zalanym nabrzeżu.
5. Przy celu 72 Hz budżet całej klatki wynosi około 13,89 ms. Sprawdzić rozkład czasu klatki po rozgrzaniu gogli. Bez pomiaru sprzętowego nie ma podstaw do deklaracji stabilnych 72 FPS ani przewagi wizualnej nad Next.
