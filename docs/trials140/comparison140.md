# Kontrola 140 • Ultimate i Next na komputerze

**Werdykt porównawczy**. 0 z 10 kategorii z przewagą potwierdzoną zgodnie z progami planu. 10 nierozstrzygniętych. To liczba zebranych dowodów, a nie liczba porażek w grze. W każdej kategorii liczba niezależnych uczestników wynosi 0. Nie ustalono czasu ani preferencji ludzi. Do oceny VR konieczny osobny pomiar.

**Wersje**. Ultimate na gałęzi feature/ultimate-116-140, stan razem z tym plikiem. Odniesienie [Ultimate 115](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/d15b447e0789b27dadc78162178cd065b43221fe). [Next itch](https://github.com/zbyniu20/bagaboo-next/tree/53b2508a674a629bc5f8fd751dbc325645a96e72) w oddzielnym katalogu. Przy ponownej kontroli na GitHubie Next nadal wskazywał tę samą rewizję. Nie przenoszono kodu ani zasobów do Ultimate. Obie gry korzystały z Godota 4.8, XR wyłączone. Braki dźwięków w kopii Next i różne sceny uniemożliwiają wspólną ocenę oprawy.

Kolumna U / N jest orientacyjną oceną projektu w skali 1–10. Zachowuję wcześniejszą ocenę 115 jako ostrożne odniesienie tam, gdzie brakuje porównywalnego pomiaru poprawy gracza. Oceny nie wchodzą do bilansu. Każda próba licznikowa to jedno wykonanie danego zestawu na profil, chyba że podano więcej. Nie mają rozkładu między graczami.

| Kategoria | U / N | Wynik techniczny i ograniczenie | Potrzebny dowód |
|---|---|---|---|
| Ruch | 8 / 8 | U 576 prób punktu chwytu. N 14 kontroli ruchu, ciało bez uwag w teście. Różne cele. | Jeden tor, P95 o 20% niższe bez dodatkowych wyrzutów |
| Pierwsze 10 minut | 8 / 8 | U 20 uruchomień automatem. N test okna i mapy 7444 sprawdzenia. | Nowe osoby, mediana do działania krótsza o 20% |
| Różnorodność | 9 / 9 | U 36 tras z wejściem, 8 śladów działa też gdzie indziej. N własny test 36 zasad, najbliższa para 0,50. Metody niewspółmierne. | Ocena tych samych czynności i co najmniej 6 dodatkowych tras z dwiema strategiami |
| Groza | 8 / 8 | U 2400 wariantów zachowania z wymuszonym alarmem, N 21 sprawdzeń. | W 6 sytuacjach ludzie po błędzie poprawiają wynik o 15 punktów procentowych więcej |
| Współpraca | 8 / 7 | U dwie instancje itch i wspólny finał, N brak odpowiadającej próby. | Dwie osoby zamieniają się rolami w obu grach |
| Powroty | 9 / 8 | U obie strony 35 pulpitów i trzy finały pociągu. Brak wspólnej miary zainteresowania. | Dobrowolne powtórki ze zmianą strategii, różnica 20 punktów procentowych |
| Oprawa | 9 / 8 | 12 par i 6 sekwencji 115 → 140 pokazuje zmiany Ultimate. Bez anonimowego głosowania i zestawu Next. | 8/12 par i 4/6 klipów wybranych przez niezależne osoby |
| Płynność | 5 / 5 | U pięć scen, rozrzut i P95 w CSV. Brak takiej samej serii Next. | Identyczna trasa kamery i obciążenie, 15% w 4/5 scen |
| Komfort | 8 / 8 | U 480 konfiguracji Nightwire, 70 wejść jedną osią i przyciskiem. N ergonomia 2395 sprawdzeń, osobna próba zasięgu 27/232 poza zasięgiem. Odmienne urządzenia wirtualne. | Te same 12 zadań, obie pozycje i ręce, przewaga 10 punktów procentowych |
| Zapis | 9 / 8 | U 20 stanów awarii oraz 3 zabicia procesu na profil. N 164 kontrole i 3 zabicia procesu. Obie gry wznowiły zapis w tej próbie. | Identyczne granice zatwierdzenia salda i wykrycie co najmniej dwóch różnic |

## Jak interpretować kontrole Next

Lokalne testy bez XR z parametrami --headless --fixed-fps 90. W powtórce 9 z 10 procesów zwróciło kod 0. Dotyczy move, save, div, input, pauza, body, dread, guide, ergo. W logach występują brakujące dźwięki, a w części prób komunikaty o zasobach przy wyjściu. Nie zaliczam tego jako 9 czystych logów. Test reach zakończył się kodem 1 i sam zgłosił 27 elementów poza zasięgiem w dolinie na 232 sprawdzone. Nie przypisuję tej obserwacji innym wersjom Next. Poza zakresem są poprawki w Next. Test save w trybie kill=1 przerwano trzy razy, odczyt kill=2 zwracał kolejno 69, 663, 1626. To licznik próby, bez wspólnej jednostki z portfelem Ultimate.

## Trzy priorytety

1. Osiem pozostałych wspólnych rozwiązań i przestrzenne zadania w świecie. Pierwsze do zmiany są cztery ślady, które rozwiązują 01.
2. Utrzymać dwa różne miejsca pracy zespołu także w napadach i dopracować reakcje mieszkańców. Sprawdzić te same kontrakty z dwiema osobami.
3. Porównać obie gry na identycznych torach, z pełnymi zasobami, włącznie z pościgiem. Zachować osobną listę prób na Quest 3 i 3S.
