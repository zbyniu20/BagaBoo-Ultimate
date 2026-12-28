# 165 · Audyt Ultimate i Next bez gogli

**Werdykt** — w żadnej z dziesięciu kategorii nie udało się dotąd potwierdzić przewagi według [kryteriów uzgodnionych przy 140](../trials140/comparison140.md). Osiem zwycięstw pozostaje celem. To wynik oceny dostępnych dowodów. Brak danych nie jest porażką w danej kategorii.

Porównanie wykorzystuje stan tej gałęzi i [Next itch, 53b2508](https://github.com/zbyniu20/bagaboo-next/tree/53b2508a674a629bc5f8fd751dbc325645a96e72). W obu grach Godot 4.8, XR wyłączone. Oddzielne katalogi użytkownika, brak zmian w Next. Testy używają różnych map i kryteriów. Liczba asercji nie jest punktacją.

| Kategoria | Ultimate 165 | Next i warunek rozstrzygnięcia |
|---|---|---|
| Sterowanie i ruch | Syntetyczne chwyty prowadzą przez 70 wariantów. 576 przypadków odzyskania śledzenia. | 14 kontroli ruchu, ciało bez uwag. W dolinie 27/232 punktów poza zasięgiem. Trzeba porównać obie gry na tym samym torze i przy tych samych wymiarach ramion. |
| Pierwsze 10 minut | 20 startów automatem na profil. | 7444 sprawdzenia okna i map, bez ludzkiego pomiaru czasu pierwszej akcji. |
| Różnorodność | 36 tras. 0 wspólnych rozwiązań w 23 800 próbach między trasami 01–35 dla ustalonych sterowań. | 36 zasad, podobieństwo najbliższej pary 0,50. Potrzeba wspólnego testu przenoszenia rozwiązań. |
| Horror | 6 modeli, 2400 wariantów spotkania i oddzielny sprawdzian sześciu obron. | 21 kontroli grozy. Potrzeba porównania zachowania gracza po pierwszej porażce. |
| Współpraca | Dwa procesy gry na jednym komputerze kończą 12 napadów i ratunek w pociągu. | Brak równoważnej próby współpracy i zmiany ról między ludźmi. |
| Powroty | 70 bocznych przepraw, nagrody za wybór drogi, wspólne zakończenie. | Brak pomiaru dobrowolnych powrotów tych samych osób w obu grach. |
| Oprawa | [Sześć światów](worlds.jpg), [Model C](model.jpg), [przeciwnicy](155.jpg) z silnika. | Brak anonimowego wyboru odpowiadających sobie kadrów i ruchu. |
| Płynność | Mediana wszystkich czterech scen zmalała względem Ultimate 140 w ostatniej serii. Rozrzut jest duży. | Brak wspólnej trasy kamery i obciążenia w Next. Wynik PC nie wyznacza wydajności Quest 3S. |
| Komfort i dostępność | Krótki chwyt, obsługa jedną ręką, ograniczenie bodźców, 8 języków. | 2395 kontroli wygody. Potrzebne próby komfortu, widzenia i zasięgu z osobami w goglach. |
| Stabilność i zapis | Odzyskiwanie po trzech wymuszonych przerwaniach na profil, migracje 140 → 165. | 164 kontrole zapisu, 176 pauzy. Potrzebny ten sam zestaw awarii w obu grach. |

## Odtworzenie pomiarów

Dla Next uruchomiono kolejno `godot --headless --path game --xr-mode off --fixed-fps 90 -- test=NAZWA`. Kod wyjścia 0 dla move, save, div, input, pauza, body, dread, guide i ergo. Kod 1 dla reach. Kopia testowa Next zgłaszała brak części dźwięków oraz niewyczyszczone zasoby przy wyjściu. Nie należy traktować dziewięciu wyników z kodem 0 jako dziewięciu bezbłędnych sesji. Bez odsłuchu porównawczego.

Dla Ultimate [procedura odtworzenia](../../tools/verify165.sh) i [wyniki](tests165.txt). 700 rozwiązań to 35 tras × 2 wybory × 2 warianty ziarna × 5 kroków czasowych. Każde rozwiązanie odtwarzano na 34 innych trasach po tej samej stronie. Próba nie wyklucza wszystkich możliwych sekwencji gracza.

## Kolejność dalszych prób

1. Na tym samym sprzęcie przejść po jednej trasie w każdym świecie. Zmierzyć liczbę błędnych chwytów, czas pierwszego celu i próby po porażce.
2. Przeprowadzić tę samą dwuosobową sesję w obu grach, z zamianą ról i utratą połączenia. Oddzielnie sprawdzić głos i logowanie, jeśli będą dostępne.
3. Na Quest 3S porównać czasy klatek, pamięć, temperaturę i komfort po dłuższej jeździe. Powtórzyć na Quest 3.
