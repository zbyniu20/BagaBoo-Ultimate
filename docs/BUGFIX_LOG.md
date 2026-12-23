# Historia napraw

## Dwukrotne uderzenie przy oderwaniu dłoni

Przy ruchu pionowym z 1,12 m do 1,36 m nad środkiem prawego stroika jedno spóźnione uderzenie liczyło się dwukrotnie. Działo się to zarówno przy 72, jak i 90 krokach na sekundę. Odcinek wyjścia wciąż przecina bryłę stroika. Poprzedni kod odblokowywał kontakt i natychmiast sprawdzał ten sam odcinek ponownie.

Teraz po opuszczeniu obszaru dotyku kolejny kontakt można zarejestrować dopiero w następnej próbce. Przed poprawką test „fast release is not a second hit” zawiódł w obu przebiegach, dając 51/53. Po zmianie wynik to 53/53. Dodatkowe próby przejścia po poręczach zwiększyły zakres do 59/59.

[Poprawka i testy](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/784bb33fbbe2a3309ef725796401bb7564d5bc5b)

## Eksport i zasoby Android

Pierwsza próba zgłosiła brak szablonu Android, SDK, konfiguracji JDK i klucza. Po uzupełnieniu narzędzi eksport bez Gradle zawierał parametr OpenXR, ale brakowało biblioteki loadera i kategorii startowej VR. Pierwotny manifest miał również tę samą nazwę dostawcy dla FileProvider i AndroidX Startup, a zasoby odwoływały się do brakującego XML wariantu ikony.

[Etap pakowania](https://github.com/zbyniu20/BagaBoo-Ultimate/commit/837ce0e02a6e633d118db0552a17311972a9a024) sprawdza sumy szablonu oraz AAR, dodaje loader i wpisy potrzebne do startu VR, rozdziela nazwy dostawców i przywraca XML ikony. Zmiany dotyczą pośredniego eksportu przed podpisaniem. Ponowny przebieg tools/quest.sh zakończył się pomyślnie. Start na goglach pozostaje otwarty.
