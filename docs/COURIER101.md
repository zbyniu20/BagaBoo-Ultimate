# Nocne zlecenia na wyspach

Otwórz w Nightwire listę zleceń na wyspach. Przy każdym zadaniu znajdziesz informację o dodatkowej próbie za 60 XP. Pierwsze miejsce uruchamia drogę do drugiego. Na tej drodze masz trzy okazje do wykonania dodatkowej czynności. Telefon oznacza zwykłe ukończenie znakiem ✓, a zdobyte wyróżnienie symbolem ◆. Po ukończeniu wszystkich trzech odcinków i zaliczeniu celu gra zapisuje wyróżnienie i przyznaje jednorazową premię. Medale za czas pozostają osobne.

| Zlecenia | Próba po drodze |
|---|---|
| 1–12 | Naciśnij kolejno lewy, prawy i lewy chwyt w trzech kolejnych odcinkach. Trzymanie chwytu z poprzedniego odcinka nie wystarczy. |
| 13–24 | Zatrzymaj się na co najmniej 0,6 s w każdym odcinku. |
| 25–36 | Naciśnij dwukrotnie A. Za każdym razem puść przycisk przed kolejnym naciśnięciem. |
| 37–48 | Wykonaj slalom. Wychyl tor ruchu o około 2 m w podaną stronę względem linii między punktami, następnie zmień stronę. |
| 49–60 | Podążaj blisko prostej do celu. Utrzymaj odchylenie poniżej 1,5 m przez co najmniej 0,85 s na każdym odcinku. |

Zadania mają 60 różnych uporządkowanych par czynności z puli 18, wcześniej 18 par. Nowe reguły dotyczą przejścia między punktami. Końcowe zadanie można zaliczyć również po pominięciu premii. Nie zmieniono układu wysp ani protokołu. Nowy stan odcinka ma stały rozmiar i żyje tylko podczas rozgrywki. Etykiety pięciu prób mają osiem wersji językowych.

## Test

`tests/courier101.gd` zaliczył 506/506 kontroli. Robot wchodzi ze stacji na każdą wyspę, planuje drogę na podstawie przeszkód i celu, podaje grze ruch gałki i przyciski w krokach 1/30 s. Nie przestawia postaci, zegara, odznak ani znaczników zaliczenia. Sprawdza 60 pierwszych ukończeń, a następnie wraca do każdego zlecenia po wyróżnienie i ponownie odczytuje zapis. Łączna droga w obu seriach wyniosła 11 567 m. Osobny fragment testuje reakcję na utratę śledzenia. Kierowanie jest świadome stanu gry. To nie jest eksperyment z początkującym graczem.

W pierwszej wersji sterownik nie umiał wybrać punktu na slalomie i trasie precyzyjnej, gdy jego wymarzony środek odcinka był zasłonięty. Teraz szuka przejezdnego punktu w granicach właściwego odcinka. Pozostawiono kolizje i warunki zaliczenia. Próbę rozszerzono z pięciu przykładowych zleceń na wszystkie 60.

WYMAGA GOGLI. Czytelność, obrót względem trasy, dostępność przy użyciu jednej ręki i komfort slalomu.
