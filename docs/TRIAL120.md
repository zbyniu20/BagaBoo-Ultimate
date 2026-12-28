# Próba I • Sygnał • 116–120

Punkt odniesienia Ultimate d15b447e0789b27dadc78162178cd065b43221fe. Wersja źródłowa. Bez eksportu i usług zewnętrznych. Godot 4.8 stable, osobne katalogi użytkownika, grafika GL na llvmpipe 640×360. Numer próby nie zmienia identyfikatora dystrybucji.

- 116. Ponowienie na 115 po 89 + 9 zestawów Solo i itch. Next 53b2508a674a629bc5f8fd751dbc325645a96e72 w osobnym katalogu. Tylko pięć prób logiki ruchu, zapisu, różnorodności, wejścia i pauzy, kod wyjścia 0. Brak części dźwięków OGG w kopii. To nie jest porównanie odsłuchu ani pomiar FPS Next.
- 117. W tej samej misji wyłączenie odświeżania napisu obniżyło P95 kroku z 6700 do 72 µs. Ograniczony bufor układu napisów ze zmiennymi cyframi zachowuje aktualny tekst. tools/trace117.gd, 1000 kroków. Mediana/P95/P99 w µs 52/6700/9843 → 39/88/261. Kroków ponad 2 ms 83 → 8. Sam układ P95 5460 → 24 µs.
- 118. Dotyk, chwyt, użycie, puszczenie i utrata kontaktu w contact118. Ponowny chwyt wymaga neutralnej dłoni. Wejście zastępcze A z osią lub Q/E. Kolizja w teście jest wymuszona. Fizyczny zasięg wymaga kontroli na urządzeniu.
- 119. W Dzwonnicy dłoń podpowiada ruch po zwłoce. Zapis biletu, 20 uruchomień automatycznych EN/PL. Brak pomiaru dziesięciu minut z nowymi osobami.
- 120. Stacja solo → V → Misje → Sygnał 59 → 01. Na pulpicie Q Q Q E Q lub E E E Q E z puszczeniem między akcjami. Przesterowanie zeruje strojenie. Odbiornik stacji pokazuje kierunek, na szlaku działa tarcza albo wabik. Wariant poza rankingiem, stare wejścia zachowane.

## Sprawdzenie

Na obu kopiach signal120 279/279, starts119 240/240, legible101 76/76, play80 26/26. Sygnał w GL 283/283 z zapisem kadrów. Trzy ślady wejścia, po trzy powtórki. 250 zmian napisów. Poprawiono podwójną obsługę spacji jako wabika.

[Surowe pomiary](trials140/recheck120.csv) z tools/recheck115.gd, pięć par. Mediany z P95 klatek w ms, peron 24,926 → 20,234, pojazd 42,459 → 35,391. P95 logiki odpowiednio 5730 → 127 oraz 662 → 595 µs. Kopia pomiarowa sprzed korekty spacji, próba bez wciskania tego klawisza. Obciążenie współdzielonego CPU jest zmienne. Nie przenosić wyniku na Quest.
