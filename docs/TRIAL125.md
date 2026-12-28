# Próba II • Sześć światów • 121–125

W stacji solo otwórz Misje → Sygnał 59. 00 to Dzwonnica. Przy 01–35 wybierz stronę, potem steruj pulpitem. Kółko oznacza puszczenie. Przytrzymanie kończy się puszczeniem w paśmie. Dla krótkiego zasięgu okno trafienia pozostaje otwarte i ciśnienie nie rośnie ponad cel. Po potwierdzeniu operacji gra zapamiętuje ją osobno dla danej strony. Ukończenie pulpitu usuwa ten punkt i uruchamia szlak z osłoną lub wabikiem. Odznaka wariantu wymaga ukończenia szlaku.

- 121. Kanał, opóźnienie echa, źródło sygnału, wzrost i obieg wody na trasach 02–09.
- 122. Równowaga, hamowanie, światło, rozdział ruchu i obwody 10–19.
- 123. Echo, odwracanie kierunku, zatrzymanie i miech 20–29. Brak ruchu kamery wymuszonego przez pulpit.
- 124. Powroty 30–35 korzystają z lokalnych zamków i łączą reguły. Oddzielny zapis postępu podlega walidacji.
- 125. [Karty i warianty](trials140/routes125.md). W oznacza balans, P ciśnienie, T trafienie w okno, R powtórzenie, C obwód, S zatrzymanie, G wzrost, D podział strumienia, B hamowanie, V odbicie.

To wariant opcjonalny. Miniatury pracują na jednym pulpicie. Sygnał rozszerza wejście na trasę, zachowuje stare próby i finały. Część scenariuszy z planu ma reprezentację symboliczną, np. echo to kierunek, bez nagrania trajektorii obiektu w przestrzeni. Dwie ścieżki wejścia nie dowodzą dwóch niezależnych strategii w całym świecie.

## Audyt

[630 par](trials140/pairs125.csv). Dla 595 par pulpitów próba w obie strony i dla obu wyborów. 35 par z Dzwonnicą ma inny interfejs. [Wejścia](trials140/inputs125.txt) co 50 ms po wyborze i puszczeniu. Zero oznacza neutralny, 1 lewo, 2 prawo. Ziarno 137 + ID. Po zmianach liczba bezbłędnych przejść cudzym śladem spadła z 14 do 8. Pozostałe przypadki w CROSS125, format źródło, cel, strona. W szczególności trasę 01 da się rozwiązać początkiem kilku dłuższych sekwencji. Test mierzy zgodność wejścia, nie podobieństwo odczuwane przez człowieka.

Test routes125, 278/278 na każdym profilu. Próby czysta, z błędem oraz z powrotem na obu stronach 35 pulpitów. Dla 01 powrót jest od początku. 02–35 ponowne otwarcie dziennika po pierwszej operacji. Poprzednie finały midnight101 179 kontroli, train106 56/56. Sterownik campaign125 czyta symbole pulpitu, gesty i zagadki drzwi, przy chodzeniu zna kierunek do celu i stan mechanizmu. Wejście do wariantu przez funkcję po odblokowaniu. To test integracyjny. Brakuje niezależnego gracza prowadzonego wyłącznie obrazem.

Na obu profilach campaign125 zaliczył 322/322, po 36 ukończeń z ponownym odczytem w 72 i 90 krokach na sekundę. Wszystkie pięć zestawów przeszło na obu profilach.
