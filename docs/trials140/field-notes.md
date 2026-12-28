# Kontrola ręczna na PC

Dwa warianty źródłowe. Do testów użyto Godota 4.8, wyłączonego XR, osobnych katalogów danych i lokalnego renderera programowego. W checkoucie źródłowym najpierw zaimportuj projekt w osobnym katalogu. Kopię itch przygotowuje istniejące narzędzie tools/itch82.py. W testach nie było połączenia z produkcją, eksportu, migracji prawdziwego konta ani wysyłania zaproszeń.

## Gdzie sprawdzić zmiany

1. Na czystym profilu obserwuj Dzwonnicę przez chwilę, potem samodzielnie zwolnij bijak. Po powrocie na stację otwórz V. Na ostatniej stronie znajdziesz wznowienie, ostatni trop i pokaz gestu, zależnie od bieżącego zadania.
2. Misje → Sygnał 59 → 01. Używaj Q/E z puszczaniem lub osi z przyciskiem. Lewa strona daje ochronę, prawa odciąga zagrożenie. Przy alarmie puść obie strony i odczekaj albo przytrzymaj wskazaną. Po rozwiązaniu przejdź szlak. Sprawdź symbol na stacji.
3. Uruchom 15, po pierwszym potwierdzeniu wyjdź. Po ponownym wejściu wybierz tę samą stronę. Sprawdź zachowanie po błędzie, po przerwaniu i po powrocie. W 26 przytrzymuj sterowanie i puść w zaznaczonym paśmie. Dla 30–35 odblokowania są lokalne. Stan 00 i 01 nie ma częściowego zapisu pulpitu.
4. W Północy wybierz Ostatni pociąg. W itch w lokalnym pokoju jedna osoba bierze bilet, druga ustawia zwrotnicę. Uzgodnijcie stronę lampy. Za przejściem odciągnijcie Konduktora, zabierzcie Mirę i wsiądźcie. W Solo cały przebieg da się wykonać samodzielnie.
5. Na profilu z odblokowanym miastem sprawdź każdy z trzech węzłów i wróć po przerwaniu decyzji. Przy Molo zaparkuj uszkodzone auto przy naprawionym warsztacie. W menu sprawdź pozostały czas. Przy specjalnym napadzie wybierz L lub R dla alternatywnej drogi. Pieniądze za to samo zakończenie awarii powinny być doliczone raz.

## Co obejmują dowody

- [Solo](solo140.txt) i [itch](itch140.txt). Kontrole z 89 zestawów, 17 dodatkowych i jednej próby układu. Powtórki po poprawkach pokazane osobno. Po dodaniu skrótów na ekranie domowym ponownie sprawdzono wejście przez V. Po ostatnim skróceniu trzech tekstów w menu powtórzono kontrolę języków, układu i czytelności. Kolejność zestawów zależy od czasu wykonania.
- [Pamięć](memory140.csv) obejmuje statyczną pamięć Godota i liczbę węzłów po powrocie do stacji co dziesięć cykli. To nie jest zużycie pamięci GPU ani całego procesu.
- [Przejście LAN](loop130.txt) pokazuje osobno fazę obu klientów, tor, Mirę i położenia. Widok w grze po stronie klienta zależy od danych gospodarza. Test w jednym procesie z dwiema instancjami korzysta z osobnych dzienników.
- [Porównanie pod obciążeniem](load140.csv) i [kontrola po zakończeniu pozostałych testów](perf140.csv). Pierwsza seria służy wykryciu ryzyka. Przy obciążeniu równoległym wersje miały zmienne warunki. Podczas tej serii poprawiono animację łokcia i widoczność pulpitu. W próbkowanych scenach nie włączano pulpitu. Druga seria korzysta z końcowych skryptów.
- Porównanie obrazu dotyczy wejścia na tę samą trasę w starszym wydaniu oraz w opcjonalnym wariancie. Na lewo 115, na prawo 140. [Trasy 01, 05 i 10](stills-0.jpg), [15, 20 i 25](stills-1.jpg), [03, 07 i 13](stills-2.jpg), [16, 23 i 26](stills-3.jpg). [Nagranie](motion.mp4) zawiera sześć dwusekundowych próbek w kolejności pierwszych dwóch arkuszy. Każda strona pary pochodzi z klatek Godota. Obraz 960 × 270, 12 klatek/s, bez ścieżki audio. Szybkość odtwarzania jest ustalona przy zapisie i nie służy do oceny wydajności.

## Odtwarzanie testów

Użyj kopii projektu z odrębnymi katalogami danych. To polecenie sprawdza treść skryptów, uruchamia zestawy w izolowanych katalogach, próby przerwania procesu i na końcu dwie instancje lokalne tylko w profilu itch.

```bash
bash tools/verify140.sh /tmp/solo140/game /tmp/itch140/game
```

Na komputerze z działającym ekranem GL uruchom osobno pomiary porównawcze w nowym katalogu. Przedtem zaimportuj obie wersje Solo. Nie uruchamiaj równolegle regresji. Surowe logi powstaną obok tabeli.

```bash
python3 tools/bench140.py /tmp/solo115/game /tmp/solo140/game /tmp/measurements140
```
