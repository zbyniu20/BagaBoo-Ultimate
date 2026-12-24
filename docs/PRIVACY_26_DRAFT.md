# Private Quest 26.2 • working draft / Projekt do weryfikacji

Read this update with the [existing draft and unresolved items](PRIVACY_23_DRAFT.md). The owner still needs to check both services, applicable agreements, retention, consent, reporting and deletion before distributing a test. No policy, declaration, contact or release channel was published or changed.

## English

- Arena peers exchange position, hand and head pose, readiness, raised-hand signals, vehicle and game state. Movement or active push-to-talk can trigger an in-game noise flag. This flag carries no audio samples. The separate optional voice service still carries voice when enabled. The last arena mode, layout, difficulty, highest reduction in detail and timing target may appear in the local report.

- Voice starts off. **Local mic test • 5s** needs microphone permission. This action stops game voice and briefly measures the input level. The local test path discards samples without sending them to other players or writing a recording. Enabling room voice ends the local test. Check both behaviours on a headset before making a final statement about the SDK.
- The host can retry up to five previously entered guest IDs during the session. The plugin holds these shortcuts in memory, clears its list on session reset and does not include them in the local report. This does not describe retention at Epic, Meta or the system keyboard.
- Group play adds mission actions, votes to visit the Port and shared movement. Progress including a checkpoint may remain in local save copies. Restore is available for up to one hour. Expiry disables the option without promising file deletion.
- **Save local report** writes or replaces a local beta26.json containing counters, timing, party size, activity, zone, progress, tracking and save health. The action does not include account IDs, raw poses or audio and does not submit anything. Only share a reviewed summary privately.

## Polski

- Na arenie uczestnicy wymieniają pozycję, orientację głowy i dłoni, gotowość, gesty uniesienia rąk, stan pojazdów i przebieg rundy. Szybki ruch lub aktywne nadawanie mogą włączyć znacznik hałasu. Znacznik nie zawiera próbek dźwięku. Osobna usługa rozmów przesyła głos po włączeniu. Raport lokalny może zawierać ostatni tryb, trasę, trudność, największą redukcję szczegółów i docelową częstotliwość.

- Głos jest początkowo wyłączony. Lokalna próba wymaga zgody na mikrofon. Przerywa rozmowę w grze i przez maksymalnie pięć sekund mierzy poziom sygnału. Kod próby odrzuca próbki bez zapisywania nagrania i przesyłania ich innym graczom. Włączenie rozmowy kończy próbę. Zachowanie SDK wymaga sprawdzenia na goglach.
- Gospodarz może powtórzyć zaproszenie dla pięciu wcześniej wpisanych ID w tej sesji. Wtyczka przechowuje skróty w pamięci, czyści listę przy resetowaniu sesji i pomija ją w raporcie. Oddzielnie trzeba sprawdzić przechowywanie danych przez Epic, Meta i klawiaturę systemową.
- Grupa wymienia akcje misji, głosy za przejściem do Portu i ruch graczy. Kopie zapisu mogą zawierać punkt wznowienia. Po godzinie opcja wygasa. Dane mogą pozostać na dysku do kolejnego zapisu.
- **Zapisz raport lokalnie** tworzy lub zastępuje beta26.json. Obejmuje liczniki, czasy, liczebność grupy, zadanie, strefę, postęp, stan śledzenia i zapisu. Nie zawiera ID kont, surowych pozycji ani dźwięku. Nie jest wysyłany automatycznie. Przed przekazaniem sprawdź treść i przekaż wyłącznie potrzebne informacje prywatnie.
