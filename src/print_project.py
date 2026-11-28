"""Create an unsliced multi-plate project using local slicer profiles."""
import base64
import json
import os
from pathlib import Path
from io import BytesIO
import shutil
import struct
import subprocess
from tempfile import TemporaryDirectory
from xml.etree import ElementTree as ET
from zipfile import ZipFile

from slicer_profiles import configuration, resolve_profile
MACHINES = {
    "generic-orca": ("orca", "Custom", "MyMarlin 0.4 nozzle", 250),
    "S1": ("orca", "Anycubic", "Anycubic Kobra S1 0.4 nozzle", 250),
    "S1-next": ("anycubic", "Anycubic", "Anycubic Kobra S1 0.4 nozzle", 250),
    "U1-orca": ("orca", "Snapmaker", "Snapmaker U1 (0.4 nozzle)", 270),
    "U1": ("snapmaker", "Snapmaker", "Snapmaker U1 (0.4 nozzle)", 270),
    "Artisan-orca": ("orca", "Snapmaker", "Snapmaker Artisan (0.4 nozzle)", 400),
    "Artisan": ("snapmaker", "Snapmaker", "Snapmaker Artisan (0.4 nozzle)", 400),
}


def check_selection(printer, material, shim_material=None):
    if (not isinstance(printer, str) or printer not in MACHINES
            or material not in ("PLA", "PETG") or shim_material not in (None, "TPU")):
        raise ValueError("Choose a supported printer, PLA or PETG, and optionally TPU for the height shims.")


def mesh_bounds(binary):
    vertices = [vertex for face in struct.iter_unpack("<12fH", binary[84:])
                for vertex in (face[3:6], face[6:9], face[9:12])]
    return tuple((min(axis), max(axis)) for axis in zip(*vertices))


def check_fit(meshes, bed):
    margin = bed
    for name, binary in meshes.items():
        size = tuple(round(high-low, 3) for low, high in mesh_bounds(binary))
        if any(dimension > bed for dimension in size):
            raise ValueError(f"{name} is {size[0]:g} × {size[1]:g} × {size[2]:g} mm and does not fit the {bed} mm build volume in its print orientation.")
        margin = min(margin, bed-max(size[:2]))
    return margin


def slicer_command(backend, spec, work):
    service = spec.get("compose_service")
    if service:
        compose = Path(spec.get("compose_file", "")).expanduser()
        if not compose.is_absolute() or not compose.is_file():
            raise ValueError(f"Set compose_file to an existing absolute path for {backend}.")
        if not shutil.which("docker"):
            raise ValueError("Docker CLI is required for Compose slicers.")
        return ["docker", "compose", "-f", str(compose), "run", "--rm", "-T",
                "--volume", f"{work}:{work}", "--workdir", str(work),
                "--user", f"{os.getuid()}:{os.getgid()}", service]
    executable = shutil.which(str(Path(spec["executable"]).expanduser()))
    if not executable:
        raise ValueError(f"The {backend} slicer executable is unavailable on this host.")
    return [executable]


def print_project(meshes, printer, material, shim_material=None, *, case_colors=None):
    check_selection(printer, material, shim_material)
    backend, vendor, machine, bed = MACHINES[printer]
    bed_margin = check_fit(meshes, bed)
    spec = configuration()["backends"][backend]
    presets = Path(spec.get("system_profiles", Path(spec["config"]) / "system")).expanduser()
    if printer == "generic-orca":
        process = "0.20mm Standard @MyMarlin"
    elif printer in ("U1-orca", "Artisan-orca", "Artisan"):
        process = f"0.20 Standard @{machine}"
    else:
        process = f"0.20mm Standard @{machine}"
    filament_vendor, filament = {
        "orca": ("OrcaFilamentLibrary", f"Generic {material} @System"),
        "anycubic": (vendor, f"Anycubic {material} @{machine}"),
        "snapmaker": (vendor, f"Generic {material}"),
    }[backend]
    if printer in ("Artisan-orca", "Artisan"):
        filament_vendor = vendor
        filament = f"Snapmaker Dual {material}" if backend == "orca" else f"Snapmaker {material} @Dual"

    names = {"machine": (vendor, machine), "process": (vendor, process),
             "filament": (filament_vendor, filament)}
    filaments = ["filament"]
    if shim_material == "TPU":
        names["shim-filament"] = (filament_vendor, filament.replace(material, shim_material))
        filaments.append("shim-filament")
    shim_slot = len(filaments) if shim_material else 1
    palette = [None]*len(filaments)
    color_slots = {}
    if case_colors is not None:
        lower = "mixer" if "mixer-tray.stl" in meshes else "pad"
        color_parts = [f"{lower}-tray-base", f"{lower}-tray", f"{lower}-bezel", f"{lower}-bezel-accent",
                       "fm1-tray-base", "fm1-tray", "fm1-bezel", "fm1-bezel-accent", "gutter-cover", "seam-bridges"]
        palette[0] = case_colors[1].upper()
        for part, color in zip(color_parts, case_colors):
            color = color.upper()
            if color not in palette:
                palette.append(color)
                filaments.append("filament")
            color_slots[part] = palette.index(color)+1
    suffix = "-TPU-shims" if shim_material else ""
    if case_colors is not None:
        suffix += "-multicolor"
    filename = f"Cashdesk-{'mixer' if 'mixer-tray.stl' in meshes else 'pad'}-{printer}-{material}{suffix}.3mf"
    process_name = "Cashdesk Standard 0.20 mm"
    with TemporaryDirectory(prefix="cashdesk-project-") as temporary:
        work = Path(temporary)
        command = slicer_command(backend, spec, work)
        for kind, (profile_vendor, name) in names.items():
            profile_kind = "filament" if kind == "shim-filament" else kind
            try:
                values, _ = resolve_profile(presets / profile_vendor / profile_kind / (name+".json"), spec, profile_kind)
            except (OSError, ValueError) as error:
                raise ValueError(f"Unable to load the {name} profile for {backend}: {error}") from error
            if kind == "machine":
                machine_values = values
            if kind == "process":
                if float(values.get("layer_height", 0)) != 0.2:
                    raise ValueError(f"The stock process {name} does not use 0.20 mm layers.")
                values.update(name=process_name, print_settings_id=process_name, enable_support="1",
                              support_on_build_plate_only="0")
                # The 248 mm tray leaves only 1 mm per side on 250 mm beds.
                if bed_margin < 2*float(values.get("brim_width", 5)):
                    values["brim_type"] = "no_brim"
                if printer == "U1":
                    values = {"curr_bed_type": "Textured PEI Plate", "nozzle_diameter": machine_values["nozzle_diameter"],
                              "support_remove_small_overhang": "1"} | values
            (work / f"{kind}.json").write_text(json.dumps(values))

        plates = []
        for name, binary in meshes.items():
            model = work / name
            model.write_bytes(binary)
        for name, binary in meshes.items():
            model = work / name
            if model.stem.endswith(("-base", "-accent")):
                continue
            companions = [f"{model.stem}-{suffix}.stl" for suffix in ("base", "accent")]
            parts = [name] + [companion for companion in companions if companion in meshes]
            x, y, _ = mesh_bounds(binary)
            centre_x, centre_y = ((bed-sum(axis))/2 for axis in (x, y))
            objects = []
            for filename_part in parts:
                slot = shim_slot if filename_part == "height-shims.stl" else color_slots.get(Path(filename_part).stem, 1)
                placement = {"path": str(work / filename_part), "count": 1, "filaments": [slot],
                             "pos_x": [centre_x], "pos_y": [centre_y], "pos_z": [0]}
                if len(parts) > 1:
                    placement["assemble_index"] = [1]
                objects.append(placement)
            plates.append({
                "plate_name": "" if backend == "anycubic" else model.stem,
                "need_arrange": False,
                "objects": objects,
            })
        plan = work / "plan.json"
        plan.write_text(json.dumps({"plates": plates}))
        target = work / filename
        result = subprocess.run(
            [*command, "--datadir", str(work / "config"), "--load-settings",
             f"{work / 'machine.json'};{work / 'process.json'}", "--load-filaments",
             ";".join(str(work / f"{name}.json") for name in filaments), "--load-assemble-list", str(plan),
             "--export-3mf", str(target)], cwd=work, capture_output=True, text=True,
            timeout=90, env=os.environ | {"APPIMAGE_EXTRACT_AND_RUN": "1"},
        )
        if result.returncode or not target.is_file():
            raise ValueError(f"{backend} failed to export the unsliced project. " + (result.stderr or result.stdout)[-650:])
        project = target.read_bytes()
        with ZipFile(BytesIO(project)) as archive:
            if archive.testzip() is not None:
                raise ValueError("The slicer returned a corrupt project.")
            model = ET.fromstring(archive.read("Metadata/model_settings.config"))
            config = json.loads(archive.read("Metadata/project_settings.config"))
            counts = [len(plate.findall("model_instance")) for plate in model.findall("plate")]
            expected_materials = [shim_material if shim_material and i == shim_slot else material
                                  for i in range(1,len(filaments)+1)]
            if counts != [1]*len(plates) or config.get("printer_settings_id") != machine or config.get("filament_type") != expected_materials:
                raise ValueError((f"The exported project did not retain the requested settings (plates={counts}, " f"printer={config.get('printer_settings_id')!r}, material={config.get('filament_type')!r})."))
            if float(config.get("layer_height", 0)) != 0.2 or str(config.get("enable_support")) != "1":
                raise ValueError("The slicer did not retain the 0.20 mm layer height and enabled supports.")
            if case_colors is not None:
                expected_slots = {Path(item["path"]).name: str(item["filaments"][0])
                                  for plate in plates for item in plate["objects"]}
                actual_slots = {}
                for obj in model.findall("object"):
                    for part in obj.findall("part"):
                        source = part.find('metadata[@key="source_file"]')
                        slot = part.find('metadata[@key="extruder"]')
                        if slot is None:
                            slot = obj.find('metadata[@key="extruder"]')
                        if source is not None and slot is not None:
                            actual_slots[source.get("value")] = slot.get("value")
                if actual_slots != expected_slots:
                    raise ValueError("The slicer did not retain the multicolor part assignments.")
                defaults = config.get("filament_colour") or ["#FFFFFF"]
                config["filament_colour"] = [color or defaults[min(i,len(defaults)-1)]
                                             for i, color in enumerate(palette)]
                output = BytesIO()
                with ZipFile(output, "w") as updated:
                    for member in archive.infolist():
                        contents = json.dumps(config).encode() if member.filename == "Metadata/project_settings.config" else archive.read(member)
                        updated.writestr(member, contents)
                project = output.getvalue()
        return {"name": filename, "project": base64.b64encode(project).decode()}
