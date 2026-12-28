# Ruch, komfort i powrót na stację

Testy na PC, Godot 4.8, wyłączony XR. Porównanie z kodem ruchu z `09f486d`. W dwóch lokalnych kopiach sprawdziłem scenę podstawową i jej wariant itch.io z `tools/itch82.py`.

## Co odtworzyłem i poprawiłem

- Nieprawidłowy chwyt i spóźniona próbka potrafiły przesunąć gracza na poręczy. Chwyt przerywa się po przerwie ponad 55 ms. Pierwsza poprawna próbka ustala nowy punkt odniesienia.
- Na linie chwyt rozpoczyna się powyżej 0,48, trwa powyżej 0,35. Przypadkowe wahanie nacisku, zerwanie kontaktu albo utrata odczytu nie wywołują wyrzutu. Świadome puszczenie jedną ręką działa przy niedostępnej drugiej. Rozpęd odzwierciedla rzeczywiste podciągnięcie do granicy wysokości. Trzymana lina nie zamienia się w soczewkę po zbliżeniu ręki do celu.
- Po utracie dłoni kolejny ruch drugiej ręki nie dziedziczy wektora poprzedniej. Pierwsza poprawka kasowała również poprawny rozpęd przy szybkim odciągnięciu drugiej ręki w powietrzu. Po zawężeniu warunku do kontaktu z powierzchnią `motion_body.gd` wrócił z 70/74 do 74/74.
- W aucie położenie pasażera przechodzi kontrolę kolizji co najwyżej co 9 cm. Kamera XR zachowuje kierunek gracza, prawy drążek steruje obrotem. Przemieszczenie ma limit 18 m/s i ochronę krawędzi obrazu. A przerywa przejazd. Wariant itch kończy przejazd także po 400 ms bez danych kierowcy lub przy zmianie wysokości o ponad 25 cm. Nieprawidłowe wejście sterowania zatrzymuje ruch.
- Po eliminacji w arenie obserwacja wymaga przytrzymania A i zwalnia do 2,8 m/s. Wymuszony odrzut włącza ochronę obrazu także po ukryciu interfejsu. Przywrócenie fokusu bez wznowienia aplikacji nie uruchamia rozgrywki.
- Wyjście na stację wróciło na koniec listy Nightwire. Strzałka w lewo od pierwszej pozycji działa ponownie. Diagnostyka, Ekspert i Północ zachowują własne pozycje w menu.

## Wyniki

| Próba | Scena podstawowa | itch.io |
| --- | --- | --- |
| `input80.gd` przed i po | 7/8 → 8/8 | 7/8 → 8/8 |
| `motion_body.gd` | 74/74 | 74/74 |
| `tracking66.gd` | 110/110 | 110/110 |
| `grapple.gd` oraz `tide.gd` | 0 błędów | 0 błędów |
| `arena80.gd` | 203/203 | 203/203 |
| `motion101.gd` | 53/53 | 53/53 |
| `journey.gd` | 98/98 przy 72 i 90 Hz symulacji | — |

`motion101.gd` odtwarza ruch w 45, 72, 90 i 120 Hz symulacji. W starej wersji itch zaliczono 16/50. Obecnie test wykrywa wariant po obecności metody `passenger92`. W wersji podstawowej odtwarza dane kierowcy z pokoju i wywołuje `city_tick`, w itch sprawdza sesję `direct`. Trzy dodatkowe asercje sprawdzają zachowanie nowych metod obserwacji i ochrony obrazu, których poprzednio brakowało. Do uruchomienia po przygotowaniu i zaimportowaniu kopii użyj `godot --headless --path "$ITCH" --xr-mode off --script "$PWD/tests/motion101.gd"`.

W podstawowej scenie `safety.gd` zakończył się wynikiem 167/167. W kopii itch ten sam test zwrócił 166/167 również przed zmianami. Asercja „alternative” oczekuje jednego wpisu w innym wariancie menu sieci. Nie zmieniano testu ani reguł dostępu. Ponadto w kopii itch sprawdzono `city33.gd` 10005/10005, `city65.gd` 735/735, `city81.gd` 964/964 i `pass100.gd` 231/231.

**WYMAGA GOGLI.** Sprawdzić komfort przejazdu i obserwacji, widoczność osłony w obu oczach, przełączanie kontrolerów na dłonie, zdjęcie gogli i wznowienie przez menu systemowe. Próg utraty danych i limit prędkości wymagają próby na rzeczywistej sieci. Testy syntetyczne nie mierzą komfortu ani czasu klatki Quest.
