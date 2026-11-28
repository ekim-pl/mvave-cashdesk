# M‑VAVE Cashdesk

![M‑VAVE Cashdesk FM‑1 Pads Edition project poster by ekiM](assets/poster-by-ekim-shop.png)

Cashdesk is a parametric, 3D-printable dock for the M‑VAVE FM‑1 and either an SMC‑PAD or an SMC‑Mixer. The devices sit in separate trays that lock together with dovetails and snap bridges. Choose flush open frames or control overlays to suit how you use the devices.

## Run the generator

M‑VAVE Cashdesk and its author, ekiM, have no official affiliation with M‑VAVE. The M‑VAVE and FM‑1 names and logos belong to M‑VAVE.

Get the [Cashdesk repository](https://github.com/ekim-pl/mvave-cashdesk) and run this command from the checkout:

```sh
docker compose up
```

Open [http://localhost:8765](http://localhost:8765) once the server starts. The container includes OpenSCAD and the supported slicers. To limit access to your computer, start it with `CASHDESK_BIND=127.0.0.1 docker compose up`.

For a host install, use Python 3.9+ and OpenSCAD 2021.01+, then run `python3 src/generator.py`. See the [host installation guide](https://github.com/ekim-pl/mvave-cashdesk/blob/main/docs/en/installation.md) or the [Docker guide](https://github.com/ekim-pl/mvave-cashdesk/blob/main/docs/en/docker.md) for setup details.

## Configure a case

1. Choose your lower controller and frame style. The FM‑1 always goes in the rear tray.
2. Measure each device’s housing. Take the height from its support contact points to the flat control face, excluding knobs and faders. Enter those measurements and adjust the tilt and clearance as needed.
3. Select **Generate case**. Inspect the port openings in the rear view and the tray joints in the exploded view.
4. [Export your parts and check the print setup](export.html).

Credit **M‑VAVE Cashdesk by ekiM** when using or sharing the design. Offers to sell prints, sales of prints and paid supply of prints are forbidden. [Read the project license](https://github.com/ekim-pl/mvave-cashdesk/blob/main/LICENSE).
