# Próba I • 102–106 • Ostatni pociąg

Gałąź feature/ultimate-102-115 od 9284bc5. Kod źródłowy Godot 4.8. Numer próby jest numerem etapu. Ustawienia eksportu i identyfikatory aplikacji bez zmian.

## Wejście i zasady

Po Dzwonnicy w ćwiczeniach odsłaniane jest imię z biletu. Po dłuższej bezczynności pojawia się demonstracja rytmu. Na stacji wybierz Nightwire → Misje → Północ → Ostatni pociąg. Na komputerze V, strzałki i Enter. Wybierz bilet, przestaw zwrotnicę i skieruj lampę na odpowiedni tor. L/R to chwyty lub Q/E. W VR opuść zaciśniętą dłoń, przy lampie wykonaj ruch w bok. A lub spacja pozwala ustawić stronę pozycją przy dźwigni i zatrzasnąć lampę. Z dala od celu przytrzymaj A przez 0,6 s i puść, aby odciągnąć Konduktora na przeciwną stronę. Przejdź wybranym torem. Zabierz Mirę albo omiń ją i wejdź do pociągu. Trzy finały dają po 75 XP raz, wliczając premię za znacznik. Po ratunku tunelem następne podejście ma szersze przejście. W wersji próbnej skutki widać w liczniku historii i na peronie. Brakuje dekoracji w hubie.

## Sieć

Na itch uczestnicy tego samego pokoju wybierają tę samą historię. Jeden bierze bilet, inny może obsłużyć lampę, odciągnąć strażnika albo ratować. Gospodarz rozstrzyga wejścia, pozycję przeciwnika, odnowienie, tor i wynik. Stan podróżuje w rozszerzeniu ramki pozycji, a nie w profilu gracza. Zwykła Północ pozostaje lokalna. Host musi grać w tę samą misję. Nie ma oddzielnych widoków dla dyspozytora ani automatycznego doboru ról.

## Sprawdzenie i ograniczenia

- 102. Wstępny przebieg na itch ze źródeł 101 uzyskał 85/89. Headset, safety i ultimate zakładały menu Solo, a night_wire zgłosił pozostawione zasoby. Pełny przebieg referencyjny planowany ponownie z odizolowanego drzewa Solo. Pierwszą kopię roboczą Solo odświeżono przed końcem serii, więc nie jest czystym pomiarem. Render GL 640×360 na CPU uruchomił się bez pamięci podręcznej shaderów. Nie wyciągam z tego wniosków o FPS w goglach.
- 103. Arrival101 18/18, wejścia symulowane. Brak próby z ludźmi. Test nie mierzy czasu nauki ani rozumienia wskazówek przez nowych graczy.
- 104–105. Nowy test w obu profilach 47/47, w tym 4 przejścia bez ustawiania pozycji, błędna lampa, powtórzenie nagrody, odczyt z dysku, gesty i utrata śledzenia. Naprawiono naliczanie XP od wcześniej zdobytych znaczników. Próba 2/4/5 sprawdza logikę jednej drużyny i odtworzenie ramki na replice w jednym procesie. Nie jest pełną próbą połączenia ani awarii sieci. Bot zna położenie celów.
- 106. Oświetlony bilet, dźwignia, obracana lampa, cień, ruchomy pas światła, sygnały przestrzenne i ikony. GL 59/59 z zapisem 12 obrazów. Po obejrzeniu pierwszych ujęć poprawiono zasłanianie kamery przy lampie i dodano nadruk na bilecie. Potrzebny odsłuch w VR. Test nie stanowi oceny jakości przez graczy.

[Wyniki Solo](trials115/solo106.txt) · [itch](trials115/itch106.txt) · [GL](trials115/render106.txt)

Po imporcie, miksowaniu i ponownym imporcie według TEST101.md uruchom w katalogu repozytorium polecenie poniżej. STAGE wskazuje rodzica przygotowanego katalogu game. Do testów używaj osobnego katalogu danych.

```sh
python3 tools/suites101.py "$STAGE/game" train106 midnight101 arrival101 play80
```
