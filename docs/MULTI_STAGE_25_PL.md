# BagaBoo Ultimate 25 • ruch dłońmi i śledzenie ciała

Kod eksperymentalny do prób na Quest 3 i 3S. Bazą jest [wariant prywatnej bety 24](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/c3acd14c6d7941b14f84e0469b78829476b46e86). Oznaczenie 25 dotyczy zmian w kodzie. Identyfikator pakietu i numer kompilacji Android pozostają bez zmian.


Kadr testowy z Godota pokazuje pozycję stojącą, obniżenie ciała i uniesienie ręki. Do rozwiązania pozy użyto symulowanych współrzędnych głowy i dłoni. Widok w goglach może się różnić.

## Co pokazało porównanie

W [oryginalnej grze](https://github.com/zbyniu20/bagaboo/blob/170e5d5f450a77b800a180521e5cdbd8daed9e9d/core/player.js) pęd wynika z kontaktu z otoczeniem i ruchu dłoni z ostatnich klatek. W Ultimate 24 chwyt pozwalał ciągnąć się przez powietrze. W eksperymencie przy kroku 1/90 s ruch kontrolera o 40 cm przez 0,2 s na wysokości 1,2 m powodował w Ultimate 24 przesunięcie o 60 cm jeszcze przed puszczeniem chwytu. Wyizolowane funkcje ruchu pierwowzoru na pustej przestrzeni dawały 0 cm. To porównanie kodu ruchu z uproszczonym otoczeniem po stronie oryginału, bez grania w goglach.

Oryginał daje więcej przestrzennych decyzji. W The Well szuka się przyczepnych elementów podczas ucieczki w pionie, a w Flooded Metro wybiera się pomiędzy hałaśliwym skrótem i bezpieczniejszą trasą. W Ultimate większość wypraw prowadzi przez serię punktów połączonych odcinkami po 4 m. W 35 trasach testowych było od 11 do 17 odcinków przed ewentualnym powrotem. Atutami są różne reakcje 16 typów przeciwników, sekrety, etapy z ładunkiem, boczne przejścia i sześć finałów. Powtarzalność głównej drogi pozostaje największym problemem poziomów. Test 24 z automatem znającym cele i wzory gestów dał medianę 36 s na trasę. Gracz odkrywający trasę i szukający sekretów może potrzebować znacznie więcej czasu.

## Sterowanie

- Wykonaj kalibrację na normalnej wysokości. Nisko opuszczona wirtualna dłoń ma większy zasięg. Kontroler nie musi dotykać prawdziwej podłogi.
- Oprzyj wirtualną dłoń o podłoże i przesuń ją do tyłu. Zmieniaj ręce. Nie musisz trzymać chwytu. Szybkie odepchnięcie w dół daje wybicie w kampanii i na stacji. Podparcie o oznaczone fizycznie słupki i ściany pozwala zmieniać kierunek.
- Chwyt pozostaje przy linie, soczewce, drabinach, poręczach prologu i interakcjach. Lewa gałka nadal jest dostępna. Prawa gałka obraca widok. Podczas jazdy pozostaje sterowanie pojazdem.
- W prologu ruch jest ograniczony do osi mostu. Areny, Port pieszo i wnętrza zachowują własne ograniczenia kolizji i ruchu w poziomie. W zadaniach stacjonarnych nie dodano swobodnego chodzenia. Nie każda dekoracja ma powierzchnię do odbicia.

## Implementacja

W palm_motion.gd działają wykrywanie kontaktu z podłożem, testy odcinka na bryłach, krótkie uśrednianie prędkości, ograniczenie poślizgu widocznej dłoni, impuls startowy, hamowanie i wibracja przy uderzeniu. Kontakty dwóch dłoni są uśredniane. Przerwa w śledzeniu, pauza, obrót i zmiana sceny usuwają poprzednie próbki. Współdzielone trasy zachowują wcześniejszy limit ruchu do 3 m/s, lokalny ruch do 4,65 m/s. Wybicie wymaga kontaktu. Parametry wymagają dostrojenia na sprzęcie.

Body_pose.gd rozdziela kierunek spojrzenia i tułowia. Na podstawie ruchu głowy, kierunku rąk i prędkości wylicza barki, łokcie, pochylenie, obręcz biodrową, kolana i kroki. Widok lokalny ukrywa własną głowę, a przy prowadzeniu pojazdu także tors i nogi. Lustro i pobliskie awatary korzystają z tego samego modelu. Poza 12 m gracze zdalni mają uproszczony model. Nogi są animowane, nie sterują kolizjami.

Obsługiwane są też opcjonalne dane [XRBodyTracker](https://docs.godotengine.org/en/stable/classes/class_xrbodytracker.html). Odczyt uwzględnia ważność pozycji poszczególnych stawów. W razie braku sygnału działa rekonstrukcja z trzech punktów. Projekt nie zawiera dostawcy [Godot OpenXR Vendors dla Meta](https://godotvr.github.io/godot_openxr_vendors/manual/body_tracking.html). Nie włączono rozszerzeń platformy ani dodatkowych uprawnień. Działania śledzenia szkieletu przez Meta nie potwierdzono. Nowe współrzędne stawów nie są zapisywane ani przesyłane. Pozostali gracze odtwarzają ruch z dotychczasowych danych pozy.

## Wyniki z komputera

| Próba | Wynik |
|---|---|
| Ruch, ściana, skok, obrót, utrata pozycji i model ciała | 74/74 po poprawce inicjalizacji testowego źródła, pięć kolejnych przebiegów. Ruch przy 45, 72, 90 i 120 krokach/s |
| Kampania | 98/98. Po prologu automat pokonał 35 tras przy 72 i 90 krokach/s bez gałki i chwytu do przemieszczania. Znał cele i używał gestów oraz wabika |
| Trasy i profile | 11 971/11 971, w tym sprawdzanie kodów tras |
| Kolekcja | 391/391, zapis 238 elementów w teście z podstawionymi pozycjami pomocniczymi |
| Lina i granice | Cztery częstotliwości, 0 błędów po rozdzieleniu odbicia wspomaganego od zachowania przy pracy dłońmi |
| Awatary, pierwsze uruchomienie, wejście XR, Port XR | 1197/1197, 51/51, 27/27, 342/342 |
| Sterowanie i reguły | Jazda 12 648/12 648, Undertow 253/253, Port 536/536, nabrzeże 530/530, gry 4811/4811, sesja 102/102 |
| Lokalizacja | 20 725/20 725, 741 kluczy w sześciu dodatkowych językach |
| Pięciu lokalnych klientów | Każdy ukończył cztery rundy po 24 sekwencje, zobaczył grupę w Porcie i wrócił na stację. Test ustawia odblokowanie Portu. Używa lokalnego transportu i atrap usług |

W czasie prac pierwsze próby ujawniły błędy kompilacji, zatrzymania na końcu trasy, rozbieżności starego testu odbicia i nieustalone flagi atrap stawów. Poprawiono kod i scenariusze. W teście wybicia przy ścianie użyto serii trzech próbek ruchu w dół po pierwszym kontakcie. Pojedyncza próbka po ruchu poziomym nie wystarcza do pokonania progu wygładzania.

## Przed testem ze znajomymi

W prywatnym profilu grupowym misje Stacji 59 nadal opierają się na wyborze symboli. Hide & Survive polega na wyborze sektora, podczas gdy w pierwowzorze gracz rzeczywiście chowa się na mapie. Nowe sterowanie nie otwiera kampanii online dla pięciu osób. Następnym priorytetem jest poziom kooperacyjny z kryjówkami, kilkoma drogami ucieczki, zmianą wysokości i ratowaniem członka ekipy.

Na Quest 3 i 3S pozostają do sprawdzenia kalibracja na stojąco i siedząco, naturalność wybić i biegu, przenikanie rąk, widoczność tułowia przy pochylaniu, zachowanie po uśpieniu, komfort i płynność w długiej sesji. Należy też zweryfikować prywatne połączenie Meta/Epic oraz rzeczywistą rozmowę. Nie zbudowano ani nie podpisano APK. Nie wprowadzono płatnych zależności.

Testy można powtórzyć po imporcie zasobów w kopii roboczej. Wymagany jest Godot 4.8. Uruchom z katalogu projektu.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --editor --path game --xr-mode off --import
for t in motion_body grapple routes journey gorilla headset first_install harbor_xr; do
  godot --headless --path game --xr-mode off --script "$PWD/tests/$t.gd" || exit 1
done
```
