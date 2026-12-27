# BagaBoo Ultimate 82 · wydanie źródłowe dla itch.io

Stan z 27 grudnia 2026. Godot 4.8, budżet wydany 0 €. Baza 80 to 98dbe11. Etap 81 to 5c75cda. Wersja 82.0.0-test.1, kod 182. Lokalna gałąź feature/ultimate-82-itch. Brak eksportu, podpisywania, publikacji, Actions i zmian w main.

## Co gracz dostaje

Na Stacji 59 wejdź w **Ekipa i głos → Zaloguj • BagaBoo**. Pierwsze użycie funkcji sieciowych w sesji wymaga ponownego wyboru tej samej czynności jako deklaracji pełnoletności. To tymczasowy warunek testów tej edycji. Nie potwierdza wieku w usłudze Meta. Zasada dotyczy także logowania. Nie stanowi zmiany docelowej grupy wiekowej gry.

- Wpisz dotychczasowy nick i hasło do konta BagaBoo. Wybierz OK po każdym polu. Strzałka ⇧ zmienia zestaw znaków. Na planszy symboli można na 4 sekundy pokazać hasło albo wrócić do nicku. B anuluje. Po zalogowaniu w panelu jest opcja wylogowania. Klawiatura ekranowa udostępnia litery łacińskie bez znaków diakrytycznych, cyfry, spację i symbole ASCII. Hasła spoza tego zestawu wymagają dalszego rozszerzenia obsługi VR.
- Można też grać jako gość. Na stacji gospodarz tworzy pokój Wi-Fi. Znajomym udostępnia prywatnie adres IPv4 i ośmiocyfrowy PIN. Pozostali wybierają dołączenie, wpisują adres oraz PIN. Potrzebują tej samej wersji i wzajemnej łączności UDP w zaufanej sieci lokalnej. PIN ogranicza dołączenie. Ruch ENet w LAN nie jest szyfrowany. Bez przekierowywania portów.
- Do wspólnego portu wszyscy muszą mieć własne odblokowanie oraz zagłosować w oknie 15 s. Zakończ bieżącą aktywność. Nowi gracze dołączają na stacji. Po utracie gospodarza następuje wyjście z pokoju. Próba ponownego połączenia ma sens po powrocie gospodarza z tym samym adresem i kodem. Nowy pokój otrzyma nowy kod.
- W porcie otwórz Nightwire, potem Misje → Scary GTA → Akcje specjalne. Dołącz do ekipy na pierwszym etapie. Pozostałe osoby mogą swobodnie jeździć.

## Miasto, samochody i areny

Etap 81 dodaje 12 operacji z 48 etapami i 16 rodzajami czynności. Pozostało 40 wcześniejszych kontraktów. Przebudowa obejmuje 12 aren i 18 z 30 samochodów, z różnymi gabarytami, prowadzeniem i hamowaniem. Szczegóły opisano w [raporcie 81](../stage81/Raport.md).

Gospodarz prowadzi ruch 8 samochodów, 12 przechodniów, 2 radiowozów i drona. Rozsyła stan skrzyń, eskorty, pościgów, zdarzeń i sygnalizacji. Wspólna jest podstawa czasu dla pogody, pory dnia i przypływu. Widać pojazdy graczy, lakier i parkowanie. Zakupy, zapisy, wnętrza prywatne i scenariusze indywidualne pozostają lokalne. Stan miasta ma 260 bajtów na odbiorcę przed opakowaniem transportowym. Powyżej 6 osób częstotliwość spada z maksymalnie 8 do 4 aktualizacji na sekundę. Dane o ruchach graczy dochodzą osobno. Koszt przekazywania pozycji wzrasta wraz z liczbą uczestników.

## Tożsamość i prywatność

Kontrakt sprawdzono w [BagaBoo](https://github.com/zbyniu20/bagaboo/blob/170e5d5f450a77b800a180521e5cdbd8daed9e9d/core/auth.js) oraz [Next](https://github.com/zbyniu20/bagaboo-next/blob/53b2508a674a629bc5f8fd751dbc325645a96e72/game/src/net/admin.gd).

1. Klient wysyła nick i hasło przez HTTPS do /login w bagaboo-api.bagaboo-api.workers.dev. Przekierowania są wyłączone. Obsługuje anulowanie, błędne dane, blokadę prób i timeout.
2. Odpowiedź musi zawierać token. Następnie klient żąda /vouch i sprawdza podpis ES256, nick, przeznaczenie, świeżą liczbę losową oraz termin ważności. Klucz weryfikacyjny jest publiczny. Konto nie powstaje lokalnie.
3. Zalogowany uczestnik uzyskuje osobne potwierdzenie dla miejsca w pokoju. Hasło i token sesji nigdy nie trafiają do gospodarza. Gospodarz sprawdza podpisany dokument i rozsyła nazwy. Własny nick gospodarza pochodzi z jego lokalnie potwierdzonej sesji. Klienci ufają gospodarzowi w zakresie oznaczeń nad postaciami. Nazwa nie nadaje uprawnień administracyjnych. Przy braku potwierdzenia zostaje numer gracza.
4. Hasło nie jest zapisywane. Token jest tylko w pamięci, do wylogowania, zakończenia sesji lub upływu godziny. Po ponownym uruchomieniu wymagane jest logowanie. Next dodatkowo przywraca sesję. Ultimate nie kopiuje zapisów, uprawnień ani haseł z urządzeń graczy. Brak rejestracji, zmiany hasła i międzywersyjnych pokoi.

Zastosowano ten sam serwis kont oraz własne identyfikatory odbiorcy potwierdzenia. Nie użyto prawdziwego konta i nie wykonywano żądań do działającej usługi. Akceptacja identyfikatorów Ultimate przez produkcyjny serwer i poprawność odpowiedzi wymagają testu na kontrolowanym koncie. Sprawdzić również zgodę operatora na wykorzystanie usługi przez tę edycję i informacje dla użytkowników przed publicznymi testami.

## Warianty i testy

W katalogu źródeł wykonaj poniższe polecenia z Godot 4.8, Pythonem 3.10+ i Bash. Ścieżka docelowa musi być nowa.

```bash
bash tools/check82.sh
python3 tools/itch82.py ../Ultimate82-itch
```

Drugie polecenie tworzy oddzielny projekt źródłowy Godota. Otwórz jego project.godot. Zwykły katalog game uruchamia dotychczasowy wariant. Identyfikator itch.io to com.zbyniu20.bagabooultimate.itch. Osobny zapis. Brak zależności od kont Meta/Epic w tej ścieżce gry. W przyszłym procesie przygotowania manifestu wariant wymaga BBU_ITCH=82. Weryfikacja XML obejmuje osobny pakiet i dostawców danych, INTERNET, zakaz mikrofonu, kopii zapasowej, debugowania i ruchu HTTP bez TLS. Sprawdzono XML w pamięci. Plik instalacyjny nie powstał.

Model połączeń bazuje na prywatnym pokoju gospodarza. W podstawowym profilu działa LAN. Eksperymentalna ścieżka internetowa wykorzystuje sygnalizację PeerJS przez WSS, STUN Google i Twilio oraz WebRTC. Domyślnie pozostaje ukryta. Wariant z --webrtc-dir wymaga sprawdzonej biblioteki ARM64 i NOTICES.txt. Narzędzie jedynie sprawdza podstawową strukturę i dołącza pliki dostarczone przez operatora. Brak TURN, migracji hosta i głosu w itch.io. Przy korzystaniu z internetu sygnalizacja ujawnia usłudze m.in. kod pokoju w identyfikatorze i dane potrzebne do nawiązania połączenia. Nie uruchomiono tej ścieżki przez internet. Nie potwierdzono kosztów ani dostępności infrastruktury dla publicznego wydania. Wariant Meta/EOS zachowano osobno.

[Wyniki](testy.txt) obejmują testy w Godocie na komputerze. 30 końcówek ENet na pętli lokalnej sprawdza protokół. Trzy instancje sceny sprawdzają rozgrywkę. Oddzielny test 3 i 6 procesów z zastępnikami SDK dotyczy profilu Quest. Starszy serwer WebSocket ma własny test 30 procesów. Wyników tych testów nie należy sumować. Galeria zawiera 35 ujęć scen z etapu 81 i 4 ujęcia interfejsu 82. Kamera i dane rozgrywki są przygotowane przez skrypty testowe. Ujęcie miasta ma dwóch symulowanych graczy. Renderowanie na komputerze w Mesa llvmpipe.

## Warunki wydania testowego

- Na fizycznych Quest 3 i 3S sprawdzić świeżą instalację, aktualizację, wznowienie po uśpieniu, tutorial, skalę interfejsu oraz sterowanie dłońmi i kontrolerami. Zmierzyć opóźnienie CPU/GPU, pamięć, temperaturę i zgubione klatki po co najmniej 30 minutach jazdy i walki. Dla 72 Hz na klatkę przypada około 13,9 ms.
- Sprawdzić prawdziwe konto testowe w obu grach, poprawny i błędny login, anulowanie, wylogowanie, odrzucenie przeterminowanego potwierdzenia i widoczność nicku u drugiego gracza. Bez przesyłania haseł i tokenów w raportach.
- Wykonać próbę 2, potem 4–6 urządzeń w LAN, odłączenie, ponowne dołączenie i utratę gospodarza. Dopiero po pomiarach zwiększać grupę. Odłożyć zapowiedź internetu do sprawdzenia połączenia między różnymi sieciami oraz utraty sygnalizacji.
- Przed dystrybucją sprawdzić podpis, uprawnienia, prywatność, zasady udziału testerów i zgodność tekstu strony z zawartością faktycznego pliku. Projekt nie przeszedł odbioru sprzętowego ani produkcyjnego.
