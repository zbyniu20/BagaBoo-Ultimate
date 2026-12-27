# BagaBoo Ultimate 66 · Ruch gracza

27 grudnia 2026 · Godot 4.8 · model C z widoczną górą ciała · koszt 0 €

## Jak grać

W pauzie otwórz statystyki. Przewiń do **Śledzenie ciała** lub **Śledzenie dłoni**. W angielskim menu szukaj **Body tracking** i **Hand tracking**. Śledzenie dłoni włącza się domyślnie. Śledzenie ciała jest opcjonalne. Włącz je w statystykach i zaakceptuj okno Questa. Przy odmowie pozostaje animacja obliczana z pozycji głowy i dłoni. Jeśli po przyznaniu dostępu nadal widzisz IK, wznów sesję XR i sprawdź ustawienia ruchu w goglach.

Przy przejściu na sterowanie bez kontrolerów pokaż przed sobą otwarte dłonie. Przed potwierdzeniem poczekaj na gotowość. Kontroler z prawidłowym sygnałem ma pierwszeństwo dla swojej ręki. Do wyłączenia obsługi dłoni podczas gry w VR użyj prawego kontrolera Touch. Zapobiega to odcięciu dostępu do menu.

| Gest | Działanie |
|---|---|
| Kciuk i wskazujący | Prawa dłoń odpowiada A i spustowi. Lewa odpowiada X i lewemu spustowi. |
| Kciuk i środkowy | Prawa dłoń odpowiada B. Lewa odpowiada Y. |
| Kciuk i serdeczny | Przytrzymaj i przesuń dłoń od punktu zetknięcia. Lewa steruje ruchem lub jazdą w poziomie i w głąb. Prawa steruje obrotem i wyborem w menu w poziomie i pionie. Rozłącz palce, by wyzerować gałkę. |
| Kciuk i mały | Wciśnięcie odpowiedniej gałki. Prawa otwiera m.in. telefon w Scary GTA. |
| Zaciśnięcie pozostałych palców | Uchwyt analogowy. Otwórz dłoń, aby puścić. |
| Uniesienie lewej dłoni | Mapa w obsługiwanych trybach. Na trasie spójrz na dłoń przez 0,45 s, aby przypomnieć sterowanie. |

Gdy system Questa rozpoznaje gest systemowy, gra może nie otrzymać pełnej sekwencji ruchu. Sterowanie gestami nie zapewnia wibracji. Spust i A/X dzielą gest, co trzeba sprawdzić w zadaniach wymagających osobnych przycisków.

## Ciało i granice danych

- Silnik odczytuje do 26 punktów na dłoń. Dla każdej ręki tworzy jedną grupę maksymalnie 24 segmentów palców. Zmiana źródła, utrata chwytu i powrót z pauzy wymagają neutralnej pozycji, zanim kolejny gest zostanie przyjęty. Po utracie lewej dłoni samochód zatrzymuje się. Po dłuższej utracie obu rąk włącza się blokada sterowania.
- Model C zachowuje tors, głowę i ręce. Ruch bioder, kręgosłupa, łopatek i ramion kieruje tułowiem. Gdy system dostarcza pozycje dolnej części ciała, położenie kolan i stóp wpływa na przechył i przesunięcie środka ciężkości. W powietrzu i w pojeździe efekt wygasa. Nie dodano nóg do siatki gracza. Oszacowania nóg nie przesuwają kamery i nie zdobywają punktów.
- W statystykach IK oznacza animację zastępczą. XR UPPER oznacza dostępność części danych szkieletu. XR FULL wymaga obu kolan i obu stóp. Licznik przy znaku ~ oznacza poprawne współrzędne bez flagi bezpośredniego śledzenia. XR FULL nie oznacza, że każdy punkt jest mierzony fizycznie. Wskazanie ciała dotyczy ostatniego użytego zestawu danych podczas gry.
- Surowych stawów nie zapisujemy ani nie wysyłamy. Sieć nadal przesyła standardową pozycję gracza, głowy i dłoni. Pozostali gracze widzą dotychczasową rekonstrukcję postaci bez oddzielnej synchronizacji każdego palca. Dokładne palce są lokalne i widoczne w lustrze.
- W ustawieniach zapisywany jest wybór obsługi ciała i dłoni. Zmiana ustawienia w grze nie cofa uprawnienia nadanego w systemie. Dostępem systemowym zarządza właściciel gogli.

## Integracja

Skrypty tools/quest.sh, tools/quest_private.sh i tools/build52.sh przygotowują w oddzielnym katalogu GDExtension z oficjalnej dystrybucji Godot OpenXR Vendors 5.2.1. Moduł pobiera narzędzie tools/xr66.py, które weryfikuje sumę SHA-256 przed instalacją. Można wskazać wcześniej pobrany godotopenxrvendorsaddon.zip przez BBU_XR_VENDORS_ZIP. W repozytorium pozostają źródła i licencja. W otwartym bezpośrednio projekcie Godot działa obsługa XRHandTracker i zastępczy szkielet, a dane Meta XRBodyTracker wymagają wtyczki. Narzędzie można też uruchomić na kopii katalogu game przed importem do edytora. Nie uruchamia eksportu.

Dotychczasowy mechanizm przygotowania manifestu dodaje wymagania opcjonalne dla dłoni i ciała oraz uprawnienia com.oculus.permission.HAND_TRACKING i com.oculus.permission.BODY_TRACKING. Nie dodaje dostępu do obrazu z kamer, mikrofonu lub sieci. Sprawdzenie finalnego manifestu, zgód i modułu na urządzeniu wymaga przyszłego eksportu. W tej iteracji nie powstała aplikacja ani podpisany pakiet.

## Weryfikacja sprzętowa przed wydaniem

1. Na Quest 3S sprawdzić instalację, uruchomienie kontrolerami oraz samymi dłońmi, zgodę na śledzenie ciała, odmowę i cofnięcie zgody w ustawieniach systemowych.
2. Przetestować ruch na siedząco i stojąco, skłon, przeniesienie ciężaru na jedną stronę, krzyżowanie rąk, powrót z menu systemu i ponowne centrowanie.
3. Porównać w lustrze ruch każdego palca, zmianę Touch na dłoń i powrót. Sprawdzić orientację dłoni, uchwyty, podnoszenie przedmiotów, jazdę, telefon i dostęp do menu przy słabym oświetleniu. Nie polegać na gestach uznawanych przez system za zarezerwowane.
4. W identycznych przejazdach zmierzyć czasy CPU i GPU, pamięć, P95/P99 i liczbę spóźnionych klatek przy 72 Hz przez co najmniej 15 minut, z włączonym i wyłączonym śledzeniem. Sprawdzić stabilność po rozgrzaniu gogli i przy pełnej sesji. Budżet klatki przy 72 Hz wynosi około 13,89 ms.

## Dokumentacja

- [OpenXR Vendors 5.2.1](https://github.com/GodotVR/godot_openxr_vendors/releases/tag/5.2.1-stable)
- [Zakres danych ciała](https://godotvr.github.io/godot_openxr_vendors/manual/body_tracking.html)
- [XRHandTracker](https://docs.godotengine.org/en/stable/classes/class_xrhandtracker.html)

## Wyniki w środowisku testowym

Czysty import w Godot 4.8 z dołączoną wtyczką zakończył się pomyślnie. Wszystkie 69 skryptów wymienionych w testy.txt zakończyło się bez zgłoszonych błędów. Test Tracking66 zaliczył 110/110 kontroli bez okna i 111/111 z rendererem oraz zapisem PNG. Dane wejściowe w tych testach są syntetyczne. Test rozpoznaje 26 punktów dla każdej dłoni, gesty, pracę w 72, 90 i 120 krokach na sekundę, utratę obu dłoni, sterowanie mieszane, odtwarzanie rękawicy w lustrze oraz wpływ danych nóg na tułów. To nie jest pomiar FPS.

Testy tests/quest/check.py zakończyły się wynikiem 11/11. Trzy testy tests/quest/xr66.py z lokalną kopią oficjalnej wtyczki potwierdziły oczekiwane deklaracje w próbce manifestu, odrzucenie niewłaściwego archiwum oraz format bibliotek ARM64 i wyrównanie segmentów 16 KiB. Uruchomiono je bez tworzenia APK.

Testy lokalne 2–6 klientów sprawdziły też działanie grup po zmianach wejścia. Osobny test A/B z symulowanym ruchem do 30 graczy przeszedł 520/520 kontroli. Pomiary sieci pochodzą ze środowiska testowego. Nie obejmują rzeczywistej sesji na goglach, zewnętrznych usług Epic ani działania mikrofonów użytkowników.
