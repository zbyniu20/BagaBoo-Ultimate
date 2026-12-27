# Testy wydania 84

Używaj wariantu itch. Polecenia zakładają Godot 4.8 stable dla Linux, Bash, Node z poleceniem peerjs z pakietu peer 1.0.2, PulseAudio, Python z cryptography oraz oficjalne archiwum webrtc-native 1.2.2 wskazane przez BBU_RTC_ZIP. Dla każdej próby wybierz świeży katalog wyników. Import projektu i 30 równoczesnych gier obciążają procesor oraz pamięć. Uruchamiaj próby po kolei.

```bash
bash tools/check82.sh
python3 tests/cloud83.py
python3 tools/itch82.py ../relay84
godot --headless --path ../relay84 --xr-mode off --script "$PWD/tests/soak84.gd"
godot --headless --path ../relay84 --xr-mode off --script "$PWD/tests/rotation84.gd"
bash tools/net83.sh 30 360 migration > ../test360.log 2>&1
python3 tests/results84.py ../test360.log ../test360.csv
bash tools/net83.sh 30 180 migration > ../test180.log 2>&1
python3 tests/results84.py ../test180.log ../test180.csv
bash tools/net83.sh 4 75 migration-mic > ../mic.log 2>&1
python3 tests/results84.py ../mic.log ../mic.csv 4
```

W trybie migration skrypt uruchamia proces gospodarza oraz 29 klientów, lokalny PeerJS, STUN i wirtualny odbiornik PulseAudio. Każdy klient musi zobaczyć pełny skład. Czas przebiegu jest liczony od wspólnego startu. Po 60% czasu proces testowego gospodarza kończy sam siebie przez SIGKILL. Linia Killed dla niego jest oczekiwana. Wymagane są podsumowanie przed awarią, jeden znacznik CRASH84, przywrócenie klientów i dokładnie jeden nowy gospodarz. Filtr uwzględnia dwa znane komunikaty juice związane z ograniczeniami odczytu interfejsów w środowisku testowym. Pozostałe błędy są zgłaszane. Użyj co najmniej 60 s i 4 graczy. Połączenia testowe pozostają na komputerze.

Tryb migration-mic używa wirtualnego mikrofonu PulseAudio. Cztery procesy gry przechwytują generowany ton przez AudioStreamMicrophone. Mikrofon i wyjście są na różnych urządzeniach wirtualnych. Test kończy się błędem, jeśli po przejęciu pokoju przestaje działać przechwytywanie lub nadawanie.

Test rotation84.gd wykorzystuje 30 obiektów pokoju w jednym procesie. Powiadomienia o utracie gospodarza są wstrzykiwane, a połączenia i transmisja odbywają się przez ENet. Test soak84.gd sprawdza godzinę czasu symulowanego z sześcioma nadawcami rotującymi po miejscach gości. Liczy ruch w pamięci, bez gniazd sieciowych ani odtwarzania dźwięku.

## Jak czytać CSV

- `slot` to miejsce gracza. Wiersz 1 kończy się tuż przed awarią, pozostałe opisują całe sesje. Flaga `server` wskazuje rolę przy ostatnim pomiarze.
- `ms` mierzy czas od planowanej awarii do powrotu pełnego składu, awatarów i aktualizacji miasta. `heard` obejmuje też kolejną ramkę zdekodowanego głosu. Pierwszy proces ma w obu kolumnach zero. Dokładność ogranicza krok testu.
- `frames` i `missing` dotyczą próbek liczby awatarów po pierwszych 5,5 s. Pomijają samą migrację oraz sekundę po odzyskaniu stanu. `gap` i `audio_gap` to maksymalne odstępy w ms w pętli pomiarowej i w obserwacjach bez wzrostu licznika głosu. Nie mierzą dźwięku w słuchawkach.
- `sent` to próby wysłania ramek głosu. `played` liczy przekazanie zdekodowanych ramek do odtwarzacza. `concealed` oznacza zastąpienie brakującej próbki krótkim wygaszeniem. `dropped` obejmuje spóźnienia, duplikaty oraz wycofanie starych ramek z kolejki. `peak` to najwyższa liczba oczekujących ramek na głos. `skipped` dotyczy blokady wysyłania przez kanał RTC. `expected` jest całką z przewidywanej liczby słyszanych osób po czasie w ms, używaną do wykrywania dużych ubytków.
- `delta` mierzy zmianę pamięci statycznej Godot w bajtach od rozgrzewki. Nie obejmuje wszystkich alokacji bibliotek natywnych, sprzętu ani procesu Androida.
- `shortened` oraz `samples_removed` w późniejszych próbach mierzą użycie skracania ramek podczas przeciążenia i łączną liczbę usuniętych próbek mono przy 16 kHz. Wcześniejsze wersje tego mechanizmu nie miały.

## Eksport i sprawdzenie

Wymagane są JDK 21, Android SDK 36, build-tools 36.1.0, szablony eksportu Godot, OpenXR i webrtc-native. Parametry środowiska opisuje [procedura wersji 83](../stage83/Testy.md). Numery 82 i 83 w nazwach narzędzi oraz flaga BBU_ITCH=83 oznaczają profil i zestaw funkcji. Kod wersji 184 ustawia skrypt itch82.py.

```bash
bash tools/itch83.sh ../Ultimate84-unsigned.apk
bash tools/verify83.sh ../Ultimate84-unsigned.apk
```

Weryfikacja tworzy tymczasową kopię z jednorazowym podpisem. Uruchomienie skryptów z zasobów APK odbywa się na komputerze z bibliotekami Linux. Przed dystrybucją trzeba sprawdzić wydanie podpisane kluczem właściciela na goglach, na dwóch różnych łączach oraz przy utracie gospodarza i powrocie z tła.
