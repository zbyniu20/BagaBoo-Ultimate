# Próba III • Łowcy • 126–130

- 126–127. Obserwacja przy pulpicie Sygnału korzysta z ostatniego dotkniętego przełącznika. Łowca nie dostaje położenia głowy. Sześć bodźców to zmiana przewodu, przepływ, nierównowaga, impuls, powtórzenie i rytm. Osobne stany patrolu, podejrzenia, alarmu, pogoni, szukania i uspokojenia. Bodziec środowiska daje sygnał pozorny, błąd na pulpicie wyzwala zagrożenie.
- 128. Ruch sylwetki i anteny, ikona oraz przestrzenne źródło alarmu. W czasie zagrożenia puść sterowanie na 0,92 s albo trzymaj wskazaną stronę przez 0,38 s. Operacja jest wtedy zamrożona. Porażka cofa bieżącą operację. Dla ciszy włącz ograniczenie dźwięku.
- 129. Po dwóch porażkach dodatkowe 1,25 s. Dwie udane obrony przywracają bazowy czas. Po menu lub utracie obu wejść 0,45 s stabilizacji. Pomoc obowiązuje podczas bieżącej próby.
- 130. Na tablicy Ostatniego pociągu pojawiają się przydzielone informacje, zależne od numeru kursu i składu. Po wyjściu członka drużyny role rozkładają się ponownie. Wspólne wskazówki i możliwość zastąpienia partnera pozostają. Tablica pokazuje wezwanie z istniejącego pola ping.

## Dowody

Oba profile, po 6 zestawów. hunters130 13512/13512, w tym 6 × 100 × 4 próby automatów obrony, 600 bodźców pozornych, 100 sekwencji pomocy i podział 1/2/4/5. Zmieniane strona, ślad, ziarno oraz czas ostrzeżenia, część kombinacji powtarza stan. train106 56/56, handoff115 54/54, replay115 9/9, signal120 279/279, routes125 278/278.

**Tylko itch.** [Przebieg](trials140/loop130.txt) dwóch lokalnych instancji gry w jednym procesie Godot, osobne profile, rzeczywiste połączenie LAN 127.0.0.1. Gracz drugi przełącza zwrotnicę, pierwszy obsługuje lampę. Pierwsze podejście zakończyło się złapaniem przy wyjściu i fazą 2. Sterownik użył istniejącego wabika po przejściu zwrotnicy. Oba klienty zapisały uratowanie Miry, loop130 7/7. Bez logowania, zewnętrznego serwera i testu głosu.

Ograniczenia. Wspólna sylwetka i dwie uniwersalne obrony dla sześciu bodźców. Nie są to całkowicie osobne modele, animacje i sposoby obrony na każdym szlaku. Próby logiki są oddzielone od renderowania, brak niezależnego odbioru z ludźmi, oceny w skali szarości i odsłuchu. Próbki lokalne nie potwierdzają działania na Internecie ani na goglach.
