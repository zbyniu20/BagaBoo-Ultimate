# BagaBoo Ultimate 0.1.0 · Pierwszy prototyp Dzwonnicy

23 grudnia 2026 · [Kod wykorzystany do kompilacji](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/837ce0e02a6e633d118db0552a17311972a9a024) · gałąź `feature/bagaboo-ultimate-quest`

## Co można już przejść

Pierwsza scena solo zawiera dwa stroiki. Chwyt poręczy i pociągnięcie do siebie przesuwają gracza wzdłuż pomostu. Lewy stroik uruchamia echo powtarzane po czterech uderzeniach. Prawy wymaga dotyku w oknie ±0,30 s. Po trzech pomyłkach okno rośnie do ±0,48 s. Sukces otwiera most i odblokowuje ruch do Strażnika. Odznaka zostaje w lokalnym profilu. Są podpowiedzi PL/EN, pauza, anulowanie, ponowna próba i pięć syntetyzowanych tonów przestrzennych.

Strażnik to autorski model postaci niezależnej wykonany w Blenderze. Gracz ma uproszczone dłonie. Ruch działa po jednej osi, a blokada krawędzi jest regułą tej trasy. Wciąż brakuje swobodnego poruszania się, pełnych kolizji ciała i modelu gracza z animowanym szkieletem.

## Kontrola wersji testowej

| Zakres | Wynik | Dowód i ograniczenie |
| --- | --- | --- |
| Import i logika | POTWIERDZONE | Godot 4.8 stable 6b1d9928d, Linux, tryb headless. 59/59 asercji po czystym imporcie. |
| Scena solo | POTWIERDZONE w symulacji | Przejście od startu po odznakę samymi symulowanymi chwytami przy 72 i 90 krokach na sekundę. Dodatkowo próba mieszana z zatrzymaniem na zamkniętym moście, błędnym uderzeniem, pauzą i ponowieniem. |
| Dane z finalnego APK | POTWIERDZONE | Po wypakowaniu assets z podpisanej paczki uruchomiono scenę w edytorze Linux bez grafiki i powtórzono 59/59 asercji. Test nie uruchamia bibliotek Android ani runtime Questa. |
| Błąd ponownego kontaktu | NAPRAWIONY | [Regresja odrywania dłoni](BUGFIX_LOG.md), wcześniej 51/53. |
| Pakowanie | POTWIERDZONE | Godot 4.8, OpenJDK 21, SDK 36, Build Tools 36.1.0, Khronos OpenXR 1.1.65. Wyłącznie ARM64. Zweryfikowany manifest VR, śledzenie głowy, wpisy Quest 3 i 3S, loader, model, scena, skrypty i akcje. |
| Integralność | POTWIERDZONE | apksigner verify, osobny odczyt podpisów v2/v3, zipalign z parametrem -P 16, unzip -tq. Jedyny podpis testowy. |
| Sieć i głos | NIE ZAIMPLEMENTOWANO | Brak serwera, kont, mikrofonu, sesji LAN i online. W manifeście tylko dwa uprawnienia OpenXR. |
| Instalacja, start VR, sterowanie, obraz, dźwięk i komfort | WYMAGA GOGLI | Brak urządzeń. Bez pomiarów FPS, termiki i baterii. Zewnętrzne rendery Blendera mają inne oświetlenie. |

## Plik do lokalnej instalacji testowej

- Nazwa pliku prywatnego `BagaBoo-Ultimate-Quest-0.1.0.apk`
- Identyfikator `com.zbyniu20.bagabooultimate`, wersja 0.1.0, kod 1
- Rozmiar 27 844 889 B
- SHA-256 `f57e817273ac1c72af43d016ca5f8a854e8a1a008318b9d41162ba211c9f84ef`
- SHA-256 certyfikatu testowego `4711fd2770f19a450f4e92b83d44c02886dfaf1a5c43ae378b7d4b449aeddca0`
- Podpis tymczasowy służy wyłącznie do prób. Kolejny klucz może wymagać odinstalowania aplikacji, co usuwa jej lokalny postęp. Nie użyto kluczy innych projektów.
- Instrukcja kompilacji znajduje się w [README](../README.md). Po uzyskaniu dostępu do własnych gogli z aktywnym trybem dewelopera i autoryzowanym połączeniem USB można użyć `adb install BagaBoo-Ultimate-Quest-0.1.0.apk`. Instalacja pozostaje niesprawdzona.

## Zakres dalszych prac

Rejestr pierwowzoru na 170e5d5f450a77b800a180521e5cdbd8daed9e9d ma 6 wpisów hub, 21 level, 11 game i 1 virtual. Sprawdzono rejestr oraz wybrane fragmenty ruchu, ustawień i listy testów. Pełny audyt pozostaje otwarty. Oryginał nie został zmieniony.

Docelowy projekt to 7 stref, 36 poziomów, 16 minigier, 16 istot, 24 gadżety i 200 kosmetyków. Obecny prototyp stanowi fragment pierwszego rozdziału. Nie zaliczono całego poziomu ani trybu sieciowego. Brak płatnych usług i nowych kosztów.

1. Po wznowieniu sprawdzić gałąź i uruchomić testy z README. Dodać kalibrację wysokości i zasięgu, pozycję siedzącą oraz ochronę głowy i dłoni przy ruchu poza osią poręczy.
2. Rozszerzyć echo jednego dotyku do 12-sekundowej sekwencji zdarzeń „Sztafeta przez czas”. Dodać Słuchacza, który uczy się rytmu, i alternatywną trasę.
3. Przygotować test dwóch klientów, scenę obciążeniową, kolejne światy i pełny model gracza. Zadania „Pocztówki z jutra” oraz „Orkiestra chmur” są na etapie projektu.
4. Na Quest 3 i 3S sprawdzić instalację, zimny start offline, obraz obu oczu, Touch, małą przestrzeń, pauzę, utratę śledzenia, zapis i dłuższe obciążenie. Częstotliwość symulacji w testach nie stanowi pomiaru FPS.
