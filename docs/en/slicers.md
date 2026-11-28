# Export STL and 3MF files

[Polski](../pl/slicers.md)

Use the individual STLs with any slicer that imports STL. To prepare a printer-specific project with one object per plate, use **Download unsliced 3MF**. The generator calls the selected slicer on its host to build the project. Open the downloaded file in that slicer to review and slice it.

## Supported printer presets

All presets use a 0.4 mm nozzle and start from the stock Standard 0.20 mm process.

| Printer | Supported slicers | Nominal bed width |
|---|---|---:|
| Generic Marlin (`MyMarlin`) | OrcaSlicer | 250 mm |
| Anycubic Kobra S1 | OrcaSlicer, Anycubic Slicer Next | 250 mm |
| Snapmaker U1 | OrcaSlicer, Snapmaker Orca | 270 mm |
| Snapmaker Artisan | OrcaSlicer, Snapmaker Orca | 400 mm |

The SMC‑PAD needs 248 mm of printable width. Check any edge exclusions on a 250 mm bed. The SMC‑Mixer needs 277 mm of printable width and fits the Artisan preset. With any preset, check the available space for brim and supports. The exporter enables supports, including supports starting on the model, and disables the brim when total bed clearance is less than twice the process profile’s brim width.

## Choose materials and colors

1. Select a printer and slicer pair and choose PLA or PETG as the main material.
2. Choose **Single color** for one mesh per part with the top accent groove open. Choose **Multicolor** to export the tray stripes and frame accents as separate filament volumes within their parent objects. Matching case colors share a filament slot.
3. Under **Height shims**, choose **Same material** or **TPU**. TPU applies to all 16 round shims. You can also slice the shim STL separately using a TPU profile.
4. Download the 3MF, open it in the selected slicer, map filament slots to your loaded materials and check plate fit and supports. Review the front dovetail keys and cable openings in the sliced layers.

## Configure a host slicer

The [Cashdesk Docker image](docker.md) supplies the three supported slicers and their stock profiles. With a host installation, install the chosen slicer and its stock printer, process and filament profiles, including TPU if you need it.

| Backend key | Default executable | Default stock profile directory |
|---|---|---|
| `orca` | `OrcaSlicer` | `~/.config/OrcaSlicer/system` |
| `snapmaker` | `Snapmaker_Orca` | `~/.config/Snapmaker_Orca/system` |
| `anycubic` | `AnycubicSlicerNext` | `/usr/share/AnycubicSlicerNext/resources/profiles` |

If you need to override a path, use [`config.example.json`](../../config.example.json) as a reference for `.local-config.json` in the repository root. Set `executable` to the binary or executable AppImage. Set `config` to change the slicer configuration directory, or `system_profiles` to point directly to the directory containing the stock vendor folders:

```json
{
  "backends": {
    "orca": {
      "executable": "/opt/OrcaSlicer/OrcaSlicer.AppImage",
      "system_profiles": "/opt/OrcaSlicer/resources/profiles"
    }
  }
}
```

Set `MVAVE_CASHDESK_CONFIG` to select a different project configuration file. The profile directory must contain the matching stock JSON files with their inherited parent profiles.

## Share slicer backends

Set `SLICER_BACKENDS_CONFIG` to the path of a shared JSON file. The generator loads built-in defaults, then shared settings, then project-local overrides.

For a local Linux Docker daemon, you can route a backend through Compose. Copy [`compose.slicers.example.yaml`](../../compose.slicers.example.yaml) to a shared location and provide locally built images whose entrypoints invoke the slicer CLI directly. Set the backend’s `compose_file` to the absolute path of that file and `compose_service` to its service name. For example:

```json
{
  "backends": {
    "orca": {
      "compose_file": "/opt/slicers/compose.yaml",
      "compose_service": "orca",
      "system_profiles": "/opt/OrcaSlicer/resources/profiles"
    }
  }
}
```

The generator launches a disposable service container as the calling user and mounts the export staging directory at the same absolute path. Keep matching stock profiles accessible on the generator host. Set `compose_service` to `null` in a project override to use the native executable again.

## Troubleshoot an export

- **Executable unavailable.** Check the configured command or Compose service and verify the account running the generator can launch it.
- **Profile could not be loaded.** Check the named printer, process or filament preset and its parent profiles in the stock profile tree.
- **Part does not fit.** Check the reported dimensions and your usable bed area. Select Artisan for the standard SMC‑Mixer case if you are using a bundled preset.
- **Missing or incomplete 3MF.** Check the generator output and verify that the configured slicer and stock profile files are from matching releases. You can download the STL files and import them into your slicer manually.
