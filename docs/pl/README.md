# M‑VAVE Cashdesk

[Strona projektu](https://ekim-pl.github.io/mvave-cashdesk/pl/) · [English](../../README.md)

> M‑VAVE Cashdesk jest w wersji beta i nadal jest aktywnie rozwijany.

![Plakat projektu M‑VAVE Cashdesk FM‑1 Pads Edition autorstwa ekiM](../../assets/poster-by-ekim-shop.png)

M‑VAVE Cashdesk to parametryczna stacja dokująca do druku 3D dla M‑VAVE FM‑1 oraz SMC‑PAD lub SMC‑Mixer. Urządzenia w oryginalnych obudowach wkłada się do osobnych podstaw. Podstawy łączą się na jaskółczy ogon i są blokowane zdejmowanymi zatrzaskami. Do wyboru są otwarte ramki oraz nakładki z otworami na elementy sterujące.

Projekt M‑VAVE Cashdesk i jego autor, ekiM, nie są oficjalnie powiązani z firmą M‑VAVE. Nazwy i logotypy M‑VAVE oraz FM‑1 należą do firmy M‑VAVE.

Generator działa lokalnie, a obsługuje się go w przeglądarce. Pozwala wprowadzić wymiary, obejrzeć złożony model i widok rozstrzelony oraz pobrać osiem plików STL i model OpenSCAD. Może też utworzyć projekt 3MF dopasowany do drukarki, gotowy do otwarcia w slicerze.

[Wersja SMC‑PAD](../../assets/assembly.png) · [Wersja SMC‑Mixer](../../assets/assembly-mixer.png) · [Dostęp do tylnych gniazd](../../assets/rear-access.png)

## Uruchom generator

W katalogu repozytorium uruchom:

```sh
docker compose up
```

Otwórz [http://localhost:8765](http://localhost:8765). Obraz Linux amd64 zawiera OpenSCAD oraz OrcaSlicer, Snapmaker Orca i Anycubic Slicer Next z fabrycznymi profilami. Compose domyślnie udostępnia port 8765 na wszystkich interfejsach. Aby ograniczyć dostęp do swojego komputera, uruchom `CASHDESK_BIND=127.0.0.1 docker compose up`.

Bez Dockera zainstaluj Python 3.9+ i OpenSCAD 2021.01+, uruchom `python3 src/generator.py` i otwórz [http://127.0.0.1:8765](http://127.0.0.1:8765). Do eksportu 3MF potrzebny jest także obsługiwany slicer z fabrycznymi profilami.

## Sprawdź szerokość stołu

| Dolny kontroler | Wymiary złożonej stacji | Wymagana szerokość druku dolnej podstawy |
|---|---:|---:|
| SMC‑PAD | 248 × 300 mm | 248 mm |
| SMC‑Mixer | 277 × 275 mm | 277 mm |

Podstawy drukuje się oddzielnie. Na nominalnym stole 250 mm dolna podstawa SMC‑PAD zostawia łącznie 2 mm zapasu. Spośród dostępnych presetów dolna podstawa SMC‑Mixer mieści się na stole Snapmaker Artisan. Sprawdź dostępny obszar, brim i podpory w slicerze.

## Dokumentacja

- [Pierwsze kroki](quick-start.md) prowadzą od pomiarów do pobrania modeli.
- [Instalacja](installation.md) opisuje uruchamianie na komputerze i dostęp przez sieć lokalną.
- [Docker](docker.md) opisuje Compose, Docker CLI i kopiowanie wygenerowanych plików.
- [Slicery i eksport](slicers.md) obejmują obsługiwane drukarki, ustawienia 3MF i rozwiązywanie problemów.
- [Dopasowanie i montaż](assembly.md) opisują części, orientację druku, wkładki, podkładki i ramki.
- [Testy](testing.md) obejmują szybkie sprawdzenia, eksporty z użyciem rzeczywistych narzędzi i CI.

Edytowalny model znajduje się w pliku [`designs/cashdesk.scad`](../../designs/cashdesk.scad). Otwórz go w OpenSCAD i wybierz kontroler, rodzaj ramek oraz część do renderowania parametrami `controller`, `top_style` i `part`.

## Licencja

Przy korzystaniu z projektu lub udostępnianiu projektu, modeli czy wydruków podaj informację **M‑VAVE Cashdesk by ekiM**. [Licencja projektu](../../LICENSE) pozwala przekazywać wydruki bezpłatnie. Oferowanie wydruków na sprzedaż, ich sprzedaż i odpłatne dostarczanie są zabronione. Zakaz obejmuje także wydruki zmodyfikowanych projektów oraz odpłatne wydruki na zamówienie.
