# Czytelność w Północy i podczas jazdy

W telefonie wybierz **Nightwire → Ustawienia → Większe napisy**. Na komputerze telefon otwiera klawisz V, w VR przytrzymanie lewej gałki. Przełącznik ma etykiety w ośmiu językach. Rozmiar zostaje zapisany w profilu. Domyślnie obowiązuje rozmiar standardowy.

W Północy podpowiedzi mają ciemne tło dopasowane do liczby i szerokości wierszy. Przy tej samej odległości od kamery nominalna skala liter wzrosła o 46% w trybie standardowym i o 88% przy większych napisach względem wcześniejszej wersji. Bardzo długie słowo może spowodować zmniejszenie tekstu. Napisy przy celach i ostrzeżenia mają mocniejszy kontur. Po przeglądzie kadrów odsunąłem napis o 9 cm od pręta znacznika, który przecinał cyfry. Ściany nadal przesłaniają znacznik.

Na trasach miejskich oba dolne wiersze mają więcej miejsca i ciemniejsze tło. Rozmiar czcionki informacji o zadaniu wzrósł z 44 do 47 lub 54, a legendy z 40 do 42 lub 48. Po wyjściu z przejazdu wraca układ menu.

## Sprawdzenie na PC

Godot 4.8, profil itch, wyłączony XR, OpenGL Compatibility, Mesa llvmpipe, 1280 × 720. Kadr w każdej z trzech lokacji Północy po 3,7 s bez ruchu. Kadr w tunelu po 2 s jazdy. W grze działała zwykła kamera. Wywołania rysowania w poszczególnych kadrach przedstawia tabela.

| Kadr | Wcześniej | Standard | Większe napisy |
|---|---:|---:|---:|
| midnight0 | 21 | 22 | 22 |
| midnight1 | 19 | 20 | 20 |
| midnight2 | 21 | 22 | 22 |
| road | 52 | 52 | 52 |

Test `legible101` zaliczył 76/76 sprawdzeń bez obrazu oraz 84/84 przy zapisie ośmiu kadrów. Sprawdza wybór w ustawieniach, ponowny odczyt zapisu, dopasowanie tła, kolejność warstw, zawijanie polskiego tekstu oraz powrót do menu. Osobno wykonano testy `midnight101` 179/179, `mastery101` 1091/1091, `input80` 8/8 i `guide65` 28/28.

Uruchom z katalogu repozytorium. Zmienna ITCH oznacza ścieżkę do przygotowanego profilu itch, a OUTPUT ścieżkę do istniejącego katalogu na kadry.

```sh
godot --headless --path "$ITCH" --xr-mode off --script "$PWD/tests/legible101.gd"
godot --path "$ITCH" --xr-mode off --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --script "$PWD/tests/legible101.gd" -- "$OUTPUT"
```

Dla wersji sprzed poprawki użyj starej kopii projektu i obecnego skryptu testu. Dopisz `before` po argumencie OUTPUT. Test wykona tylko przebieg porównawczy z czterema kadrami.

**WYMAGA GOGLI.** Sprawdź w Quest 3S oba rozmiary przy ruchach głowy i z bliska, widoczność obuoczną celu przy patrzeniu pod kątem oraz wpływ dodatkowego tła na czas klatki. Liczby z PC nie określają płynności gry w goglach.
