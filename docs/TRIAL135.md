# Próba IV • Port po zmroku • 131–135

Po własnym odblokowaniu miasta → Nightwire → Miasto → zadania dzielnic albo trzy specjalne napady. Przy pierwszym punkcie napadu L i R wybierają kierunek, A zachowuje domyślne wejście. W wersji sieciowej nadal obowiązuje wspólny cel standardowy.

- 131. Dalej obowiązują grid109, outcome109 i dotychczasowe znaczniki nagrody. Aktywny skutek trwa 600 s czasu lokalnej gry w mieście, odliczanie pomija pauzę. Ukończenie zapisuje nowy czas razem z wypłatą. Kolejne zapisy i normalne opuszczenie miasta utrwalają pozostały czas. Przy zamknięciu procesu wraca ostatni zapis. Dawny wynik bez licznika dostaje początkowe 600 s. Historia zostaje po wygaśnięciu.
- 132. Jeden zespół sześciu mieszkańców przy trzech węzłach. Harmonogram z ziarnem i dwoma kierunkami po chodnikach. Postać zmienia trasę po zmianie usług. Aktualizacja blisko gracza, bez tworzenia kolejnych grup na granicach stref. Symbole rozróżniają role. To ograniczona symulacja, bez pełnego przenoszenia towaru między sklepami i bez dynamicznego planowania każdego obejścia.
- 133. Molo obejmuje warsztat, sygnalizację, pasażerów i ładunek. Po naprawie warsztatu zatrzymaj auto przy znaku Mola, uszkodzenia maleją co 2 s. Tunel steruje warunkami alarmu i windy, Doki zmieniają kierunek i tempo konwoju. Telefon pokazuje aktywny czas i zapamiętany wybór. Nie wszystkie usługi mają fizyczny odpowiednik. Brakuje m.in. kompletnego kursu promu z autem i nowej pamiątki w domu.
- 134. Ruch zwalnia i ustępuje przy wyłączonej sygnalizacji. Patrol przy lokalnym zgłoszeniu szuka legalnego wjazdu za kamerą. Jeżeli nie ma takiego dojazdu, korzysta z istniejącego punktu. Pozostaje ryzyko widocznego pojawienia się auta. Dotychczasowy świadek, ostatnia obserwacja i wygaszenie pozostają w patrol34.
- 135. Konwój ma alternatywną taśmę, świadek może czekać (L) i wrócić (R), ekspozycja zmienia jego cel. W Zasilaniu druga droga umożliwia obniżenie ciśnienia przyciskiem A. Model świadka ma znaczenie pomocnicze. Zaliczenie nadal zależy od obecności gracza i stanu alarmu.

## Wyniki na każdym profilu

| Próba | Wynik | Zakres |
|---|---|---|
| harbor135 | 1051/1051 | 30 dób modelu harmonogramu, 72 warianty stanu i podejścia, pauza, upływ, wypłata |
| crossroads111 | 1737/1737 | 12 zakończeń w ruchu, powtórki nagród i 3 napady, 6232,2 m |
| streets34 / life34 | 2198/2198 i 1745/1745 | świadek, patrol, utrata widoczności, codzienny ruch |
| city81 | 964/964 | stan miasta w symulacji |
| heist101 | 195/195 | 12 istniejących tras, 5196 m |

Dodatkowo w harbor135 jest 100 krótkich odcinków symulacji ruchu i 24 przejścia napadów pieszo, razem 12 384 m. Te 24 to trzy misje × dwa kierunki × dwa skutki dzielnicy × dwa rytmy obsługi jednym sterownikiem. Nie ma tu zaliczenia dwuosobowego napadu. W 72 próbach badano dwa podejścia przy samym celu, bez pomiaru 72 pełnych dojazdów. Poprawiono wcięcie w obsłudze czasu i błędne sprawdzanie klucza rekordu zamiast znacznika wypłaty w teście. Brak zmian w usługach, mapie i wydaniu sklepowym.
