# Próba II • mapa 36 tras po próbie III

ID odpowiada indeksom w [Atlasie](../game/scripts/atlas.gd). Dzwonnica jest osobnym samouczkiem. Dalej zestawiono [próby przestrzenne](../game/scripts/basin.gd), [sekwencje](../game/scripts/acts32.gd) i [reguły dojścia](../game/scripts/walk.gd). Błąd może zatrzymać postęp bez utraty życia. Po złapaniu gracza obowiązuje ostatni bezpieczny punkt. Tabela nie wymienia wszystkich dodatkowych bram.

Echo oznacza opcjonalny prolog z wyborem osłony lub wabika. Kreska oznacza pierwotną trasę. Sześć dodatkowych poziomów 30–35 to powroty do sześciu światów.

| ID | Trasa | Echo | Główna czynność | Co zatrzymuje gracza i jak wrócić | Finał |
|---|---|---|---|---|---|
| 0 | Dzwonnica | — | Uderz na znak | Za wczesny chwyt • puść i czekaj na znak | Stacja 59 |
| 1 | Druty nad przepaścią | Antena | Zbierz boje w wybranej kolejności | Pominięta brama • wróć po brakujący rdzeń | Ostatni rdzeń |
| 2 | Kabina bez drzwi | — | Wybierz drogę na tratwę | Fala • wróć do punktu kontrolnego. Pominięty powrót • odtwórz drogę po rdzeniach | Powrót do startu |
| 3 | Audycja z jutra | — | Zatrzymuj się przy odbiornikach | Ruch przy czerwonych oczach • odczekaj do końca sygnału | Przejście po ostrzeżeniu |
| 4 | Ktoś nadaje | — | Wyprzedź ruchomy sygnał | Ciemny rdzeń • poczekaj na następny błysk | Ostatni impuls |
| 5 | Korzenie nad głową | Szczepienie | Dobierz kolejność transportu bezpieczników | Pominięta brama • wróć po brakujący rdzeń | Ostatni rdzeń |
| 6 | Owoc z zębami | — | Obejdź latarnię we wskazaną stronę | Brak ładunku • przyłóż dłoń przy ostatnim punkcie | Dostarczenie ładunku |
| 7 | Prządka | — | Podnieś dłoń wskazaną przy znaku | Pominięty powrót • odtwórz drogę po rdzeniach | Powrót do startu |
| 8 | Szklarnia po zmroku | — | Otwórz dach szklarni | Ruch przy czerwonych oczach • odczekaj do końca sygnału | Przejście po ostrzeżeniu |
| 9 | Ostatnie zbiory | — | Złap i zasadź nasiona | Ciemny rdzeń • poczekaj na następny błysk | Ostatni impuls |
| 10 | Wejście dla obsługi | Balast | Uruchom windę obsługi | Pominięty powrót • odtwórz drogę po rdzeniach | Powrót do startu |
| 11 | Karuzela bez koni | — | Rozkręć karuzelę | Zła dłoń • zmień stronę chwytu | Ostatnia właściwa dłoń |
| 12 | Stoisko z nagrodami | — | Zważ nagrody | Brak ładunku • przyłóż dłoń przy ostatnim punkcie | Dostarczenie ładunku |
| 13 | Próba cienia | — | Ukryj się przed reflektorem | Fala • wróć do punktu kontrolnego. Ciemny rdzeń • poczekaj na następny błysk | Ostatni impuls |
| 14 | Ostatnia parada | — | Poprowadź paradę | Ruch przy czerwonych oczach • odczekaj do końca sygnału | Przejście po ostrzeżeniu |
| 15 | Pismo błyskawic | Styki | Nakreśl błyskawicę | Ciemny rdzeń • poczekaj na następny błysk | Ostatni impuls |
| 16 | Czytelnia ciszy | — | Ucisz trzy regały | Ruch przy czerwonych oczach • odczekaj do końca sygnału | Przejście po ostrzeżeniu |
| 17 | Katalog kroków | — | Wpisz kod krokami | Zła dłoń • zmień stronę chwytu | Ostatnia właściwa dłoń |
| 18 | Deszcz do góry | — | Odwróć deszcz | Brak ładunku • przyłóż dłoń przy ostatnim punkcie | Dostarczenie ładunku |
| 19 | Burza pod szkłem | — | Uziem burzę | Fala • wróć do punktu kontrolnego. Pominięty powrót • odtwórz drogę po rdzeniach | Powrót do startu |
| 20 | Próba generalna | Cień | Dyryguj orkiestrą | Zła dłoń • zmień stronę chwytu | Ostatnia właściwa dłoń |
| 21 | Pod deskami | — | Przemknij pod sceną | Ruch przy czerwonych oczach • odczekaj do końca sygnału | Przejście po ostrzeżeniu |
| 22 | Fałszywa widownia | — | Ucisz widownię | Ciemny rdzeń • poczekaj na następny błysk | Ostatni impuls |
| 23 | Dubler ucieka | — | Złap dublera na bis | Brak ładunku • przyłóż dłoń przy ostatnim punkcie | Dostarczenie ładunku |
| 24 | Bez aktorów | — | Podnieś i opuść kurtynę | Zła dłoń • zmień stronę chwytu | Ostatnia właściwa dłoń |
| 25 | Pod stacją | Zegar | Nastaw zwrotnice | Pominięta brama • wróć po brakujący rdzeń | Ostatni rdzeń |
| 26 | Sześć oddechów | — | Weź sześć oddechów | Brak ładunku • przyłóż dłoń przy ostatnim punkcie | Dostarczenie ładunku |
| 27 | Minuta w rozsypce | — | Złóż wskazówki | Fala • wróć do punktu kontrolnego. Ruch przy czerwonych oczach • odczekaj do końca sygnału | Przejście po ostrzeżeniu |
| 28 | Ten, który powtarza | — | Powtórz echo wstecz | Zła dłoń • zmień stronę chwytu | Ostatnia właściwa dłoń |
| 29 | Zaginiona sekunda | — | Zatrzymaj ostatnią sekundę | Ruch zeruje czas • zatrzymaj się na nowo | 3 s bezruchu |
| 30 | Pokój ujemny | — | Odwróć polaryzację | Pominięty powrót • odtwórz drogę po rdzeniach | Powrót do startu |
| 31 | Pod korą | — | Obudź korzenie | Ruch przy czerwonych oczach • odczekaj do końca sygnału | Przejście po ostrzeżeniu |
| 32 | Trzynasty wagonik | — | Dogoń trzynasty wagon | Ciemny rdzeń • poczekaj na następny błysk | Ostatni impuls |
| 33 | Biała strona | — | Narysuj pustą stronę | Brak ładunku • przyłóż dłoń przy ostatnim punkcie | Dostarczenie ładunku |
| 34 | Garderoba zero | — | Zamień maski miejscami | Fala • wróć do punktu kontrolnego. Zła dłoń • zmień stronę chwytu | Ostatnia właściwa dłoń |
| 35 | Jutro o tej samej porze | — | Zamknij pętlę czasu | Ruch zeruje czas • zatrzymaj się na nowo | 3 s bezruchu |
