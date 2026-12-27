# Odzyskanie i testy wydania 83

Bazą jest zachowane archiwum źródeł 82 z rewizji ca21253. Użyto lokalnej gałęzi feature/ultimate-83-cloudflare odtworzonej z ZIP. Zwykły katalog game uruchamia poprzedni profil. Korzystaj z oddzielnego wariantu itch. Polecenia zakładają Linux, Godot 4.8 stable, Python 3.12 i Bash.

## Testy bez Androida

```bash
bash tools/check82.sh
python3 tests/cloud83.py
export BBU_RTC_ZIP="$HOME/godot-extension-webrtc_native.zip"
python3 tools/rtc83.py "$BBU_RTC_ZIP"
python3 tools/itch82.py ../Ultimate83-itch --rtc-zip "$BBU_RTC_ZIP"
bash tools/net83.sh 6 240 voice
BB83_PUBLIC=yes bash tools/net83.sh 2 24 virtual
```

Skrypt cloud83 wymaga pakietu Python cryptography. Syntetyczny klucz i serwer HTTP istnieją wyłącznie w teście. Główna gra używa HTTPS. Skrypt rtc83 pobiera oficjalne webrtc-native 1.2.2-stable lub sprawdza istniejące archiwum według przypiętej sumy SHA-256. Dołączone informacje licencyjne trafiają do i18n/webrtc-notices.txt. Nie włączaj w grze trybu testowego z lokalnymi adresami.

Skrypt net83 wymaga działającego PulseAudio z pacat i pactl, polecenia peerjs z pakietu npm peer 1.0.2 oraz pakietu Python websockets 16 dla publicznej próby. Pracuje w świeżym katalogu. Zwykła próba korzysta z lokalnej sygnalizacji. Opcja BB83_PUBLIC=yes przechodzi przez adapter proxy do publicznego PeerJS i przesyła tam tymczasowe dane potrzebne do nawiązania połączenia. W obu przypadkach lokalny STUN i kanały danych między procesami działają na jednym komputerze. Wirtualny mikrofon korzysta z niezależnego źródła testowego. Gdy system testowy odmawia enumeracji interfejsów, libjuice zgłasza getifaddrs i brak kandydatów hosta. Test dopuszcza tylko te dwa komunikaty obok pozytywnego wyniku wymiany danych.

## Kontrola APK

Wymagany jest JDK 21, Android SDK 36, Build Tools 36.1.0, cmdline-tools/latest, oficjalne szablony eksportowe Godot 4.8, OpenXR loader 1.1.65 oraz OpenXR Vendors 5.2.1-stable. Ustaw JAVA_HOME, ANDROID_HOME, GODOT_TEMPLATE z pełną ścieżką do android_release.apk, XR_AAR i BBU_RTC_ZIP. Dla lokalnej kopii dodatku XR ustaw BBU_XR_VENDORS_ZIP. Narzędzia kontrolują sumy wejść.

```bash
bash tools/itch83.sh ../Ultimate83-unsigned.apk
bash tools/verify83.sh ../Ultimate83-unsigned.apk
```

Pierwszy skrypt kompiluje most do Android Keystore i dodaje go jako classes2.dex. Drugi podpisuje kopię wyłącznie do testu i usuwa ją razem z tymczasowym kluczem. Sprawdza podpisy, ułożenie danych, manifest, zasoby oraz biblioteki. Uruchamia kod gry z paczki w Godocie na komputerze z linuksowymi odpowiednikami bibliotek natywnych. Wymaga Godota i otoczenia Linux x86_64. Nie korzysta z emulacji Quest. APK przeznaczona do późniejszego podpisania przez właściciela pozostaje bez podpisu.

## Próby wymagające sprzętu

1. Sprawdź konto testowe i przywrócenie po zamknięciu procesu, odłączeniu internetu oraz po wylogowaniu na goglach. Sprawdź urządzenie współdzielone i odmowę dostępu do mikrofonu.
2. Przeprowadź sesję między dwiema różnymi sieciami oraz próbę 4–6 urządzeń przez 30–60 minut. Sprawdź rozmowę w obie strony, pogłos, zanik Wi-Fi, przełączanie paneli systemowych, powrót ze stanu uśpienia, zmianę stref i tempo ruchu dłoni.
3. Rejestruj czas klatek CPU i GPU, temperaturę, pamięć, opóźnienie i przerwy dźwięku. Przy docelowych 72 Hz budżet to około 13,9 ms na klatkę. Dopiero po pomiarach zwiększaj liczbę osób. Utrata gospodarza kończy sesję.
