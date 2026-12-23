# BagaBoo Ultimate • Multi-Stage 21 • Night Signals

23 grudnia 2026 · Gałąź `feature/ultimate-21-night-signals` · Godot 4.8 · Budżet wykorzystany 0 €

**Stan** — kod i testy lokalne. Do testów w goglach potrzebna jest osobna kompilacja prywatna. Nie powstał podpisany APK 115. Nie zmieniano produkcji, paneli dostawców ani gałęzi głównej. Nie uruchamiano GitHub Actions.

Bazą jest [stan 114](../docs/QUEST_PRIVATE_114.md) z commitu `d23aea37418cacf77d42fe24164fc0513fd52810`. Zmiany w grze obejmują wspólne źródła Godot. Profil Quest Online ma teraz wersję 21.0.0-alpha.1, kod 115 i protokół 3. Zostawiono dotychczasowe oznaczenia bazowego profilu solo 111 i narzędzia diagnostycznego 112. Nie należy traktować starej binarki jako wersji 21.

## Jak zacząć bez zdradzania zakończenia

1. Na stacji wybierz **Expeditions → Undertow**. Poziomy są dostępne osobno. Wybierz lokalizację, wykonaj trzy zadania i odszukaj wejście. Przy złotym znaku naciśnij A lub spację. W niektórych miejscach trzeba najpierw znieruchomieć lub wykonać trzy impulsy.
2. Jeśli masz odblokowany Port, otwórz telefon przez **Pause → Phone**, X na lewym kontrolerze lub P na klawiaturze. Gałka albo strzałki przewijają listę. A lub Enter wybiera. B lub Escape cofa. X albo P zamyka ekran.
3. Zacznij od **Dead letters**. Pierwsza pozycja ustawia cel kolejnego rozdziału. Wysiądź z auta i szukaj sygnału na piechotę. Po odkryciu przesłuchaj **Night radio**. Zebrane echa z **Signal scanner** mają drugi sens w **Ghost dial**.
4. W **Underworld** wybierz jedną z dziesięciu bram. Mapa wskazuje wybrany punkt i pozycję gracza. Do wejścia użyj A lub spacji na piechotę po zakończeniu innych aktywności. Mapa daje kierunek i odległość w linii prostej. Gracz wybiera ulice samodzielnie.

## I. Wspólny Port i głos

- Prywatny tryb EOS A/B otrzymał przejście ze stacji do Portu. Każda osoba odblokowuje miasto na własnym profilu i potwierdza przejście osobno. Wiadomość drugiego klienta nie zapisuje odblokowania. Wersja 3 używa odrębnych nazw połączenia i pokoju.
- Pakiet stacji zajmuje 69 bajtów. W Porcie 76 bajtów obejmuje też kąt pojazdu, model, flagi, postęp przekaźnika i fazę przypływu. Odbiornik sprawdza nadawcę, generację, numer kolejny, rozmiar i zakres pól. W mieście współrzędne partnera nie są odbijane jak przy stole na stacji.
- Kierowca i zwiadowca mogą poruszać się niezależnie lub uzgodnić przejazd. Pasażer podąża za autem z ograniczeniem tempa i zachowuje kontrolę kierunku patrzenia. Brak nowej pozycji, oddalenie, ukrycie partnera lub niedozwolony punkt przerywają przejazd. To uproszczone podążanie za kierowcą. Nie ma pełnej wspólnej symulacji zawieszenia i kolizji.
- **Night relay** wymaga obu osób przy czterech kolejnych punktach. Współpraca nie nadaje uprawnień, pieniędzy ani trwałych odblokowań. Ruch cywilów, ekonomia, tropy, wnętrza i postępy fabularne pozostają lokalne. Wnętrza są dostępne po wyjściu z pary.
- Głos przestrzenny pozostaje opcjonalny. Mikrofon wymaga świadomego włączenia, zgody i chwytu. W telefonie i menu pauzy nadawanie zostaje przerwane. Zakończenie sesji usuwa partnera i audio. Nie zweryfikowano działania systemowego okna uprawnień, połączenia RTC ani opóźnienia między goglami.
- **Granica dostępności** — prywatna warstwa natywna nadal dopuszcza dwa zatwierdzone konta dorosłych. Próby 30 klientów dotyczą istniejącego lokalnego serwera i symulacji pakietów. Nie ma publicznego pokoju EOS na 30 osób. Nie wdrażano serwera. Dostarczenie zgłoszenia moderatorowi pozostaje niedostępne.

## II. Horror i laboratorium

| Lokalizacja | Zadanie |
| --- | --- |
| Terminal Zero | Odtwórz odprawę zaginionego lotu |
| Floodlight Stadium | Przywróć światło na trybunach |
| Mercy Hospital | Przywróć puls |
| Afterhours Mall | Opuść rolety po zamknięciu galerii |
| The Dry Aquarium | Napełnij zbiorniki |
| Dead Letter Office | Ostempluj niedostarczone listy |
| Kiln Nine | Schłodź piece |
| The Sunken Choir | Dostrój chór |
| The Wax Ferry | Odtwórz pasażerów z wosku |
| Last Transmission | Przerwij transmisję |

Każda lokacja ma własny obrys, kolorystykę i obiekty 3D. Scenariusze korzystają ze wspólnej mechaniki trzech interakcji i powrotu do wyjścia. Graf przejść i kolejność punktów zmieniają się przy wejściu. Ten sam graf obsługuje pościg i wskazówki. Zagrożenie reaguje zależnie od odmiany na ruch, spojrzenie lub bezruch. Losowe zdarzenia ujawniają pozycję, przyspieszają przeciwnika albo chwilowo go zatrzymują. Złapanie cofa etap i odsuwa przeciwnika bez przenoszenia kamery.

Laboratorium na stacji korzysta z istniejącego projektu potwora. Aplikacja **Monster lab** w Porcie pozwala niezależnie zmieniać sylwetkę, tempo i regułę polowania. Stacja zapisuje najlepszy czas z karą 5 s za schwytanie. Za pierwsze zaliczenie danej bramy w Porcie otrzymuje się 95 jednostek waluty gry. Ukończenie poziomu na stacji nie otwiera ukrytego miasta.

## III. Nightwire, miasto i sekrety

Telefon zachowuje aparat widm, SOS i lokalizację auta. Dziesięć nowych aplikacji działa w grze bez połączeń z numerami telefonów i bez zapisywania obrazu z urządzenia.

| Aplikacja | Funkcja |
| --- | --- |
| Night map | Dziewięć dzielnic, wskaźnik położenia i cel GPS |
| Dead letters | Sprawa w dziewięciu częściach i archiwum |
| Signal scanner | Wyciszenie wskazówek, ostatnia wiadomość i zebrane echa |
| Underworld | Wybór bram i oznaczenia ukończenia |
| Monster lab | Trzy parametry w trzech wariantach |
| Real estate | Zakup trzech biznesów i odbiór dochodu po zleceniach |
| Identities | Trzy tożsamości i jedna zmiana poza zasięgiem wzroku na pościg |
| Dispatch | Zlecenia dzielnicowe, poziom alarmu i reputacja |
| Night radio | Syntetyczne melodie i ukryta audycja |
| Ghost dial | Zagadka oparta na dziewięciu odkryciach i trwała niespodzianka w mieście |

Alarm ma pięć poziomów. Poziom wpływa na tempo radiowozu i obecność drona w pościgach dzielnicowych. Reputacja wpływa na zachowanie pieszych, dostępność eskorty i wypłatę. Przebranie zmienia reguły wykrycia i kontaktu, bez zmiany modelu ciała. Nieruchomości to trzy udziały w biznesach z osobnym saldem. Nie są to mieszkania do umeblowania. Nowe obiekty miasta to oznaczone bramy prowadzące do proceduralnych wnętrz, bez pełnych zewnętrznych modeli kompleksów.

### Porównanie z wcześniejszym BagaBoo

| Element | Oryginał WebXR | Ultimate 21 |
| --- | --- | --- |
| Punkty dla podpowiedzi | 42, m.in. skoki i graffiti | 45 nowych, w tym 9 listów, 9 easter eggów i 27 interakcji środowiskowych |
| Wskazówki | Kontrola co 0,5 s, odstęp 25 s, wiadomość przez 60 s | Te same czasy w aktywnej rozgrywce na piechotę. Promień wykrywania 26 m |
| Priorytet | Kolejny krok sprawy przed innymi znaleziskami | Kolejny list, następnie najbliższy dostępny sygnał |
| Powtórki | Raz na punkt na sesję | Raz na punkt na sesję. Odkryty punkt milczy także po ponownym uruchomieniu |
| Informacja | Krótki komunikat, dźwięk i wibracja | Komunikat, ekran telefonu, sygnał i impuls XR z uwzględnieniem łagodnych efektów |
| Dodatkowa zagadka | Osiem easter eggów w opisie oryginału | Dziewięć ech, lokalne wybieranie numeru, zmiana motywu po 45 odkryciach |

Porównanie dotyczy mechaniki opisanej w dokumentacji poprzedniej gry. Nie przeprowadzono porównania obrazu na dwóch urządzeniach. Nowy profil uruchamia się po angielsku. Nazwy dziesięciu aplikacji mają osiem wariantów językowych. Część nowych komunikatów, listów i poleceń pozostaje po angielsku również przy innym języku interfejsu.

## Testy i ograniczenia

| Próba | Wynik |
| --- | --- |
| Nightwire i Undertow | 989/989, w tym 640 wariantów grafu, 45 odkryć, odczyt zapisu, obie drogi wejścia, pościg i ekonomia |
| Logika Quest A/B | 517/517 z atrapą mostu i symulacją ruchu sieciowego. Nie korzysta z usług Epic |
| Symulacja 30 klientów Portu | 43 116 wysłanych pakietów, 1736 celowo utraconych, 816 spóźnionych odrzuconych. Modelowane p50/p95 wyniosły 189/280 ms |
| Pełne sceny Godot na serwerze lokalnym | 2 klientów w Porcie, 30 w sesji wspólnej i 30 w ruchu miejskim. Końcowe przebiegi bez błędów |
| Podróż, sterowanie, pierwsze uruchomienie | Journey 98/98 przy krokach 72 i 90 Hz, Harbor XR 342/342, First install 51/51. To testy wejść, nie pomiar FPS |
| Kontrole projektu | 8 testów konfiguracji prywatnej, 16 testów narzędzi USB z atrapami, testy bezpieczeństwa i języka. Sprawdzono język startowy przy polskim i niemieckim języku systemu |
| Pakowanie | Zestawy zasobów Quest ID i Quest Online kontrolowane oddzielnie. Brak podpisu APK i bibliotek producentów w tej próbie |

Próby wykonano na kolejnych wersjach w trakcie prac. Uruchomiono też 35 dotychczasowych zestawów Godot ze źródeł. Test podróży przekroczył pierwszy limit 130 s przy równoległym obciążeniu i przeszedł osobno. Pierwsza próba ruchu 30 aut na wyjściu ALSA przekroczyła limit. Powtórka na prywatnym wyjściu PulseAudio zakończyła się prawidłowo. W teście prywatnym poprawiono izolację zapisu, aby ponowne użycie numeru procesu nie dawało odblokowanego Portu. Sprawdzono też, że ukrycie partnera pozostaje aktywne po zmianie strefy.

### Głos lokalny

Końcowa próba WSS na pętli zwrotnej używała 30 klientów i syntetycznego dźwięku po 10 s na wariant. Do jednego słuchacza trafiają maksymalnie cztery najbliższe strumienie. Wartość p95 dotyczy odstępów między aktualizacjami stanu pokoju.

| Aktywni nadawcy | Odebrane ramki / oczekiwane | p95 aktualizacji |
| --- | --- | --- |
| 0 | 0 / 0 | 118,2 ms |
| 4 | 29 000 / 29 000 | 116,8 ms |
| 30 | 30 000 / 30 000 | 108,3 ms |

Wcześniejsze przebiegi nie zawsze spełniały progi. Pod obciążeniem przy czterech nadawcach odebrano 24 128 z 29 000 ramek, a w innej próbie bez głosu p95 przekroczyło 190 ms. To otwarte ryzyko wydajności. Wynik ostatniej próby nie potwierdza stabilności w internecie ani parametrów EOS RTC.

### Powtórzenie wybranych kontroli

W katalogu repozytorium z Godot 4.8, G++, Pythonem i zależnościami testów uruchom kolejno poniższe polecenia. Testy obciążeniowe wykonuj osobno.

```bash
python3 tests/quest/check.py -v
bash tools/quest_lab.sh safety first_install harbor_xr languages night_wire
bash tools/quest_packs.sh
python3 tests/safety.py
python3 tests/voice_load.py --seconds 10
```

## Przed testem na goglach

Pięć ID zgadza się z odciskami transkrypcji. Nie potwierdzono ich z zalogowanym panelem Epic. Próby kompilacji zatrzymały się na braku nagłówków OVR_Platform.h i eos_sdk.h. Potrzebne są też lokalne biblioteki, podpis i przegląd prywatnego wdrożenia. Sprawdź [instrukcję testu i lokalnego wpisania sekretu](QUEST_PRIVATE_SETUP_PL.md). Nie wpisuj sekretu w repozytorium ani czacie. Meta App Secret nie jest używany.

Nie zweryfikowano renderowania w obu oczach, czytelności telefonu, wibracji, wydajności Quest 3S ani komfortu pasażera. Lokalny serwer graficzny nie uruchomił się, więc nie powstały zrzuty z działającej gry. Na sprzęcie sprawdź najpierw spokojny przejazd, przerwanie śledzenia i ponowne uruchomienie gry. Potem na dwóch zatwierdzonych kontach sprawdź wspólny Port, rozłączenie, mikrofon, blokowanie i powrót do gry solo.
