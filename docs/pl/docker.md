# Uruchamianie Cashdesk w Dockerze

[English](../en/docker.md)

Obraz korzysta z Ubuntu 26.04 dla Linux amd64 i zawiera Python, OpenSCAD, OrcaSlicer, Snapmaker Orca oraz Anycubic Slicer Next z fabrycznymi profilami. Pierwsza budowa wymaga dostępu do internetu, aby pobrać zależności i pakiety producentów. Inne architektury procesora wymagają emulacji amd64.

## Docker Compose

W katalogu repozytorium uruchom:

```sh
docker compose up
```

Otwórz [http://localhost:8765](http://localhost:8765). Domyślnie Compose nasłuchuje na wszystkich interfejsach, więc inne urządzenia w sieci lokalnej mogą użyć adresu komputera z Dockerem. Aby udostępnić generator tylko lokalnie i zmienić port:

```sh
CASHDESK_BIND=127.0.0.1 CASHDESK_PORT=8766 docker compose up
```

Przy tych ustawieniach otwórz [http://localhost:8766](http://localhost:8766). Użyj `docker compose up -d`, aby uruchomić generator w tle, `docker compose logs -f generator`, aby śledzić logi, i `docker compose down`, aby zatrzymać i usunąć kontener. Po zmianach w plikach kopiowanych do obrazu wykonaj `docker compose up --build`.

## Docker CLI

```sh
docker build --platform linux/amd64 -t mvave-cashdesk .
docker run --rm --init --platform linux/amd64 --name mvave-cashdesk -p 8765:8765 mvave-cashdesk
```

Otwórz [http://localhost:8765](http://localhost:8765). Opcja `-p 127.0.0.1:8766:8765` ogranicza dostęp do adresu lokalnego i zmienia port na 8766. Aby zatrzymać kontener, naciśnij Ctrl+C lub uruchom `docker stop mvave-cashdesk` w innym terminalu.

## Zachowanie wygenerowanych plików

Pliki pobrane z przeglądarki zapisują się na urządzeniu z przeglądarką. Aby skopiować pliki STL i SCAD z kontenera, wykonaj jedno z poniższych poleceń po wygenerowaniu obudowy i przed usunięciem kontenera:

```sh
docker compose cp generator:/app/build/. ./build/
# Dla kontenera uruchomionego przez Docker CLI
docker cp mvave-cashdesk:/app/build/. ./build/
```

Pliki 3MF pobieraj przez generator. Jeśli generator działa na hoście, a slicery w osobnych kontenerach, zobacz [współdzieloną konfigurację slicerów](slicers.md#współdzielona-konfiguracja-slicerów).
