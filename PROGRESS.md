# Ultimate • 101 • prace z 28.12.2026

Gałąź feature/ultimate-36-surpass-next. Sprawdzone podstawy z GitHub to Ultimate 1e538e0 i Next 53b2508. Kontynuujemy również lokalne 09f486d, które zawiera etapy do 100. Żadnej zmiany main, usług, kont, podpisu wydawcy ani repozytorium wzorca. Koszt 0 €.

1. Awarie i postęp • zweryfikować przerwanie zapisu oraz odtworzenie po aktualizacji.
2. Przejścia • sporządzić spis, oddzielić przejście zwykłym sterowaniem od testu stanu.
3. Ruch i wygoda • pasażer, obrót, chwyt, pauza, głos.
4. Wydajność • porównać renderery i obciążenie pokoju. Quest 3S i termika WYMAGA GOGLI.
5. Słabsze kategorie • osobna recenzja przed i po, korekty pierwszych minut.
6. Zawartość • sprawdzić nową mechanikę rytmu i obrony.
7. Szlif • kadry, czyste buildy, kontrola profili, lista 20 minut, ponowne porównanie.

## Dziennik

Start • izolowana kopia 09f486d. check82 oraz eksport itch83 zakończone powodzeniem. APK 200, SHA256 f5ba9b38d844aebaaecfa40ce7e501c32971f61a8971a9225a0917625538e3e8. ADB bez urządzeń. Bezpośredni git do wzorca wymaga uwierzytelnienia. Używamy tylko odczytu przez połączenie GitHub, push lokalnie DISABLED.

101 • uruchomiono obie gry na osobnych profilach. Biblioteka wzorca nie dostarczała klonu przez Git, pobrano jego potrzebne źródła i binaria z rewizji 53b2508 przez GitHub do kopii tylko do odczytu, z kontrolą identyfikatorów obiektów. OGG pominięto. Wyniki w docs/NEXT101.md, katalog Ultimate w docs/CATALOG101.md.

- Zapis • trzy przerwania procesu podczas zapisu i odzyskanie uszkodzonego portfela. Zgodność z formatem 20.0.0-alpha.1 z zachowanej kopii źródeł linii 100, test na PC 3/3 i 8/8. Oryginalny podpis i aktualizacja Androida WYMAGA GOGLI.
- Przejścia • wykryto dwa rozbieżne zachowania powrotu do stacji. Przywrócono ostatnią pozycję menu. Test szuka teraz widocznej opcji i sprawdza jej indeks oraz powrót do stacji, zamiast wpisywać historyczne 9. PLAY 26/26, INPUT 8/8. Przejście całego katalogu z jednego profilu bez skrótów nadal otwarte.
- Ruch • 53/53 w obu profilach. Usunięto błędne wywołanie testu WebRTC dla wariantu solo, który używa własnej ścieżki pasażera. Pierwsze uruchomienie 18/18. Wykryto brak tłumaczenia wyjścia z auta i dodano sześć brakujących tekstów.
- Sieć • sterowanie głosem wymaga zgody, wyczyszczono stare próbki po powrocie do pokoju. Testy powrotu w trzech procesach 324/324. Pierwsza próba WebRTC na 30 procesach utraciła gospodarza przed wyznaczonym momentem podczas równoległych zadań. Nie zaliczono przebiegu. Oddzielono obciążenia.
- Szlif • 3 historie z Pulsem, 9 zakończeń, odznaki i podpowiedzi dla 9 przejazdów. Poprawiono wygląd Dzwonnicy, znacznik bramki oraz komunikaty hamowania. Testy ekranów nie zastępują oglądu w VR.
- APK • oddzielny profil Meta solo i itch, kod 201. Weryfikacja obejmuje tymczasowo podpisaną kopię oraz wykonanie zasobów APK w silniku komputerowym. Udostępniane pliki czekają na podpis właściciela.


## Wynik 101 po kolejnych poprawkach

- Odrębny test podróżnika rozwiązał 72 cyfry widoczne na ekranie i ukończył klasyczną kampanię na dwóch nowych profilach. Zna pozycje celów ruchu. 112/112 kontroli. Północ przeszła dodatkowe trzy próby z samym tekstem kierunkowym.
- Po pierwszej recenzji 12 napadów zyskało wybór trasy i 48 zamków na obwodach. Po drugiej rozdzielono rekordy i poprawiono czytelność poleceń na wiadukcie. Oddzielny sterownik ukończył 12/12 przejazdów bez wpisywania pozycji. Zlecenia na wyspach dają 60 par akcji i pięć prób premiowych. Zachowano pierwotne odblokowania.
- Próba B 30 procesów zaliczona. Próba C niezaliczona, gospodarz i jedna dalsza instancja zniknęli za wcześnie. Próba D po zmianie predykcji, w odosobnieniu, zakończona wynikiem 29/29. Przerwa na migrację nadal wynosi ok. 5 s. Zestawienie i arkusze w [TEST101](docs/TEST101.md).
- W większej serii po dodaniu napadów 88/89 skryptów przeszło bez błędów. Pocket zwrócił 67/67, ale pozostawił zasoby podczas kończenia procesu. Dodano zatrzymanie odtwarzaczy i opróżnienie kolejki dźwięku przed zwolnieniem sceny testowej. Nie zmieniano asercji ani wykrywania wycieków. Trzy osobne powtórki 67/67 bez wycieku.
- [Ocena niezależna](docs/ULTIMATE_VS_NEXT.md) po rozdzieleniu rekordów i ostatnich próbach 3/7/0. Nadal otwarte są cel 8 zwycięstw, pełne przejście wszystkich trybów jednym profilem bez skrótów, stabilność pełnego pokoju przy dodatkowym obciążeniu, kontrola produkcyjnego logowania, próba sprzętowa, kwalifikacja sklepu i podpis właściciela. Nie zgłaszano do sklepu.

- Finał • 89/89 procesów PC, dwa czyste eksporty i niezależna weryfikacja obu pakietów 201. Wyniki, sumy SHA-256, ograniczenia i instrukcja odtworzenia w [TEST101](docs/TEST101.md). Próba instalacji na urządzeniu WYMAGA GOGLI.
