# Powrót do prywatnego pokoju itch

## Wynik

Pierwszy przebieg na Godot 4.8 ujawnił błąd. U obserwatora po odejściu gościa znikał model, ale pozostawał wpis głowy w `direct.poses`. Ten sam wpis pozostawał po powrocie na inne miejsce. Gospodarz zaliczył 85/85, gość 67/67, obserwator 83/85.

Po poprawkach i rozszerzeniu scenariusza trzy kolejne uruchomienia zaliczyły po 324/324 kontrole. Każde uruchomienie miało trzy odrębne procesy Godot z własnymi katalogami danych. Połączenie lokalne ENet, adres 127.0.0.1, automatycznie wybrany port, bez usług zewnętrznych. Pliki pomocnicze przenoszą zaproszenie i sygnały gotowości. Dane ruchu i stan aktorów idą przez kod gry.

| Rola | Liczba członków widziana kolejno | Wynik w każdym przebiegu |
|---|---|---:|
| Gospodarz | 3 → 2 → 3 → 3 → 3 | 124/124 |
| Obserwator | 3 → 2 → 3 → 3 → 3 | 111/111 |
| Gość | 3 → 0 → 3 → 3 → 3 | 89/89 |

Gość przekazywał zamknięty lewy chwyt na miejscu 3. Wyszedł, poczekał na potwierdzenie usunięcia starego modelu i wrócił na miejsce 4 z neutralnym chwytem. Po 1,25 s kontrolnego oczekiwania próba ponownie odłączyła gościa i od razu wywołała dołączenie bez oczekiwania na reakcję gospodarza. Gość otrzymał miejsce 5. Kod pokoju, gospodarz, generacja i Stacja 59 pozostały te same. To ponowne dołączenie gościa, bez odzyskiwania tożsamości konta.

Test odczytuje rzeczywiste węzły postaci. Kontroluje widoczność i unikalność modeli, usunięcie starych węzłów, liczbę dzieci sceny, rozmieszczenie przy stacji, granice pozycji głowy, dane obu dłoni przed i po kwantyzacji oraz ich współrzędne w świecie. Akceptowana odchyłka pozycji modelu wynosi 3 cm, pozycji dłoni w świecie 4 cm. Sprawdza też brak dawnych naciśnięć, próbek predykcji, aktywnego mikrofonu, odbioru i transmisji głosu.

## Dodatkowe przypadki w pamięci procesu gospodarza

1. **Miejsce 30 → 30.** Osobne dane testowe opisują 30 miejsc. Pierwszy gracz na miejscu 30 wysłał pakiet 501. Gospodarz przyjmuje nowego gracza przed upływem 120 ms zwłoki odświeżenia listy. Obserwator otrzymuje oba komunikaty w jednej klatce. Usuwa starą głowę, model i numer sekwencyjny. Pakiet 1 od nowego gracza zostaje przyjęty.
2. **Kolejka głosu.** W odrębnym obiekcie pokoju siedem logicznych miejsc włącza łączenie ramek. Test wstawia syntetyczne ramki do pamięci, usuwa nadawcę i sprawdza zwolnienie odtwarzacza, wyczyszczenie kolejki, pozycji źródła i metadanych. W pakiecie mieszanym pozostaje nienaruszona ramka ruchu innej osoby. Kontrola obejmuje też usunięcie wiadomości od odłączonego gracza i wyczyszczenie pozycji dźwięku przed migracją.

## Zmiany i ograniczenia

Gospodarz rozsyła informację o zwolnionym miejscu przed natychmiastowym ponownym przydziałem tego samego numeru. Po stronie obserwatora lokalny sygnał usuwa poprzedni model i wyzerowuje historię ruchu już przy pierwszej liście. Format pakietów i wersja protokołu 100 pozostały bez zmian. Test nie symuluje spóźnionych datagramów z internetu po ponownym przydziale miejsca. Protokół nie identyfikuje kolejnych właścicieli miejsca w obrębie jednej generacji.

Test wykonano na wersji LAN z wyłączonym XR i domyślnie wyłączonym głosem. Nie ocenia jakości rozmowy, mikrofonu, Cloudflare, kont ani połączeń WebRTC przez NAT. Pełna lista 30 miejsc w tym teście jest przypadkiem jednostkowym. WYMAGA GOGLI pozostają jakość dźwięku przestrzennego, widoczność w sterowniku XR i wydajność na Quest 3S.

## Uruchomienie

Z katalogu repozytorium po przygotowaniu i imporcie wersji itch jak w `docs/MIDNIGHT101.md` uruchom poniższe polecenie.

```bash
bash tests/return101.sh "$STAGE/game"
```

Skrypt tworzy katalog tymczasowy i usuwa go po zakończeniu. Zwraca błąd przy przekroczeniu czasu, braku wymaganej linii podsumowania lub zgłoszeniu błędu silnika.
