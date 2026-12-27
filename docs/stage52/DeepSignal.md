# Deep Signal · próba etapów 36–52

Punkt wyjścia to `1e538e04f37b9a01d99997cdcd6bf84d87f295a3` z etapu 35. To wydanie poglądowe. Stara kampania, sklep, napady i bramka odblokowania miasta zostają. Nowe aktywności mają własne znaczniki w `signals52`. Pierwszy sukces w próbie daje XP. Powtórzenie nie zmienia liczby gwiazdek kampanii ani nie wypłaca ponownie nagrody za tę samą próbę.

## Wejście i sterowanie

Po samouczku wybierz **Stacja 59 → Wyprawy → Deep Signal • 52**. Po angielsku wybierz **Expeditions**. Skrót jest na końcu listy. Z pierwszej pozycji przejdź w lewo. Wyprawy, Próby i Sny to krótkie zadania solo. Asysta ruchu upraszcza szerokie gesty. Chwyty służą do interakcji. Po zakończeniu A rozpoczyna rewanż, B wraca do listy.

- W archipelagu lewa gałka porusza postacią, prawa obraca ją skokowo. A zmienia cel, zbiera materiał lub wykorzystuje recepturę. Blisko obiektu można wykonać naprawę wskazaną sekwencją chwytów. Poza stanowiskiem chwyt używa wyposażonego narzędzia. Perły przy obrzeżach odblokowują wzory w kolekcji. Trzy naprawy uruchamiają przejście przy nadajniku. Strzałka w przypisanej lokacji Undertow wskazuje kolejne przejście w trybie solo.
- W Polowaniu trzeba uruchomić trzy totemy i bramę przed upływem 120 s. Kontakt z cieniem odbiera życie. Przeszkody są wspólne dla gracza i nawigacji cienia.
- Poza menu w zwykłej rozgrywce solo kliknij prawą gałkę. W mieście przytrzymaj także lewy chwyt. X zachowuje dotychczasowe Nightwire. Wybierz klucze portu, namierzaj je po kolei i zbierz 12. W misji Skarbiec mgły po zdobyciu karty wybierz zasilanie skarbca. Dojedź do przełącznika i użyj tej opcji ponownie. Alarm podczas drugiego etapu będzie wyłączony w tym podejściu.
- W wersji komputerowej użyj strzałek i Enter, Q/E, WASD, spacji, F i Esc.

## Budowanie

W pełnym klonie potrzebny jest również commit bazowy do testu migracji. Użyj Godot 4.8 stable, szablonu android_release.apk, JDK 21, Android SDK 36, Build Tools 36.1.0, cmdline-tools, Python 3, narzędzi GNU i AAR OpenXR 1.1.65. Ustaw ANDROID_HOME, GODOT_TEMPLATE i XR_AAR. Uruchom z korzenia repozytorium.

```bash
bash tools/build52.sh
bash tools/test_station52.sh
python3 tests/quest/check.py
```

Skrypt buduje profil offline w katalogu tymczasowym i sprawdza jego manifest, zawartość, biblioteki arm64, wyrównanie 16 KiB, brak danych prywatnych i brak podpisu. Test migracji tworzy fikcyjny profil, wczytuje go nowszym kodem i sprawdza wznowienie. Nie jest to aktualizacja zainstalowana na urządzeniu.

Wersja 52.0.0-preview.1 ma versionCode 152 i własny identyfikator `com.zbyniu20.bagabooultimate.preview52`. Nie zastępuje bety ani nie odczytuje jej danych. Do lokalnego podpisania użyj `bash tools/sign52.sh plik-unsigned.apk /ścieżka/klucz.jks alias`. Nie umieszczaj kluczy ani haseł w repozytorium. Aby wrócić do bety, uruchom ją z jej własnej ikony.

## Stan wdrożenia

| Etap | Zmiana | Do sprawdzenia lub dokończenia |
|---|---|---|
| 36–37 | Izolowany eksport i test starszego zapisu. | Porównanie nagrań z gogli, rendererów i kosztu klatki. |
| 38–39 | Zegar i dach stacji, dłonie, regały, sześć rodzin dekoracji na trasach z aktywnym modułem basin. | Pełne sylwetki i warianty tras, wrogowie, test widoku bez HUD. |
| 40–42 | Detale aren, sufity Undertow, dźwigi w porcie. | Cała scenografia miasta, pojazdy, komplet wnętrz i test termiczny. |
| 43–45 | Utrata śledzenia przerywa gest. 36 ćwiczeń i trzy krótkie Sny. | Pełne przestrzenne wyprawy, alternatywne drogi oraz współdzielone przedmioty. |
| 46 | 17 prób solo, w tym 7 układów Polowania z botem i rewanżem. | Role, głosowanie, uwalnianie i sieciowa rywalizacja. |
| 47–48 | 8 sektorów, 40 miejsc, 23 otwarte pawilony, 24 naprawy, 16 receptur, 17 wariantów zachowania, 12 zdarzeń i 24 narzędzia. | Duży świat, indywidualne reguły zadań, rozwiązania w grupie. Część efektów i ruchów jest wspólna. |
| 49 | Podręczna mapa i cel solo, 24 perły, 249 lokalnych wariantów wyglądu w 6 grupach. | Pełne aplikacje telefonu, wielojęzyczność dodatku, osobne modele i widoczność dodatków u innych graczy. |
| 50 | Dwanaście kluczy i opcjonalne odcięcie alarmu. | Synchronizacja dzielnic i osobne zachowania straży. |
| 51 | Opcjonalny profil stacji z 30 miejscami, rozszerzony format głosowania i próby zmiany gospodarza w symulacji. | Kompilacja prywatna, głos, rzeczywiste połączenia, rozłączenia i testy obciążenia. |
| 52 | Niepodpisany APK offline, skrypty kontroli oraz podpisu. | Podpis właściciela, instalacja oraz odbiór na Quest 3 i 3S. |

## Oddzielny profil prywatny

Domyślny limit prywatnej grupy pozostał równy 6. Przygotowanie prywatnego projektu z BBU_STATION30=1 jest opcjonalne. Wymaga dotychczasowych prywatnych SDK, konfiguracji i uprawnień użytkowników testowych. Obsługa dotyczy stacji i wspólnego przejścia do portu. Wszyscy uczestnicy muszą używać zgodnej wersji. Field26 pozostaje do 6, napady duetu do 2. Tryb głosowy wymaga zgody. Symulacja nie potwierdza połączeń EOS ani działania RTC na urządzeniu.

## Próby odbiorcze

W obu modelach gogli należy porównać te same punkty w stacji, Czytelni, porcie i Undertow, wykonać pełny obieg ośmiu wysp, przerwać śledzenie podczas chwytu i uruchomić ponownie aplikację. Zmierzyć czasy CPU i GPU, klatki pominięte, szczyt pamięci i temperaturę po 30 minutach. Dla 72 Hz budżet wynosi 13,89 ms, dla 90 Hz wynosi 11,11 ms. Rozpocząć test sieciowy od dwóch zatwierdzonych kont, potem sprawdzać 4–5, 6, 12, 16 i 30 w obsługiwanych scenach. Zapisać osobno testy po zmianie gospodarza, odmowie mikrofonu, utracie Wi-Fi oraz wznowieniu po uśpieniu.
