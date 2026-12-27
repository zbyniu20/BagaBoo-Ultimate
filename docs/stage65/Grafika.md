# BagaBoo Ultimate · 65 · Nocne miasto

27 grudnia 2026 · źródła etapu 64 z lokalnej rewizji 37ec708 · Godot 4.8 · 0 €

## W grze

W Scary GTA pojawiło się 16 witryn, nocne okna, balkony, markizy, podwieszane lampy, dachy, spersonalizowany zegar i pasażerowie kolejki. Oświetlenie mokrej nawierzchni i wody jest stylizowane. Używa tekstur i shaderów bez dodatkowej kamery odbić. Zmieniłem niebo, mosty i światła w sześciu światach, cieniowanie futra i oczu. Zachowałem reguły jazdy, granice mapy i fizykę. Osiem nowych nadwozi używa wspólnych siatek, każde ma jedną powierzchnię i co najwyżej 2118 trójkątów. Wskaźnik prędkości i kierownica reagują na jazdę. Cztery specjalne pojazdy zachowują własne modele. Narzędzia do odtwarzania grafiki to tools/districts65.py, tools/motorworks65.py i tools/dusk65.gd. Gotowe zasoby są dołączone. Informacja o znakach DejaVu Sans Bold jest w DejaVu.txt.

Podpowiedzi o sterowaniu i zwykłe wskazówki nawigacyjne pojawiają się przy wejściu lub zmianie celu i zaczynają znikać po 5 s. Zanik trwa 0,65 s. Tryb łagodny pomija animację. Wstrzymanie i wznowienie gry ponownie pokazuje sterowanie. Na trasie przywołasz je spojrzeniem na uniesioną lewą dłoń przez 0,45 s lub klawiszem M. W mieście działa też otwarcie mapy nadgarstkowej. W Poradniku wybierz „Sterowanie • Zawsze”, aby przypiąć opisy przycisków. Przypomnienia po utknięciu mają osobny przełącznik. Zachowano priorytet alarmów, zadań na czas, samouczka, zaproszeń i błędów zapisu. Pomoc, która była stałym elementem nawigacji, zajmuje teraz mniej miejsca.

## Koszt renderowania

Sześć warstw zabudowy trafia do jednej grupy aktywnych elementów. W 81 położeniach w dziewięciu dzielnicach grupa miała 504–994 elementy zamiast 1350 z pustymi pozycjami. Zmiana kwartału aktualizuje tylko potrzebne witryny. Przy ścianach blisko gracza widać pełne dekoracje. W zewnętrznym pierścieniu zostaje sylwetka i światło. Przy częstym przekraczaniu 16 ms w XR gra tymczasowo usuwa zewnętrzny pierścień. Przywraca go po co najmniej 12 s stabilniejszej pracy. To reakcja na czas klatki silnika, nie pomiar czasu GPU. Budynki i kolizje są niezależne. W teście 81 pozycji szczyt samych ozdób zmalał z 26 688 w pierwszym prototypie do 9 312 trójkątów.

Godot 4.8, OpenGL Compatibility, Mesa llvmpipe, 1280 × 720, widok mono. Liczniki dotyczą pojedynczej wyrenderowanej klatki na ujęcie. Zestaw 14 kadrów miasta nie ma wag i nie modeluje czasu spędzonego w każdym miejscu. Trzy dalsze ujęcia dotyczą modelu i tras. Materiały, pamięć i wypełnienie ekranu także wpływają na płynność. Nowy atlas i niebo zajmują dodatkową pamięć. Test nie rozstrzyga wydajności na Quest 3S ani porównania z inną grą. Nie przeprowadzono sesji sprzętowej z 30 graczami.

| Kadr | Wywołania 64 | Wywołania 65 | Prymitywy 64 | Prymitywy 65 |
|---|---:|---:|---:|---:|
| high | 65 | 53 | 45698 | 35298 |
| car | 48 | 43 | 41414 | 32036 |
| ward0 | 16 | 13 | 29992 | 22768 |
| port | 31 | 24 | 35042 | 27470 |
| canal | 40 | 32 | 37898 | 37466 |
| driver | 76 | 72 | 40462 | 41426 |
| driving | 71 | 58 | 36912 | 31592 |
| tram | 38 | 27 | 35910 | 29490 |
| ward5 | 14 | 11 | 29576 | 21860 |
| motor8 | 47 | 42 | 40436 | 31370 |
| sunset | 20 | 18 | 38946 | 30834 |
| wharf | 35 | 28 | 35590 | 28290 |
| plaza | 26 | 24 | 38286 | 31290 |
| garage | 48 | 43 | 41414 | 32036 |
| copper | 38 | 39 | 42811 | 43129 |
| map14 | 114 | 115 | 39610 | 40024 |
| walk19 | 23 | 24 | 34438 | 34852 |

Wywołania rysowania dla 14 ujęć miasta łącznie spadły z 575 do 488 (15,1%).

Prymitywy dla 14 ujęć miasta łącznie spadły z 527576 do 433226 (17,9%).

W zbliżeniu na tablicę rozdzielczą liczba prymitywów wzrosła. Trzy kadry spoza miasta mają dodatkowe wywołanie i trochę więcej geometrii. W widoku jazdy zniknięcie dwóch podpowiedzi daje spadek z 58 do 50 wywołań.

## Weryfikacja

68 skryptów testowych przeszło na czystym imporcie etapu 65. Wykaz zawiera testy.txt. Dodatkowe uruchomienia z rendererem zakończyły się wynikami City65 7673/7673, Art64 2087/2087, Coast 23628/23628 i Guide65 28/28. W Art64 liczba kontroli zależy od widocznych instancji. Narzędzie tools/views64.gd zapisuje zrzuty bezpośrednio z silnika. Część scen pokazuje zewnętrzna kamera bez interfejsu. W galerii sprawdzono 44 obrazy, 17 porównań i zmianę widoku kokpitu w przeglądarce przy szerokości 390 i 1440 px. Bez eksportu APK, zmian w main i uruchamiania Actions.
