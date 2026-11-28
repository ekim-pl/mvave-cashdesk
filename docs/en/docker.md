# Run Cashdesk in Docker

[Polski](../pl/docker.md)

The Docker image uses Ubuntu 26.04 for Linux amd64 and includes Python, OpenSCAD, OrcaSlicer, Snapmaker Orca and Anycubic Slicer Next with stock profiles. The first build needs internet access to download dependencies and vendor releases. Other CPU architectures need amd64 emulation.

## Docker Compose

Run from the repository root:

```sh
docker compose up
```

Open [http://localhost:8765](http://localhost:8765). By default, Compose listens on all interfaces, so another computer on the LAN can use the Docker host’s address. To publish only on loopback and use a different host port:

```sh
CASHDESK_BIND=127.0.0.1 CASHDESK_PORT=8766 docker compose up
```

Open [http://localhost:8766](http://localhost:8766) with those settings. Use `docker compose up -d` for a background run, `docker compose logs -f generator` to follow the logs and `docker compose down` to stop and remove the container. Rebuild after editing files copied into the image with `docker compose up --build`.

## Docker CLI

```sh
docker build --platform linux/amd64 -t mvave-cashdesk .
docker run --rm --init --platform linux/amd64 --name mvave-cashdesk -p 8765:8765 mvave-cashdesk
```

Open [http://localhost:8765](http://localhost:8765). Use `-p 127.0.0.1:8766:8765` to publish on loopback at port 8766. Press Ctrl+C to stop the foreground container or run `docker stop mvave-cashdesk` from another terminal.

## Keep generated files

Browser downloads are saved on the device running the browser. To copy the container’s STL and SCAD build files to the host, run one of these commands after generating a case and before removing the container:

```sh
docker compose cp generator:/app/build/. ./build/
# For the Docker CLI container
docker cp mvave-cashdesk:/app/build/. ./build/
```

Download 3MF files through the generator. For a host install that calls slicers in separate containers, see [shared slicer backends](slicers.md#share-slicer-backends).
