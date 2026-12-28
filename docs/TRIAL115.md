# Próba III • 112, 114 i 115

**28 grudnia 2026 • kod źródłowy • Godot 4.8 • koszt usług 0 €**

Wynik końcowy obu profili to **98 z 98 zestawów na każdy profil**. Są to powtórzenia tej samej listy w różnych konfiguracjach. Największą zmianą w rozgrywce jest misja, w której ratunek zależy od toru i decyzji przy pasażerce. Do testów w grupie polecam najpierw przejście Ostatniego pociągu, potem zamianę osób odpowiedzialnych za lampę i za odciągnięcie Konduktora. Brakuje rozstrzygającej próby graczy porównującej oba tytuły.

| Stan | Identyfikator i zakres |
|---|---|
| Ultimate 101 | [9284bc5](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/9284bc5dca4d89169253a3b467f49b4a6869081d) • [89/89 Solo](trials115/baseline101.txt) |
| Próba I | [6b30bfe](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/6b30bfea823f9e22d60242d5ae414257280e8af9) • [102–106](TRIAL106.md) |
| Próba II | [5294f25](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/5294f253e0bf42ea37c98f489223a5deb272ce2b) • [107–111](TRIAL111.md) i [reguły 36 tras](ROUTES115.md) |
| Próba III | `feature/ultimate-102-115` • rewizja zawierająca ten raport • [Solo](trials115/solo115.txt) i [itch](trials115/itch115.txt) |
| Next | [53b2508](https://github.com/zbyniu20/bagaboo-next/commit/53b2508a674a629bc5f8fd751dbc325645a96e72) • ponownie potwierdzony stan gałęzi itch |

Wszystkie trzy próby dotyczą kodu. Pozostawiono numery wersji i pakietów 101. Pominięto etap 113 oraz budowanie i inspekcję APK. Bez Actions, integracji do main, ingerencji w Next ani zmian usług produkcyjnych.

## Co się zmieniło po drugiej próbie

- **Początek gry.** Dwa celowo błędne chwyty przed ruchem oraz przedwczesne naciśnięcie przy dzwonie. Sterownik śledzi napisy, wykonuje wszystkie siedem ćwiczeń i potwierdza zapis. W EN przy 72 krokach/s i w PL przy 90 krokach/s przejście do polecenia L GRIP zajęło po 10,4 s symulowanych od rozpoczęcia próby ruchu. Wliczono bezczynność. Nie jest to pomiar czasu nauki człowieka.
- **Ostatni pociąg.** Dodano zapamiętanie krótkiego chwytu do kolejnej ramki, zatrzymanie przed rozjazdem do czasu ustawienia lampy i poprawne liczenie złej próby. Sprawdzono cztery przejścia i trzy zakończenia. [Nagrania wejść 50 Hz](../tests/train115.json) odtworzono na obu profilach bez podglądu celu i bez napisów. To dane ruchu i przycisków, bez nagrania wideo. Próba 54/54 odtwarza zmianę gospodarza po ratunku przed wypłatą. Pięć niezależnych zapisów odtworzyło ten sam wynik dwukrotnie i każdy dostał raz 75 XP. Spóźniony uczestnik bez wcześniejszego stanu nie dostał nagrody. To test replik w jednym procesie. Utrata wysłanego pakietu nadal może zgubić pojedyncze wejście.
- **Widoczność.** Przy podejściu od tyłu lampa była ciemna. Dodano soczewki i boczne znaczniki, poprawiono sylwetkę Miry. Wspólne rysowanie części obniżyło koszt pierwszego stałego ujęcia z 27 do 22 wywołań. Na stacji jest teraz tablica z imieniem uratowanej pasażerki i liczbą sztafet. [12 par ujęć](trials115/views115.csv) porównuje pierwotny Peron Zero z dodatkową misją. Są to sześć pozycji kamery na wysokościach 1,12 i 1,65 m. Ujęcie przy bramie przesunięto w obu próbach w bok, by kamera nie wchodziła w postać. Wartości colors i edges opisują próbki pikseli, bez oceny estetycznej.
- **Echo i sztafety.** Zróżnicowano czas nadejścia i reakcji w 100 próbach na każde z trzech zagrożeń. Po błędzie sprawdzana jest kolejna skuteczna obrona. Każdy kod E1 ma trzy odcinki. Po przerwie wybierz ten sam kod z listy. Zapis pamięta następny odcinek. Po ukończeniu pozostaje znacznik i można zacząć od nowa. Pierwszy test wznowienia wykrył odrzucanie całkowitej wartości odczytanej z JSON jako liczby zmiennoprzecinkowej. Poprawiono sprawdzanie typu i zakresu. Zweryfikowano wznowienie z dysku po obu odcinkach i odrzucenie kodów z inną wersją lub błędną cyfrą. Nie ma pola do wpisywania kodu ani wspólnego zapisu na serwerze.
- **Port i wyspy.** 12 ścieżek wyborów i trzy napady, w tym ponowna próba wypłaty za każdą decyzję. Test marszu i zadań dał 1737/1737. W 12 wyprawach z celami dodatkowymi uzyskano 48/48. Zdarzenie portowe można wznowić bez limitu czasu. Nie wdrożono automatycznego wygasania ani ogólnomiejskiej symulacji transportu. W osobnym teście dotychczasowe 12 tras ucieczki dało 25/25, 351 skrętów i zero zderzeń.

## 112 • zasięg i napisy

W ustawieniu krótkiego zasięgu świadomy chwyt liny powyżej 0,7 może sięgnąć do 42 cm od osi. Wspomaganie sprawdza przeszkody między dłonią i liną. Przy wyłączonej opcji pozostaje dotychczasowy próg. Przy dźwigni i lampie dostępne jest także A lub spacja. Poprawiono podmianę liter klawiszy, która mogła zmieniać fragmenty słów.

Matryca liny i dźwigni obejmuje obie ręce, dwie wysokości próbek, zasięgi 42/60/85 cm oraz 60/72/90/120 kroków na sekundę. Sprawdzono przeszkodę, zanik śledzenia i powrót bez impulsu. Osobno Motion 53/53, Motion and body 74/74 i Tracking 110/110. To pokrycie wybranych interakcji. Pełnego przejścia wszystkich gestów w każdej pozycji nie potwierdzono.

Dodano tłumaczenia głównych wskazówek pociągu, Echo, trzech ostrzeżeń i Pilota dla DE, ES, FR, NL, IT i PT obok EN i PL. Sprawdzono rozmiary tła napisów w obu ustawieniach i ośmiu językach. Niektóre dodatkowe teksty w mieście oraz nazwy światów wykorzystują angielski poza PL. Test obwiedni nie zastępuje oceny odczytu w goglach.

## 114 • zapis i stabilność

[Log prób](trials115/extra115.txt) • 1000 sekwencji zapisu i odczytu na każdy profil. Próba błędnego stanu wycofała zmiany, konflikt lokalnych kopii zachował oba warianty. Trzy wymuszone zatrzymania oddzielnych procesów podczas zapisu i próba uszkodzenia portfela zakończyły się odzyskaniem potwierdzonych danych. Aktualizacja z kopii źródeł 101 uzyskała 3/3 przy przygotowaniu i 8/8 przy odczycie w każdym wariancie. W itch użyto konfiguracji itch 101 i skryptów 101. Cloud83 18/18 pracował z lokalną usługą testową.

Test od czystego profilu uzyskał 21/21. Po Dzwonnicy pominięto opcjonalne ćwiczenia, odczytano cyfry siódmego zamka z widocznej tabeli, pokonano pieszo 528 m i zakończono pierwszy napad. Po powrocie i ponownym odczycie pliku sprawdzono poziom, dostęp, odznakę, czas, monety i wyposażenie. Test zna cel ruchu oraz sterowanie w napadzie. Weryfikacja dostępu korzysta wyłącznie z zagadki gracza. Traveller101 112/112 sprawdza oddzielnie klasyczną kampanię.

Po 100 cyklach wejścia i powrotu do stacji liczba węzłów wynosiła stale 236 w dziesięciu punktach kontrolnych Solo. Od cyklu 20 do 100 pamięć statyczna silnika pozostawała w granicach 124,747–124,751 MB. Test nie mierzy długiej sesji na urządzeniu.

W serii odniesienia itch uzyskano 85/89. Trzy testy oczekiwały menu z wersji Solo. Rozdzielono oczekiwania dla obu profili, pozostawiając kontrolę Solo. W teście Nightwire zatrzymano odtwarzacze przed zwolnieniem sceny. Ostatecznie przeszło 89 podstawowych oraz dziewięć dodatkowych zestawów w każdym profilu.

## 114 • pomiary PC

[Pięć par pełnych przebiegów](trials115/frames115.csv) z naprzemienną kolejnością wersji. Godot 4.8, Mesa llvmpipe na CPU, cztery wątki, GL Compatibility, 640 × 360, jedna kamera bez XR. Sterownik zgłosił brak możliwości zmiany VSync oraz niedostępną pamięć podręczną shaderów w obu wersjach. Wartości poniżej to mediany pięciu wyników na scenę. W każdej próbie było 30 klatek po rozgrzaniu i 150 mierzonych wywołań fizyki. Kolumna „wejście” mierzy czas do pierwszego narysowanego kadru wraz z testowymi krokami. Nie mierzy opóźnienia kontrolera. MB oznacza pamięć statyczną Godot.

| Scena | Klatka mediana / P95 w ms | Logika mediana / P95 w µs | Wejście w ms | MB | Wywołania |
|---|---:|---:|---:|---:|---:|
| Stacja 101 | 20,20 / 28,76 | 18 / 72 | 579 | 96,5 | 60 |
| Stacja 115 | 21,60 / 27,75 | 19 / 78 | 633 | 97,0 | 60 |
| Peron 101 | 12,75 / 17,94 | 24 / 63 | 217 | 103,9 | 16 |
| Peron 115 | 14,16 / 20,23 | 27 / 127 | 231 | 104,5 | 16 |
| Pojazd 101 | 18,68 / 28,89 | 226 / 511 | 641 | 115,0 | 76 |
| Pojazd 115 | 19,57 / 31,89 | 198 / 439 | 652 | 115,6 | 76 |
| Ulica 101 | 13,67 / 21,87 | 250 / 810 | 99 | 115,0 | 41 |
| Ulica 115 | 14,99 / 21,81 | 212 / 521 | 105 | 115,6 | 41 |
| Panorama 101 | 17,52 / 27,60 | brak | 23 | 115,0 | 54 |
| Panorama 115 | 18,30 / 26,01 | brak | 18 | 115,6 | 54 |
| Ostatni pociąg 115 | 14,67 / 21,49 | 18 / 35 | 69 | 118,7 | 28 |

Nową misję mierzono osobno po powrocie z miasta, więc nie ma odpowiednika w 101. Wywołań rysowania w dotychczasowych scenach nie przybyło. W pierwszej serii mediana klatki klasycznego peronu wzrosła o 11,0%, P95 pojazdu o 10,4%. Na peronie rozrzut median klatki w samym 101 wyniósł 11,30–24,53 ms. Dodatkowy test wydłuża próbę do 150 klatek i 1000 kroków po rozgrzaniu. Próbki obejmują dłuższy fragment rozgrywki. Porównujemy wersje w obrębie jednej serii.

[Kontrola na dłuższych próbach](trials115/recheck115.csv) z odwróconą kolejnością startową dała następujące wyniki.

| Scena | Mediana 101 → 115 w ms | P95 101 → 115 w ms | Logika mediana 101 → 115 w µs | Logika P95 101 → 115 w µs |
|---|---:|---:|---:|---:|
| Peron | 13,20 → 13,22 | 20,09 → 22,58 | 34 → 34 | 5512 → 5864 |
| Pojazd | 21,16 → 20,71 | 30,20 → 32,30 | 222 → 207 | 542 → 503 |

**Otwarty problem wydajności.** Wzrost mediany peronu nie powtórzył się. P95 klatki na peronie jest wyższe o 12,4% przy porównaniu median P95. Kandydat miał gorsze P95 w dwóch z pięciu par. W pojeździe różnica P95 spadła do 6,9%. W obu wersjach na długim odcinku peronu występują również kosztowne kroki logiki. Klasyczny peron zachował 16 wywołań i 11 634 prymitywy. Dodatkowe obiekty Ostatniego pociągu powstają tylko w nowej misji. Brak dowodu na jedną przyczynę skoków. Przed kolejnymi efektami wskazany jest profil czasu GPU, CPU i zapisu na Quest 3S. Nie sprawdzono 72 Hz na urządzeniu ani pełnego pokoju.

## 115 • ponowne porównanie z Next

Punktem odniesienia pozostaje ten sam commit itch co w [poprzednim audycie](ULTIMATE_VS_NEXT.md). Próby obu gier używały Godot 4.8 na tym samym komputerze. Pierwszą serię Next odrzucono, ponieważ na kopii roboczej brakowało reguły importu tablicy tekstur. Po przywróceniu oryginalnego pliku importu z tej samej rewizji powtórzono sześć poleceń. Wszystkie zwróciły kod 0 bez błędów skryptów. W kopii Next nie było plików OGG i wystąpiły komunikaty o brakujących dźwiękach. Dźwięk jest wyłączony z oceny. Różne scenariusze i liczby asercji nie dają wspólnej skali wyniku.

| Kategoria | Dowód i granice porównania | Przewaga |
|---|---|---|
| Ruch rękami | Ultimate ma próbę chwytu przy przeszkodzie, Next zaliczył 14 kontroli ruchu. Brak obserwacji dłoni na urządzeniu. | Nieustalona |
| Pierwsze 10 minut | Ultimate 10,4 s do zmiany wskazówki, Next 40 kontroli wejść bez takiego samego pomiaru czasu. | Nieustalona |
| Różnorodność | Ultimate ma sześć prologów z dwiema drogami, trzy napady i 12 wypraw pilotażowych. Test Next rozróżnił 36 zasad na 36 poziomach. | Nieustalona |
| Groza | Sprawdzono reakcje na ostrzeżenia w 300 wariantach Ultimate. Brak porównania, czy gracze potrafią objaśnić przyczynę porażki. | Nieustalona |
| Gra z innymi | Wspólna decyzja na peronie i odtworzenie ramki końcowej. Brak wspólnej sesji graczy. | Nieustalona |
| Powroty | W Ultimate są 3 zakończenia i 12 sztafet z zapisem odcinka. Brak pomiaru dobrowolnych powtórek w obu grach. | Nieustalona |
| Oprawa | Ujęcia dotyczą dwóch stanów Ultimate. Nie powtarzano porównania obrazu Next w tych samych kadrach. | Nieustalona |
| Płynność i ładowanie | Dane GL dotyczą Ultimate. Przygotowanie terenu Next zajęło 41,58 s w narzędziu, co nie mierzy wejścia gracza. | Nieustalona |
| Komfort | Ultimate ma wspomaganie chwytu i napisy. Next zaliczył 176 kontroli pauzy w 15 miejscach. Brak pomiaru zmęczenia. | Nieustalona |
| Zapis i stabilność | W Ultimate przerwano rzeczywiste zapisy i odtworzono kopie. Next zaliczył 164 kontrole zapisu. Brak identycznych prób awarii. | Nieustalona |

Nie przypisano punktów za samą obecność funkcji. Nie potwierdzono celu 8/10. Brak testów porównawczych z udziałem ludzi i niezależnej oceny zrozumiałości. Przeciwnicy sygnalizują zagrożenie lokalnie, bez analizy nagrań głosu. W sztafecie wybór tego samego kodu prowadzi do tych samych reguł, ale każdy zapisuje własny wynik. W Ostatnim pociągu można podzielić czynności, lecz automatycznego podziału ról i indywidualnych rozkładów jeszcze nie ma.

## Odtworzenie

Potrzebne są Linux, Python 3 i Godot 4.8. Uruchom z katalogu repozytorium. Skrypt tworzy tymczasowe dane i usuwa tylko własny katalog. W trakcie prac polecenia testowe wykonywano także osobno. Ostatnie zmiany wizualne lampy i postaci sprawdzono w testach misji i GL po uruchomieniu serii podstawowej.

```bash
bash tools/regression115.sh
```

Dla pomiaru korzystaj z osobnych zaimportowanych kopii 101 i kandydata, na których wykonano miks i ponowny import jak w skrypcie. Ustaw OLD i NEW na bezwzględne ścieżki ich katalogów game. Próba aktualizacji dla itch przyjmuje argument 101.0.0-test.1. Każdy pomiar wymaga działającego ekranu X11. W porównaniu par zmieniaj kolejność wersji po każdym przebiegu.

```bash
bash tools/upgrade115.sh "$OLD" "$NEW" 101.0.0-alpha.1
export LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=4
export XDG_DATA_HOME="$(mktemp -d)"
for src in "$OLD" "$NEW"; do
  export BBU_SHOTS="$(mktemp -d)"
  mode=candidate
  if [ "$src" = "$OLD" ]; then mode=reference; fi
  for script in render115 recheck115 platform115; do
    godot --path "$src" --xr-mode off --audio-driver Dummy --rendering-method gl_compatibility \
      --resolution 640x360 --disable-vsync --script "$PWD/tools/$script.gd" -- "$mode"
  done
done
```

Pierwszy odbiór sprzętowy powinien objąć czytelność telefonu i lampy w obu oczach, zasięg przy grze siedzącej, zmianę dłoni, zdjęcie i ponowne założenie gogli, odsłuch sygnałów, płynność i temperaturę po dłuższej sesji. Zrozumienie ról i chęć powtórki wymagają oddzielnej próby z ludźmi.
