# BagaBoo Ultimate 0.2.0 · Stacja 59

23 grudnia 2026 · [Kod gry i testy](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/ebb9816c00e313664692205d888cba944fe52b17) · [Poprzednia wersja](PROTOTYPE_0_1.md) · [Historia usterek](BUGFIX_LOG.md)

**Etap projektu** — grywalny prototyp Godot 4.8 i eksperymentalny eksport na Quest 3 oraz 3S. Serwer działa w testach lokalnych. Publiczny serwer nie został uruchomiony. Brak pomiarów i potwierdzenia startu na urządzeniu.

## Co gracz może zrobić

- Rozegrać Dzwonnicę, korzystając z poręczy i opóźnionego echa swojej dłoni. Wrócić do bazy, zmienić język lub skalibrować pozycję.
- Wybrać jeden z sześciu światów. Każdy ma pięć podstawowych tras i jedną ukrytą. Trasy po prologu korzystają ze wspólnych segmentów i reguł. Różnią się układem, kierunkami, wystrojem, celami i zagrożeniami. Ruch opiera się na pociąganiu rękami, z dodatkowym sterowaniem gałką. Na trasie działają punkty kontrolne i wabik.
- Odszukać siedem tropów. Każde wejście wymaga sześciu odpowiedzi. Po błędach pojawia się pomoc. W pokoju serwer przydziela indywidualne sekwencje i sprawdza każdy krok. Dołączenie do innej osoby nie omija bramki. Uczestnicy mogą tłumaczyć sobie zasadę. W trybie offline niezależne instalacje mogą wylosować taki sam układ.
- Poprawiać rekordy, zbierać ślady, odblokować dziewięć pamiątek na nadgarstek, odtwarzać trasy z pocztówek. W schronie można zmienić światło i karmić stworka. Jest też orkiestra chmur. Salon oferuje 16 krótkich lokalnych prób na dwóch tarczach.
- Zachować postępy w profilu gościa na urządzeniu. Plik station59.json ma kopię zapasową. Odznaka prologu ma też osobny zapis. Nowa sesja sieciowa ponownie sprawdza wejście do sekretów. Pieniądze online są przypisane do połączenia i znikają po rozłączeniu.

## Jedno miasto i dwa sposoby gry

W pokoju każdy wybiera sam. Obie grupy widzą te same ulice, pojazdy i fazę wody. Pełny cykl trwa 90 sekund. Najniższy obszar zalewa się na ostatnie 24 sekundy. Sieć ulic jest niewielka. Prowadzenie obejmuje przyspieszanie, skręcanie, jazdę do tyłu, hamowanie i ograniczenie do jezdni.

| Wybór | Cel | Rozliczenie |
| --- | --- | --- |
| Kooperacja | Cała grupa zbiera trzy różne skrzynie. Każdą może podjąć tylko jeden kierowca. | Serwer dzieli 900 monet po skompletowaniu dostawy między nadal obecnych uczestników kooperacji, którzy dowieźli ładunek, oraz ich aktualnych pasażerów w kooperacji. Kwoty zaokrągla w dół. |
| Swobodna gra | Własne skrzynie, wybór kierunku i czasu powrotu. Cudza dostawa nie usuwa skrzyni z twojego świata. | Tylko kierowca otrzymuje 90, 160 lub 240 monet za odpowiednią skrzynię. |

W garażu pustym autem można wybrać **Zmień kontrakt**. Do wspólnego przejazdu potrzebna jest zgoda obydwu osób. Kierowca wybiera **Zaproś / wsiądź** w odległości do 4 m. Pasażer bez ładunku potwierdza w tym samym menu. Każdy może zakończyć wspólny przejazd. Typ kontraktu pozostaje indywidualny. Offline można jeździć samemu.

## Prywatny pokój i głos

Do 30 uczestników na serwer. W tej samej strefie widać postacie, głowy i ręce, a w mieście także samochody. Członkowie w innych strefach są dostępni na liście grupy. Serwer obsługuje koncert, bramki, przejazdy i wypłaty. Sprawdza część ruchu, korzysta z pozycji zgłaszanych przez klienta. Potwory i postępy poszczególnych wypraw są w dużej części lokalne. Zaproszenie do pokoju nie gwarantuje identycznego przebiegu fabuły u wszystkich.

Odsłuch i mikrofon są domyślnie wyłączone. Włączenie mikrofonu uruchamia też odsłuch i wymaga zgody Androida. Głos przechodzi przez serwer pokoju. Słychać do czterech najbliższych mówiących osób w tej samej strefie w promieniu poniżej 14 m. Dostępne jest wyciszanie poszczególnych osób. Testowa transmisja to 12 kHz mono w ramkach 40 ms. Nie sprawdzono naturalności rozmowy, echa, odporności na słabe łącze ani uprawnień na urządzeniu.

**BoyIsGamer** jest jedyną rolą administracyjną w obrębie serwera. Dostaje wyróżniony wygląd i oznaczenie, tryb olbrzyma, niewidzialność, szybszy ruch na trasach i możliwość usunięcia uczestnika. Operator uruchamia serwer z opcją --pair w prywatnym terminalu. Jednorazowy kod dla właściwej osoby ma 10 cyfr, 120 sekund ważności i limit pięciu prób. Nie należy go udostępniać grupie. Sam nick nie przyznaje uprawnień. Po rozłączeniu rola wygasa. Nie podłączono zewnętrznego konta ani globalnej usługi tożsamości.

## Powtarzanie prób

Wymagania, import i przygotowanie prywatnego pokoju opisuje [README](../README.md). Po imporcie uruchamiaj testy po kolei z katalogu repozytorium z Godotem w PATH i aktywnym środowiskiem Pythona. Skrypty sieciowe uruchamiają własny serwer. Port 18559 musi być na czas tych prób wolny. Pełne sceny korzystają na Linuksie z testowej konfiguracji ALSA.

```bash
set -e
for test in check routes arcade session journey; do
  godot --headless --path game --xr-mode off --script "$PWD/tests/$test.gd"
done
python3 tests/port.py
python3 tests/network.py
python3 tests/full_session.py 2 city_peer.gd
python3 tests/full_session.py 30
python3 tests/full_session.py 30 traffic.gd
```

## Wyniki z 23 grudnia 2026

| Próba | Wynik | Co obejmuje |
| --- | --- | --- |
| Dzwonnica | 59/59 | Kontakt, rytm, chwyt, prolog i zapis |
| Trasy i profil | 11 969/11 969 | W tym 10 000 przypadków kodów pocztówek, 210 sekwencji bramek i odzyskanie kopii profilu |
| Salon | 64/64 | Trzy warianty i upływ czasu dla każdej z 16 prób |
| Scena aplikacji | 87/87 bez obrazu, 98/98 z renderowaniem | UI, wejścia, postacie, głos przestrzenny z danych testowych, zmiana kolorystyki aut i kadry |
| Wyprawa od zera | 74/74 | Sterowanie symulowanymi dłońmi przy krokach 1/72 i 1/90 s, wszystkie 36 zaliczeń po ponownym odczycie. Skrypt zna kolejność odpowiedzi. |
| Transport i administracja | 2, 4 i 30 klientów | Osobne procesy, odmowa 31. miejsca, uprawnienia, brak powtórnego użycia kodu, indywidualne bramki i koncert |
| Pełne sceny w bazie | 30/30 | Po 29 innych postaci, wspólny koncert, jeden nadawca syntetycznego głosu, odbiór i usunięcie obiektów po wyjściu |
| Wspólny samochód | 2/2 | Różne kontrakty w jednym mieście, wejście do auta za zgodą, rozdzielenie i zamiana trybów |
| Rozliczenie | 4 graczy serwera | Zegar symulowany. 28 bramek, wspólne 450 + 450, osobne 90 + 0, brak podwójnego naliczenia |
| Równoczesna jazda | 30/30 | 15 osób w kooperacji i 15 niezależnych. Wejście przez menu, symulowane klawisze, jazda po tę samą skrzynię i powrót. Wspólna grupa oddała jedną z trzech, każdy niezależny kierowca dostał 240 monet. |

Pierwsze pięć zestawów wykonano również na zasobach rozpakowanych z końcowego APK, w środowisku Linux z wyłączonym XR. Renderowanie programowe Mesa. Klienci sieciowi pracowali lokalnie na jednym hoście, bez renderowania obrazu VR, z limitem 30 klatek na sekundę w teście pełnych scen. Były też nieudane próby obciążeniowe opisane w historii usterek. Krótka próba ciągła wcześniejszej wersji obejmowała 3094 zmiany scen w 180 s. Wskazanie pamięci statycznej silnika zmieniło się o 256 B po rozgrzaniu. Długi test stabilności czeka na wykonanie.

## Stan wydania

Zbudowano prywatny pakiet testowy ARM64, wersja 0.2.0 (2), minimum API 29, docelowo API 36. Sprawdzono ZIP, wyrównanie 16 KiB, podpis, wpisy Androida dla gogli, obecność loadera OpenXR i zasobów. Tymczasowy podpis może uniemożliwić aktualizację poprzedniej instalacji bez jej usunięcia. Odinstalowanie grozi utratą lokalnych postępów.

**Wymagają gogli** — start, prawidłowe działanie OpenXR, kontrolery i skala ciała, komfort jazdy, zasięg rąk, powrót z uśpienia, uprawnienia i rozmowy, temperatura, pamięć i rzeczywista liczba klatek.

**Wymagają dalszych prac** — dłuższe rozdziały i pełna fabuła, swobodna fizyka wspinaczki, rozbudowane lokacje i przeciwnicy, wieloosobowe minigry, trwała ekonomia miasta i więcej zadań, synchronizacja świata i ponowne dołączanie, stała tożsamość administratora, moderacja i ochrona młodszych graczy. Brak próby na oddzielnych sieciach i wdrożenia publicznego. Nie uruchomiono usług płatnych.
