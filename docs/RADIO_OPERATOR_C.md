# BagaBoo Ultimate · Radiooperator C

24 grudnia 2026 · Godot 4.8 · podstawa etapu 27 `dc40f67`

## Wygląd i ruch

Tułów kończy się na wysokości pasa. Model zawiera głowę, tułów, dwa ramiona, dwa przedramiona i dwie dłonie. Kod gry przestał dokładać biodra, nogi i stopy do postaci lokalnej, odbicia w lustrze i postaci innych graczy. Obliczenia ruchu i kroków nadal działają. W widoku z pierwszej osoby gracz zachowuje dotychczasowe rękawice.

Miedziane futro, bursztynowe oczy, błyskawica, opaska, słuchawka i radiostacja powstają z geometrii oraz kolorów wierzchołków. Gracze zachowują różne kolory futra. Nakrycia głowy i korona administratora pozostają oddzielnymi dodatkami. Radio jest elementem wizualnym tułowia. Obsługa czatu głosowego pozostała bez zmian.

| Plik w game/assets | Trójkąty | Bajty |
|---|---:|---:|
| gorilla.glb | 10 681 | 341 128 |
| operator_lite.glb | 3 888 | 132 864 |

Model B miał 11 277 trójkątów przed dołożeniem dolnych kończyn przez grę. Nowe pliki zajmują łącznie 473 992 bajty, wobec 227 468 bajtów poprzedniego GLB. Gra współdzieli siatki oraz jeden nieprzezroczysty materiał na kolor. Każda ruchoma część ma pojedynczą powierzchnię. Kolor futra zmienia się przez maskę UV. Model nie wymaga tekstury ani dynamicznych cieni.

Gra włącza uproszczone siatki przy 7 m i wraca do pełnych przy 5 m. Różne progi ograniczają przełączanie przy małych ruchach. Dla powiększonej postaci obie odległości rosną 1,7 raza.

## Obciążenie sceny z awatarami

Trzy przebiegi dla każdej wersji. Godot 4.8, OpenGL Compatibility, Mesa llvmpipe na CPU, 800 × 450, bez XR. Każda próba obejmowała 22 klatki rozgrzewki i 64 mierzone odstępy między klatkami. Identyczny skrypt symulował aktualizacje rąk bez mapy, sieci, głosu i innych graczy na żywo. Tabela podaje medianę z trzech wyników w każdej kategorii. Strzałka prowadzi od etapu 27 do modelu C.

| Inne postacie | Wywołania rysowania | Prymitywy w klatce | Mediana czasu w ms | 95. percentyl w ms |
|---:|---:|---:|---:|---:|
| 1 | 17 → 10 | 18 361 → 10 689 | 23,22 → 16,03 | 45,99 → 27,97 |
| 5 | 85 → 50 | 91 805 → 53 445 | 47,74 → 35,96 | 97,39 → 75,77 |
| 29 | 402 → 290 | 373 267 → 153 822 | 121,94 → 57,04 | 202,30 → 136,55 |

Liczba wywołań i prymitywów była powtarzalna. Czasy klatek mocno się wahały. W pierwszej próbie z jedną postacią mediana wzrosła z 15,79 do 17,80 ms, a przy pięciu postaciach 95. percentyl wzrósł z 65,95 do 75,77 ms. Surowe wyniki zawiera plik pomiary.csv w paczce. Wyniki na CPU nie pozwalają przewidzieć liczby FPS w goglach.

## Weryfikacja

- Import obu modeli po zastosowaniu poprawki do czystego etapu 27. Sprawdzono indeksy, długości normalnych, pola trójkątów i osiem części w każdym pliku.
- Test awatara 1493/1493, także po rozpakowaniu eksportu zasobów Meta Quest. Obejmuje 29 symulowanych postaci, lustro, pozycje dłoni, utratę śledzenia, odzyskanie śledzenia i zmianę szczegółowości.
- Ruch i ciało 74/74, wejścia gogli 27/27, Ultimate 94/94, sesja 102/102. Test postępów objął 200 wariantów akcesoriów i nie zgłosił błędów. Dopasowanie każdego kapelusza wymaga oceny wizualnej.
- FIELD26 przeszedł 774 645 kontroli w 24 symulowanych scenariuszach profilu prywatnej bety. Test odbył się lokalnie bez połączenia z usługami zewnętrznymi.

## Odtworzenie

W gotowej kopii projektu z zaimportowanymi zasobami wykonaj z katalogu głównego repozytorium poniższe polecenia. Podgląd i pomiar wymagają aktywnego wyświetlacza.

```bash
godot --headless --path game --xr-mode off --script "$PWD/tests/gorilla.gd"
godot --path game --xr-mode off --resolution 1536x1024 --script "$PWD/tests/operator_preview.gd" -- "$PWD/operator.png"
godot --path game --xr-mode off --resolution 800x450 --audio-driver Dummy --script "$PWD/tests/operator_bench.gd"
```

Pliki GLB można ponownie wygenerować poleceniem `python3 tools/gorilla.py` z zainstalowanym NumPy. Po zmianie geometrii ponów import. Oświetlenie studyjne i tło należą wyłącznie do podglądu.

## Weryfikacja na goglach

Nie zbudowano APK ani nie zmierzono FPS na Quest 3 lub 3S. Przed betą porównaj obie wersje w tej samej lokacji i przy tym samym odświeżaniu. Sprawdź najpierw 4–5 osób, potem większą grupę. Zmierz czas CPU i GPU, opuszczone klatki i zachowanie po rozgrzaniu gogli. Przy 72 Hz budżet to około 13,89 ms na klatkę. Oceń z bliska widok w dół, lustro, rozluźnione i uniesione ręce, jazdę, nakrycia głowy oraz zmianę szczegółowości przy 5–7 m.
