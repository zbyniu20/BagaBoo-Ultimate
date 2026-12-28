# Próba II • 107–111 • Sześć światów i awaria w porcie

Punkt wyjścia [Próba I](TRIAL106.md). Powtórzenie czystej wersji 101 w odizolowanym profilu Solo [89/89](trials115/baseline101.txt). Oryginalny zapis nie jest potrzebny. Wersja źródłowa.

## Jak zagrać

- 107. Ze Stacji 59 wybierz Nightwire → Misje → Północ → Echo. Sześć wejść na klasyczne trasy. Wybierz osłonę lewym chwytem lub wabik prawym. Dostrój antenę, zaszczep gałąź, zrównoważ balast, połącz styki, ustaw cień albo zatrzymaj zegar. Na komputerze Q/E i A/D. Sukces daje premię na start zwykłej trasy. Oznaczenie podejścia jako wznowionego chroni zwykłe rekordy. Zmiany dotyczą sześciu opcjonalnych prologów, pozostałe trasy zachowują reguły.
- 108. Gdy pojawi się ostrzeżenie, przy Konduktorze puść chwyt, przy Ogrodniku zatrzymaj także ruch, przy Dublerze użyj przeciwnej ręki. Są to przeszkody w prologach. Wpływ na ostrzeżenie mają zmiany sygnału, aktywność gracza i zapamiętany chwyt. Błąd cofa próbę i wydłuża czas reakcji. Próba 300 scenariuszy obejmuje po 100 iteracji na zachowanie, z powtarzającymi się kombinacjami częstotliwości i stron. To nie jest 300 osobnych map.
- 109. W odblokowanym mieście, w menu miasta, wybierz Awaria i jeden z trzech rejonów. Podejdź do znacznika pieszo, podejmij dwie decyzje i wykonaj zadanie. Zamknięcie zadania i ponowne otwarcie wznawia zapisany wybór. W świecie pozostaje znak sytuacji, a decyzja w Tunelu zmienia okna alarmu w misji Świadek. To lokalny scenariusz, bez globalnego wyłączania oświetlenia miasta, warsztatów lub wszystkich promów.
- 110. W Napad + wybierz Konwój (odtwórz sygnały), Świadka (zatrzymuj się podczas przeszukiwania) albo Zasilanie (wyważ obwody). W Północ → Pilot wybierz jedną z 12 wypraw. Na drugim odcinku holuj boję, wybieraj przeciwną stronę lub układaj pomost. Niepowodzenie odbiera tylko dodatkową odznakę. Napady zachowują wspólną pierwszą wypłatę i oddzielny czas specjalny. Zastosowano mechanikę logiczną holowania i escorty, bez fizyki liny i autonomicznego NPC świadka.
- 111. Północ → Sztafeta. Wybierz z listy ten sam kod E1 co znajomy. Każdy gra trzy próby na swoim urządzeniu. Znacznik kompletu i licznik są lokalne. Kod działa bez internetu i nie przenosi dostępu do miasta. To asynchroniczne wyzwanie, bez serwera rankingów i bez synchronizacji na żywo. Do równoczesnej współpracy służy Ostatni pociąg.

## Wyniki

[itch 9/9](trials115/itch111.txt) i [Solo 5/5](trials115/solo111.txt). W obu CROSSROADS 1079/1079, 6232 m w symulacji miasta. Dwa wybory w każdym z sześciu światów, jedna pełna sztafeta, 12 zakończeń w trzech rejonach z odczytem stanu i 3 napady. W teście miasta użyto profilu z dostępem. Pilot 48/48, 1163 m na 12 wyprawach. Bot zna cel i używa zwykłych próbek ruchu. Testy prologów podają akcje wprost do ich logiki. Poprawiono konflikt nazw w GDScript oraz powiązanie licznika zagrożenia z czasem zadania. Bot musi zareagować na ostrzeżenie Ogrodnika.

Po przygotowaniu jak w próbie I uruchom poniższe polecenie.

```sh
python3 tools/suites101.py "$STAGE/game" crossroads111 islands110 train106 midnight101 play80
```
