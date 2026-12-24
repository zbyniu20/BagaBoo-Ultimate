# BagaBoo Ultimate 34 · Życie miasta

24 grudnia 2026 · Scary GTA / Dead Tide · Godot 4.8 · wersja lokalna

## Pierwsze 10 minut

1. Po odblokowaniu miasta wejdź solo. W menu pauzy pod B wybierz **Życie miasta**. Możesz też wejść przez telefon, Dyspozytornię, pozycję „Fabuła • zlecenia • broń” i „Życie miasta”.
2. Wybierz **Znajdź zdarzenie** lub nazwę oczekującego zgłoszenia. Jeżeli wolisz inne zadanie, wybierz **Kolejne zgłoszenie** przed przyjęciem. Powiadomienia można wyłączyć na czas pobytu w mieście.
3. Jedź za strzałką. Na miejscu wybierz B → Wysiądź, jeśli zadanie wymaga podejścia pieszo. Użyj A do interakcji. Na komputerze odpowiednikami są Esc i spacja.
4. Wybierz **Warsztat** w menu miasta, zatrzymaj auto pod znakiem klucza i wybierz usługę. Lakier obejrzysz po zaparkowaniu, gdy odsuniesz się od samochodu.
5. Wybierz **Wszystkie dzielnice** i nazwę dzielnicy. Podejdź pieszo do oznaczonych drzwi. Menu pozwoli kupić lub wyremontować lokal, odebrać czynsz i przywołać auto. Po zamknięciu menu możesz wejść do środka. Ponowny wybór lokalu w menu przy drzwiach otwiera zarządzanie.

W trakcie innej misji, eskorty lub przewozu skrzynek dokończ bieżące zadanie. Zgłoszenie uliczne można przerwać w menu miasta bez nagrody. Podczas pościgu zgub patrol lub zatrzymaj się i poczekaj na mandat.

## Jak reaguje miasto

- **Mieszkańcy.** Symulacja utrzymuje lokalnie 12 pieszych i 8 pojazdów. Kurierzy, ratownicy, mechanicy i fotografowie mają różne dodatki, tempo i reakcje. Tempo zmienia się w trzech fazach po 80 s. Mieszkańcy mogą odejść od zagrożenia, zgłosić wykroczenie i przywitać gracza. Fotograf może zatrzymać się na zdjęcie, a ratownik reaguje w pobliżu potrzebującej osoby. Kierowcy ustępują także przy trzech rodzajach zdarzeń.
- **Policja.** We swobodnej grze widoczny świadek w promieniu 10 m może zgłosić mocne uderzenie lub jazdę powyżej około 30 km/h utrzymaną przez 1,8 s. Pierwszy poziom wprowadza radiowóz, drugi dodaje próbę przechwycenia przez kolejną załogę, trzeci drona. Po utracie widoczności patrol szuka gracza w ostatnim znanym miejscu. Ukrycie trwa 6, 8 lub 10 s. Utrzymanie kontaktu z bliska przez 2,6 s oznacza mandat do 20, 40 lub 60 jednostek. Istniejące misje mają własne zasady pościgu.
- **Warsztaty.** Każda z 9 dzielnic ma punkt serwisowy. Mocne zderzenia we swobodnej grze powodują do 3 stopni uszkodzeń. Naprawa kosztuje 20 za stopień. Pakiet sportowy kosztuje 135, poprawa hamowania i skrętu 90, wzmocnienie na wypadek zderzeń 120. Jeden aktywny pakiet na pojazd. Po zakupie można przełączać pakiety bez kolejnej opłaty. Do wyboru są cztery dodatkowe kolory za 25 za zmianę oraz bezpłatny powrót do fabrycznego lakieru.
- **Nieruchomości.** 9 lokali wykorzystuje istniejące wnętrza. Zakup kosztuje 180–220, remont 145. Pomoc w dzielnicy przynosi 15 czynszu we własnym lokalu na miejscu i po 5 w pozostałych. Remont podwaja przychód danego lokalu. Limit oczekującego czynszu wynosi 1200 na lokal. Dotychczasowe trzy sklepy zachowują osobne rozliczenia.
- **Odbudowa dzielnic.** Udana pomoc lub odprowadzenie mieszkańca zapala kolejny segment oświetlenia na fasadzie. Przy drugim mieszkańcy zaczynają machać. Trzeci obniża cenę zakupu zestawów w miejscowym warsztacie o 25. W holu kupionego lokalu można zobaczyć, w których dzielnicach gracz ma już nieruchomość.

## Pięć rodzajów zgłoszeń

| Zgłoszenie | Warunek | Nagroda w grze |
|---|---|---:|
| Awaria prądu | Uruchom kolejno dwa przekaźniki pieszo. | 85 |
| Pierwsza pomoc | Pozostań przy mieszkańcu przez 3 s bez ruchu. | 65 |
| Próba prędkości | Przejedź przez 3 bramki z prędkością 9–21 km/h. | 95 |
| Zgubiony ładunek | Oddaj skrzynię albo przywłaszcz ją i uruchom pościg drugiego poziomu. | 55 lub 155 |
| Trop widma | Odnajdź trzy echa i potwierdź je przyciskiem A z bliska. | 80 |

Kolejność zmienia się w seriach po pięć. Nowa seria omija na początku dwa ostatnie rodzaje zgłoszeń. Pierwsza automatyczna propozycja pojawia się po około 32 s dostępnej swobodnej gry. Oferta wygasa po 60 s, a przyjęte zadanie po 115 s. Przywłaszczenie ładunku nie daje punktu odbudowy ani wpływów z czynszu.

## Weryfikacja

| Nowy zestaw | Wynik | Zakres |
|---|---:|---|
| life34 | 1745/1745 | Menu i teksty w ośmiu językach, wszystkie lokale i warsztaty, zakupy, odmowa zapisu, obie decyzje o ładunku, mandat, ucieczka i dezaktywacja w trybie połączonym |
| streets34 | 2198/2198 | 450 konfiguracji celów przy wysokiej wodzie, kolejność zgłoszeń, reakcje świadków i pieszych, działanie części, patrol i ciągły przejazd przez bramki |
| xr34 | 16/16 | Symulowane kontrolery Touch, GPS, automatyczne otwarcie warsztatu i lokalu, odbiór skrzyni oraz ochrona przed podwójnym zakupem |
| endurance34 | 335/335 | Dojazdy 10 pojazdami do 9 warsztatów przy obu stanach wody oraz 90 cykli zgłoszeń i pościgów |

Razem 4294 sprawdzenia w czterech nowych zestawach. Część testów ustawia gracza w wybranych punktach. W teście bramek samochód pokonuje trasę sterowaniem. Podczas 90 cykli liczba bezpośrednich dzieci węzła świata wynosiła 148 na początku i maksymalnie 148. Ten pomiar nie określa zużycia pamięci ani FPS.

W trakcie prac przeszło 29 różnych zestawów Godot na źródłach. Po końcowych poprawkach powtórzyłem testy związane ze zmianami. Dodatkowo przeszła walidacja 808 kluczy w tests/languages.py. Na zasobach po eksporcie z integracją Quest przeszło 15 zestawów, w tym wszystkie cztery nowe, city33, contracts33, xr33, ride33, controls_qa, harbor_xr, port22, nightfall31, quest/ab, quest/crew29 oraz quest/cloud30. Wyników powtórnych uruchomień nie dodaję do 4294.

W pierwszej próbie night_wire silnik zgłosił przy zamykaniu dwa pozostawione obiekty i jeden zasób. Ponowienie z rozszerzonym logiem i kolejne przebiegi nie odtworzyły ostrzeżenia. Przyczyna pozostaje niepotwierdzona.

Zrzuty pochodzą ze sceny uruchomionej przez tests/views34.gd w Godot na komputerze. Użyłem testowego zapisu, ustawionej kamery, wyłączonego XR i ukrytego HUD. Do oceny w goglach pozostają płynność, wygoda skręcania, czytelność menu i widoczność sygnałów podczas pościgu. Eksport obejmuje zasoby. Nie budowałem APK. Nowe systemy działają lokalnie w trybie solo. Aktywne pościgi i zgłoszenia nie są wznawiane po wyjściu z miasta.

## Zastosowanie zmian

Wybierz tylko jeden plik w zależności od punktu startowego. Umieść go obok katalogu repozytorium i uruchom polecenia w czystej kopii z odpowiednią wersją.

**Jeśli masz etap 32** z feature/ultimate-32-skyline, rewizja 3914c542440d62295fa3203f0722d6c39c5c1145, użyj wersji łącznej z poprawkami QA32 i etapem 33.

```bash
git switch -c feature/ultimate-34-living-city
git apply --check ../BagaBoo32-34.patch
git apply ../BagaBoo32-34.patch
```

**Jeśli masz już etap 33** z lokalnego commitu e04361c lub po nałożeniu BagaBoo33.patch, użyj samego przyrostu.

```bash
git switch -c feature/ultimate-34-living-city
git apply --check ../BagaBoo33-34.patch
git apply ../BagaBoo33-34.patch
```

Prace wykonano na lokalnej gałęzi feature/ultimate-34-living-city. Bez publikacji, bez merge do main, bez GitHub Actions i bez dodatkowych kosztów.
