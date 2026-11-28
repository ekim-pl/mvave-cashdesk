# M‑VAVE Cashdesk

[Project website](https://ekim-pl.github.io/mvave-cashdesk/) · [Polska wersja](docs/pl/README.md)

> M‑VAVE Cashdesk is currently in beta and under active development.

![M‑VAVE Cashdesk FM‑1 Pads Edition project poster by ekiM](assets/poster-by-ekim-shop.png)

M‑VAVE Cashdesk is a parametric, 3D-printable desktop dock for the M‑VAVE FM‑1 and either an SMC‑PAD or an SMC‑Mixer. The devices drop into separate trays with their factory housings intact. The trays join with dovetails and removable snap bridges. Choose flush open frames for access to the device faces or control overlays that fit around the controls.

M‑VAVE Cashdesk and its author, ekiM, have no official affiliation with M‑VAVE. The M‑VAVE and FM‑1 names and logos belong to M‑VAVE.

The local browser generator lets you enter your measurements, see both devices in an assembled or exploded view, and download eight STL files and the configured OpenSCAD design. It can also create an unsliced, printer-specific 3MF project.

[SMC‑PAD assembly](assets/assembly.png) · [SMC‑Mixer assembly](assets/assembly-mixer.png) · [Rear port access](assets/rear-access.png)

## Start the generator

From the repository root, run:

```sh
docker compose up
```

Open [http://localhost:8765](http://localhost:8765). The Linux amd64 image includes OpenSCAD, OrcaSlicer, Snapmaker Orca and Anycubic Slicer Next with stock profiles. Compose publishes port 8765 on all interfaces by default. Run `CASHDESK_BIND=127.0.0.1 docker compose up` to limit access to your computer.

To run on the host, install Python 3.9+ and OpenSCAD 2021.01+, then run `python3 src/generator.py` and open [http://127.0.0.1:8765](http://127.0.0.1:8765). For STL and OpenSCAD exports, these are the only generator dependencies. For 3MF export, also install a supported slicer and its stock profiles.

## Check your printer bed

| Lower controller | Assembled footprint | Printable width needed for the lower tray |
|---|---:|---:|
| SMC‑PAD | 248 × 300 mm | 248 mm |
| SMC‑Mixer | 277 × 275 mm | 277 mm |

The trays print separately. A nominal 250 mm bed leaves 2 mm of total width clearance for the SMC‑PAD lower tray. Among the bundled printer presets, the Snapmaker Artisan fits the SMC‑Mixer lower tray. Check the usable area, brim and supports in your slicer.

## Documentation

- [Quick start](docs/en/quick-start.md) walks through measuring, generating and downloading a case.
- [Installation](docs/en/installation.md) covers host setup and network access.
- [Docker](docs/en/docker.md) covers Compose, the Docker CLI and keeping generated files.
- [Slicer integration](docs/en/slicers.md) lists supported printers and explains 3MF settings and troubleshooting.
- [Fit and assembly](docs/en/assembly.md) covers the printed parts, orientation, inserts, shims and frame installation.
- [Testing](docs/en/testing.md) covers local checks, real-tool exports and CI.

The editable model lives in [`designs/cashdesk.scad`](designs/cashdesk.scad). Open it in OpenSCAD and use `controller`, `top_style` and `part` to choose a controller preset, frame style and part to render.

## License

Credit **M‑VAVE Cashdesk by ekiM** when using or sharing the project, its models or prints. You may give prints away under the [project license](LICENSE). Offers to sell prints, sales of prints and paid supply of prints are forbidden, including prints based on modified designs and paid print-on-demand orders.
