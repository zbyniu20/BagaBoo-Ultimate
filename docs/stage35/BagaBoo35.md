# BagaBoo Ultimate 35 · Rozdroża

24 grudnia 2026 · Scary GTA / Dead Tide · Godot 4.8 · osobna gałąź `feature/ultimate-35-crossroads`

Mapa nadal zajmuje **720 × 480 m**. Granice X wynoszą od −360 do 360 m, a Z od −432 do 48 m. Obszar dziewięciu dzielnic zajmuje 345 600 m².

![Most przypływu widziany z góry](Span6.jpg)

## Co zawiera gałąź

- [Etap 33 · Nocna zmiana](../stage33/BagaBoo33.md) obejmuje też poprawki po testach etapu 32. Dodaje dzielnice, dwustronne wejścia, zaplecza, zadania fabularne, kontrakty i wyposażenie.
- [Etap 34 · Życie miasta](../stage34/BagaBoo34.md) wprowadza reakcje przechodniów, świadków, pościgi, warsztaty, lokale z czynszem i wydarzenia uliczne.
- Etap 35 dodaje zakrzywione drogi, dwa wiadukty, dwa tunele, dwa kanały, dziewięć podziemi, dwa modele pojazdów i trzy napady w duecie.

Starsze raporty opisują stan w chwili zakończenia tamtych prac. Wszystkie trzy etapy są w historii jednej gałęzi od wersji 32 z rewizji `3914c542440d62295fa3203f0722d6c39c5c1145`. Instalując całość, pomiń opisane wcześniej łatki.

## Pierwszy przejazd

W odblokowanym mieście solo, w pojeździe bez ładunku i aktywnej misji, wybierz **B → Trasy specjalne**. Wybierz trasę, dojedź za wskazaniem GPS i zatrzymaj się w pierścieniu. Gra wybiera stronę startu na podstawie położenia na osi wschód–zachód. Chcąc pojechać w drugą stronę, wybierz trasę ponownie po przeciwnej stronie. W menu tras możesz ją przerwać. Gra przeniesie pojazd do bliższego końca rozpoczętego odcinka.

Na trasie gra prowadzi pojazd wzdłuż zakrętów. Gracz steruje gazem, hamulcem i pozycją w poprzek drogi. Kamera pozostaje w poziomie. Uderzenie w krawędź kosztuje 54% aktualnej prędkości. Zdobądź co najmniej cztery z pięciu bramek i dotrzyj do końca. Pierwsze zwycięstwo na każdej trasie daje 120 w walucie gry. Kierunek przeciwny nie ponawia wypłaty.

| Dzielnica | Trasa | Co robi gracz |
|---|---|---|
| Solniska | Wąż solny | Zmienia stronę na motocyklu w ciasnym slalomie. |
| Stocznia | Śluzy stoczni | Prowadzi łódź między bojami. Na drugiej i czwartej bramce trzyma hamulec A przez sekundę. |
| Targ Nocny | Aleja lampionów | Utrzymuje 12–23 km/h pod lampionami. |
| Spalarnia | Tunel pieców | Ściga się z czasem między podświetlonymi ścianami. |
| Cytadela | Wiadukt w chmurach | Naprzemiennie przejeżdża bramki przy 12–16 i 17–23 km/h. |
| Katedra Mgły | Tunel echa | Zapamiętuje położenie znikających bramek na motocyklu. |
| Zachodni Falochron | Most przypływu | Zwalnia gaz podczas mijania bramek i pilnuje limitu czasu. |
| Stary Port | Sprint portowy | Zmienia pas między wąskimi bramkami na czas. |
| Szklane Ogrody | Szklany kanał | Przeciwdziała zmiennemu prądowi bocznemu łodzi. |

W garażu dostępne są **Ryś 900** za 420 oraz **Motorówka Manta** za 690 w walucie gry. Na odcinkach wodnych i motocyklowych dostajesz odpowiedni pojazd zastępczy, jeśli go potrzebujesz. Wybór w garażu pozostaje zapisany. Dla uszkodzonych pojazdów i ustawienia spokojnej jazdy gra dostosowuje czas sprintu oraz pozwala osiągnąć wymagane przedziały prędkości.

![Śluzy stoczni z łodzi](Route1.jpg)
![Aleja lampionów](Route2.jpg)
![Tunel pieców](Route3.jpg)
![Tunel echa na motocyklu](Route5.jpg)
![Sprint portowy](Route7.jpg)

## Budynki i podziemia

Wybierz **B → Życie miasta → Wszystkie dzielnice**. Podejdź do właściwych drzwi pieszo, wejdź przyciskiem A i odszukaj windę po lewej. Zjedź do podziemia przyciskiem A. Wrócisz tą samą windą.

Każdy z dziewięciu lokali dzielnicowych prowadzi do innego pomieszczenia. Są tu kopalnia kryształów, suchy dok, herbaciarnia, kotłownia, serwerownia, krypta, dzwon nurkowy, archiwum i ogród zimowy. Idź za znacznikiem. W części pomieszczeń trzeba odczekać 1,5 s przy celu lub użyć A w czasie impulsu. Pierwsze ukończenie danego podziemia zapisuje wynik i daje 95.

![Kopalnia kryształów](Cellar0.jpg)
![Serwerownia](Cellar4.jpg)

## Napady z drugą osobą

W prywatnym duecie Quest obie osoby muszą mieć odblokowane miasto i wspólnie wejść do portu. Wybierzcie **B → Ekipa i głos** oraz ten sam napad. Odczekajcie na synchronizację. Każdy gracz otrzymuje własne polecenie i złoty znacznik. Turkusowy znacznik wskazuje cel partnera. Do auta wraca się przez **B → Wsiądź** obok miejsca zaparkowania.

| Napad | Pierwszy etap | Drugi etap | Finał |
|---|---|---|---|
| Lustrzany skarbiec | Odcięcie zasilania i otwarcie skarbca | Przejęcie walizki i obserwacja | Zaparkowanie obu aut w wyznaczonych miejscach |
| Ostatni prom | Zaparkowanie i odbiór walizki | Przejazd przez sygnał i parkowanie partnera | Odbiór walizki pod osłoną drugiego auta |
| Czarny sygnał | Obserwacja i odcięcie zasilania | Otwarcie sejfu i obserwacja | Dwa przejazdy przy 8–22 km/h |

Sesja trwa maksymalnie pięć minut. Gesty wymagają A, a przejazd i postój gra ocenia z pozycji oraz prędkości. Oboje potwierdzają warunki przez 0,75 s z oknem 3,5 s dla przejazdu. Pauza, brak świeżej pozycji i rozbieżne wybory zatrzymują postęp. Ponowne wybranie aktywnego napadu przerywa go. Gra zapisuje lokalne odznaczenie, bez przekazywania pieniędzy czy przedmiotów między profilami.

## Zasięg zmian i ograniczenia

- Miejsce na kręte drogi powstało kosztem 173 dawnych adresów. Pozostało **1756 budynków z 3512 wejściami**, 620 wolnych działek i 226 zamkniętych łączników. Budynki nadal korzystają z 27 układów i dziewięciu motywów. Część przecznic i modeli się powtarza. Dziewięć tras ma odmienne zasady, lecz wspólny system pięciu bramek.
- Poza trasami specjalnymi działa swobodna jazda. Górne odcinki i kanały mają wjazdy w pierścieniach. Dolne ściany tuneli zamykają się tylko na czas próby, aby pozostawić przejezdne przecznice. Kanały korzystają z uproszczonego ruchu łodzi. Motorówka w swobodnej grze wykorzystuje model jazdy dotychczasowego ślizgacza.
- Trasy, gospodarka i rozbudowane wnętrza należą do trybu solo. Napady działają w duecie Quest. Starszy serwer zachowuje dotychczasowy układ. Protokół pozycji pokazuje drugiej osobie zgodny starszy model jednośladu lub łodzi. Osobny komunikat napadu ma 21 bajtów przed nagłówkiem transportu.
- Zrzuty przedstawiają sceny z Godot, 1440 × 810, OpenGL Compatibility, Mesa llvmpipe, z ustawioną kamerą i ukrytym HUD. Skrypt [views35.gd](../../tests/views35.gd) korzysta z osobnego profilu testowego. To ujęcia z komputera. Liczba klatek na Quest 3S pozostaje do pomiaru.

## Kontrola jakości

| Test | Wynik | Zakres |
|---|---:|---|
| [routes35.gd](../../tests/routes35.gd) | 169/169 | 18 przejazdów po 5/5 bramek, wariant spokojny, garaż, widok pojazdu, kolizja z brzegiem, przerwanie i brak ponownej wypłaty |
| [approach35.gd](../../tests/approach35.gd) | 72/72 | 31 212 próbek na trasach GPS z garażu do 18 wjazdów i 18 celów napadów przy dwóch stanach wody |
| [cellars35.gd](../../tests/cellars35.gd) | 101/101 | Przeszukanie siatki podłogi co 25 cm, przeszkody, mechanizmy, winda i trwałość nagrody |
| [quest/heist35.gd](../../tests/quest/heist35.gd) | 1984/1984 | Dwie instancje z osobnymi profilami, menu, role, odrzucanie powtórek i obcych pakietów, pauza, utrata świeżości pozycji, anulowanie, komplet trzech napadów |
| [city33.gd](../../tests/city33.gd) | 10 005/10 005 | Ponowna kontrola miasta po zmianie działek i przesunięciu trasy portowej |
| [endurance34.gd](../../tests/endurance34.gd) | 334/334 | Próba długotrwała, liczba bezpośrednich dzieci węzła świata na początku i w szczycie wyniosła 168 |

Przeszło 31 zestawów na źródłach i 19 na zasobach po eksporcie dla Meta Quest. Część zestawów wykonano w obu środowiskach. Przeszły też test warsztatu i weryfikacja 810 kluczy tłumaczeń w sześciu dodatkowych językach. Cztery nowe zestawy obejmują 2326 sprawdzeń. Przejazdy korzystają z programowego sterowania. Test dojazdów sprawdza prześwit wzdłuż wyznaczonej drogi. Symulacja napadów ustawia postacie w punktach zadań i wymienia zakodowane pakiety w jednym procesie.

Podczas prób przesunięto trasę w Starym Porcie po wykryciu konfliktu przy granicy dzielnicy, usunięto słupki auta z widoku łodzi i motocykla oraz dostosowano trudność dla spokojnej jazdy. Test duetu po zwolnieniu scen czeka teraz na zakończenie sprzątania obiektów przez silnik. Dwa powtórzenia na wyeksportowanych zasobach zakończyły się bez ostrzeżeń.

Lokalny eksport zasobów z ustawieniami Meta Quest powstał bez podpisywania APK. Przed betą trzeba sprawdzić w goglach oba kontrolery, wygodę zakrętów i zmiany wysokości, wydajność Quest 3S oraz prawdziwe połączenie dwóch urządzeń przez Epic. Nie wykonywano scalenia do main ani uruchomienia GitHub Actions. Koszt dodatkowych usług wyniósł 0 €.
