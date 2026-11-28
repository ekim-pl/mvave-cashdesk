# Test the generator

[Polski](../pl/testing.md)

Run the fast suite from the repository root with Python 3.9 or newer:

```sh
python3 -m unittest discover -s tests -v
```

It starts the server from a temporary working directory, checks the homepage, license and assembly images, and exercises validation and simulated failures on loopback. The real OpenSCAD and slicer tests are skipped in this mode.

## Run the real tools

Run the smoke check inside the Docker image:

```sh
docker compose run --build --rm --no-deps \
  -v "$PWD/tests:/app/tests:ro" -v "$PWD/build:/app/build" \
  -e CASHDESK_REAL_TESTS=smoke generator \
  xvfb-run -a python3 -m unittest discover -s tests -v
```

Ensure the container user can write to the mounted `build/` directory. Smoke mode creates a PAD project for Generic Marlin in OrcaSlicer, validates the downloaded 3MF and reopens it to slice the seam-bridge plate. Set `CASHDESK_REAL_TESTS=full` in the command for all seven printer presets and the concurrent STL export check. With matching host tools, stock profiles and a working display, you can also run `CASHDESK_REAL_TESTS=full python3 -m unittest discover -s tests -v`.

## Full export matrix

| Preset ID | Configuration | Main material | Shim material | Color mode |
|---|---|---|---|---|
| `generic-orca` | PAD, open | PLA | Same | Single |
| `S1` | PAD, overlay | PETG | TPU | Single |
| `S1-next` | PAD, open | PLA | TPU | Multicolor |
| `U1-orca` | PAD, open | PETG | Same | Multicolor |
| `U1` | PAD, overlay | PLA | TPU | Multicolor |
| `Artisan-orca` | Mixer, open | PETG | Same | Single |
| `Artisan` | Mixer, overlay | PLA | TPU | Multicolor |

The tests verify the downloaded ZIP, all eight plates, object placement and nonempty meshes, retained printer and process settings, the TPU assignment and the grouping of matching colors. They reopen a representative 3MF in each slicer and require fresh G-code from plate 6. The concurrent test generates the two controller variants at the same time and compares their STL downloads with the meshes in their separate build directories.

## Continuous integration

GitHub Actions runs the fast and smoke suites on pushes and pull requests. Open **Actions → Generator tests → Run workflow** to run the full suite. A published release also triggers the full suite. Real-tool tests write downloaded projects and slicing logs under `build/test-results/`. CI uploads that directory on failure when files are available.
