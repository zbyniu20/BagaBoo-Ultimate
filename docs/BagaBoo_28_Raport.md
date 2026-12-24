# BagaBoo Ultimate · Etap 28
## Stroje, sklep i nauka gry

24 grudnia 2026 · źródła Godot 4.8 · gałąź `feature/ultimate-28-style-and-tutorial`

Punktem wyjścia jest etap 27 w rewizji `dc40f677af3e8cced2429b2b6f89dd709ca6f07e`. Gałąź zawiera [model Radiooperator C od pasa w górę](RADIO_OPERATOR_C.md), [dwie wersje geometrii](../game/assets/) i [testy](../tests/). Zachowano reguły rozgrywki i dotychczasowe progi odblokowania nagród.

## Gdzie wejść

- Na stacji wybierz **Mój schron → Sklep ze strojami**. Można też podejść do różowego stoiska w hali i użyć A. Na komputerze użyj Enter.
- Wybierz kategorię i przeglądaj warianty. Przy płatnym przedmiocie zobaczysz cenę w żetonach ◆. Po wejściu w potwierdzenie domyślnie zaznaczone jest anulowanie. Aby kupić przedmiot, zmień wybór na **Kup i załóż** i potwierdź.
- W **Moich zestawach** są trzy miejsca. Zapisz zestaw, zmień wygląd i wybierz **Załóż** przy odpowiednim numerze. Zastąpienie istniejącego zapisu wymaga potwierdzenia.
- Po wykonaniu duetu w Dzwonnicy i przejściu przez most uruchamia się siedem ćwiczeń. B lub Esc pozwala je pominąć. Powrót do nauki jest w **Komfort → Poradnik**. W pauzie wybierz **Jak grać**, a potem przesuń wybór w lewo z pierwszej karty.
- W rozdziałach **Próby 1–35** i **Undertow 1–10** wybierz konkretną próbę. A lub Enter uruchamia ćwiczenie. Po zaliczeniu przejdź tym samym przyciskiem do drugiej i trzeciej części. B lub Esc wraca do poradnika. Przy aktywnej próbie w poradach z pauzy dostępna jest też pozycja **Przećwicz tę próbę**.

## Co gracz może zmienić

| Kategoria | Warianty |
|---|---|
| Futro | 16 odcieni oraz kolor automatyczny |
| Okulary, zegarki, ozdoby szyi i przypinki | 5 opcji w każdej kategorii oraz zdejmowanie każdego elementu osobno |
| Zestaw radiowy | 8 konfiguracji, w tym brak fabrycznych dodatków, sama słuchawka, samo radio i warianty kolorystyczne |
| Nakrycia głowy | 200 dotychczasowych wariantów z odblokowaniem za postępy |
| Rękawice | Wersja podstawowa i 7 nagród |

Sklep łączy przymierzalnię nowych przedmiotów z istniejącymi ekranami nakryć głowy, rękawic i lustrem. Zegarek jest dekoracją. Zastępuje opaskę na przedramieniu. Słuchawki zasłaniające uszy wyłączają pojedynczą słuchawkę operatora. Funkcje głosowe są niezależne od wyglądu.

Przyjęte zasady ekonomii to 90 ◆ na start oraz 1 ◆ za 2 XP, również za wcześniejsze postępy. Saldo wynika z XP i zakupów zapisanych w profilu. Zakup nie zmniejsza XP ani środków na pojazdy. W każdej z czterech nowych kategorii pierwszy dodatek jest bezpłatny. Ceny płatnych przedmiotów mieszczą się między 25 a 90 ◆. Elementy nie zapewniają przewagi. Nie ma płatności prawdziwymi pieniędzmi.

Zapis używa istniejącego mechanizmu kopii bezpieczeństwa i wycofania po błędzie. Nie ma synchronizacji zakupów z chmurą ani serwerowego potwierdzenia własności. Do innych graczy trafia liczbowy kod wyglądu. Klient prywatnej bety używa osobnego 13-bajtowego komunikatu z numerem sesji i kolejnością aktualizacji. Dotychczasowe pakiety pozy pozostały bez zmian. Klasyczny serwer wymaga aktualizacji kodu do obsługi rozszerzonych strojów.

## Samouczek i pomoc

Ćwiczenia wprowadzają ruch, obrót, chwyt, spust, asymetryczny gest, gest oburącz i przycisk echa. Gra sprawdza działania i zapisuje etap. Trening jest stacjonarny. Ćwiczenie echa sprawdza przycisk, a prawdziwy pościg odbywa się na trasie.

Poradnik zawiera reguły tras, zamki, rytuały, próby, 16 gier salonowych, 5 dyscyplin ruchowych, 3 gry rzutowe, 24 elementy wyposażenia, pojazdy, tryby zespołowe, komfort i sklep. Najobszerniejsze objaśnienia przygotowano po polsku i angielsku. Pozostałe sześć języków korzysta z podstawowych opisów i symboli. Nie każda poboczna interakcja ma osobną symulację.

Wszystkie 45 prób korzysta w treningu z tej samej logiki co w kampanii. Trening ma własny stan, bez nagród i zapisywania zaliczeń. Odpowiedzi wybiera się spustami lub Q/E. Lewa gałka lub A/D zmienia pas w ćwiczeniu. Ruch do tyłu symuluje odchylenie gałki w dół lub S.

Pomoc działa lokalnie. Podczas gry obserwuje między innymi etap zadania, błędy, dystans do celu i stan mechanizmu. Zwykle reaguje po 18 s bez postępu, przy krótkich próbach po 8 s. W wybranych zadaniach reaguje wcześniej po kolejnych błędach. Wskazówka jest widoczna przez 6 s. Osiągnięcie nowego etapu lub zbliżenie się o ponad 0,65 m do śledzonego celu czyści komunikat. Sam obrót i chodzenie w kółko nie zaliczają celu. Pomoc ma przerwy między komunikatami. Można ją wyłączyć przez **Komfort → Poradnik → Podpowiedzi**. Pozostają zwykłe komunikaty o sterowaniu i bieżących celach.

## Wyniki weryfikacji

| Test lokalny | Wynik |
|---|---:|
| Sklep, saldo, zakup, zapis, zestawy, lustro, odległość | 78/78 |
| Samouczek, karty, przypomnienia, wejścia do stref, trening | 1872/1872 |
| Pierwszy start i ponowne otwarcie z symulowanymi kontrolerami przy 72, 90 i 120 Hz | 78/78 |
| Awatar i śledzenie ciała | 1493/1493 oraz 74/74 |
| Sterowanie, sesja, Ultimate | 27/27, 102/102, 94/94 |
| Języki i szerokości napisów | 20 885/20 885 |
| Próby, kolejność i mapa | 2810/2810, 400/400, 85/85 |
| Porównanie 990 par prób | 0 błędów |
| Undertow | 253/253 |
| Symulacje prywatnej bety A/B i grup | 520/520 oraz 1178/1178 |
| FIELD26, 24 symulowane scenariusze | 774 645/774 645 |
| Serwer i wiadomości o wyglądzie | 30 profili testowych, odrzucono 240 błędnych zmian |

Testy przechodziły także po zastosowaniu poprawki do czystego etapu 27. Po eksporcie zasobów z ustawieniami Meta Quest i ich rozpakowaniu powtórzono testy sklepu i samouczka z wynikiem 78/78 i 1872/1872. Automatyczny test treningu sprawdził 45 prób na trzech etapach przy jednym ustalonym wariancie losowania.

## Wydajność i granice testu

Godot 4.8 w trybie Compatibility, 800 × 450, Mesa llvmpipe na CPU, jedna kamera bez XR. Liczby dotyczą samej sceny testowej awatarów. Kompletny strój w tym pomiarze obejmował nakrycie głowy, okulary, zegarek, naszyjnik, przypinkę, kolor futra, rękawice i barwę radiostacji.

| Inni gracze | Wywołania rysowania bez dodatków → w stroju | Prymitywy bez dodatków → w stroju |
|---:|---:|---:|
| 1 | 10 → 15 | 10 689 → 12 441 |
| 5 | 50 → 75 | 53 445 → 61 313 |
| 29 | 290 → 343 | 153 822 → 170 434 |

Warianty mają wspólne siatki i materiały. Od 7 m znika drobna biżuteria, zegarki i okulary. Pełny wygląd wraca przy 5 m. Dodatki zwiększają koszt rysowania. Wyników z komputera nie można przeliczyć na FPS gogli.

Przed testami ze znajomymi trzeba zbudować APK i sprawdzić na urządzeniu czytelność gestów, dopasowanie nakryć głowy, widoczność zegarka przy mapie nadgarstkowej, zmianę stroju między fizycznymi klientami i czas klatki po rozgrzaniu w grze z 4–5 osobami. Nie wykonano testów na fizycznych goglach ani połączeń z usługami Meta i Epic. Publikacja na osobnej gałęzi, bez scalania do `main` i bez uruchamiania GitHub Actions. Dodatkowy koszt 0 €.

## W czym oryginalne BagaBoo nadal wygrywa

Porównanie dotyczy kodu [BagaBoo w rewizji 170e5d5](https://github.com/zbyniu20/bagaboo/tree/170e5d5f450a77b800a180521e5cdbd8daed9e9d) i Ultimate 28. Oceniałem, co gracz może zrobić i jak może grać ze znajomymi. Bez wspólnego testu na goglach pozostają otwarte pytania o płynność, wygodę i siłę wrażeń.

| Obszar | Co daje oryginał | Jak działa Ultimate 28 |
|---|---|---|
| Własny tor dla znajomych | [Warsztat](https://github.com/zbyniu20/bagaboo/blob/170e5d5f450a77b800a180521e5cdbd8daed9e9d/levels/workshop.js) pozwala ustawiać start i metę, rozmiar i wysokość platform oraz zapisać trzy mapy. [Custom Race](https://github.com/zbyniu20/bagaboo/blob/170e5d5f450a77b800a180521e5cdbd8daed9e9d/levels/custom.js) przekazuje sprawdzoną mapę gospodarza gościom. | [Warsztat Ultimate](../game/scripts/playground.gd) również ma siatkę 20 × 20 i limit 80 bloków. Można budować online. Próba czasowa działa lokalnie i prowadzi przez dwa stałe punkty. |
| Pościgi zależne od miejsca | W [metrze](https://github.com/zbyniu20/bagaboo/blob/170e5d5f450a77b800a180521e5cdbd8daed9e9d/levels/metro.js) skrót przez wodę zdradza gracza pluskiem. W [kopalni](https://github.com/zbyniu20/bagaboo/blob/170e5d5f450a77b800a180521e5cdbd8daed9e9d/levels/mine.js) trzeba zdecydować, kiedy zgasić lampę. W [studni](https://github.com/zbyniu20/bagaboo/blob/170e5d5f450a77b800a180521e5cdbd8daed9e9d/levels/well.js) zespół otwiera kraty, uciekając pionowo przed wspólną falą. | [Łowcy](../game/scripts/haunt.gd) reagują m.in. na ruch, dźwięk i światło. [Undertow](../game/scripts/undertow.gd) ma własne reguły. Na głównych [trasach](../game/scripts/walk.gd) często wraca przechodzenie kolejnych odcinków w określonej kolejności, nawet gdy zmienia się zadanie. |
| Pokazywanie własnych potworów | [Monster Lab](https://github.com/zbyniu20/bagaboo/blob/170e5d5f450a77b800a180521e5cdbd8daed9e9d/levels/monsterlab.js) ma sześć gniazd części, test pościgu za trzema manekinami na czas i wspólną galerię potworów graczy w pokoju. | [Laboratorium Ultimate](../game/scripts/monster_lab.gd) oferuje pięć cech, budżet, trzy zapisy i trening. Brakuje wspólnej wystawy i porównania wyników na identycznej próbie z manekinami. |

W oryginale uruchomiono lokalnie testy `workshop` (31/31), `monsterlab` (31/31) i `metro` (18/18) z katalogu [tests/modes](https://github.com/zbyniu20/bagaboo/tree/170e5d5f450a77b800a180521e5cdbd8daed9e9d/tests/modes). W Ultimate powtórzono również `playground` (24/24), `undertow22` (253/253), `night_wire` (1414/1414) i `safety` (167/167). Zestawy sprawdzają różne zachowania, więc liczba kontroli nie służy do porównania jakości gier.

**Rekomendacja po etapie 28.** Najpierw umożliwić wspólny wyścig na trasie gospodarza. Sprawdzić, czy po dołączeniu kolejnej osoby wszyscy widzą ten sam tor, start i metę, czy podczas biegu nikt nie może przesunąć przeszkód i czy rewanż działa bez ponownego tworzenia pokoju. Następnie zaprojektować pościg, w którym drużyna musi wybrać między dwiema drogami o różnych zagrożeniach. To propozycje kolejnego etapu.
