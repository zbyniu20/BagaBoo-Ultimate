# BagaBoo Ultimate 81 · wspólny port

Baza 98dbe11. Godot 4.8. Kod źródłowy bez eksportu Androida. Budżet 0 €.

## Rozgrywka

W odblokowanym Scary GTA otwórz telefon Nightwire (V lub przytrzymanie lewej gałki), następnie Misje → Scary GTA → Akcje specjalne. Do ekipy dołącz na pierwszym etapie. Pozostałe osoby mogą swobodnie jeździć.

- 12 nowych operacji, 48 etapów i 16 rodzajów czynności. Cofanie do doku, obserwacja z chodnika, regulowanie prędkości, rytm chwytów i wspólny sejf. W dwóch zadaniach czysty przejazd premiuje dodatkowe 65 punktów. Poza nimi pozostaje wcześniejszych 40 kontraktów Nightwire.
- 12 przebudowanych aren z różnymi przejściami i zniszczalnymi przeszkodami. Turkusowe strzałki przyspieszają gracza i boty, bursztynowe pasy spowalniają. Zniszczenie osłony nie usuwa ścian.
- 30 miejsc w garażu Quest. Przebudowa 18 dotychczasowych samochodów obejmuje sześć rodzin po trzy warianty, inną zwrotność, hamowanie i gabaryty. Podgląd w garażu. Kolejne egzemplarze korzystają ze wspólnych siatek.

## Synchronizacja

Koordynator sesji Quest w strefie 36 symuluje 8 samochodów, 12 przechodniów, 2 radiowozy i drona. Rozstrzyga zbiórkę trzech skrzyń, eskortę, sygnalizację, pościg i pięć typów zdarzeń. Czas dnia, pogoda, przypływ i transport portowy mają wspólną podstawę czasu. Pojazdy graczy przekazują model, lakier i parkowanie. Każdy zachowuje własny zapis. Scenariusze solowe, zakupy i prywatne wnętrza nie są wspólnym stanem.

Stan świata ma 260 bajtów na odbiorcę, do 8 wysyłek/s dla maksymalnie 6 osób i do 4 dla większych grup. To do 2080 lub 1040 B/s na odbiorcę przed narzutem sieci, poza pozycjami, dłoniami i głosem. Informacja o pojeździe powiększa komunikat ekipy z 64 do 79 bajtów. Wszyscy powinni używać tego samego wydania. Po 1,5 s bez danych klient ukrywa nieaktualnych aktorów. Przyjmowane są tylko nowsze ramki aktualnego koordynatora. Liczniki rozliczeń są przechowywane w pamięci na czas sesji. Awaryjny powrót nie wypłaca pieniędzy za ładunek.

## Weryfikacja

- 77 zestawów Godota. Powtórki po poprawkach oraz lista w testy.txt. W czystej kopii uruchomiono bash tools/check81.sh. Kontrole CITY81 964/964, VARIETY81 821/821. Testy misji podstawiają gesty i pozycje oraz sprawdzają trasę. Nie zastępują ręcznego przejścia w goglach.
- bash tools/quest_lab.sh oraz powtórki na 3 i 6 procesach przez UDP na jednym komputerze z zastępnikami SDK. Weryfikacja lakieru z zapisu, jazdy, parkowania, zdarzenia i powrotu do stacji. 30 miejsc w symulacji portu. Standardowy prywatny profil Quest ma limit 6. Próba 30 procesów starszego serwera WebSocket dotyczy oddzielnego transportu.
- 35 oryginalnych zrzutów PNG 1280 × 720, FRAMES81 50/50. Dodatkowy przebieg PLAY 36/36. Test ustawia kamerę, zdarzenia i pojazdy. City zawiera dwóch symulowanych uczestników. Mesa llvmpipe bez V-Sync. Liczniki renderowania dotyczą pojedynczych ujęć na komputerze.

Do odbioru nadal potrzebne są próby fizyczne na Quest 3 i 3S, pomiar płynności po rozgrzaniu, ruch dłoni i kontrolerów, zmiana gospodarza, przerwy w łączności i test dwóch różnych sieci. Nie sprawdzono produkcyjnych usług Meta i EOS ani podpisanego pakietu.
