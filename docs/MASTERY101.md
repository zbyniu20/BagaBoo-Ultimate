# Odznaki za powtórne przejazdy

Pierwszy sukces na każdej z dziewięciu tras nadal wymaga co najmniej czterech poprawnych bramek i dotrzymania limitu tam, gdzie obowiązuje. Pierwsza wygrana daje 120 wirtualnych monet. Lista tras pokazuje ✓ przy ukończonej trasie, ☆ przy dodatkowym zadaniu w opisie i ★ po zdobyciu odznaki. Dodatkowe zadanie można zignorować. Nieudana próba zdobycia gwiazdki nie odbiera podstawowego wyniku.

Gwiazdka wymaga pięciu poprawnych bramek, ukończenia przejazdu i spełnienia warunku danej trasy.

| Trasa | Zadanie |
| --- | --- |
| Wąż solny | Traf w środek każdej bramki z dokładnością do 48 cm. |
| Śluzy stoczni | Zatrzymaj łódź przy krysztale na 132. metrze. |
| Aleja lampionów | Utrzymaj wymagane tempo w bramkach i zatrzymaj auto na 135. metrze. |
| Tunel pieców | Puść gaz i hamulec przed bramkami 1, 3 i 5. |
| Wiadukt w chmurach | Zachowaj naprzemienne przedziały prędkości i zatrzymaj się na 138. metrze. |
| Tunel echa | Zachowaj dokładność do 58 cm mimo znikających bramek. |
| Most przypływu | Pokonaj bramki 2, 3 i 4 bez gazu i hamulca, w pozostałych zachowaj dotychczasowe zasady. |
| Sprint portowy | Puść gaz i hamulec przed bramkami 1, 2 i 5. |
| Szklany kanał | Skoryguj boczny prąd i zmieść się w odległości 78 cm od środka każdej bramki. |

Przy krysztale przytrzymaj hamulec A (spacja na komputerze) przez 0,6 s w promieniu 2 m wzdłuż trasy. Przejazd bez gazu i hamulca wymaga co najmniej 0,16 s swobodnego toczenia bezpośrednio przed bramką. Ekran pokazuje kierunek korekty, pozostałą odległość lub czas przytrzymania hamulca. Wcześniejsza wersja podawała polecenie hamowania łodzi za późno. Gra oblicza teraz drogę hamowania na podstawie prędkości i typu pojazdu.

Wpisy `mastery101_0` – `mastery101_8` korzystają z lokalnego dziennika i mają osobny licznik. Ponowne zwycięstwo nie powiela odznaki ani wypłaty. Przy błędzie zapisu gracz widzi komunikat, a dziennik cofa nowy wpis. Reguły, polecenia i wyniki są dostępne w ośmiu językach.

## Sprawdzenie na PC

Uruchomić `godot --headless --path "$PROJECT" --xr-mode off --script "$PWD/tests/mastery101.gd"` na zaimportowanej kopii gry. Test startuje na profilu z odblokowanym miastem, wybiera trasy w menu i korzysta z mechanizmu startowego. Następnie steruje wyłącznie drążkiem i hamulcem w kontrolerze jazdy. Nie przestawia pozycji pojazdu, bramek, czasu wyścigu ani wyniku. Sterownik czyta dane trasy i prędkość. Zatrzymanie przy krysztale inicjuje na sygnał widoczny dla gracza.

- `mastery101.gd` przeprowadza 31 przejazdów, w tym trzy nieudane próby zdobycia gwiazdki przy zaliczeniu podstawowej trasy oraz powtórki wszystkich dziewięciu przy ograniczeniu do 65% wychylenia drążka. Test sprawdza ponowny odczyt odznak i stan monet.
- `routes35.gd` dodatkowo sprawdza punkty startowe, oba kierunki każdej trasy, kolizje, powrót do auta i tryb łagodny z uszkodzonym pojazdem.
- **WYMAGA GOGLI.** Sprawdzić czas reakcji gracza na sygnał hamowania i czytelność małych cyfr w obu oczach. Częstotliwości 72 i 90 Hz dotyczą kroków symulacji na PC.

W scenie podstawowej i kopii itch.io uzyskałem po 1091/1091 w `mastery101.gd` i po 169/169 w `routes35.gd`. Dodatkowa próba z renderowaniem GL Compatibility na Mesa llvmpipe w wariancie itch dała 1094/1094, w tym zapis trzech kadrów. Po pierwszym podglądzie dodałem widoczny kryształ nad celem precyzyjnym i poprawiłem opis hamulca na komputerze. Ponowny podgląd potwierdził obecność znacznika i napisu SPACE. Aby odtworzyć ujęcia, użyj testu bez opcji `--headless` i dodaj `-- "$OUTPUT/"` dla istniejącego katalogu.
