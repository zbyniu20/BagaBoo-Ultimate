# BagaBoo Ultimate 84 · Przejęcie pokoju i czat głosowy

27 grudnia 2026 · wariant itch · 84.0.0-test.1 · kod 184 · koszt prac 0 €

## Co zauważy gracz

Wszyscy w pokoju powinni mieć wydanie 84. Po utracie gospodarza gra sama odnajduje wyznaczonego następcę. Pozostałe osoby nie wpisują kodu. Gdy nowy gospodarz chce zaprosić kogoś na stacji, podaje nowy PIN, a w Wi-Fi również swój lokalny adres IPv4. W czasie odzyskiwania pokoju transmisja głosu jest wstrzymana. Gracz nadal może wyłączyć mikrofon. Wyjście z pokoju lub utrata fokusu kończy rozmowę.

Po wznowieniu zachowane są miejsca graczy, ustawienia odsłuchu i indywidualne wyciszenia. Głos wraca z pustą kolejką, żeby uniknąć odtwarzania starych słów. Nadawanie wymaga wcześniejszego włączenia mikrofonu i odpowiedniego uprawnienia. Pokój mieści 30 graczy. Jednocześnie głos może przekazywać do sześciu osób. Pozostałe słuchają, a kolejne głosy wchodzą po zwolnieniu miejsca.

## Jak działa zmiana gospodarza

Gospodarz wybiera najniższy zajęty numer poza swoim. Przy zmianie składu rozsyła plan przejęcia. Każdy klient dostaje własne jednorazowe potwierdzenia, a następca komplet dla ekipy. Po utracie gospodarza nowa instancja pokoju ma inny PIN i numer sesji. Gość i następca sprawdzają swoje potwierdzenia. Gra ponownie weryfikuje nicki przez istniejący mechanizm kont. Proces przejęcia nie przekazuje następcy hasła ani tokenu sesji konta.

Gra uznaje brak wiadomości od gospodarza przez 4,4 s za awarię. Jawna informacja o wyjściu pozwala reagować szybciej. Jeśli wrócą wszyscy, pokój rusza od razu. Przy niepełnym składzie następca czeka do 13 s od rozpoczęcia własnego przejęcia i potrzebuje ścisłej większości ocalałego składu, licząc siebie. Oczekiwanie na połączenia kończy się po 22 s. Przykładowo z 29 ocalałych trzeba zebrać co najmniej 15. Wykluczenie z pokoju jest osobną operacją.

Scary GTA korzysta z ostatniego poprawnego stanu miasta, jaki otrzymał następca. Zmienia się źródło symulacji i zaczyna nowa seria numerów rozliczeń. Salda już zapisane na urządzeniu zostają. Nie ma gwarancji odtworzenia zmian, których poprzedni gospodarz nie zdążył rozesłać. Niezatwierdzone głosowania i stare akcje są kasowane. W trwającej rundzie Monster następca przejmuje rolę potwora, jeśli brak innego i zostało co najmniej dwóch uczestników rundy.

## Przebieg prac i pomiary

Testy obciążenia wykorzystywały 30 osobnych procesów Godot na jednym komputerze, lokalny PeerJS i STUN oraz prawdziwe kanały danych WebRTC. Użyto wspólnego czasu startu, sceny stacji, głosowania na Scary GTA i ruchomych postaci. W 60% czasu próby proces gospodarza był bez ostrzeżenia kończony sygnałem SIGKILL. Po tym momencie grało 29 osób. Przesyłano syntetyczne ramki po 20 ms, z trzema rotującymi źródłami mowy. Uruchomienie było bez obrazu, do 25 klatek na sekundę i z 30 krokami fizyki na sekundę. W grze pozostaje 90 kroków fizyki. Próba nie mierzy płynności renderowania VR.

| Próba | Powrót graczy | Mediana powrotu | Najpóźniejszy powrót głosu | Pomiary z brakami postaci | Odrzucone ramki* |
|---|---:|---:|---:|---:|---:|
| 360 s · pierwsze ustawienia | 29/29 | 8,208 s | 8,559 s | 0/248522 | 6,034% |
| 180 s · krótszy limit | 29/29 | 5,047 s | 5,451 s | 0/120578 | 7,312% |
| 180 s · końcowe ustawienia | 29/29 | 4,914 s | 5,022 s | 0/121189 | 3,411% |
| 75 s · wirtualny mikrofon | 3/3 | 4,771 s | 4,815 s | 0/5715 | 0,008% |

\* Udział odrzuconych ramek w sumie odtworzonych i odrzuconych. Licznik obejmuje przepełnienie kolejki, opóźnienia i duplikaty. Nie jest pomiarem strat samego łącza. Pomiary widoczności dotyczą liczby obiektów postaci po rozgrzewce, z pominięciem przerwy na przejęcie i jednej sekundy po nim. Czas przywrócenia głosu oznacza pierwszą ramkę przekazaną do odtwarzacza po potwierdzeniu składu i miasta.

Pierwszy start przerwano po wykryciu wyścigu przy zapisie pliku z czasem rozpoczęcia. Zapis jest teraz atomowy. W próbie 360 s komplet danych powstał przed błędem składni uruchomionego skryptu powłoki, który zmieniłem podczas pracy. Zestaw 30 podsumowań sprawdził niezależny analizator. W kolejnej próbie wszystkie 29 klientów potwierdziło powrót, lecz jeden klient przy zamykaniu kanału zgłosił błąd SCTP. Ten przebieg nie przeszedł całej kontroli. Dodałem informację o wyjściu, sprawdzanie stanu połączenia i krótki czas na dostarczenie ostatniego komunikatu. Odtwarzacz przy zapełnieniu obu buforów szuka podobnych fragmentów fali i łagodnie łączy je, skracając przeciążoną ramkę o 3–6 ms. Zwykłe ramki pozostają pełnej długości.

## Co udało się potwierdzić

- Końcowa próba 30 procesów trwała 180 s. Przez 108 s działał pełny pokój. Po awarii pozostało 29 osób. Publikowany pomiar pochodzi z ostatniej wersji źródeł. Testy sieciowe uruchomiono w Godot na Linuksie. Gra przekazała 706098 ramek głosu do odtwarzaczy. Licznik odrzuceń wyniósł 24936. Mechanizm skracania zadziałał 129171 razy i usunął łącznie 387,5 s próbek zsumowanych dla wszystkich odbiorców. Nie potwierdzono jakości odsłuchowej ludzkiej mowy.
- Maksymalny zaobserwowany odstęp pętli pomiarowej wyniósł 1108 ms, a najdłuższy zaobserwowany okres bez wzrostu licznika głosu poza migracją 388 ms. Zmiana pamięci statycznej Godot po rozgrzewce wyniosła maksymalnie 297586 bajtów na proces. Ograniczenie kolejki wynosi osiem ramek. Nie mierzono pełnej pamięci natywnej ani zużycia zasobów na goglach.
- Cztery wirtualne mikrofony przechwytywały ton przez PulseAudio i AudioStreamMicrophone. Każdy z trzech pozostałych klientów wznowił nadawanie i odbiór. Odtworzono 35 613 ramek, odrzucono 3. Ten przebieg poprzedził końcową korektę dobrowolnego wyjścia.
- W jednym procesie przeprowadzono 100 kolejnych zmian gospodarza ENet z ponownym dołączeniem byłego gospodarza jako gracza. Przywracano komplet 30 miejsc. Odebrano 2900/2900 komunikatów ruchu. Powiadomienia o rozłączeniu w tym teście były wstrzykiwane.
- W przyspieszonej symulacji 60 min przekazywania głosu przy 30 miejscach, maksymalnie sześciu nadawcach i wyłączonym odsłuchu gospodarza przeliczono 1 040 320 ramek wejściowych. Celowo pominięto 28 895, a 14 650 zduplikowano. Kontrola objęła 10 434 192 pakiety wyjściowe w pamięci, z próbkowaniem adresatów i sprawdzeniem łącznej liczby bajtów. Nie wystąpiła rozbieżność. To odrębna próba logiki przekazywania, bez sieci i renderowania.
- Zestaw źródłowy Godot przeszedł 2846 sprawdzeń. Dodatkowo przeszły testy profilu eksportu, lokalnego kontraktu API kont i magazynu sesji JVM. W teście Monster wynik jest najpierw synchronizowany z gospodarzem, a po awarii sprawdzane są punkty, wyciszenia i rola potwora. Wstępną próbę odrzucono, ponieważ stan wpisany lokalnie mógł zostać nadpisany starszą tablicą wyników.
- Zbudowano osobny wariant com.zbyniu20.bagabooultimate.itch. Sprawdzono manifest VR, biblioteki ARM64, wyrównanie 16 KiB, podpis v2/v3 na tymczasowej kopii i skrypty wyjęte z APK w Godot na Linuksie. Dostarczona wersja APK jest niepodpisana. SHA-256 pliku APK wynosi `4af413cedb292f14703800f7a90b340bb47ba32ec09180e066082ea22613db57`.

Wyniki zawiera katalog docs/stage84 w archiwum źródłowym. Skrypt results84.py analizuje podsumowania każdego klienta, a Testy.md opisuje kroki odtworzenia.

## Granice weryfikacji

Do przejęcia potrzebny jest osiągalny następca. Jednoczesna utrata gospodarza i następcy, trwały podział sieci, niedostępna sygnalizacja lub blokada bezpośredniego WebRTC przez NAT mogą zakończyć sesję. Brak zewnętrznego serwera rozstrzygającego podział sieci i płatnego przekaźnika TURN. Do sieci LAN używaj zaufanego Wi-Fi. Nie zmieniano usługi Cloudflare, nie uruchamiano GitHub Actions i nie publikowano gry.

Przed wydaniem dla graczy pozostają testy na fizycznych Quest 3S. Potrzebne są różne łącza domowe, mowa ludzi, kontrola słyszalności po wyciszeniu i po wybudzeniu, zmiana gospodarza podczas rzeczywistej rozgrywki oraz pomiar czasu klatek, temperatury i pamięci po długiej sesji. Wydanie testowe zachowuje dotychczasowe potwierdzenie 18+. Wyniki lokalne nie gwarantują braku przerw na dowolnym łączu.
