# BagaBoo Ultimate · Multi-Stage 29

24 grudnia 2026 · Godot 4.8 · [baza etapu 28](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/1035f5b328fd6f4b490086be6af53dd5f897fde7) · gałąź `feature/ultimate-29-living-levels`

Zmiany obejmują 35 tras kampanii, 10 lokacji Undertow, polowanie, warsztat, wyścigi i laboratorium. Nowe tryby grupowe korzystają z prywatnej bety Quest dla 2–6 osób. Grupa powinna używać tej samej wersji gry. Klasyczny serwer WebSocket zachowuje dotychczasową wspólną budowę. Nowy wyścig i wystawa działają w trybie grupowym Quest. Koszt dodatkowy 0 €. Praca i testy lokalne, bez GitHub Actions i bez scalania do main.

## 1. Przebudowa tras

Po drugiej próbie w kampanii gracz wchodzi na otwartą przestrzeń. Podłoga i blokady ruchu zmieniają się razem. Można iść po przekątnej i omijać zagrożenia. Do otwarcia wyjścia trzeba wykonać zadanie. Strzałka, odległość, symbol i przypomnienia wskazują aktualny cel. Zwykłe wejście na metę nie zalicza sali.

| Zasada | Numery tras | Co decyduje o zaliczeniu |
|---|---|---|
| Ratowanie boi | 1, 8, 15, 25, 32 | Wybór kolejności i dotarcie do każdej boi |
| Dostawa bezpieczników | 5, 10, 18, 26, 33 | Każdy bezpiecznik trzeba osobno dostarczyć do środka |
| Fala | 2, 13, 19, 27, 34 | Dotarcie do następnej tratwy przed końcem odliczania |
| Nasłuch | 3, 9, 16, 22, 30 | Zatrzymanie przy odbiorniku. Przy stałym szumie mikrofonu wystarczy dłuższy postój |
| Lustro | 7, 14, 17, 23, 29 | Ustawienie się przy znaku i podniesienie wskazanej ręki |
| Orbita | 6, 12, 21, 28, 35 | Okrążenie latarni we właściwym kierunku. Ruch pod prąd cofa postęp |
| Przechwycenie | 4, 11, 20, 24, 31 | Przecięcie toru ruchomego sygnału i kolejne przechwycenia |

To siedem rodzin zadań w pięciu wariantach. Zachowano wspólne elementy wprowadzenia, część mostów, radio, próby dłoni, sekrety i finały. Trasy z pocztówek zachowują własny układ. [Nowe sale](../game/scripts/basin.gd) · [ruch i zaliczanie](../game/scripts/walk.gd) · [geometria](../game/scripts/works.gd).

W [Undertow](../game/scripts/undertow.gd) zmieniłem sposób łączenia pomieszczeń. Powstały m.in. obwód stadionu, boczne korytarze oddziału, aleje centrum handlowego i kanały akwarium. Każda lokacja ma regułę związaną z miejscem. Wspólny cel trzech urządzeń i drogi powrotnej pozostał. W symulacji sprawdziłem po 100 wariantów każdej lokacji.

## 2. Przeciwnicy

[Łowca](../game/scripts/haunt.gd) uwzględnia bieg po wodzie i liściach, ruch w reflektorze, lądowanie na blasze, ruch przy kurtynie oraz impuls dzwonu. W grze solo bada miejsce powstania hałasu. Poza pasem zagrożenia można schować się w bezruchu. W grze sieciowej sygnał trafia do istniejącego mechanizmu wyboru celu.

W Undertow można m.in. uniknąć wykrycia przez wolny ruch w wodzie, ukryć się w ślepym zaułku sortowni lub zwabić przeciwnika fałszywym echem nadajnika. Bliskość przeciwnika nadal stanowi zagrożenie.

## 3. Edytor i zapis

W stacji otwórz **Salon → Wspólna budowa** w trybie lokalnym. Wybierz pole spojrzeniem. W pauzie otwórz **Edytor trasy**. Ustaw start S, bramę ◆ i metę F. Do budowania służy A lub spacja. Kolejne naciśnięcia zmieniają wysokość, czwarte usuwa blok. Są cztery rozmiary pędzla, trzy miejsca zapisu, test od startu i potwierdzanie nadpisania. Zachowano siatkę 20 × 20, limit 80 bloków oraz dotychczasowe cofanie i obracanie. Bloki są przeszkodami, a wyścig odbywa się po podłożu.

[Edytor](../game/scripts/course.gd) sprawdza poprawność pól i ciągłość drogi od wejścia przez start i bramę do mety. Po wczytaniu toru można go zmienić i zapisać w innym miejscu.

**Jak działa Save.** Profil lokalny przechowuje m.in. postęp, stan nauki, kosmetyki, zapisane tory i projekty potworów. W kampanii solo wybierz **Wyprawy → Wznów trasę**. Gra odtwarza ostatni zapisany punkt jednej trasy. Wznowienie nie daje rekordu. Wyjście przed następnym punktem może oznaczać powtórzenie fragmentu. Wyścig na żywo nie jest wznawiany z zapisu. Trzy miejsca w edytorze dotyczą map.

[Zapis](../game/scripts/journal.gd) używa zweryfikowanego pliku tymczasowego, kopii poprzedniego stanu i dodatkowej kopii rezerwowej. Po uszkodzeniu wszystkich kopii gra chroni je przed nadpisaniem. Kopie mogą zawierać wcześniejszy postęp. Nie wdrażano synchronizacji między goglami ani własnej kopii w chmurze. Usunięcie danych aplikacji może usunąć również kopie lokalne.

## 4. Wyścig na torze gospodarza

1. Gospodarz zapisuje poprawny tor. W prywatnym pokoju Quest wybiera **Ekipa i głos → Tryb → Wyścig z warsztatu** oraz numer miejsca.
2. Wszyscy głosują za trybem. Gospodarz uruchamia start. Każdy klient dostaje ten sam opis toru o długości 106 bajtów i sprawdza go przed załadowaniem.
3. Po trzech sekundach ruszaj przez bramę do mety. Mapa nadgarstkowa pokazuje aktywny cel. Gospodarz sprawdza kolejność, przemieszczenie i ściany. Pierwszy poprawny finisz rozstrzyga wyścig.
4. Podczas biegu mapa pozostaje zablokowana. Wynik jest widoczny przez około siedem sekund. Rewanż wymaga ponownego głosowania. Zmiana składu grupy resetuje arenę.

[Stan grupy i komunikaty](../integrations/quest/runtime/field26.gd) · [ruch i kolizje](../integrations/quest/runtime/yard26.gd) · [menu i HUD](../integrations/quest/runtime/entry.gd).

## 5. Laboratorium i wystawa

W **Wyprawy → Laboratorium potworów** można modyfikować pięć dotychczasowych cech, dobrać grzebień, wylosować zestaw w granicach budżetu, obejrzeć trzy zapisane projekty i uruchomić pościg za trzema manekinami. Najlepszy czas dla danej konfiguracji zapisuje się lokalnie. To powtarzalna próba porównawcza na miniaturowej scenie. Właściwy trening w Undertow nadal działa oddzielnie.

W **Ekipa i głos → Tryb → Wystawa potworów** każdy gracz pokazuje aktywny projekt po głosowaniu grupy. Gra przesyła kod cech i buduje figury lokalnie. Uwzględnia ukrytych graczy przy tworzeniu wystawy. Nie przesyła własnych plików 3D. [Galeria i pościg](../game/scripts/menagerie.gd).

## Usterki znalezione w trakcie prac

- Na trasie 3 po wyjściu z sali łowca mógł cofnąć gracza przed zakończone zadanie. W 4 z 40 podejść test przekroczył 120 sekund. Dodałem punkt zapisu na wyjściu także na nieparzystym odcinku i krótką ochronę po kolejnych porażkach. W powtórce 40/40 przejść w tym samym limicie.
- Po odczycie JSON wartości 2 i 2.0 były rozróżniane przy sprawdzaniu listy. Poprawiłem przywracanie grzebienia i miejsca wybranego przez gospodarza. Test uszkadza wyłącznie swój tymczasowy profil.
- Poprawiłem nazwy opcji, usunąłem zbędne ustawienia z menu wystawy i wyścigu oraz skorygowałem zamykanie scen testowych. Trzy kolejne uruchomienia testu odzyskiwania zapisu na wyeksportowanych zasobach zakończyły się bez ostrzeżeń o pozostających zasobach.

## Testy lokalne

| Zestaw | Wynik |
|---|---:|
| [Sale, teren, edytor i laboratorium](../tests/world29.gd) | 1120/1120 |
| [Wyścig i galeria, symulowane grupy 2–6](../tests/quest/crew29.gd) | 298/298 |
| [Powtórne przejścia trasy 3](../tests/retry29.gd) | 80/80 |
| [Odzyskiwanie profilu](../tests/save29.gd) | 23/23 |
| [Kampania, 35 tras przy 72 i 90 Hz](../tests/journey.gd) | 98/98 |
| [Punkty kontrolne i wznowienia](../tests/continuity.gd) | 271/271 |
| Trasy i profil, kolejność przejścia, mapa | 11 971/11 971, 400/400, 89/89 |
| [Undertow](../tests/undertow22.gd) | 253/253 kontroli, 1000/1000 wariantów przejścia |
| Samouczek, pierwszy start, sklep | 1872/1872, 78/78, 78/78 |
| Gry i warsztat, bezpieczeństwo | 4811/4811, 24/24, 167/167 |
| Języki i szerokości w dotychczasowym zestawie | 20 885/20 885 |
| Symulacje Quest FIELD26, A/B i grup | 774 645/774 645, 520/520, 1178/1178 |

Liczby oznaczają sprawdzenia w testach. Częstotliwości 72 i 90 Hz oznaczają krok symulacji. Po czystym imporcie, podłączeniu skryptów prywatnej bety, eksporcie pakietu zasobów Meta Quest i rozpakowaniu powtórzono World29, Crew29, Save29, Academy28 i Style28. Wszystkie przeszły. Nowe napisy etapu 29 opracowano po polsku i angielsku. Inne języki korzystają dla nich z angielskiej wersji.

W przygotowanym projekcie Godot z zaimportowanymi zasobami można uruchomić z katalogu repozytorium następujące kontrole.

```bash
for suite in world29 save29 retry29 journey continuity undertow22
do
  godot --headless --path game --xr-mode off --script "$PWD/tests/$suite.gd" || exit 1
done
```

Dla Crew29 trzeba użyć kopii projektu z podłączonym profilem prywatnym przez funkcję `wire` z [prepare.py](../integrations/quest/prepare.py) i wskazać skrypt `tests/quest/crew29.gd`.

## Granice weryfikacji

Nie powstało instalacyjne APK. Testy nie łączyły się z Meta ani Epic. Brak pomiaru FPS i temperatury, wspólnej sesji fizycznych gogli oraz potwierdzenia komfortu w VR. W tej sesji serwer obrazu nie otworzył lokalnego gniazda, więc nie udało się też zweryfikować nowych kadrów w widoku graficznym. Przed betą sprawdzić w szczególności widoczność małych znaczników, ruch dłoni w lustrze, ustawienie graczy na starcie, opóźnienie wyniku i rewanż z 4–5 osobami po rozgrzaniu gogli.
