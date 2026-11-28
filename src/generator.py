"""Local Cashdesk web generator. Set OPENSCAD to an executable path if needed."""
import base64
from functools import partial
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import math
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory
from xml.etree.ElementTree import ParseError
from zipfile import BadZipFile

from print_project import MACHINES, check_selection, print_project

ROOT = Path(__file__).resolve().parent.parent
RANGES = {
    "fm_size": [(153, 175), (85, 103), (14, 29)],
    "clearance": [(0.3, 1.5)],
    "liner": [(0, 3)],
    "pad_angle": [(4, 10)],
    "fm_angle": [(10, 22)],
}
GROOVE_RANGES = {
    "groove_width": [(0.6, 1.8)],
    "groove_depth": [(0.35, 1.1)],
}
ASSETS = {
    "/": ("index.html", "text/html"),
    "/LICENSE": ("LICENSE", "text/plain; charset=utf-8"),
    "/assembly.png": ("assets/assembly.png", "image/png"),
    "/assembly-mixer.png": ("assets/assembly-mixer.png", "image/png"),
    "/assets/assembly.png": ("assets/assembly.png", "image/png"),
    "/assets/assembly-mixer.png": ("assets/assembly-mixer.png", "image/png"),
}
LOWER = {
    "pad": {"size": [(205, 229), (130, 149), (15, 31)], "footprint": [248, 300]},
    "mixer": {"size": [(238, 258), (105, 124), (15, 31)], "footprint": [277, 275]},
}
PARTS = {
    "pad": "pad-tray", "fm1": "fm1-tray",
    "pad_bezel": "pad-bezel", "fm1_bezel": "fm1-bezel", "cover": "gutter-cover",
    "bridge": "seam-bridges", "stop_inserts": "fit-inserts",
    "height_shims": "height-shims",
}

DEVICE_LAYERS = ("body", "controls", "light", "glass")


def configured_source(settings):
    if (not isinstance(settings, dict)
            or settings.keys() - {"controller", "top_style", "case_colors"} - GROOVE_RANGES.keys() != RANGES.keys() | {"pad_size"}):
        raise ValueError("Provide all dimensions, angles, clearance and liner thickness.")
    controller = settings.get("controller", "pad")
    if not isinstance(controller, str) or controller not in LOWER:
        raise ValueError("Choose SMC-PAD or SMC-Mixer.")
    top_style = settings.get("top_style", "open")
    if top_style not in ("open", "overlay"):
        raise ValueError("Choose an open frame or a control overlay.")
    preset = LOWER[controller]
    source = (ROOT / "designs" / "cashdesk.scad").read_text()
    source = re.sub(r'(?m)^controller = "[^"]+";', f'controller = "{controller}";', source)
    source = re.sub(r'(?m)^top_style = "[^"]+";', f'top_style = "{top_style}";', source)
    if "case_colors" in settings:
        colors = settings["case_colors"]
        if (not isinstance(colors, list) or len(colors) != 10
                or any(not isinstance(color, str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", color) for color in colors)):
            raise ValueError("Provide ten case colors in #RRGGBB format.")
        source = re.sub(r"(?m)^case_colors = [^;]+;", f"case_colors = {json.dumps(colors)};", source)
    ranges = RANGES | {name: GROOVE_RANGES[name] for name in GROOVE_RANGES.keys() & settings.keys()}
    for name, limits in dict(ranges, pad_size=preset["size"]).items():
        values = settings[name] if len(limits) > 1 else [settings[name]]
        if not isinstance(values, list) or len(values) != len(limits):
            raise ValueError(f"Invalid dimensions for {name}.")
        for value, (low, high) in zip(values, limits):
            if type(value) not in (int, float) or not low <= value <= high:
                raise ValueError(f"{name} values must be within the displayed ranges.")
        replacement = json.dumps(values if len(limits) > 1 else values[0])
        source, count = re.subn(rf"(?m)^{name} = [^;]+;", f"{name} = {replacement};", source)
        assert count == 1, name
    _, pad_d, pad_h = settings["pad_size"]
    _, fm_d, fm_h = settings["fm_size"]
    pad = math.radians(settings["pad_angle"])
    fm = math.radians(settings["fm_angle"])
    gap = settings["clearance"]
    _, depth = preset["footprint"]
    gutter = depth-138
    drop = 2.1
    if (11 + pad_d*math.cos(pad) + pad_h*math.sin(pad) + gap >= gutter or
            106 - (fm_d*math.cos(fm) + fm_h*math.sin(fm) + gap) < 5.5 or
            (pad_h+max(settings["liner"], 0.8)+drop)*math.cos(pad) >= 30.8):
        raise ValueError("This combination exceeds the fixed case envelope. Check body depth, thickness, angle and clearance.")
    return source, preset["footprint"]


def generate(settings, executable, *, include_preview=True, multicolor=False):
    source, footprint = configured_source(settings)
    lower = "mixer" if settings.get("controller") == "mixer" else "pad"
    build = ROOT / "build"
    build.mkdir(exist_ok=True)
    with TemporaryDirectory(prefix=".pending-", dir=build) as temporary:
        folder = Path(temporary)
        model = folder / "cashdesk.scad"
        model.write_text(source)

        def export(part, name, *defines):
            target = folder / f"{name}.stl"
            process = subprocess.run(
                [executable, "--export-format", "binstl", "-D", f'part="{part}"',
                 *defines, "-o", str(target), str(model)],
                capture_output=True, text=True, timeout=90 if part == "fm1_bezel" else 45,
            )
            if process.returncode or not target.is_file() or "ERROR:" in process.stderr:
                raise ValueError("OpenSCAD could not build these settings. " + process.stderr[-500:])
            return base64.b64encode(target.read_bytes()).decode()

        parts = dict(PARTS, pad=f"{lower}-tray", pad_bezel=f"{lower}-bezel")
        files = {}
        for part, name in parts.items():
            defines = ('-D', 'tray_color_layer="upper"') if multicolor and part in ("pad", "fm1") else ()
            files[f"{name}.stl"] = export(part, name, *defines)
        if multicolor:
            for part in ("pad", "fm1"):
                tray_name, bezel_name = parts[part], parts[f"{part}_bezel"]
                files[f"{tray_name}-base.stl"] = export(part, f"{tray_name}-base", "-D", 'tray_color_layer="base"')
                files[f"{bezel_name}-accent.stl"] = export(f"{part}_accent", f"{bezel_name}-accent")
        preview = {
            layer: export("devices", f"devices-{layer}", "-D", f'device_layer="{layer}"')
            for layer in DEVICE_LAYERS
        } if include_preview else {}
        if include_preview:
            preview["trim"] = export("trim", "accent-trim")
        folder.rename(build / folder.name.replace(".pending-", "export-", 1))
    return {"source": source, "meshes": files, "footprint": footprint, "preview": preview}


class Handler(BaseHTTPRequestHandler):
    def __init__(self, *args, executable, **kwargs):
        self.executable = executable
        super().__init__(*args, **kwargs)

    def send_data(self, body, content_type, status=200):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", len(body))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        asset = ASSETS.get(self.path)
        if asset is None:
            self.send_error(404)
            return
        name, content_type = asset
        self.send_data((ROOT / name).read_bytes(), content_type)

    def do_POST(self):
        if self.path not in ("/generate", "/print-project"):
            self.send_error(404)
            return
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if not 0 < size <= 4096:
                raise ValueError("Invalid request size.")
            request = json.loads(self.rfile.read(size))
            if self.path == "/generate":
                result = generate(request, self.executable)
            else:
                if not isinstance(request, dict) or request.keys() - {"shim_material", "multicolor"} != {"settings", "printer", "material"}:
                    raise ValueError("Provide case settings, printer, and material.")
                printer, material = request["printer"], request["material"]
                shim_material = request.get("shim_material")
                multicolor = request.get("multicolor", False)
                if type(multicolor) is not bool:
                    raise ValueError("Choose single-color or multicolor printing.")
                check_selection(printer, material, shim_material)
                _, footprint = configured_source(request["settings"])
                colors = request["settings"].get("case_colors") if multicolor else None
                if multicolor and colors is None:
                    raise ValueError("Provide the case colors for multicolor printing.")
                if footprint[0] > MACHINES[printer][3]:
                    raise ValueError(f"The {footprint[0]} mm lower tray exceeds this printer’s {MACHINES[printer][3]} mm build width.")
                generated = generate(request["settings"], self.executable, include_preview=False, multicolor=multicolor)
                meshes = {name: base64.b64decode(data) for name, data in generated["meshes"].items()}
                result = print_project(meshes, printer, material, shim_material, case_colors=colors)
            status = 200
        except ValueError as error:
            status, result = 400, {"error": str(error)}
        except (KeyError, BadZipFile, ParseError):
            status, result = 503, {"error": "The slicer did not produce a complete project."}
        except (OSError, subprocess.TimeoutExpired):
            tool = "OpenSCAD or the slicer" if self.path == "/print-project" else "OpenSCAD"
            status, result = 503, {"error": f"{tool} is unavailable or timed out."}
        self.send_data(json.dumps(result).encode(), "application/json", status)


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--host", default="127.0.0.1", help="IPv4 address to bind")
    parser.add_argument("--port", type=int, default=8765)
    options = parser.parse_args()
    handler = partial(Handler, executable=os.environ.get("OPENSCAD", "openscad"))
    with ThreadingHTTPServer((options.host, options.port), handler) as server:
        print(f"Cashdesk generator at http://{options.host}:{server.server_port}", flush=True)
        server.serve_forever()
