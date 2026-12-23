# BagaBoo Ultimate · Zaginiona sekunda

**23 grudnia 2026 · Wydanie testowe 1.0.0-rc.4 · Android 103 · Quest 3 i 3S**

Raport obejmuje RC3 i RC4 od [poprzedniego kandydata](RAPORT_1_0_RC2.md). Koszt dodatkowych usług wyniósł 0 €. Gra solo działa lokalnie. Pokoje grupowe wymagają hosta. Prywatne APK i zestaw USB są przeznaczone do instalacji próbnej. Testy odbyły się na Linuksie. Start na goglach i jakość w VR pozostają do potwierdzenia.

## Pierwsze uruchomienie

Na nowym profilu gra startuje po angielsku. Na ekranie startowym przed zatwierdzeniem przyciskiem A naciśnij X raz, żeby wybrać polski, albo dwa razy, żeby wybrać niemiecki. W bazie wybierz **Language**. Dostępne są English, Polski, Deutsch, Español, Français, Nederlands, Italiano i Português. Po zmianie na polski pozycja nazywa się **Język**. Wyboru dokonuje każdy gracz osobno. Na komputerze działa też klawisz L.

Zapis pl lub en z poprzedniej wersji ma pierwszeństwo. Brak zapisu albo nieznany kod powoduje wybór angielskiego. Menu, opisy, wskazówki do zagadek, nazwy tras i komunikaty rozgrywki działają bez pobierania danych. Głos graczy jest przekazywany bez tłumaczenia. Oznaczenia kontrolerów, kody, nazwy własne i część skrótów technicznych pozostają wspólne.

## Zaproszenia

W tym samym pokoju otwórz menu Y na wybranym poziomie. Wybierz **Crew & voice → Invite to this level** lub **Ekipa i głos → Zaproś na ten poziom** i wskaż gracza. Widać numer nadawcy, nazwę miejsca, próbę i odliczanie. Odbiorca przytrzymuje X i naciska A, żeby dołączyć, lub B, żeby odmówić. W edytorze służą do tego J i N.

| Zdarzenie | Skutek |
| --- | --- |
| Pierwsza lub druga odmowa albo upływ 10 s | Można wysłać kolejne zaproszenie. Serwer odrzuca spóźnioną akceptację. |
| Trzecia nieprzyjęta próba | Blokada kolejnej próby od tego nadawcy do tego odbiorcy do końca sesji serwera. Na serwerze z profilami samo ponowne połączenie nie zeruje licznika. |
| Przyjęcie | Gracz przechodzi na poziom nadawcy. Licznik dla tej pary w tym kierunku wraca do zera. W mieście wybiera rodzaj kontraktu. |
| Wyjście nadawcy, zmiana trasy lub wyciszenie podczas oczekiwania | Zaproszenie zostaje anulowane. Wysłana próba pozostaje wykorzystana. |
| Zajęta skrzynka lub zablokowany poziom | Brak nowej próby. Każdy zachowuje własną zagadkę. |

Przyjęto jedną oczekującą wiadomość przychodzącą i jedną wychodzącą na osobę. Zaproszenie działa wewnątrz gry. Nie wysyła powiadomień do znajomych Meta poza pokojem. Zaproszenie do samochodu działa oddzielnie.

## Zmiany w grze

- W sześciu światach są łącznie 36 tras z Dzwonnicą, 16 prób w salonie, puchar, Montażownia oraz ukryte miasto Martwa Fala. Na 35 trasach dodano po trzy światła do ocalenia. Przytrzymaj wskazaną dłoń przy celu przez około 0,16 s. W ustawieniu łagodnym cel pozostaje nieruchomy. Nagrody są widoczne w bazie. Postęp jest zapisywany lokalnie.
- Zmieniono animacje i sylwetki łowców, twarze oraz rękawice awatarów, oznakę administratora, światła i detale pojazdów. Dodano dekoracje, odmienne kolory światów i przestrzenne odgłosy. Część geometrii jest grupowana. Modele i lokacje korzystają ze wspólnych elementów generowanych w kodzie.
- Obrót w bazie uwzględnia pozycję głowy. Przejście do zagadki wygasza ruch. Poprawiono kalibrację, kontakt z przeszkodami i powrót po przerwie. W sześciu pojazdach sprawdzane są przód, środek i tył, również podczas skrętu. Ruch dzieli się na krótkie odcinki. Menu zatrzymuje samochód.
- Oddzielono awatary i głos w grupach różnych tras graczy. Wyciszenie profilu na hoście z bazą SQLite przetrwa zmianę numeru gracza. Serwer rozsyła stan równolegle. Odsłuch i mikrofon są domyślnie wyłączone. Zasięg głosu w strefie wynosi 14 m, do czterech pobliskich mówców na słuchacza.
- BoyIsGamer to jedna rola administratora na bazę serwera. Wymaga sparowania przez właściciela. Sama nazwa ani uruchomienie pokoju USB nie przydzielają roli. Nie ma globalnego powiązania z kontem Meta.

## Sprawdzenie wydania

| Element | Wynik |
| --- | --- |
| Pakiet | com.zbyniu20.bagabooultimate, 28 443 164 B, Android min. 29 i docelowy 36, ARM64 |
| Kompilacja | Godot 4.8 stable, OpenXR loader 1.1.65, szablon Release, debugowanie i kopia Android wyłączone |
| Kontrola APK | Podpis testowy V2 i V3, wyrównanie 16 KiB, trzy biblioteki ARM64, 32 skrypty, aktywność VR, mapa Touch, bank dźwięków i trzy pliki językowe |
| Zestaw USB | 28 627 105 B, 65 wpisów. APK, instrukcja, skrypty Windows i Linux, serwer i websockets 16.0 wraz z licencją. Wymaga Pythona 3.11+ i ADB. |
| Próba po rozpakowaniu ZIP | Kontrola sumy, skrypt sprawdzający na Linuksie, start serwera bez zewnętrznych bibliotek Pythona, dwóch klientów i przyjęcie zaproszenia |
| Instalator | Osiem testów z symulowanym ADB. Nie przeprowadzono instalacji na urządzeniu ani próby skryptów w Windows. |

SHA-256 plików przekazanych prywatnie

```text
0def1360a6a643c491a4bd33e75eaeb65deae20e41cbc607a6925d24a0b68405  BagaBoo-Ultimate-Quest-1.0.0-rc.4.apk
75afc33eefa9aa256e7d51f4f01a9f4422b96e4a89d209482c2239b9b2c31a52  BagaBoo_Quest_1_0_RC4_USB.zip
```

## Zasoby wyjęte z podpisanej paczki

Uruchomiono skompilowane skrypty i sceny z katalogu assets w Godot na Linuksie z wyłączonym XR. Wyniki liczą sprawdzenia warunków w testach. W szczególności liczba kontroli tekstu obejmuje wielokrotny pomiar wierszy w różnych stanach ekranu.

| Zakres | Wynik |
| --- | --- |
| Dzwonnica, wspinaczka i przeszkody | 59/59, cztery kroki czasowe, 35 komnat i 16 zachowań bez błędów |
| Trasy i zapis | 11 971/11 971. Dwa przejścia od nowego profilu, 74/74 kontroli. Po wczytaniu zachowano 36 ukończeń w każdym przebiegu. Automat znał rozwiązania. |
| Salon i sesja | 64/64 oraz 102/102 |
| Pojazdy | Sześć pojazdów, garaż i sześć kontraktów bez błędów. Jazda 8 910/8 910 przy 45, 72, 90 i 120 krokach na sekundę. |
| Postęp | 200 wariantów stroju, cykle, schron, zakończenia i 24 elementy edytora bez błędów |
| Sterowanie | 23/23 z symulowanymi kontrolerami oraz 12/12 przypisań Touch |
| Odkrycia | 188/188 oraz 458/458 dla świateł, w tym niewłaściwa dłoń i trwałość zapisu |
| Języki | 17 629/17 629. Sprawdzenie domyślnego języka, wyboru i odczytu preferencji, szerokości wierszy, ekranów i zagadek. Wszystkie klucze wywołane na sprawdzonych ekranach miały tłumaczenia. |
| Osobna kontrola źródeł | 614 angielskich kluczy z sześcioma dodatkowymi tłumaczeniami, zgodne argumenty formatowania. Polski i angielski są również zapisane bezpośrednio w kodzie gry. |

## Gra sieciowa

Testy połączeń korzystały z serwera Python i lokalnych klientów na jednym komputerze. Pełne sceny uruchamiano początkowo z projektu, a w końcowych próbach z zasobów APK, bez renderowania obrazu, z limitem 30 klatek na sekundę i symulowanym dźwiękiem. Wyniki opisują wymianę danych oraz stan scen. Nie mierzą szybkości rysowania 29 awatarów na mobilnym GPU.

| Próba | Wynik |
| --- | --- |
| Zaproszenia na serwerze | Akceptacja przed upływem 10 s, odmowa przy 10 s, trzy próby, powrót profilu po rozłączeniu, powtórzenie starej odpowiedzi, blokada ukrytej trasy i wyciszenie. Z 29 jednoczesnych próśb do jednej osoby przyjęto do skrzynki jedną. Osobno sprawdzono 30 akceptacji. |
| Dwa procesy gry | Nadawca pozostał przy angielskim. U odbiorcy sprawdzono w ośmiu językach nazwę poziomu i polecenie dołączenia. Odmowa, rzeczywiste 10 s bez odpowiedzi, przyjęcie za trzecim razem. Oba procesy potwierdziły obecność drugiego awatara na poziomie 8. |
| Miasto i puchar w dwóch procesach | Wspólny przejazd, zmiana trybu, pasażer i wynik konwoju 1 do 0. Osobne zaliczenie pucharu. |
| Transport i uprawnienia | 2, 4 i 30 klientów, odmowa dla 31. uczestnika. Osobne zagadki, pozycje, koncert, jedyny administrator, odrzucenie ponownego użycia kodu i usunięcie gracza. |
| Pokój z 30 pełnymi scenami | 30/30. Każdy klient miał 29 zdalnych awatarów w scenie. Jeden nadawca wysłał sztuczny ton, 29 pozostałych utworzyło źródło dźwięku. Wspólnie zakończono koncert. |
| Testy serwera miejskiego | 28 indywidualnych zamków, podział 450 + 450, samodzielna wypłata 90 + 0, pościg i podział 600 + 600. Przypływ, fałszywy adres, ratunek, wyścig 6 do 1 i brak podwójnej wypłaty. |
| Awaria połączenia i głos | Symulowane opóźnienie 35–160 ms i pominięcie 25% pozycji. Powrót profilu, trwałe wyciszanie i izolacja tras. W osobnej próbie dwa procesy Godot wymieniały dane głosu przez lokalne WSS z tymczasowym certyfikatem. |
| Zawody | 16 turniejów po 30 zgłoszeń. Sprawdzono odliczanie, przedwczesne i podwójne wyniki oraz wygaśnięcie. |
| Miasto z 30 pełnymi scenami | 30/30 na zasobach APK przy wyjściu PulseAudio. Każdy klient widział pojazdy pozostałych 29. Piętnaście osób współpracowało przy pierwszej wspólnej dostawie bez wypłaty na tym etapie. Pozostałe piętnaście osób zaliczyło samodzielny kurs po 240 monet. |

## Problemy wykryte w testach

1. Pierwotna próba miasta w RC3 zakończyła się błędami 16 z 30 procesów. Przeniesiono generowanie próbek audio do etapu eksportu i dodano ponowne wykorzystanie danych siatek. Pierwsze powtórzenie zakończyło się poprawnie. W RC4 przy wyjściu ALSA bez podłączonego urządzenia próby nadal przekraczały 49 sekund. W dwóch przebiegach ze źródeł limit przekroczyło 25 i 12 procesów, a na wyeksportowanych plikach pięć. Do limitu wlicza się czas startu wszystkich procesów i oczekiwania na zebranie grupy. Ten wariant testu pozostaje niestabilny.
2. Przy innych sterownikach wszystkie auta dojechały, ale część procesów zgłaszała pozostawione zasoby dźwięku przy zamykaniu. Test nie dochodził do końcowego potwierdzenia po instrukcji oczekiwania wewnątrz metody zwracającej decyzję o zamknięciu drzewa scen. Rozdzielono obsługę klatki i kończenie sesji. Automat wymaga teraz komunikatu o ukończeniu sprzątania z każdego procesu. Dla miasta sprawdza słabe referencje do wszystkich próbek banku.
3. Po zmianie w teście uruchomiono prywatne wyjście PulseAudio 48 kHz na komputerze testowym. W pierwszej poprawnej próbie 30 samochodów przygotowanie klienta trwało 3,859–17,913 s, sam przejazd 14,460–15,997 s. Wszystkie procesy potwierdziły zwolnienie próbek po 44–162 ms od zlecenia usunięcia sceny. Limit 49 s pozostał bez zmian. Poprawki tej części dotyczą narzędzi testowych. Użyto tego samego podpisanego APK.
4. Pierwszy zbiorczy przebieg skryptu zatrzymał się na próbie miejskiej. Dalsze wyniki pochodzą z oddzielnych uruchomień. Nie wyciągamy z nich wniosków o wydajności 30 oddzielnych gogli.
5. Na koniec powtórzono kolejno wszystkie pięć prób pełnych scen z zasobów APK. Zaproszenia, wspólne auto i zawody uzyskały po 2/2. Koncert i przejazd uzyskały po 30/30. Każdy proces potwierdził zakończenie procedury wyjścia. W drugim udanym przejeździe przygotowanie trwało 6,474–19,616 s, jazda 13,019–14,452 s, a zwolnienie próbek 24–257 ms.

## Stabilność i obraz

Przez 60,225 s przeprowadzono 666 cykli przełączania wypraw, stacji i salonu. Wzrost statycznej pamięci silnika względem 25. cyklu wyniósł 210 230 B przy progu 32 MiB. Ta krótka próba nie mierzy zajętości pamięci GPU ani nagrzewania urządzenia.

Z zasobów APK zapisano 31 obrazów w Godot przy wyłączonym XR i renderowaniu Mesa llvmpipe. Sesja uzyskała 116/116, odkrycia 197/197, języki 17 637/17 637 wraz z zapisem ośmiu kadrów. Sterownik zgłosił brak możliwości zmiany synchronizacji pionowej. Portrety przeciwników i grupa awatarów zostały ustawione przez scenariusz testowy. Pokazują modele gry. Zrzuty przedstawiają pojedynczy widok z komputera.

## Co pozostaje przed publicznym wydaniem

- Sprawdzić instalację, pierwszy start OpenXR, obraz w obu oczach, śledzenie dłoni, odczucia podczas jazdy, zasięg, wibracje, uśpienie i wznowienie na Quest 3S. Sprawdzić czytelność tłumaczeń w goglach i zlecić ich korektę osobom biegle posługującym się każdym językiem.
- Zmierzyć rzeczywistą płynność, pamięć, zużycie baterii i temperaturę podczas dłuższej gry. Krok symulacji 72 lub 90 Hz nie potwierdza uzyskania takiej liczby klatek na sekundę.
- Na co najmniej dwóch urządzeniach sprawdzić mikrofon, odmowę zgody na jego użycie, wyciszanie, słyszalność, powrót do gry i zaproszenia. Przetestować różnych operatorów sieci oraz grupę graczy z niezależnymi urządzeniami.
- Do publicznego działania potrzebne są decyzje o hostingu, trwałym podpisie, odzyskiwaniu profili i sposobie weryfikacji wyników oraz ochrony młodszych graczy. Nie uruchomiono publicznej usługi ani płatnego hostingu.

[Instalacja USB](QUEST_USB.md) · [Historia napraw](BUGFIX_LOG.md) · [Uruchomienie i weryfikacja](../README.md)
