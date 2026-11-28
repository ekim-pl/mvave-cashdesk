"""Assertions on the 3MF actually received over HTTP."""
import json
import os
from pathlib import Path
import subprocess
from xml.etree import ElementTree as ET
from zipfile import ZipFile

from print_project import MACHINES, slicer_command
from slicer_profiles import configuration


def meta(node, key, default=None):
    item = node.find(f'metadata[@key="{key}"]')
    return default if item is None else item.attrib["value"]


def check_project(test, path, printer, controller, material, shim, colors):
    _, _, machine, bed = MACHINES[printer]
    with ZipFile(path) as archive:
        test.assertIsNone(archive.testzip())
        relationships = ET.fromstring(archive.read("_rels/.rels"))
        target, = [r.get("Target") for r in relationships if r.get("Type").endswith("/3dmodel")]
        model = ET.fromstring(archive.read(target.lstrip("/")))
        config = json.loads(archive.read("Metadata/project_settings.config"))
        test.assertEqual(config["printer_settings_id"], machine)
        test.assertEqual(float(config["layer_height"]), 0.2)
        test.assertEqual(str(config["enable_support"]), "1")

        settings = ET.fromstring(archive.read("Metadata/model_settings.config"))
        ids = []
        for plate in settings.findall("plate"):
            instance, = plate.findall("model_instance")
            ids.append(meta(instance, "object_id"))
        test.assertEqual(len(ids), 8)
        test.assertEqual(len(set(ids)), 8)
        test.assertCountEqual(ids, [i.get("objectid") for i in model.findall("{*}build/{*}item")])
        # All three supported slicers use a three-column plate overview
        # for eight plates, with one fifth of a bed between plates.
        for item in model.findall("{*}build/{*}item"):
            plate = ids.index(item.attrib["objectid"])
            transform = list(map(float, item.attrib["transform"].split()))
            test.assertEqual(transform[:9], [1, 0, 0, 0, 1, 0, 0, 0, 1])
            for actual, expected in zip(transform[9:], [(plate % 3)*1.2*bed, -(plate // 3)*1.2*bed, 0]):
                test.assertAlmostEqual(actual, expected, places=2)
        groups = {}
        slots = {}
        for obj in settings.findall("object"):
            parts = []
            for part in obj.findall("part"):
                name = meta(part, "source_file")
                parts.append(name)
                slots[name] = int(meta(part, "extruder", meta(obj, "extruder", "1")))
            groups[obj.get("id")] = sorted(parts)
        expected = [[n + ".stl"] for n in (controller+"-tray", "fm1-tray", controller+"-bezel",
                    "fm1-bezel", "gutter-cover", "seam-bridges", "fit-inserts", "height-shims")]
        if colors:
            for group in expected[:4]:
                name = group[0][:-4]
                group.append(name + ("-base.stl" if name.endswith("tray") else "-accent.stl"))
        test.assertCountEqual([groups[i] for i in ids], [sorted(group) for group in expected])
        for name, slot in slots.items():
            test.assertGreater(slot, 0)
            test.assertEqual(config["filament_type"][slot-1], shim if shim and name == "height-shims.stl" else material)
        if colors:
            names = [controller+"-tray-base", controller+"-tray", controller+"-bezel", controller+"-bezel-accent",
                     "fm1-tray-base", "fm1-tray", "fm1-bezel", "fm1-bezel-accent", "gutter-cover", "seam-bridges"]
            used = {}
            for name, color in zip(names, colors):
                slot = slots[name+".stl"]
                test.assertEqual(config["filament_colour"][slot-1].upper(), color)
                test.assertEqual(used.setdefault(color, slot), slot)

        # The slicers translate build items into a multi-plate overview.
        # Component coordinates are relative to each individual plate.
        for obj in model.findall("{*}resources/{*}object"):
            components = obj.findall("{*}components/{*}component")
            test.assertTrue(components)
            for component in components:
                filename = component.attrib["{http://schemas.microsoft.com/3dmanufacturing/production/2015/06}path"]
                resource = ET.fromstring(archive.read(filename.lstrip("/")))
                mesh = resource.find(f'.//{{*}}object[@id="{component.get("objectid")}"]/{{*}}mesh')
                test.assertIsNotNone(mesh)
                test.assertIsNotNone(mesh.find("{*}triangles/{*}triangle"))
                vertices = mesh.findall("{*}vertices/{*}vertex")
                test.assertTrue(vertices)
                transform = list(map(float, component.attrib["transform"].split()))
                for axis in range(3):
                    values = [sum(float(v.get(key))*transform[j*3+axis] for j,key in enumerate("xyz"))
                              + transform[9+axis] for v in vertices]
                    test.assertGreaterEqual(min(values), -0.05)
                    test.assertLessEqual(max(values), bed+0.05)


def slice_plate(path, printer):
    backend = MACHINES[printer][0]
    work = path.parent / ("slice-" + printer)
    work.mkdir(exist_ok=True)
    command = slicer_command(backend, configuration()["backends"][backend], work)
    log = work / "slicer.log"
    (work / "plate_6.gcode").unlink(missing_ok=True)
    with log.open("w") as stream:
        result = subprocess.run([*command, "--datadir", str(work / "config"), "--allow-newer-file", "--slice", "6",
                                 "--outputdir", str(work), str(path)], cwd=work, stdout=stream,
                                stderr=subprocess.STDOUT, timeout=300,
                                env=os.environ | {"APPIMAGE_EXTRACT_AND_RUN": "1"})
    if result.returncode:
        raise AssertionError(f"Plate slicing failed. See {log}")
    if not (work / "plate_6.gcode").stat().st_size:
        raise AssertionError(f"Empty G-code. See {log}")
