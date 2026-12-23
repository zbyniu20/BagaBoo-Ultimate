# BagaBoo Ultimate 2.1 · Powrót do wyprawy

23 grudnia 2026 · 2.1.0-alpha.1 · Android 105 · Quest 3 i 3S · prywatna alfa

[Zmiany w kodzie](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/ebc8df88b145d9480bad0f2d597f863b08b76335) · [Poprzedni raport](MULTI_STAGE_2_0.md) · [Instalacja i pomiar](QUEST_USB.md) · [Sterowanie](../README.md)

**Wniosek.** Na komputerze udało się zebrać 238 celów na jednym profilu i dokończyć kampanię w dwóch symulacjach ruchu. Gra ma już działający zapis w połowie wyprawy. Główne ograniczenia to powtarzalność tras, niewielka przestrzeń miasta, zakres zabaw dla grup i brak prób na fizycznych goglach. Procent z Dziennika opisuje kolekcję gracza. Brakuje danych do wyliczenia wiarygodnego procentu gotowości do premiery.

![Rozbitek, wznowienie trasy, lustro i grupa graczy](alpha21/game.jpg)

Pojedyncza kamera w Godot 4.8 na Linuksie, zasoby z podpisanego APK, renderowanie OpenGL przez Mesa, wyłączony OpenXR. Scenariusze testowe ustawiły położenie gracza i postaci. Ostatni kadr przedstawia sztucznie ustawioną grupę. Pomiar obciążenia sieci wykonano oddzielnie.

## Ile gry jest w porównaniu z BagaBoo

Punktem odniesienia jest rejestr oryginału z rewizji `170e5d5f450a77b800a180521e5cdbd8daed9e9d` oraz opis systemów, układ miasta i model gracza z tej wersji. Liczenie wpisów ma ograniczoną wartość. W oryginale do poziomów zaliczono również Scary GTA i laboratorium potworów. W Ultimate miasto jest osobne, a prolog wchodzi do 36 tras.

| Obszar | BagaBoo | Ultimate 2.1 | Co odczuje gracz |
|---|---|---|---|
| Przygoda | 21 wpisów poziomów, wśród nich szpital, kopalnia, metro, gabinet i zatoka | Prolog, 29 kolejnych wypraw i 6 tajnych tras w sześciu światach | Więcej punktów do ukończenia. Duża część tras opiera się na tej samej konstrukcji pomostów. |
| Zabawy | 11 wpisów salonu, w tym warsztat, chowany i mecze drużynowe | 16 prób w salonie i 5 w Arenie ruchu | Znacznie więcej krótkich zadań na refleks i pamięć. Wiele używa dwóch pól dotykowych. |
| Grupa | Gracz w roli potwora, ratowanie, chowany, przejmowanie celu, liga wyścigowa | Głos, zaproszenia, puchar, wspólne przejazdy i konwoje | Brakuje porównywalnej liczby gier z różnymi rolami i własnymi mapami. |
| Edytor | Siatka 20 × 20 i do 80 bloków z elementami wysokościowymi | Montażownia z kodami tras po 5–16 odcinków | Łatwo udostępnić trasę, swoboda budowania jest mniejsza. |
| Miasto | Obrys 670 × 419 m, telefon z aplikacjami, aparat do tropienia duchów, marina, pościgi | Około 55 × 68 m, sześć pojazdów, dostawy, sześć kontraktów, pływy, radio i Rozbitkowie | Martwa Fala jest dziś zwartą dzielnicą. Największa różnica dotyczy swobodnej eksploracji. |

Granice starego miasta wynikają z `core/citylayout.js`. W nowej grze [Tide.road i clearance](../game/scripts/tide.gd) oraz [serwer](../server/station.py) ograniczają poruszanie do obszaru o ok. 1/75 pola starego prostokąta. Zestawienie nie odejmuje budynków ani wody. Nie da się na tej podstawie wyliczyć czasu gry. Z [atlasu](../game/scripts/atlas.gd) wynika, że 35 tras po prologu ma od 44 do 68 m po osi pomostów, łącznie 2052 m w jedną stronę i 2332 m z wymaganymi powrotami. Nie uwzględnia to skrótów, upadków i poszukiwań.

**Ocena wizualna.** Nowa sylwetka ma wyraźniej zarysowane dłonie, uszy, brwi, wystające kły, lampkę i wyposażenie. Oryginał zachowuje bardziej surowy, niepokojący wyraz twarzy. W 2.1 turkus i bursztyn dobrze wyznaczają cele. Fasady, pokłady, konstrukcje mostów oraz powierzchnie bez śladów użytkowania są zbyt podobne. Najpierw warto rozróżnić miejsca przez kształt i sposób poruszania się. Kolejny krok to lokalne ślady zużycia, opowieści ukryte w rekwizytach i czytelne sylwetki w ciemności. Porównanie modeli wykonano w jednym oświetleniu. Nie przeprowadzono porównania obu pełnych gier na tym samym urządzeniu.

## Zmiany od wersji 104

1. **Wznowienie solo.** [Bookmark](../game/scripts/bookmark.gd) odtwarza pozycję z numeru zaliczonego punktu i geometrii trasy. Kontroluje wersję, tryb, długość, kierunek, typy pól i niedozwolone pozycje. Zapis obejmuje czas gry, złapania, światła, pieczęcie, soczewkę, znaleziska i przejście. Gracz wraca zwrócony do następnego celu z czterema sekundami ochrony. Ładunek trzeba podnieść. Zapis nie obejmuje danych śledzenia, głosu ani bufora echa.
2. **Granice zapisu.** Jeden slot na lokalną wyprawę. Wybranie wyprawy solo od początku zastępuje slot. Wczytanie nie podbija liczby wizyt. Zwycięstwo usuwa punkt i przyznaje postęp. Rekord czasu i odznaka za czyste przejście wymagają pełnej próby. Pocztówki i przebiegi sieciowe nie zapisują punktu. Stare profile schematu 1 bez punktu zachowują poprzednie osiągnięcia.
3. **Rozbitkowie.** [Nowa aktywność miejska](../game/scripts/strand.gd) uruchamiana z pauzy po zakończeniu kursu. Na desce pojawia się różowy znacznik. Po zaparkowaniu podejdź w grze na 1,15–4,2 m od nurka. Zatrzymaj się i odtwarzaj gesty przez ok. 0,58 s każdy. Kolejno dwie, trzy i cztery pozycje dłoni. Utrata widoczności ręki zrywa przytrzymanie. Trzeci punkt leży w strefie pływów. Gracz zachowuje postęp uratowanych osób lokalnie.
4. **Dziennik.** [Kolekcja wypraw](../game/scripts/journal.gd) obejmuje 36 tras, 6 pojedynków, 16 prób salonu, 5 prób ruchowych i po 35 świateł, taśm z tras, soczewek, komnat i bocznych przejść. Dodatkowe powtórki, XP, miasto i kosmetyki nie zmieniają mianownika. W garderobie dostępnych jest 10 typów nakryć po 20 kolorów. To 200 wariantów kolorystycznych.
5. **Sterowanie i błędy.** Powrót śledzenia jednej ręki wymaga zwolnienia przycisków, gałki i chwytu. Zatrzymanie sesji zeruje trwający gest. Złapanie kasuje częściowe odliczanie ciszy. Czyszczenie echa resetuje sygnał rezonansu. Własny kod z takim samym przebiegiem jak rozdział nie dodaje już przedrostka kampanii. Dach zaparkowanego pojazdu znika, kiedy kamera po wyjściu znajduje się wewnątrz samochodu.
6. **Wygląd.** [Awatar](../game/scripts/crew.gd) otrzymał pięciopalczaste dłonie, zmieniony profil pyska i uprząż z kompasem. Ręce w lustrze mają poprawiony kierunek. Nieruchome fragmenty modelu używają współdzielonych siatek.
7. **Pomiar przez USB.** Po świadomym eksporcie w Stanie gry Android zapisuje osiem zbiorczych wartości w dzienniku aplikacji. Opcjonalny skrypt 4-Raport filtruje bieżący proces, waliduje pola, sprawdza ponownie proces i zapisuje osobny JSON. Nie zapisuje całego dziennika. Odczyt przetestowano na symulowanych odpowiedziach ADB. Dostępność wpisu w wersji release na Quest wymaga sprawdzenia.

## Wyniki weryfikacji

| Próba | Wynik | Ograniczenia |
|---|---|---|
| [Ciągłość](../tests/continuity.gd) | 270/270 | Zimne wczytanie w nowej scenie, 35 pozycji wznowienia, powroty, uszkodzone pola, ładunek, zapis Rozbitków. Część scenariuszy ustawia położenie i stan bramy. |
| [Podróż](../tests/journey.gd) | 98/98 | Dwa przejścia przez prolog i trasy przy krokach 72 i 90 Hz z syntetycznym ruchem rąk. |
| [Kolekcja](../tests/collection.gd) | 391/391, zapis po wczytaniu 238/238 | Dodatkowy przebieg na plikach z tego samego APK. Jeden profil. Skrypt ustawia pozycję przy sekretach, cel świateł i ochronę przed łowcą. Osiągnięcia zapisuje gra. Nie jest to pomiar trudności. |
| Sterowanie i wiązania | 26/26 oraz 12/12 | Symulowane kontrolery Touch i sprawdzenie pliku akcji. |
| Grafika i tłumaczenia | 655 kluczy w sześciu dodatkowych językach, 19 047/19 047 kontroli w ośmiu językach | Sprawdzono szerokość tekstu i obecność tłumaczeń. Nadal potrzebna korekta przez użytkowników języków. |
| Pozostałe moduły | Trasy i profil 11 971/11 971, jazda 8910/8910, odkrycia 188/188, światła 458/458, salon 64/64, sesja 102/102, Ultimate 88/88 | Wszystkie 18 scenariuszy Godota z głównego przebiegu przeszło. Scenariusz kolekcji dodano do kolejnych przebiegów jako dziewiętnasty. Po wydzieleniu wspólnych sterowników powtórzono również salon i Ultimate. |
| Serwer | 10 zestawów zaliczonych, 31. klient odrzucony | Test lokalny, w tym TLS, uprawnienia, prywatność, połączenie po przerwie, zaproszenia i kontrakty. |
| Pełne sceny | Po dwie instancje dla zaproszeń, miasta i pucharu. Dwa niezależne przebiegi po 30 instancji, bez zgłoszonych błędów | Osobne procesy na jednym komputerze, wirtualne urządzenie audio. |
| [Stabilność](../tests/endurance.gd) | 1371 cykli w 120,299 s, przyrost 205 026 B od cyklu 25 przy progu 32 MiB | Pamięć statyczna raportowana przez Godot. Brak pomiaru temperatury, GPU, baterii i godzinnej sesji. |
| Zestaw USB | 12 testów z atrapą ADB, 67 pozycji ZIP, zgodna suma APK, połączenie dwóch klientów po rozpakowaniu | Nie instalowano na urządzeniu. |

### Artefakty prywatne

- APK 28 493 440 B, ARM64, trzy biblioteki natywne, wyrównanie 16 KiB, OpenXR, podpis testowy v2 i v3, Android 105. SHA-256 `539da611190fadadc11094071fe57ebbad8a530854fcff75cbc8ab09fc9c43d7`.
- BagaBoo_2_1_USB.zip, 28 679 090 B. SHA-256 `b5897c5529d41cf11aba4937afa12324037ef680874b31603278eada5c4e7362`. Archiwum zawiera APK, instrukcję, instalator, serwer lokalny i skrypt pomiarowy. Klucze, dane graczy i binaria pozostają poza GitHubem.
- Koszt dodatkowych narzędzi i usług wyniósł 0 €. Pracowano na gałęzi feature/bagaboo-ultimate-quest, bez scalania z main i bez uruchamiania publicznego serwera.

## Co dzieli tę wersję od premiery

Najpierw trzeba potwierdzić aktualizację ze 104 bez utraty profilu, zimny start, oba obrazy stereo, położenie dłoni po wznowieniu, mikrofon po zgodzie i odmowie oraz odczyt raportu. Potem na Quest 3S i Quest 3 zmierzyć dłuższą jazdę, przejścia między światami i ruch w grupie. Do rozmowy i zaproszeń potrzebne są dwa niezależne urządzenia. Testowanie przez internet wymaga odrębnej próby w różnych sieciach. Stanowisko ADB nie wykryło podłączonych gogli.

Jeżeli celem jest również dorównanie oryginałowi pod względem swobody, największy efekt przyniosą rozleglejsze dzielnice z wczytywaniem otoczenia w pobliżu gracza, zespołowa rozgrywka z rolami łowcy i ratowników oraz przestrzenie o innym układzie niż most. Każde z tych rozszerzeń wymaga własnego pomiaru wydajności i sprawdzenia zasad sieciowych. Publiczne wydanie pozostaje osobną decyzją.

Instrukcja odtworzenia kompilacji i testów znajduje się w [README](../README.md). Do analizy wcześniejszej wersji użyj [źródeł 104](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/00d0d0c714a3345e1f7bd8733ffba7a3bae4cdff) w oddzielnym katalogu. Zachowaj dane aplikacji przy aktualizacji.
