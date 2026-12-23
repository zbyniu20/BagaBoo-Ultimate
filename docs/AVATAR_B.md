# BagaBoo Ultimate · Goryl B z nastroszonym futrem

23 grudnia 2026 · etap K · wersja robocza po [3.1, Android 107](QUEST_3_1.md)

**Ocena całej gry pozostaje na poziomie około 82%.** To ocena projektowa zaawansowanej alfy. Nowy wygląd jest w źródłach tej gałęzi. Wydany wcześniej prywatny pakiet 107 nadal zawiera poprzednią postać. Numer gałęzi odnosi się do planowanej kolejnej kompilacji.

![Goryl z przodu, pod kątem, z boku i z tyłu](avatar/gorilla-b.jpg)

## Co się zmieniło

- Zachowano oczy, brwi, pysk i linię ust z wariantu B. Kępki na głowie, policzkach i ramionach są skierowane do góry i na boki. Z podstawowej postaci usunięto lampę, kły i pasy. Nakrycia głowy i wyróżnienie administratora pozostają opcjonalnymi elementami modelu.
- [Generator](../tools/gorilla.py) odtwarza model i teksturę przy użyciu NumPy i Pillow. [Model](../game/assets/gorilla.glb) ma 11 277 trójkątów przed uproszczeniami silnika. Poprzedni roboczy goryl bez kępek miał 1 806. Siatki oraz materiały tego samego koloru są współdzielone. Wymaga to sprawdzenia czasu klatki w tłumie na Quest 3S.
- [Postacie w pokoju](../game/scripts/crew.gd) ustawiają łokcie na podstawie pozycji dłoni i tułowia. [Lustro](../game/scripts/gallery.gd) korzysta z tego samego modelu, uwzględnia kolor i status administratora, zamienia anatomiczne dłonie stronami i ukrywa ramię po utracie śledzenia. Zmiana dotyczy widoku postaci z zewnątrz. Rękawice oglądane z perspektywy gracza zachowują poprzedni wygląd.

## Sprawdzenie na komputerze

1. Plik GLB odtworzony z generatora i portret wyrenderowany w Godocie z projektu gry są identyczne bajtowo z odpowiednimi plikami zatwierdzonego wariantu. Zdjęcie powyżej pochodzi z [podglądu modelu](../tests/player_views.gd) przy symulowanym położeniu kontrolerów i neutralnym oświetleniu. Poprawiono powielanie postaci w tym podglądzie.
2. [Test awatara](../tests/gorilla.gd) przeszedł 1197/1197 kontroli. Jeden proces symulował lokalne lustro i 29 innych postaci, w tym administratora. Test sprawdzał współdzielenie zasobów, połączenie barku, łokcia i dłoni w pięciu pozach, utratę i odzyskanie śledzenia oraz usunięcie postaci. Pierwszy test odłączenia odczytywał stan dwukrotnie w tej samej klatce fizyki. Po uwzględnieniu kolejnej klatki wszystkie kontrole przeszły.
3. Uruchomiono scenariusze pierwszego startu 51/51, obsługi gogli 26/26, Ultimate 88/88, sesji 102/102 i odkryć 188/188. Test postępów obejmujący 200 wariantów akcesoriów nie zgłosił błędów. Testy automatyczne nie rozstrzygają dopasowania wizualnego każdego nakrycia głowy do futra.
4. Eksport zasobów według ustawień Meta Quest zawiera model, teksturę i shader. Po rozpakowaniu powtórzono testy awatara 1197/1197 i Ultimate 88/88. Dodano wymagane pliki oraz test do kontroli następnej kompilacji. Nie przygotowano w tym etapie nowego podpisanego APK.

## Jak wypada sama rozgrywka

Na krótkie podejścia solo Ultimate oferuje czytelny cel, powrót do zapisu, próby na czas i kolekcję. Podstacja 13 wprowadza pościg, taktyczny wybór między ratowaniem a aktywowaniem pól i zmianę ról. Stare BagaBoo oferowało większą różnorodność swobodnych zabaw, narzędzi miejskich i budowania. Liczba tras nie oddaje różnic między nimi. Powtarzalne pomosty i podobne wnętrza wciąż są słabym punktem. [Porównanie oryginału](RAPORT_2_1.md) opisuje stan sprzed rozbudowy miasta. [Aktualne wymiary, tryby i ograniczenia](MULTI_STAGE_3_0.md) uwzględniają dziewięć rejonów.

Następny sprawdzian jakości rozgrywki to komfort ruchu i kontaktu dłoni z otoczeniem, czytelność pościgu oraz jakość rozmów na fizycznych goglach. Dotychczasowe próby 30 procesów dotyczą kompilacji 107. Nie potwierdzają działania nowego futra na 30 urządzeniach ani publicznej usługi online.
