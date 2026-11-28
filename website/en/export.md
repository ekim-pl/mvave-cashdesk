# Export and print

[Generate a case](index.html) with your device measurements before choosing an export.

## Download the files

For manual slicing, open **Individual STL files and OpenSCAD source** and download the eight STL files. Download the configured OpenSCAD source if you want to keep an editable copy of your design.

To download an unsliced 3MF with one object per plate:

1. Select a **Printer and slicer** pair and choose PLA or PETG. The selected slicer and its stock profiles must be installed wherever the generator runs. [See the supported pairs and setup instructions](https://github.com/ekim-pl/mvave-cashdesk/blob/main/docs/en/slicers.md).
2. Choose **Single color** for solid meshes with an open accent groove or **Multicolor** for separate filament volumes for the tray stripes and frame accents. Choose **TPU** under **Height shims** if you want flexible shims.
3. Select **Download unsliced 3MF**, open the file in the selected slicer, and review the plates before slicing.

## Check fit and supports

- The SMC‑PAD lower tray is 248 mm wide, leaving 2 mm of total nominal width clearance on a 250 mm bed.
- The SMC‑Mixer lower tray is 277 mm wide. The Snapmaker Artisan accommodates it among the bundled presets.
- Check the usable area, including edge exclusions and any brim. Review supports beneath the front dovetail keys and around cable openings. Check clip fit and plug clearance on your prints.

Use the [fit and assembly guide](https://github.com/ekim-pl/mvave-cashdesk/blob/main/docs/en/assembly.md) to identify the inserts, choose the right shims and install the frames.
