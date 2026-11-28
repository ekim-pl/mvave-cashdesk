# M‑VAVE Cashdesk

![Plakat projektu M‑VAVE Cashdesk FM‑1 Pads Edition autorstwa ekiM](../assets/poster-by-ekim-shop.png)

Cashdesk to parametryczna stacja dokująca do druku 3D dla M‑VAVE FM‑1 oraz SMC‑PAD lub SMC‑Mixer. Urządzenia spoczywają w dwóch osobnych podstawach łączonych na jaskółczy ogon i blokowanych zatrzaskami. Wybierz otwarte ramki lub nakładki z otworami na elementy sterujące.

## Uruchom generator

Projekt M‑VAVE Cashdesk i jego autor, ekiM, nie są oficjalnie powiązani z firmą M‑VAVE. Nazwy i logotypy M‑VAVE oraz FM‑1 należą do firmy M‑VAVE.

Pobierz [repozytorium Cashdesk](https://github.com/ekim-pl/mvave-cashdesk) i uruchom w jego katalogu:

```sh
docker compose up
```

Po uruchomieniu serwera otwórz [http://localhost:8765](http://localhost:8765). Kontener zawiera OpenSCAD i obsługiwane slicery. Dostęp tylko z własnego komputera zapewni polecenie `CASHDESK_BIND=127.0.0.1 docker compose up`.

Aby uruchomić generator bez Dockera, zainstaluj Python 3.9+ oraz OpenSCAD 2021.01+ i wykonaj `python3 src/generator.py`. Szczegóły znajdziesz w [instrukcji instalacji](https://github.com/ekim-pl/mvave-cashdesk/blob/main/docs/pl/installation.md) i [instrukcji Dockera](https://github.com/ekim-pl/mvave-cashdesk/blob/main/docs/pl/docker.md).

## Skonfiguruj obudowę

1. Wybierz dolny kontroler i rodzaj ramek. FM‑1 zawsze zajmuje tylną podstawę.
2. Zmierz obudowy urządzeń. Wysokość zmierz od punktów podparcia do płaskiej powierzchni panelu, z pominięciem pokręteł i suwaków. Wpisz wymiary i w razie potrzeby zmień kąty nachylenia oraz luz boczny.
3. Wybierz **Generate case**. W widoku od tyłu sprawdź otwory na złącza, a w widoku rozstrzelonym obejrzyj połączenie podstaw.
4. [Wyeksportuj części i sprawdź ustawienia druku](export.html).

Przy korzystaniu z projektu lub jego udostępnianiu podaj informację **M‑VAVE Cashdesk by ekiM**. Oferowanie wydruków na sprzedaż, ich sprzedaż i odpłatne dostarczanie są zabronione. [Przeczytaj licencję projektu](https://github.com/ekim-pl/mvave-cashdesk/blob/main/LICENSE).
