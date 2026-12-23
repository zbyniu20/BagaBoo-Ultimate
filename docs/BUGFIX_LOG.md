# Historia napraw

## Dwukrotne uderzenie przy oderwaniu dłoni

Przy ruchu pionowym z 1,12 m do 1,36 m nad środkiem prawego stroika jedno spóźnione uderzenie liczyło się dwukrotnie. Działo się to zarówno przy 72, jak i 90 krokach na sekundę. Odcinek wyjścia wciąż przecina bryłę stroika. Poprzedni kod odblokowywał kontakt i natychmiast sprawdzał ten sam odcinek ponownie.

Teraz po opuszczeniu obszaru dotyku kolejny kontakt można zarejestrować dopiero w następnej próbce. Przed poprawką test „fast release is not a second hit” zawiódł w obu przebiegach, dając 51/53. Po zmianie wynik to 53/53. Dodatkowe próby przejścia po poręczach zwiększyły zakres do 59/59.

[Poprawka i testy](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/784bb33fbbe2a3309ef725796401bb7564d5bc5b)

## Eksport i zasoby Android

Pierwsza próba zgłosiła brak szablonu Android, SDK, konfiguracji JDK i klucza. Po uzupełnieniu narzędzi eksport bez Gradle zawierał parametr OpenXR, ale brakowało biblioteki loadera i kategorii startowej VR. Pierwotny manifest miał również tę samą nazwę dostawcy dla FileProvider i AndroidX Startup, a zasoby odwoływały się do brakującego XML wariantu ikony.

[Etap pakowania](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/837ce0e02a6e633d118db0552a17311972a9a024) sprawdza sumy szablonu oraz AAR, dodaje loader i wpisy potrzebne do startu VR, rozdziela nazwy dostawców i przywraca XML ikony. Zmiany dotyczą pośredniego eksportu przed podpisaniem. Ponowny przebieg tools/quest.sh zakończył się pomyślnie. Start na goglach pozostaje otwarty.

## 0.2.0 · Stan tras i testy

- Zmieniono odświeżanie tekstu po przejściu bramki i układ tablicy. Widoczność w goglach pozostaje do sprawdzenia.
- Skrypt symulacji używa wartości liczbowej chwytu w zakresie od 0 do 1. Wcześniejszy typ logiczny nie odpowiadał odczytowi kontrolera.
- Po zmianie impulsu ruchu trzy kontrole tras kończyły się błędem. Odrodzenie na wcześniejszym zakręcie zachowywało cel za nim. Przywracamy również etap drogi i stan powrotu. Powtórka dała 11 969 z 11 969. Przejście od zera potwierdziło zapis 36 zaliczeń w obu krokach symulacji.

## 0.2.0 · Ruch sieciowy i samochody

- Przy jednej próbie 30 klientów równolegle z budową APK nastąpiła awaria procesu Godota i grupa nie zebrała się w limicie. Dwie próby PulseAudio ujawniły komunikaty o niezwolnionych obiektach przy zamykaniu. Zmiana odstępu startów i limitu klatek nie usunęła wszystkich ostrzeżeń. Nie ustalono jednoznacznej przyczyny. Oddzielne próby z testowym wyjściem ALSA przeszły, w tym ponowienie na kodzie końcowym. Nie ma jeszcze dowodu stabilnego zamykania na wszystkich sterownikach audio.
- Poprawiono zasłanianie wyjazdu przez grupę aut startujących w garażu. Bardzo bliskie pojazdy są wizualnie odsuwane, więc ich położenie może różnić się od pozycji serwera. Auto zmienia barwę po zmianie kontraktu. Dodano dwie kontrole regresji.
- Pierwszy test jazdy 30 klientów przekroczył 49 s. Przy dwóch klientach trasa działała. Ograniczono interpolację postaci podczas nadrabiania fizyki oraz powtarzanie obliczeń ramion przy stałej pozie. Przy niezmienionym limicie czasu powtórka w 30 procesach zaliczyła przejazd i rozliczenia. To wynik lokalnej symulacji. Stabilność pod obciążeniem wymaga dalszych pomiarów.

## 0.3.0 do 1.0.0-rc.1

- Po rozbudowie sesji parser Godota odrzucał powtórną deklarację zmiennej. Poprawiono skrypt pokoju i ponownie uruchomiono testy.
- Test powrotu do pokoju kończył się kodem 4004, gdy klient wykorzystywał dane poprzedniego serwera. Testy wieloprocesowe mają teraz osobne tymczasowe katalogi danych. W grze utworzenie nowego profilu wymaga decyzji gracza, bo traci on dostęp do starego profilu.
- Test edytora kończył proces przed zakończeniem dźwięku. Po zapewnieniu czasu na zakończenie odtwarzania trzy powtórki edytora były czyste.
- W mieście po 600 ms bez aktualizacji pojazd jadący 9 m/s pokonywał 5,4 m. Serwer odrzucał tę zmianę przez granicę 4 m. Test odtworzył zatrzymanie na pozycji −9 zamiast −14,4. Serwer uwzględnia teraz czas przerwy przy ograniczonym zapasie ruchu. Przy dłuższej utracie synchronizacji i nieprawidłowym skoku korzysta z powrotu do garażu bez ładunku. Test potwierdził też wznowienie jazdy i brak nagrody za przeskok.
- W próbach 30 pełnych procesów klienta występowały przekroczenia limitu czasu, błędy wątków silnika oraz pozostające obiekty audio po wyjściu przy sterowniku Dummy. Oddzielna próba zakończyła się z wynikiem 29/30, bo ostatni obserwator otrzymał wynik po wyjściu reszty pokoju. Dodano diagnostykę procesu i wolniejsze uruchamianie grupy w teście. Przed koncertem wszyscy potwierdzają obecność 29 innych graczy i odbiór sygnału przez słuchaczy. Przed wyjściem wszyscy muszą potwierdzić zwycięstwo. Powtórka przy ALSA z wirtualnym wyjściem zakończyła się 30/30 bez błędów. Test nie rozstrzyga przyczyny wcześniejszych błędów wątków i sprzątania obiektów na innych sterownikach.

## 1.0.0-rc.2

- Przy granicy toru nieudany obrót o 45° był cofany o 30°. Użycie tego samego kąta w obu kierunkach usuwa odchylenie. Test kontrolerów obejmuje oba wyniki próby skrętu.
- Po utracie śledzenia neutralne położenie sterowania zapobiega wznowieniu ruchu z wciśniętą gałką. Po utracie obu kontrolerów lub zasłonięciu sesji VR trzeba zatwierdzić powrót. Obsługa wymaga jeszcze próby z prawdziwymi kontrolerami Touch.
- Taśma za ostatnim punktem trasy mogła wymagać ominięcia mety. Przeniesiono ją przed metę na brzeg ostatniego odcinka. Sprawdzono dostępność na 35 trasach.
- Usunięto z miasta dekoracyjny pierścień wież, który geometrycznie przecinał ulice. Na trasach pomijane są wieże ze środkiem na trasie. Sprawdzono położenie mapy w widoku komputerowym i przesunięto ją wyżej.
- Przy przerwanym zapisie gra mogła wczytać starszą kopię zamiast ukończonego pliku tymczasowego. Zmieniono kolejność odzyskiwania przy braku poprawnego zapisu głównego i dodano regresję z ponownym zapisem.
- Podczas tworzenia testów poprawiono zakres zmiennych i nazwę stałej śledzenia. Pierwsza symulacja wyścigu konwojów jechała przez bliższy, mniej wartościowy punkt. Zmieniono trasę kierowców testowych. Przeprowadzono też przejazd dwóch pełnych klientów z zaliczeniem pierwszego punktu.

## 1.0.0-rc.3

- Klient używał strefy 1 zarówno na pierwszej trasie, jak i dla własnych pocztówek. Wprowadzono odrębny kanał tras z filtrowaniem awatarów i dźwięku według kodu. Numer trasy nie jest rozsyłany do pokoju. Po akceptacji zaproszenia do konkretnej pocztówki otrzymuje go wyłącznie zaproszony gracz.
- Zmiana numeru uczestnika po ponownym połączeniu usuwała wyciszenie. Na hostach z kontami zapisano pary profili w SQLite. Test odtworzył wyciszenie po zamknięciu i ponownym otwarciu bazy, a następnie sprawdził jego cofnięcie.
- Wolny odbiorca mógł opóźniać kolejne wysyłki stanu. Wysyłka jednej aktualizacji obsługuje odbiorców równolegle. Pozostawiono limity zajętości bufora i czasu.
- Dawniej kolizje samochodu dotyczyły wyłącznie jego środka. Dodano sprawdzanie obrysu i podział ruchu na odcinki. Skorygowano pozycję podpór garażu i odsunięto część scenografii od sąsiednich odcinków tras. Otwarcie menu zatrzymuje auto. Na pieszo można przesuwać się wzdłuż przeszkody.
- Obrót w bazie odbywał się wokół początku śledzenia. Teraz uwzględnia położenie głowy. Wygaszenie ruchu przy wejściu w zagadkę usuwa możliwość zatrzymania skoku w powietrzu. Kalibracja ustawia początek śledzenia przy graczu. Rzeczywista reakcja OpenXR na urządzeniu pozostaje do sprawdzenia.
- Podczas prac poprawiono typy wektorów w generatorze przewodów i kroku czasu w teście jazdy. Test zaproszeń pod obciążeniem kończył pierwszego klienta przed potwierdzeniem przez drugiego, mimo że oba dotarły na poziom 8. Dodano wzajemne potwierdzenie obecności przed zamknięciem obu procesów. Powtórka zakończyła się wynikiem 2/2.

## 1.0.0-rc.4

- W próbie miejskiej 30 procesów RC3 część klientów przekroczyła limit czasu. Zamiast powielać syntezę dźwięków na starcie, eksport przygotowuje bank dźwięków. Gra współdzieli geometrię powtarzających się elementów. Ponowiono próbę 30 graczy bez zmiany limitu czasu.
- Zamiast wyliczać długość napisu wyłącznie w znakach, panel sprawdza jego szerokość w używanej czcionce. Test przechodzi przez listy, zagadki i podpowiedzi w ośmiu językach. Eksport sprawdza obecność trzech słowników oraz kodu wyboru języka.
- Na świeżym profilu domyślnie obowiązuje angielski. Profil z wcześniejszym zapisem pl lub en zachowuje swój wybór. W teście kontrolerów pierwsze dwa naciśnięcia X prowadzą kolejno do polskiego i niemieckiego bez pominięcia kontroli przed startem.
- W testach uruchamiających pełne sceny oczekiwanie na timer wewnątrz metody `SceneTree._process` przerywało scenariusz przed zakończeniem czynności wyjścia. Po udanym przejeździe nie pojawiał się komunikat końcowy, a w części procesów pozostawały obiekty odtwarzania WAV. Przeniesiono kończenie sesji do osobnej funkcji wywoływanej po klatce. Każdy klient musi teraz potwierdzić koniec procedury. Test miasta sprawdza za pomocą słabych referencji zwolnienie wszystkich próbek banku.
- Przy 30 procesach używających testowego wyjścia ALSA bez urządzenia czas startu był bardzo zmienny. Umożliwiono odtwarzanie pełnych sesji na rozpakowanych plikach APK i wspólnym lokalnym wyjściu PulseAudio o częstotliwości 48 kHz. Próba jazdy nadal wymaga dotarcia do celu i poprawnego salda w ciągu 49 sekund od startu procesu. Próba obciążeniowa na stanowisku z ALSA pozostaje niestabilna. Szczegóły są w raporcie RC4.
