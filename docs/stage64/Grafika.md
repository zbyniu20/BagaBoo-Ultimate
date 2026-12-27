# BagaBoo Ultimate · etapy 54–64

27 grudnia 2026 • Godot 4.8 • lokalna gałąź `feature/ultimate-54-64`

Punktem wyjścia była paczka źródeł etapu 53. Nie zmieniono numeru wydania ani konfiguracji eksportu. Nie utworzono APK, nie publikowano na GitHubie, nie uruchamiano Actions, nie używano płatnych zasobów. Dodatkowy koszt wyniósł 0 €. Nowe modele i tekstury powstały w projekcie. Nie kopiowano zasobów Next.

## Zakres zmian

| Etap | Co zmieniło się w grze |
|---|---|
| 54 | W Blenderze powstało 18 autorskich obiektów. Łącznie mają 9862 trójkąty. Największy ma 884. Kolory zapisano w wierzchołkach. Godot współdzieli siatki i grupuje powtarzające się obiekty przez MultiMesh. |
| 55 | Jedna tekstura 384 × 384 łączy wzory włókien, zużycia i słojów. Shadery różnicują drewno, metal, tkaniny i połysk szkła. Emalia wykorzystuje światło kierunkowe obliczane w wierzchołkach. |
| 56 | Dopasowano kolory nieba, horyzontu, mgły i światła otoczenia. Przy krawędziach materiałów pojawia się przyciemnienie. Zachowano przełącznik cieni. Odbicia są stylizowane, bez dodatkowej kamery. |
| 57 | Wszystkie 35 tras mają przypisane emblematy i dekoracje według numeru oraz rodziny świata. Obejmują m.in. stelaże antenowe, drzewa, archiwa, kurtyny i mechanizmy zegarowe. Trasy nadal współdzielą elementy scenografii. |
| 58 | Przeciwnicy mają dodatkowe elementy twarzy, torsu i dłoni. W pościgu zmienia się pochylenie i rytm ruchu. W Undertow porusza się widoczny model, zachowując położenie sterowane przez AI. |
| 59 | Model C zachowuje górną połowę ciała. Zmieniono policzki, kontury oczu, futro, palce i mankiety. Wariant bliski wzrósł z 10 681 do 11 049 trójkątów. Warianty średni i daleki mają 3888 i 496. Progi pozostają na 7 i 15 m, powrót na 12 i 5 m. |
| 60 | Dziesięć lokacji Undertow dostało zestawy dekoracji dopasowane do funkcji pomieszczeń, m.in. wyposażenie szpitala, akwarium i poczty. Zachowano graf przejść. |
| 61 | Scary GTA ma witryny w dziewięciu dzielnicach, detale wnętrz, rolety i oświetlenie okien, płyty chodników, mokrą jezdnię i ruch wody w czasie przypływu. Uzupełniono postaci uliczne i karoserie. Cztery typy aut mają nowe profile szyb. Łagodne efekty wyłączają ruch odbić wody. |
| 62 | Zmieniono stację, samouczek, 16 gier Arcade, dekoracje 55 prób studyjnych, osiem motywów wysp, areny, epizody i tory rzutowe. Próba 52 korzysta z osobnego labiryntu i wspólnych materiałów. Zachowano jej siedem układów. |
| 63 | Menu nawiązuje do tablicy dworcowej. Wybrany kafelek ma własne tło. Opis kategorii przeniesiono nad opcje. Telefon ma wyraźniejszą trasę, a mapa nadgarstkowa dodatkowe podziałki poza polem odkrywania. |
| 64 | Szyldy połączono w jedną siatkę. Rzymskie cyfry zegara korzystają ze wspólnej geometrii stacji. Witryny zajmują jeden MultiMesh o stałej pojemności 500 części. Zwykły ruch o jedną przecznicę wzdłuż osi wymienia tylko 5 z 25 działek. Dodano testy i narzędzie do zdjęć. |

### Poprawki odkryte podczas testów

- Na trasie 21 odtworzono zatrzymanie między punktami 12 i 13 przy ziarnie 2090345905. Gdy środek dłoni wysuwa się poza pomost, gra uwzględnia teraz promień dłoni na bieżącym odcinku. Granice dla ciała, teleportacji, celów i punktów kontrolnych pozostały takie same. Jest to korekta kontaktu w sterowaniu, która obejmuje też pozostałe trasy. Test Edge64 przechodzi przy kroku 1/72 i 1/90 sekundy.
- Dawny test Art53 mógł ponownie oceniać poprzednią scenę przy zamkniętym przejściu. Profil testowy otrzymuje wymagane flagi. Test potwierdza wczytanie konkretnego poziomu. Normalne zasady odblokowania pozostają w grze.
- Wczesny wariant stacji wymagał 48 wywołań rysowania w badanym kadrze. Po połączeniu elementów wynik wyniósł 36. Nadal są to dwa wywołania więcej niż w etapie 53.

## Kontrola na komputerze

Czysty import w Godot 4.8 stable 6b1d9928d, bez OpenXR. Lista 66 zakończonych powodzeniem zestawów jest w sąsiednim pliku testy.txt. Obejmuje 64 zestawy z etapu 53 i dwa nowe. To zestaw regresyjny, nie wszystkie skrypty dostępne w repozytorium.

| Próba | Wynik |
|---|---|
| Art53 | 1237/1237 |
| Art64 bez renderera | 158/158 |
| Art64 ze sterownikiem graficznym | 3367/3367, w tym odczyt transformacji witryn z MultiMesh, niedostępny w trybie headless |
| Journey i Edge64 | 98/98 i 2/2 |
| Gorilla i Deep52 | 1522/1522 i 1127/1127 |
| Undertow22 | 253/253 oraz 100 symulacji na każdą z 10 lokacji |

Wywołania rysowania odczytano z RenderingServer w pojedynczym widoku 960 × 540. Porównanie wykorzystuje tę samą kamerę i ustawienia Godot Compatibility, OpenGL 4.5, Mesa llvmpipe na CPU. Liczby zależą od kadru i widoczności. Zrezygnowano z porównania kadrów miejskich, w których zmieniono widoczność HUD.

| Kadr | Etap 53 | Etap 64 |
|---|---:|---:|
| Stacja | 34 | 36 |
| Model C na stacji | 37 | 38 |
| Szklarnia po zmroku | 111 | 113 |
| Burza pod szkłem | 112 | 113 |
| Próba 53 | 53 | 54 |
| Panorama Scary GTA | 64 | 65 |
| Mercy Hospital | 38 | 40 |

To nie jest pomiar FPS na Quest 3S. Do odbioru na urządzeniu pozostają testy stereoskopii, czytelności, wygody dłoni i opóźnień oraz pomiary czasu klatek CPU i GPU przy ruchu po mieście, przypływie, pościgach i pełnej rozgrywce sieciowej. Przy 72 Hz budżet klatki wynosi 13,89 ms. Należy sprawdzić także dłuższą sesję po rozgrzaniu gogli. Nie wykonano połączenia głosowego z drugą osobą, sesji 30 graczy na goglach ani porównania obu gier na tym samym urządzeniu.

## Odtworzenie

Z katalogu głównego projektu, po rozpakowaniu źródeł, z Godot 4.8 w PATH, w osobnym profilu testowym na Linuksie można wykonać poniższe polecenia. Ostatnie dwie próby wymagają aktywnego pulpitu i obsługi OpenGL.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path game --xr-mode off --import
godot --headless --path game --xr-mode off --script "$PWD/tests/edge64.gd"
godot --headless --path game --xr-mode off --script "$PWD/tests/art53.gd"
godot --path game --xr-mode off --audio-driver Dummy --script "$PWD/tests/art64.gd"
out="$(mktemp -d)"
godot --path game --xr-mode off --audio-driver Dummy --resolution 1280x720 --script "$PWD/tools/views64.gd" -- "$out" copper player station map4 map5 map14 map18 map24 map25 map31 walk19 dive2 high port car canal
```

Skrypt wymaga pustego folderu wyjściowego. Ustawia kamerę QA w prawdziwych scenach i zapisuje obrazy bezpośrednio z bufora widoku. W ujęciach postaci ustawiono pozę. Część kadrów ma ukryty HUD. Widok z góry wykorzystuje swobodną kamerę. W galerii siedem numerów wylosowano z kolejnych przedziałów numeracji przy użyciu Python Random(64). Widoki podglądowe nie zmieniają zapisów graczy.

Modele i tekstury są już w źródłach. Narzędzia do ponownego wygenerowania zasobów to tools/forge64.py dla Blendera, tools/gorilla.py dla Pythona z NumPy oraz tools/surfaces64.gd dla Godota. Poprawkę Git przygotowano względem rozpakowanych źródeł 53. Przy pełnej paczce 64 nie należy nakładać jej drugi raz.
