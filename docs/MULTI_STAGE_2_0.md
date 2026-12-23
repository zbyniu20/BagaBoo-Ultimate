# BagaBoo Ultimate — Zaginiona sekunda

**Multi-Stage 2.0, etapy A–O · 23 grudnia 2026 · 2.0.0-alpha.1 · Android 104**

Stan wydania to prywatna alfa do pierwszych prób na Quest 3 i 3S. Najważniejsza zmiana w grze polega na tym, że gracz może współpracować z własnym ruchem sprzed około 2,4 sekundy. Tak otwiera dodatkowe przejścia, zakłada pułapkę na łowcę i zdobywa przedmioty do schronu. Poza tym w sześciu światach czekają nowe pojedynki, a w salonie pięć prób opartych na ruchu kontrolerów.

[Wersja wyjściowa RC4](https://github.com/zbyniu20/BagaBoo-Ultimate/tree/4d04283d2ac9be92149bba3bf17c5c0fbe99b848) · [Kod i testy 2.0](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/3a53eaafd82ba2ebbf8d8386db5b1299465c2d15) · [Budowa i sterowanie](../README.md) · [Instalacja prywatna](QUEST_USB.md)

## Co zobaczy gracz

![Stacja, lustro, arena i Vox](alpha2/station.jpg)

Kadry pochodzą z Godota na Linuksie. Wykorzystano zasoby z końcowego APK, wyłączony OpenXR i pojedynczą kamerę. W górnym rzędzie widać nowe menu i awatara w lustrze. W dolnym rzędzie pokazano próbę Unik i pierwszego strażnika finału. Scenariusz ustawia pozę dłoni i pozycję przy strażniku.

![Sześć światów w kolejności kampanii](alpha2/worlds.jpg)

Od lewej u góry widać Pasmo Umarłych, Sad Dzwonków, Miasteczko Ciszy, Archiwum Burz, Teatr Drugiej Twarzy i Serce Minuty. Wspólny charakter pomostów pozostał celowo czytelny. Konstrukcje, widok nieba i światła zmieniają się między światami. To stylizowana geometria proceduralna. Zestaw nie zastępuje indywidualnie wymodelowanych 36 lokacji.

## Zakres wdrożenia

| Etap | Zmiana | Gdzie sprawdzić |
|---|---|---|
| A · Logika | Sześć wypraw wymaga odbioru skrzyni i dostawy właściwą dłonią. Po złapaniu skrzynia wraca do punktu zapisu. Oddzielono osiągnięcia pocztówek. | [Ruch i cele](../game/scripts/walk.gd), [zapis](../game/scripts/journal.gd) |
| B · Światy | Zmieniono sylwetki na horyzoncie, rytm bram i otoczenie pomostów. Dodano boczne przejścia i finały rozdziałów. | [Horyzont](../game/scripts/horizon.gd), [sceneria](../game/scripts/scenery.gd) |
| C · Oprawa | Miedź, mosiądz i barwione powierzchnie mają odrębne właściwości materiałów. Pogoda zmienia gęstość mgły i opadów. Alarm wpływa na odcień mgły. | [Materiały](../game/scripts/archipelago.gd), [shader](../game/scripts/drift.gdshader) |
| D · Animacja | Dodano przechyły i skręty tułowia, pochylenie głowy podczas pościgu, reakcje awatarów na wysokość dłoni, efekty rękawic i pływające klejnoty. | [Przeciwnicy](../game/scripts/apparition.gd), [gracze](../game/scripts/crew.gd) |
| E · Stacja | Ekran pokazuje jednocześnie sześć kategorii zamiast przewijania dwudziestu pozycji. Pozostawiono przestrzenne stanowiska. Wznowienie otwiera ostatnią wyprawę od początku. | [Menu](../game/scripts/front.gd), [obsługa akcji](../game/scripts/director.gd) |
| F · Dłonie | Chwyt, zwolnienie, prędkość rzutu, opadanie kuli, dwie ręce, podciąganie i przerwanie przy utracie śledzenia. | [Arena](../game/scripts/arena.gd) |
| G · Salon | Pięć nowych konkurencji fizycznych. Osiem ze starszych prób solo ma ruchome pola. Wariant łagodny i puchar zachowują stałe pola. | [Reguły salonu](../game/scripts/arcade.gd), [obsługa rund](../game/scripts/director.gd) |
| H · Przeciwnicy | Łowca sprawdza ostatnie miejsce dźwięku i boki trasy, reaguje na obiekt lub szybki transport, po kolejnych pościgach wyprzedza ruch. Zwiadowca sprawdza kryjówkę i drugi wylot. | [Zachowanie](../game/scripts/haunt.gd) |
| I · Opowieść | Sześć strażników z odpowiedziami po pojedynku, wspólne zagadki z własnym echem, rzadszy wariant przejścia, wątek ostatniego promu. | [Strażnicy](../game/scripts/conductor.gd), [echo](../game/scripts/afterimage.gd) |
| J · Postęp | Czas rundy, rzeczywiste XP, nowe oznaczenia i rekord. Rękawice światów, Aurora, lustro awatara, dwie gabloty i trofeum miejskie. | [Galeria](../game/scripts/gallery.gd), [postęp](../game/scripts/journal.gd) |
| K · Martwa Fala | Cztery nadajniki, fioletowy cel na mapie, warunek postoju, prom i latarnia do schronu. | [Port](../game/scripts/harbour_view.gd) |
| L · Gra prywatna | Gracz może wyłączyć głos i zaproszenia. Serwer odrzuca próby kontaktu w tym trybie. Wyciszenie dotyczy obu kierunków głosu i zaproszeń do pojazdu. | [Serwer](../server/station.py), [zaproszenia](../server/invitations.py) |
| M · Muzyka | Siedem sekwencji z lokalnego banku brzmień. Zmiana tempa podczas pościgu, emisja przestrzenna, osobna głośność wariantu łagodnego. | [Dźwięk](../game/scripts/chime.gd), [partytury](../game/scripts/horizon.gd) |
| N · Koszt obliczeń | 96 elementów pogody w jednym MultiMesh, animacja cząstek na GPU, ograniczenie cieni i liczby odświeżeń, pamięć podręczna nazw menu. | [Sceny](../game/scripts/works.gd), [pogoda](../game/scripts/horizon.gd) |
| O · Diagnostyka | Histogram czasu klatek, P95 i P99, liczniki przekroczenia budżetów 72 i 90 Hz oraz ręczny eksport JSON na urządzeniu. | [Diagnostyka](../game/scripts/flight_check.gd) |

## Zasady rozgrywki i granice zmian

**Echo.** Na 35 trasach poza Dzwonnicą gra przechowuje w pamięci 60 ostatnich próbek w odstępach około 40 ms. Nie nagrywa widoku ani głosu. Dotknij lewą ręką niebieskiego punktu na pierwszym odcinku, odsuń dłoń i poczekaj na jej powrót w postaci echa. Prawą ręką dotknij złotego punktu w czasie odtworzenia. Stałe przytrzymanie obydwu punktów nie wystarcza. Pauza, utrata aktywności XR lub złapanie czyszczą historię ruchu. A zostawia na sześć sekund pułapkę w dawnej pozycji. Przechwycenie przeciwnika daje ochronę.

**Odnoga.** Zdobądź pierwszy rdzeń, wejdź na odsłonięty pomost i dotknij kryształu. Możesz pominąć drugi rdzeń. Brama gestów przy trzecim pozostaje obowiązkowa. Nagroda zależy od świata. Po pierwszej wizycie wybrane powroty odsłaniają złotą koronę oznaczającą rzadką odmianę. Harmonogram opiera się na numerze trasy i odwiedzinach. Wariant jest powtarzalny. Rękawice Aurora odblokowuje zdobycie rzadkiego śladu.

**Finały.** Na przedostatnim punkcie piątej głównej trasy każdego świata ruch zostaje zatrzymany. Trzeba wykonać wskazane gesty obu widocznych kontrolerów. Strażnicy korzystają z modeli rozwiniętych z dotychczasowych rodzin przeciwników.

| Świat | Strażnik | Reguła pojedynku |
|---|---|---|
| Pasmo Umarłych | Vox | Po każdym geście opuść obie dłonie. |
| Sad Dzwonków | Pomona | Utrzymaj pozycję przez 0,82 s. |
| Miasteczko Ciszy | Carillon | Pięć gestów w rytmie otwierających się okien. |
| Archiwum Burz | Fulmen | Czekaj na przerwy w wyładowaniach. |
| Teatr Drugiej Twarzy | Persona | Początkowa dłoń ustala kolejność powtórki. |
| Serce Minuty | Chronos | Zakończ sekwencję dłuższym przytrzymaniem opuszczonych dłoni. |

**Przeciwnicy.** Dysk przed środkiem trasy wyznacza kryjówkę. Zatrzymanie ogranicza wykrywanie, lecz łowca może nadal dojść do ostatniego celu. Po dwóch porażkach w danej wyprawie maleje szybkość pościgu i znika dodatkowy zwiadowca. Rozbudowane poszukiwanie i współpraca zwiadowcy działają lokalnie. Pokoje sieciowe zachowują synchronizację głównego pościgu przez serwer.

**Arena.** Wybierz Salon → Arena ruchu. W rzucie do bramy zwolnij chwyt, w Łapaczu zamknij go przy kuli. Unik polega na przeniesieniu obu dłoni na zieloną stronę. Wspinaczka wymaga naprzemiennego ciągnięcia uchwytów. W próbie Dwie dłonie przenieś oba końce do obręczy. Pięć trafień daje wygraną, trzy błędy lub upływ 60 sekund kończą próbę. Między punktami zwolnij oba chwyty. Rzut ma wspomaganie kierunku. Nowe próby działają solo i wymagają kontrolerów. Nie są częścią sieciowego pucharu. Poprzednie 16 prób zachowuje dotychczasowe zasady punktacji.

**Lustro i schron.** Lustro jest animowaną reprezentacją awatara z nakryciem głowy, która odzwierciedla ruch głowy i kontrolerów. Oszczędza dodatkowy przebieg renderowania całego pomieszczenia. A otwiera garderobę. Rękawice są lokalnym dodatkiem widocznym z perspektywy pierwszej osoby. Nie są rozsyłane do innych graczy. Dwa regały z tyłu stacji uzupełniają się po pokonaniu strażników, zdobyciu śladów i rozbudowie schronu.

**Miasto.** Bez ładunku i bieżącej misji zatrzymaj się na około 1,2 s przy czterech kolejnych znacznikach. Pasażer nie zalicza zadania. Ukończenie zapisuje lokalne trofeum. Wyjście z miasta przed ukończeniem rozpoczyna sekwencję od nowa. Nie ma wypłaty do portfela na serwerze.

**Diagnostyka.** W Stan gry wybierz P95 / P99, 72 Hz / 90 Hz lub JSON. Plik `user://frame-times.json` zawiera wyłącznie statystyki. Aplikacja nie wysyła go na serwer. Dane pochodzą z odstępów wywołań gry poza menu. Rozdzielczość histogramu wynosi 1 ms, ostatni przedział obejmuje 250 ms i więcej. Maksymalna klatka jest mierzona oddzielnie. 13,89 ms i 11,11 ms to budżety dla 72 i 90 Hz. Te statystyki nie obejmują działania kompozytora VR.

## Naprawy i weryfikacja

| Problem | Zmiana | Dowód |
|---|---|---|
| Polecenie transportu bez wymogu dostawy | Wprowadzono stan skrzyni, kontakt z ręką i odzyskanie po porażce na trasach 6, 12, 18, 23, 26 i 33. | Każdy transport sprawdzono oddzielnie i w pełnym przejściu kampanii. |
| Stałe +1 po powtórce | Liczba nowych oznaczeń wynika z różnicy przed i po zapisie. Podstawowe XP za rozegranie nadal są przyznawane. Wynik i nagrodę zapisuje jedno wywołanie. | Pierwsze przejście z kompletem oznaczeń daje trzy, drugie bez poprawy daje zero. |
| Identyfikator 1 dla tras graczy | Soczewka, komnata i radio własnej trasy zapisują się pod kodem pocztówki. Nie odebrano wcześniej zdobytych oznaczeń, ponieważ ich pochodzenia nie można pewnie odtworzyć. | Sprawdzono rozdzielenie trzech kluczy. |
| Trzymanie obu przycisków omijało moment echa | Lewą rękę trzeba odsunąć przed odpowiedzią. Przerwanie usuwa poprzednie próbki. | Testy zbyt wczesnego dotyku, nieruchomych dłoni, sekwencji i pułapki. |
| Przerwa w śledzeniu podczas rzutu | Arena zwalnia obiekt i oczekuje na oba otwarte chwyty. | Pięć prób przy dwóch częstotliwościach symulacji. |
| Przeciwnik zbyt blisko w kadrze, źle widoczna obręcz | Cofnięto i obniżono strażnika, zmieniono położenie celu oraz barwę przeszkody. | Ponowny render z końcowego APK. |
| Konflikt zaproszeń po wyciszeniu | Serwer czyści oczekujące zaproszenie i wspólną jazdę pary. Zablokowano przesył głosu w obu kierunkach. | Testy prywatności, izolacji, sesji i ponownego połączenia. |
| Niestabilne powtórzenie testu po jego awarii | Nowy test używa losowego przyrostka pliku obok identyfikatora procesu, aby uniknąć odczytu pozostawionego wyniku. Poprawiono też typ flagi rekordu i nazwy pól odczytywanych z diagnostyki. | Powtórzenie testu ze świeżymi zapisami oraz testy na zasobach APK. |
| Powielony wpis tłumaczenia lustra | Usunięto duplikat i sprawdzono klucze oraz parametry formatowania. | 644 unikalne wpisy po sześć dodatkowych wersji językowych. |

### Środowisko i artefakty

Godot 4.8 stable, GDScript, Python, websockets 16.0, OpenJDK 21, narzędzia Android SDK, lokalny OpenXR Loader i istniejące zasoby. Render na Mesa llvmpipe z wyłączonym XR. Skład plansz z kadrów gry wykonano w ImageMagick. Nie kupowano modeli, nie uruchamiano płatnego hostingu ani GitHub Actions. Dodatkowy koszt użytych usług wynosi 0 €.

| Plik | Rozmiar | SHA-256 |
|---|---:|---|
| BagaBoo-Ultimate-Quest-2.0.0-alpha.1.apk | 28 493 142 B | `8fca9a3a6d812426301799963778bdac379d0ae0b6adce10f807373689766c7e` |
| BagaBoo_2_0_USB.zip | 28 677 251 B | `2d7285ce9e503ea203121efc3a9496dddea05eb38a6bb978eb89a30b7eef21fe` |

Paczka jest przekazana prywatnie. Repozytorium zawiera kod, narzędzia, kadry i dokumentację. Pakiet `com.zbyniu20.bagabooultimate` zachowuje testową tożsamość podpisu RC4. Kontrola objęła 37 skryptów, trzy biblioteki ARM64, manifest VR, wyłączone debugowanie i kopię Android, wyrównanie 16 KiB, integralność ZIP i podpis. Weryfikacja domyślna potwierdziła v3, a dodatkowy przebieg z minimalnym SDK 24 potwierdził v2 i v3. Nie testowano fizycznej aktualizacji.

Zestaw USB ma 65 wpisów. Po rozpakowaniu sprawdzono SHA-256, uruchomiono skrypt powłoki dla Linuksa i lokalny serwer z zależnością z archiwum. Dwóch klientów dołączyło do poziomu. Osiem testów instalatora korzystało z symulowanych odpowiedzi ADB. Komunikat o instalacji w teście pochodzi z tej symulacji. Nie podłączano gogli ani nie uruchamiano skryptów Windows.

### Wyniki końcowego APK na komputerze

W kolumnie wyników podano liczbę asercji lub zdarzeń raportowanych przez dany skrypt. Poszczególnych wierszy nie sumujemy. Powtórzenie tego samego scenariusza podczas eksportu i po rozpakowaniu APK nie daje dwóch niezależnych dowodów sprzętowych.

| Próba | Wynik |
|---|---|
| [Nowe mechaniki](../tests/ultimate.gd) | 88/88 bez obrazu oraz 92/92 z czterema zapisami kadrów |
| Dzwonnica | 59/59 |
| Wspinaczka, komnaty i przeciwnicy | Cztery częstotliwości, 35 komnat i 16 wzorców zachowania, zero błędów |
| Trasy, pocztówki i odzyskiwanie profilu | 11 971/11 971 |
| Starsze gry salonowe | 64/64 |
| Sesja stacji i świata | 102/102 bez obrazu, 116/116 z kadrami |
| [Kampania](../tests/journey.gd) | 98/98, w tym 36 tras, finały i przewozy przy krokach symulacji 72 i 90 Hz oraz odczyt postępów |
| Pojazdy | 8 910/8 910, dodatkowo garaż i kontrakty bez błędów |
| Progresja i edytor | 200 wariantów nakryć, odznaki, schron, zakończenia i 24 przedmioty wyposażenia bez błędów |
| Kontrolery | 23/23 symulacji wejścia i 12/12 powiązań Touch |
| Odkrycia i światła | 188/188 oraz 458/458 |
| Języki | 18 893/18 893, brak brakujących kluczy w odwiedzonych ekranach, osiem języków |
| Obraz | 18 kadrów. Sterownik programowy nie obsługuje zmiany synchronizacji pionowej. Poprzednia próba na komputerze bez urządzenia ALSA wymagała zastępczego sterownika. Końcowy render używał sterownika Dummy. |

### Sesje równoczesne

- Serwer zaliczył testy profili, pojedynczej roli administratora, osobnych zagadek, rozdzielenia tras, ponownego połączenia, moderacji i zaproszeń. Przy 29 równoczesnych próbach zaproszenia jednego gracza przyjęto jedno. Sprawdzono 30 akceptacji, limit trzech prób i granicę 10 sekund.
- Próby transportu objęły 2, 4 i 30 klientów oraz odrzucenie 31. klienta. Próba ponownego połączenia uwzględniała opóźnienie 35–160 ms i pominięcie 25% pozycji. Dwa lokalne procesy wymieniły ramki głosu przez WSS. Przetestowano 16 turniejów po 30 zgłoszeń.
- Pełne sceny na plikach z APK zaliczyły zaproszenia w różnych językach 2/2, wspólny pojazd 2/2 i zawody 2/2. Sesja koncertowa uzyskała 30/30, a sesja ruchu miejskiego 30/30. Każdy klient potwierdził procedurę zakończenia. Próby korzystały z lokalnego serwera i tymczasowego wyjścia PulseAudio 48 kHz.
- W teście 30 aut przygotowanie trwało od 4,067 do 16,030 s, przejazd od 14,630 do 16,453 s, a zwolnienie próbek od 69 do 790 ms. To czasy wielu procesów dzielących zasoby jednego hosta. Nie opisują czasu uruchamiania na goglach.

### Stabilność

W ciągu 60,024 s wykonano 761 cykli przejścia między wyprawą, bazą i salonem. Różnica raportowanej statycznej pamięci silnika względem 25. cyklu wyniosła +211 796 B przy progu 32 MiB. Próba nie mierzy zajętości pamięci GPU, nagrzewania, zużycia baterii ani stabilności po godzinie gry. Cały końcowy przebieg [validate_candidate.sh](../tools/validate_candidate.sh) zakończył się komunikatem `Candidate checks passed`.

## Co pozostaje do sprawdzenia

1. **Quest 3S i Quest 3.** Instalacja i aktualizacja z RC4 z zachowaniem postępu, zimny start, śledzenie Touch i obraz w obu oczach. Potwierdzenie poprawności shadera w trybie stereo.
2. **Ergonomia.** Dostępność kryształu, zasięg rąk, rytm Vox i Carillon, czytelność gestów, siła rzutu, odczucie jazdy, ruch przeciwników i uśpienie. Najpierw spokojny wariant. Przerwij w razie dyskomfortu.
3. **Długie sesje.** Zmierzyć rzeczywistą płynność, opóźnienie, czas CPU i GPU, temperaturę, pamięć i baterię. Porównać opady i cienie na tej samej trasie. Bez tych pomiarów nie ma podstaw do gwarancji stałych 72 ani 90 FPS.
4. **Sieć.** Dwa niezależne urządzenia, zgoda i odmowa nagrywania, wyciszenie, jakość głosu, zaproszenia i wznowienie. Potem grupa w różnych sieciach. Tryb ciszy nie zastępuje nadzoru rodzicielskiego ani moderacji publicznej.
5. **Wydanie publiczne.** Wymaga decyzji o utrzymaniu serwera, profilu i odzyskiwaniu danych, stałym podpisie, ochronie młodszych graczy oraz weryfikacji wyników. Tłumaczenia potrzebują korekty językowej. Nie uruchomiono publicznej usługi ani publikacji sklepowej.

## Odtworzenie i powrót do poprzedniego kodu

Środowisko, zależności i zmienne kompilacji opisano w [README](../README.md). Podstawowe sprawdzenie nowych mechanik po imporcie z katalogu repozytorium wykonują poniższe polecenia.

```bash
godot --headless --xr-mode off --path game --import
godot --headless --xr-mode off --path game --script "$PWD/tests/ultimate.gd"
python3 tests/privacy.py
python3 tests/languages.py
```

Budowa korzysta z `bash tools/quest.sh`. Pełna walidacja przyjmuje ścieżkę do podpisanego APK. Skrypt prywatnego zestawu USB jest przypięty do dokładnych bajtów przekazanej paczki. Nowa kompilacja ma inną sumę.

Do porównań z RC4 utwórz oddzielny katalog roboczy z wersji wyjściowej podanej na początku raportu. Nie cofaj historii wspólnej gałęzi. Starszy APK ma niższy numer Androida. Nie odinstalowuj gry w celu obejścia konfliktu podpisów lub numeru wersji, bo możesz stracić lokalny profil.
