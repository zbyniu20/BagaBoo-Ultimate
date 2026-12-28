# Nightwire 101 — 12 napadów solo

W mieście otwórz Nightwire → Napady. Przy pierwszym punkcie zatrzymaj auto i wysiądź. Lewy chwyt wybiera trasę przez miasto z dotychczasowymi punktami. Każdy napad ma inną kolejność zadań kierowcy i pieszego. Prawy chwyt wybiera obwód pieszy, który kończy się przy zaparkowanym aucie i daje dodatkowe 45 XP oraz monet. Trasę wyznaczają dostępne przejścia między przecznicami. Wybór jest lokalny dla bieżącego podejścia.

Każdy obwód zawiera cztery różne zamki. Poziom trudności rośnie co cztery napady od jednego do trzech powtórzeń każdego zamka.

- **Tarcza.** L zmniejsza, R zwiększa liczbę na tarczy 0–7. Ustaw wskazaną wartość i potwierdź przyciskiem A.
- **Przekazanie.** Chwyć wskazaną dłonią, dodaj drugą, puść pierwszą, a potem drugą. Utrata śledzenia przerywa próbę.
- **Ciśnienie.** L podnosi, R obniża ciśnienie. W podanym przedziale puść obie dłonie na ponad 0,42 s.
- **Śluza.** Naciśnij A raz na otwarcie ●. Naciśnięcie podczas × zeruje serię. Oznaczenia działają również bez rozróżniania kolorów.

| Numery z listy | Liczba powtórzeń | Finały po kolei |
|---|---:|---|
| 1–4 | 1 | Tarcza, przekazanie, ciśnienie, śluza |
| 5–8 | 2 | Tarcza, przekazanie, ciśnienie, śluza |
| 9–12 | 3 | Tarcza, przekazanie, ciśnienie, śluza |

Polecenia obu tras są dostępne po angielsku, polsku, niemiecku, hiszpańsku, francusku, niderlandzku, włosku i portugalsku. Obie gałęzie zapisują wspólny identyfikator ukończenia. Po recenzji rozdzielono rekordy i medale. L zachowuje dotychczasowy wynik przejazdu, R zapisuje osobny wynik na piechotę. Premia za pierwsze ukończenie napadu pozostaje wspólna. Zespoły nadal mają wcześniejsze cele, role i warunek zbiórki. Wejście online przerywa wariant solo i przywraca cel współdzielony dla bieżącego etapu.

## Weryfikacja

Godot 4.8, izolowana wersja itch, bez grafiki i XR. Test wczytuje scenę miasta na profilu z odblokowanym dostępem, wybiera napad klawiszami menu, parkuje i przechodzi trasę syntetycznymi krokami z ograniczeniem 2,8 m/s. Przesyła maski przycisków do właściwej logiki gry. Nie zmienia pozycji, czasu ani postępu zadań. Przed każdym napadem wczytuje miasto od początku. Śledzenie jest symulowane.

- `tests/heist101.gd` zaliczył 195/195 kontroli po rozdzieleniu rekordów, 12 pełnych obwodów R, 48 zamków, 39 140 kroków, 5196 m. Obejmuje błędne ustawienie tarczy, obniżenie ciśnienia, przerwanie śledzenia, zamknięcie pętli, pojedynczą wypłatę i ponowne odczytanie 12 zapisów.
- Istniejący `tests/loops80.gd` zaliczył 652/652, w tym zadania we wszystkich 12 wariantach L i synchronizację próbną. Ten starszy test ustawia gracza w punktach i nie potwierdza pełnego przejazdu drogami ani połączenia dwóch urządzeń.

- Oddzielny `tests/getaway101.gd` przejechał 12/12 tras L, zaliczył 25/25 kontroli, 76 752 kroki po 0,05 s i 24 953,03 m za kierownicą bez zarejestrowanych uderzeń. Program planuje drogę na podstawie siatki ulic i współrzędnych celu. Steruje gazem, hamulcem i skrętem, używa parkowania i akcji na piechotę. Po każdej trasie wczytuje miasto na nowo. Zapis wszystkich czasów odczytuje z jednego profilu, na którym od początku jest odblokowane miasto. Test wywołuje funkcje fizyki i misji. Nie odtwarza całej pętli ruchu miejskiego, patrolu, obrazu ani naturalnego zachowania człowieka.

W przygotowanym projekcie itch użyj poniższych poleceń, gdzie `STAGE` oznacza katalog tymczasowy opisany w `MIDNIGHT101.md`.

```bash
godot --headless --path "$STAGE/game" --xr-mode off --script "$PWD/tests/heist101.gd"
godot --headless --path "$STAGE/game" --xr-mode off --script "$PWD/tests/loops80.gd"
godot --headless --path "$STAGE/game" --xr-mode off --script "$PWD/tests/getaway101.gd"
```

WYMAGA GOGLI. Do sprawdzenia pozostają czytelność podpowiedzi, wygoda wykonywania gestów i równowaga nagród w prawdziwej rozgrywce.
