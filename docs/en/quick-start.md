# Generate your first Cashdesk

[Polski](../pl/quick-start.md)

Start the generator with `docker compose up` from the repository root, or [install it on your host](installation.md) and run `python3 src/generator.py`. Open [http://localhost:8765](http://localhost:8765).

1. Choose **SMC‑PAD** or **SMC‑Mixer** under **Lower controller**. The FM‑1 always goes in the rear tray.
2. Choose **Flush open frames** or **Control overlays**. Both styles use the same trays. To change styles later, print the corresponding frames and use their matching height shims.
3. Enter the housing width and depth, then measure height from the support contact points to the flat control face, excluding knobs and faders. Adjust tilt, side clearance and support shim thickness as needed. The defaults use 7° for the lower controller, 15° for the FM‑1 and 0.8 mm clearance per side.
4. Select **Generate case**. Drag to orbit, use **Rear** to inspect port access, and enable **Exploded view** to inspect the tray joint and removable parts.
5. Open **Individual STL files and OpenSCAD source** for the part meshes and an editable copy of the generated design. For a printer-specific project, choose a printer, slicer and materials under **Export for printing**, then select **Download unsliced 3MF**.

On a host install, each completed OpenSCAD export keeps its meshes and configured source in a separate `build/export-*/` directory. On Docker, that directory lives [inside the container](docker.md#keep-generated-files).

Before printing, check the usable bed and preview support placement. See [3MF setup and options](slicers.md) and the [fit and assembly guide](assembly.md).
