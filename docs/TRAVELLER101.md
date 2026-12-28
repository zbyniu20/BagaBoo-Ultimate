# Kampania klasyczna od nowego profilu

`tests/traveller101.gd` to osobny scenariusz oparty na `journey.gd`. Tworzy dwa tymczasowe profile. Na każdym przechodzi Dzwonnicę, 29 kolejnych głównych tras i 6 ukrytych. Z ekranu wygranej wraca przez menu. Na koniec tworzy nowy obiekt dziennika, który czyta zapis z dysku. Sprawdza w nim wszystkie 36 ukończeń i odblokowanie sześciu drzwi.

## Jak bot otwiera drzwi

Po wejściu przez menu bot czyta wyłącznie tekst widocznych etykiet HUD z zestawem dostępnych cyfr, nazwą reguły, numerem kroku i zadaniem. Dla każdej wskazówki wykonuje jedną operację.

| Wskazówka | Działanie |
| --- | --- |
| Krople | Liczy widoczne kropki |
| Brakująca cyfra | Sprawdza odstęp dwóch między liczbami i wybiera liczbę pośrednią |
| Bilety | Dodaje dwie wartości |
| Kartki | Odejmuje drugą wartość od pierwszej |
| Czytanie od prawej | Wybiera drugi znak, licząc od końca |
| Większa liczba | Porównuje obie wartości |

Bot naciska cyfrę 1–8 w obsłudze klawiatury gry. Nie pobiera odpowiedzi, wskazówek ani ziarna z generatora. Nie korzysta z podpowiedzi po błędnych próbach. Numer kroku musi za każdym razem wzrosnąć, a po szóstej cyfrze musi nastąpić wejście na właściwą trasę. Nieczytelna reguła, dodatkowy wiersz lub błędna odpowiedź przerywają próbę. Przy zamkach gestowych i pojedynkach bot odczytuje z HUD, którą dłoń podnieść lub opuścić. Podczas sygnału przerwy utrzymuje poprzednią pozę.

Test błędnych danych sprawdza, czy bot odrzuci wskazówkę z ujawnioną cyfrą, przestarzały numer kroku, niedopasowane działanie i brakującą regułę. W Dzwonnicy czeka na ekranowy sygnał „E × 1” przed opuszczeniem prawej dłoni. Wariant polski przełącza język klawiszem L po Dzwonnicy.

## Odtworzenie

Z katalogu repozytorium po przygotowaniu i imporcie projektu itch. Zmienna ITCH oznacza ścieżkę do katalogu z plikiem project.godot.

```sh
godot --headless --path "$ITCH" --xr-mode off --script "$PWD/tests/traveller101.gd"
```

## Wynik

Godot 4.8 na PC bez renderowania, profil itch w trybie offline. Końcowy przebieg trwał 51,85 s i dał **112/112** sprawdzeń. Częstotliwości w tabeli dotyczą kroku symulacji.

| Wariant | Ukończenia po wczytaniu | Ukryte drzwi po wczytaniu | Cyfry za pierwszym razem | Zmiany pozy na sygnał |
| --- | ---: | ---: | ---: | ---: |
| EN, 72 Hz | 36/36 | 6/6 | 36/36 | 133 |
| PL po prologu, 90 Hz | 36/36 | 6/6 | 36/36 | 133 |

Oba zestawy drzwi zostały rozwiązane bez ponawiania którejkolwiek cyfry. Wstępny przebieg na dwóch innych profilach także ukończył wszystkie trasy. W tamtej wersji testu okno rytmu w Dzwonnicy sprawdzałem w stanie gry. W wersji końcowej test czyta je z ekranu i dodatkowo sprawdza cztery przypadki błędnych danych.

## Zakres dowodu

Bot podaje próbki dłoni, chwytu i drążka, uruchamia wabik oraz korzysta ze zwykłych akcji menu. Ruchu i postępów nie zapisuje bezpośrednio. Poza zamkami to test sterowany danymi gry. Zna kolejność menu, ruch otwierający w Dzwonnicy, położenie gracza i celu, zagrożenia i stan prób ruchowych. Wykorzystuje istniejące sterowniki `crossing_driver.gd` i `act_driver32.gd`. Opcjonalne ćwiczenia pomija klawiszem Esc. Pełne ćwiczenia sprawdza osobny `arrival101.gd`. Test nie obejmuje siódmego zamka prowadzącego do miasta, dalszych kampanii ani rozgrywki sieciowej.

**WYMAGA GOGLI.** Test czyta kontrolki, nie rozpoznaje obrazu. Czytelność optyczna, działanie fizycznych kontrolerów i czas klatki na Quest 3S wymagają osobnego sprawdzenia. Rozumienie reguł przez nowych graczy wymaga obserwacji testerów.
