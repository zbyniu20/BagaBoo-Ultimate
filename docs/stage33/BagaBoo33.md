# BagaBoo Ultimate 33 · Nocna zmiana

24 grudnia 2026 · Scary GTA / Dead Tide · Godot 4.8 · wersja lokalna do testów

## Jak zagrać

Po odblokowaniu miasta wejdź solo. W menu pauzy pod B wybierz **Fabuła • zlecenia • broń**. Druga droga prowadzi przez telefon, Dyspozytornię i czwartą pozycję. Możesz zostać w swobodnej grze, przyjąć zadanie albo zmienić broń. Zakończenie aktywnego zlecenia z menu przywraca swobodną grę bez nagrody. Najpierw zakończ wcześniejszą aktywność lub dostarcz przewożone skrzynie.

- **W budynku** zatrzymaj auto i wybierz B → Wysiądź. Podejdź do turkusowych drzwi i użyj A. Przejdź do zaplecza przez przejście po lewej stronie holu. W zależności od adresu włącz zasilanie, stań przy krysztale na 1,5 s, połącz dwa przekaźniki lub naciśnij A podczas dużego impulsu. Otwórz złotą skrytkę. Zwykła skrytka daje 12 jednostek waluty raz na adres. Możesz wyjść na drugą ulicę. Samochód czeka tam, gdzie go zaparkowałeś.
- **Podczas obrony** wysiądź przy różowym znaczniku. Celuj prawą ręką i użyj prawego spustu. Zwolnij go przed kolejnym strzałem. Na komputerze strzelasz klawiszem F, a interakcję wykonujesz spacją. Pistolet jonowy ma zasięg 22 m, rozpraszacz 10 m, impuls stazy 6 m i zamraża widma na 2 s. Broń działa w starciach z widmami.
- **Przy eskorcie** podejdź pieszo do świadka, naciśnij A i wróć do auta. Użyj B → Wsiądź, dojedź do strefy odbioru i zahamuj. Podczas ucieczki zerwij kontakt wzrokowy z patrolem na 5 s i dojedź do celu.

## Zawartość

| Rozdział | Przebieg | Nagroda w grze |
|---|---|---:|
| Zaginiony rejestr | Odzyskaj dokumenty i utrzymaj sygnał pieszo przez 3 s. | 240 |
| Świadek z portu | Odeprzyj trzy widma i odwieź świadka do kryjówki. | 390 |
| Miasto po północy | Przejedź przez bramki, zamknij wyrwę i zgub patrol. | 690 |

Cztery powtarzalne zlecenia obejmują włamanie z ucieczką, polowanie, przewóz świadka oraz transport kruchego ładunku. Przy trzecim mocnym uderzeniu ładunek przepada. Rozdział ma limit 300 s, a zlecenie 190 s czasu na ulicach. Po trzech rozdziałach możesz powtórzyć pierwszy. Zapis zachowuje ukończone rozdziały, licznik zleceń, wybraną broń, garaż, pieniądze i otwarte skrytki. Przerwane zadanie nie ma zapisu w połowie.

Mapa zachowuje granice 720 × 480 m. Dziewięć dzielnic dostało własne dominanty i wzory placów. Z zabudowy zwolniłem 447 pól. Łączniki między budynkami zamykają 274 odcinki ulic. GPS i lokalny ruch uwzględniają objazdy. Do garażu doszły Zorza XR i Borsuk 4x4. Łącznie dostępnych jest 10 pojazdów, w tym motocykl i ślizgacz.

1929 adresów ma po dwa wejścia. Po wejściu gra ładuje osobne wnętrze. Hol i trzy pomieszczenia zaplecza wykorzystują 27 układów przegród, 9 motywów wyposażenia i 4 typy zabezpieczeń. Układy, modele i część ulic powtarzają się. To działający prototyp o stylizowanej grafice. Miejska siatka nadal stanowi podstawę dróg.

## Weryfikacja

25 zestawów Godot na źródłach zakończyło się powodzeniem. Dodatkowo przeszły walidacja 808 kluczy językowych i test warsztatu w Pythonie. Na zasobach po eksporcie z integracją Quest przeszło 12 zestawów, w tym wszystkie pięć nowych. Wyników z dwóch uruchomień nie sumuję.

| Nowy test | Wynik | Co sprawdza |
|---|---:|---|
| city33 | 10 245/10 245 | Podejścia do 3858 drzwi, objazdy, trasy wyścigów, osiągalność punktów w próbce wszystkich 27 układów z krokiem 25 cm, skrytki i wyjścia |
| districts33 | 2403/2403 | Cele i spawny przy 16 miejscach startu i 6 stanach postępu, także przy zalaniu. W próbie wystąpiło 90 różnych tras dostaw. Sprawdza też zniszczenie ładunku i zatrzymanie przez patrol. |
| contracts33 | 123/123 | Menu, telefon, wszystkie rozdziały i zlecenia, trafienia, nagrody, anulowanie, zapis oraz dwa nowe pojazdy. Test ustawia gracza przy celach. |
| ride33 | 7/7 | Pełny przejazd ze świadkiem z użyciem sterowania, bez ustawiania pozycji. 58,55 m, zero kolizji. Po odbiorze test jedzie tyłem. |
| xr33 | 11/11 | Symulowane kontrolery, celowanie, wciśnięty spust, utrata i odzyskanie śledzenia, pauza, anulowanie |

Pozostałe testy źródeł to languages, audit23, controls_qa, age_paths, night_wire, games22, metro, port22, pocket, nightfall31, harbor_xr, coast, map27, skyline32, driving, tide, lights, quay, session i spatial_qa. Dodatkowe testy na eksporcie obejmują controls_qa, harbor_xr, port22, nightfall31, quest/ab, quest/crew29 oraz quest/cloud30.

Zrzuty pochodzą ze sceny uruchomionej przez tests/views33.gd w Godot na komputerze z wyłączonym XR i ukrytym HUD. Kamera została ustawiona testowo. Dla 1440 × 810 odczytałem 33 wywołania rysowania na Targu Nocnym, 39 w Katedrze Mgły i 91 w scenie walki. Wartości dotyczą tych ujęć na programowym rendererze Mesa. Nie pozwalają ocenić FPS w goglach.

## Zakres i instalacja poprawki

Zmiany są lokalne na gałęzi feature/ultimate-33-city. Plik BagaBoo33.patch zawiera również lokalne poprawki QA po etapie 32, w tym kolizje warsztatu i obsługę telefonu. Punktem wyjścia jest czysta wersja etapu 32 z feature/ultimate-32-skyline, rewizja 3914c542440d62295fa3203f0722d6c39c5c1145. Jeśli QA jest już nałożone, użyj odrębnej czystej kopii etapu 32.

Z katalogu głównego takiej kopii, po umieszczeniu poprawki obok katalogu repozytorium, można wykonać poniższe polecenia.

```bash
git switch -c feature/ultimate-33-city
git apply --check ../BagaBoo33.patch
git apply ../BagaBoo33.patch
```

Nowe zlecenia i wnętrza są dostępne solo. Połączenie ze starszym serwerem korzysta z dotychczasowego układu miasta. Tryb połączony Quest nie synchronizuje nowych misji i wnętrz. Dwa nowe pojazdy mają zamienniki w starszym formacie pakietów. Rozgrywka sieciowa na fizycznych urządzeniach pozostaje do sprawdzenia.

Nie powstał instalacyjny APK. Przed betą trzeba sprawdzić w goglach Quest 3S stabilność klatek przy starciach, wygodę kierowania i celowania, czytelność wskazówek, przejścia między ulicą i wnętrzem oraz zachowanie po uśpieniu urządzenia. Bez publikacji, bez Actions i bez zmiany main. Koszt dodatkowy 0 €.
