# BagaBoo Ultimate 83 · konta, pokoje internetowe i rozmowy

27 grudnia 2026 · 83.0.0-test.1 · kod 183 · wariant com.zbyniu20.bagabooultimate.itch · koszt wykonanych prac 0 €.

## Dla gracza

1. Na Stacji 59 otwórz **Ekipa i głos**. Pierwszą czynność sieciową trzeba wybrać ponownie jako deklarację pełnoletności w tej edycji testowej.
2. **Zaloguj • BagaBoo** korzysta z istniejącego nicku i hasła. Na własnych goglach możesz wybrać **Zaloguj i zapamiętaj 7 dni**. Pozostałe osoby mogą dołączyć jako goście. Na wspólnym urządzeniu użyj zwykłego logowania i po grze wybierz **Wyloguj**.
3. Na Quest przed otwarciem pokoju wybierz **Zezwól na mikrofon**, jeśli brakuje uprawnienia. Możesz odmówić i nadal słuchać innych. Udzielenie zgody samo nie włącza nadawania.
4. Gospodarz wybiera **Utwórz pokój online** i po jego otwarciu podaje znajomym prywatnie osiem cyfr. Goście wybierają **Dołącz kodem**. Gracze powinni mieć wydanie 83. Używaj zaufanej grupy. Zapasowym wariantem w tej samej sieci jest Wi-Fi z lokalnym IPv4 i PIN-em.
5. Odsłuch w pokoju włącza się domyślnie. Wybierz **Włącz mikrofon**, żeby mówić. Wyłącz go w tym samym menu lub wycisz wybraną osobę. **Wyłącz głos** wyłącza też nadawanie. Utrata fokusu lub opuszczenie pokoju zatrzymuje rozmowę.
6. Każdy odblokowuje port na swoim zapisie. Na wspólną podróż do Scary GTA wszyscy głosują w ciągu 15 sekund. Po utracie gospodarza grupa musi wrócić na stację i utworzyć nowy pokój.

## Co się zmieniło

**Konto.** Gra wysyła dane do usługi bagaboo-api.bagaboo-api.workers.dev używanej przez BagaBoo i Next. Sprawdza podpisane potwierdzenie nicku, adresata, jednorazową liczbę i ważność. Oba identyfikatory Ultimate spełniają pokazane reguły funkcji vouch. Podczas dobrowolnego zapamiętania Android Keystore chroni klucz AES-GCM. Operacje klucza odbywają się poza wątkiem gry. Do pliku trafia zaszyfrowana sesja. Hasło nie jest zapisywane. Zwykła sesja trwa maksymalnie godzinę, zapamiętana do siedmiu dni, z możliwością wcześniejszego odrzucenia przez serwer. Po wznowieniu gra pyta o świeże potwierdzenie. Przy braku sieci można przywrócić konto później. Odrzucenie zapisanej sesji przez serwer lub wylogowanie usuwa ją. Dla członka pokoju wystawiane jest osobne potwierdzenie. Host widzi potwierdzenie nazwy, bez hasła i tokenu logowania. Sam nick nie przyznaje uprawnień administratora.

**Połączenia.** Pełny wariant zawiera oficjalne webrtc-native 1.2.2-stable. Przygotowano sygnalizację PeerJS przez WSS, obsługę zajętego kodu, ponawianie propozycji połączenia, kolejkowanie informacji ICE i wznowienie sygnalizacji po przerwie. Zestawione kanały mogą pracować podczas przywracania sygnalizacji. Zamknięte lub przeciążone kanały nie dostają kolejnych spóźnionych próbek. Ruch awatarów trafia do sieci do 20 razy na sekundę w grupie do sześciu osób. Większe grupy mają niższą częstotliwość. Gospodarz przekazuje ruch, głos i stan wspólnego miasta. Serwer kont Cloudflare działa oddzielnie. Brak wspólnych pokoi z Next.

**Rozmowa.** Mono 16 kHz, próbki po 20 ms, nieliniowe kodowanie 8-bitowe, wykrywanie ciszy i ograniczona kolejka na rozmówcę. Odbiornik porządkuje próbki, odrzuca zbyt późne i obsługuje maksymalnie sześć równocześnie mówiących osób. Jest to wspólny kanał grupowy. Ruch głosu trafia bezpośrednio do gospodarza i słuchaczy. Projekt nie zapisuje nagrań. LAN przez ENet używaj tylko w zaufanej sieci. Przy grze online PeerJS i STUN uczestniczą w nawiązywaniu połączenia, a adresy sieciowe stają się widoczne w ramach zestawiania połączeń.

## Wyniki i ograniczenia

- Aktywny serwer kont odpowiedział HTTP 200 na zapytanie o dostępność. Nie użyto prywatnych danych logowania i nie zmieniono Cloudflare ani bazy D1. Testy protokołu wykonał odizolowany serwer z tymczasowym kluczem. Sprawdził logowanie, ponowne potwierdzenie bez wysyłania hasła, nazwę w pokoju, odrzucenie cofniętego tokenu, błędy danych i wylogowanie. Wynik 18/18. Test mechanizmu szyfrowania w JVM 5/5. Sam sprzętowy magazyn kluczy Androida wymaga sprawdzenia na urządzeniu.
- Próby Godota na czystej kopii zakończyły się wynikiem 2811/2811. Dodatkowo pięć testów profilu Android. Kontrole uruchomione ponownie na wyeksportowanych skryptach rozliczono osobno.
- Pierwsze połączenie z publicznym serwerem kodów nie dostarczyło propozycji do gospodarza. Po uzupełnieniu komunikatów i ponawiania oferty dwie instancje zestawiły kanały. W powtórce z wirtualnymi mikrofonami przez 24 sekundy odtworzyły 1176 i 1175 ramek, bez odrzuceń i bez zaniku awatarów w oknie pomiaru. Użyto publicznej sygnalizacji przez lokalny adapter proxy, lokalnego STUN oraz bezpośrednich kanałów WebRTC na jednym komputerze. Sygnał kontrolny przeszedł przez wejście audio, kodowanie, kanał gry i odtwarzanie. Nie oceniano zrozumiałości rzeczywistej mowy ani pogłosu.
- W czterominutowym teście sześciu procesów z lokalną sygnalizacją każdy gracz widział pięć pozostałych postaci w każdej mierzonej klatce po pierwszych czterech sekundach. Odtworzono 355 354 ramki głosu, a odbiorniki odrzuciły 138. To liczniki aplikacji, nie miara wszystkich strat sieciowych. Po pierwszych 45 sekundach przyrost pamięci raportowanej przez Godota do końca próby wyniósł około 34–49 kB na proces. Największy odstęp między klatkami testu wyniósł 210 ms podczas równoległych prac. Pomiar obejmuje procesy bez renderowania obrazu. Nie daje wyniku FPS na goglach.
- W drugim przebiegu, 90 sekund z sześcioma osobami bez równoległego eksportu APK, nie odnotowano brakujących awatarów. Odtworzono 133296 ramek, odrzucono 198. Najdłuższy odstęp między klatkami procesu wyniósł 226 ms. Nie można przypisać opóźnień wyłącznie eksportowi. W obu próbach sygnał audio podano bezpośrednio do kodera. Czas klatek procesów na współdzielonym komputerze obejmuje opóźnienia planowania przez system. Oba wyniki wymagają porównania z pomiarem na urządzeniu.
- Środowisko testowe blokuje wyliczanie interfejsów sieciowych przez libjuice. Dlatego w logu pojawiają się dwa znane komunikaty o braku lokalnych kandydatów. Kandydaci z testowego STUN pozwolili przesłać dane. Testy nie potwierdzają działania u dwóch dostawców internetu, przez każdy rodzaj NAT ani w sieciach blokujących UDP. Brakuje TURN i automatycznego przejęcia pokoju po utracie gospodarza. Próba 30 połączeń dotyczy ENet. Rozmowa przez WebRTC była obciążana do sześciu graczy.

## Pakiet

Zbudowano oddzielny plik ARM64. Sprawdzono manifest VR, uprawnienia, dodatkowy plik DEX z obsługą sesji, pięć bibliotek natywnych, wyrównanie 16 KiB oraz 129 skryptów podstawowych i siedem modułów wariantu itch. Tymczasowa kopia przeszła weryfikację podpisów v2 i v3, w tym kontrolę v2 z minimalnym SDK 24. Po teście usunięto kopię i tymczasowy klucz. Zasoby i skompilowane skrypty wyjęte z APK przeszły 141 kontroli w Godocie na Linuxie z odpowiednimi wersjami bibliotek. Nie uruchomiono Androida ani gogli.

Plik dla właściciela jest wyrównany i niepodpisany. Przed instalacją wymaga podpisania docelowym kluczem. Nie opublikowano go na itch.io ani w Meta. SHA-256 pliku APK wynosi `270516c3b611ce8836122031b527436298145889e2be03a997147d94ed16aba9`.

Do odbioru pozostały prawdziwe konto, mikrofon i uprawnienia po restarcie na Quest, dwie różne sieci i 30–60 minut pomiarów termicznych w VR. W archiwum źródeł pliki docs/stage83/Testy.md oraz docs/stage83/wyniki.txt zawierają procedurę i wyniki.
