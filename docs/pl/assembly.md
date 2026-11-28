# Dopasowanie i montaż stacji

[English](../en/assembly.md)

![Cashdesk z kontrolerem SMC‑PAD z przodu i FM‑1 z tyłu](../../assets/assembly.png)

[Wersja SMC‑Mixer](../../assets/assembly-mixer.png) · [Dostęp do tylnych gniazd](../../assets/rear-access.png)

## Zmierz urządzenia

Oba urządzenia pozostają w fabrycznych obudowach. Wysokość zmierz od powierzchni opartych na czterech podporach, z uwzględnieniem nóżek, jeśli urządzenie je ma, do płaskiej powierzchni panelu. Model korzysta z następujących wymiarów początkowych:

| Urządzenie | Szerokość × głębokość obudowy | Domyślna wysokość od podparcia do panelu | Wysokość całkowita wg producenta |
|---|---:|---:|---:|
| FM‑1 | 161,5 × 96,5 mm | 22 mm | 28,6 mm |
| SMC‑PAD | 227 × 147 mm | 26 mm | 38 mm |
| SMC‑Mixer | 256 × 122 mm | 26 mm | 40 mm |

Dane producenta znajdziesz na stronach [FM‑1](https://www.m-vave.com/product?id=fm-1), [SMC‑PAD](https://www.m-vave.com/product?id=smc-pad) i [SMC‑Mixer](https://www.m-vave.com/product?id=smc-mixer).

Zmierz własne urządzenie przed wydrukiem nakładki. Promienie narożników w modelu wynoszą 9 mm dla FM‑1, 10 mm dla SMC‑PAD i 4 mm dla SMC‑Mixer. Układ SMC‑PAD odtworzono z [rysunku instrukcji wersji z ośmioma pokrętłami](https://manualf.oss-cn-hongkong.aliyuncs.com/manual/MIDI-KEYBOARD/SMC-PAD_ZE.pdf), przeskalowanego do opublikowanych wymiarów. Położenie nóżek i promień narożników oszacowano na podstawie [zdjęć Sinco z dokumentacji FCC](https://fccid.io/2ARCP-SMC-PAD/External-Photos/External-photos-7060343). Układ FM‑1 oparto na fm1-case360. Położenie elementów sterujących SMC‑Mixer jest przybliżone.

## Przygotuj części

Każda konfiguracja generuje osiem plików STL:

- Dolna podstawa i ramka w plikach `pad-tray.stl` i `pad-bezel.stl` albo `mixer-tray.stl` i `mixer-bezel.stl`.
- Podstawa i ramka FM‑1 w plikach `fm1-tray.stl` i `fm1-bezel.stl`.
- Dwie zewnętrzne pokrywy kabli w `gutter-cover.stl` i cztery zatrzaski łączenia podstaw w `seam-bridges.stl`.
- Trzy rozmiary sztywnych wkładek ustalających, po 16 sztuk, w `fit-inserts.stl` oraz 16 okrągłych podkładek dla obu typów ramek w `height-shims.stl`.

Podstawy, ramki i pokrywy mają płaską powierzchnię na poziomie Z=0. Drukuj ramki wierzchem do dołu, z zaczepami skierowanymi w górę. W wersji SMC‑PAD przednia podstawa zajmuje na stole 248 × 189 mm, a tylna 248 × 117,88 mm. Dolna podstawa SMC‑Mixer wymaga 277 mm szerokości. Sprawdź podpory pod zaczepami na jaskółczy ogon, które zaczynają się 3,2 mm nad stołem, oraz przy przepustach kabli. Przed montażem oczyść płaskie spody zaczepów.

Sprawdź na wydrukach dopasowanie zatrzasku, urządzenia i wtyczek przed wydrukowaniem kompletu. Tylny otwór o szerokości 70 mm w podstawie FM‑1 daje dostęp do audio, MIDI IN, USB‑C i włącznika. Sprawdź, czy wtyczki wchodzą do końca i czy da się sięgnąć do włącznika z założoną ramką.

## Złóż stację

1. **Połącz podstawy.** Opuść przednią podstawę pionowo w cztery tylne prowadnice na jaskółczy ogon. Ustaw obie podstawy płasko i od góry wsuń zatrzask w każdą parę wzmocnionych szczelin, aż tylny języczek kliknie. Aby rozdzielić podstawy, zdejmij ramki, wciśnij języczki przez wycięcia i wyciągnij zatrzaski do góry.
2. **Załóż wkładki.** Każda podstawa ma osiem słupków ustalających, po dwa przy każdej krawędzi. Wygładź powierzchnie styku wkładek i zacznij od najmniejszego rozmiaru. Trzy rozmiary dają przy domyślnych ustawieniach około 0,45, 0,25 i 0,10 mm luzu na stronę. Wybierz najmniejszy luz, który pozwala swobodnie włożyć i wyjąć urządzenie.
3. **Ustaw wysokość.** Pierwsze dwa rzędy podkładek służą do nakładek, a ostatnie dwa do otwartych ramek. W każdej parze pierwszy rząd jest dla dolnego kontrolera, a drugi dla FM‑1. W SMC‑PAD połóż dwie wyższe podkładki pod tylne nóżki i skieruj wyższy brzeg wszystkich czterech do tyłu.
4. **Poprowadź kable i załóż ramki.** Otwarte ramki zatrzaśnij przed wsunięciem urządzeń wzdłuż nachylenia podstawy. Przy nakładkach najpierw włóż urządzenia, a potem zatrzaśnij nakładki nad elementami sterującymi. Aby zdjąć nakładkę, zwalniaj zaczepy kolejno przez górne szczeliny wąskim płaskim narzędziem. Przy otwartej ramce najpierw wyjmij urządzenie, a potem zwolnij zaczepy od wewnątrz.
5. **Zamknij kanał kablowy.** Wciśnij obie zewnętrzne pokrywy w zagłębienia, aż zatrzasną się oba zaczepy każdej pokrywy. Środkowy odcinek jest częścią ramki. Aby zdjąć pokrywę, unieś ją za wewnętrzne wycięcie.

## Wykończenie

Domyślne nachylenie wynosi 7° dla przedniej podstawy i 15° dla podstawy FM‑1. Górne krawędzie spotykają się na tej samej wysokości również po zmianie kątów. Dno i nominalna grubość ścianek wynoszą 3,2 mm, z dodatkowymi wzmocnieniami przy połączeniach. Prześwit między bocznymi ściankami łączenia ma 104 mm w wersji SMC‑PAD i 133 mm w wersji SMC‑Mixer.

Aby uzyskać wygląd z ilustracji, użyj grafitowego koloru poniżej Z=7 mm, kremowego powyżej i bursztynowego w rowku na ramce. Ustawienie **Top accent groove** zmienia rowek obu ramek. Domyślnie ma 1,5 mm szerokości i 1 mm głębokości. Nad tylnym otworem FM‑1 rowek jest płytszy, aby zachować grubość mostka ramki. Ustawienie **Case colors** zmienia kolory podglądu, modelu OpenSCAD oraz wielokolorowego 3MF. Przy druku jednokolorowym wypełnij pusty rowek farbą.
