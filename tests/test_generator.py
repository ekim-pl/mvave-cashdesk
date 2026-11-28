"""HTTP startup, validation, and real OpenSCAD/slicer integration tests."""
import base64
from concurrent.futures import ThreadPoolExecutor
from contextlib import contextmanager
from functools import partial
from http.server import ThreadingHTTPServer
import json
import os
from pathlib import Path
import selectors
import struct
import subprocess
import sys
import tempfile
import threading
import unittest
from unittest.mock import patch
from urllib.error import HTTPError
from urllib.request import Request, urlopen
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
import generator
from inspect_project import check_project, slice_plate

REAL = os.environ.get("CASHDESK_REAL_TESTS", "")
COLORS = ["#112233", "#445566", "#445566", "#8899AA", "#112233",
          "#445566", "#445566", "#8899AA", "#112233", "#445566"]
CASES = [
    ("generic-orca", "pad", "open", "PLA", None, False),
    ("S1", "pad", "overlay", "PETG", "TPU", False),
    ("S1-next", "pad", "open", "PLA", "TPU", True),
    ("U1-orca", "pad", "open", "PETG", None, True),
    ("U1", "pad", "overlay", "PLA", "TPU", True),
    ("Artisan-orca", "mixer", "open", "PETG", None, False),
    ("Artisan", "mixer", "overlay", "PLA", "TPU", True),
]


def settings(controller="pad", style="open"):
    return dict(controller=controller, top_style=style, fm_size=[161.5, 96.5, 22],
                pad_size=[227, 147, 26] if controller == "pad" else [256, 122, 26],
                clearance=0.8, liner=1.5, pad_angle=7, fm_angle=15)


def post(url, route, body):
    req = Request(url + route, json.dumps(body).encode(), {"Content-Type": "application/json"})
    try:
        with urlopen(req, timeout=900) as response:
            return json.load(response)
    except HTTPError as error:
        # Preserve the server's diagnostic in positive integration-test failures.
        error.reason = error.read().decode()
        error.close()
        raise


@contextmanager
def server():
    # Port zero lets the OS allocate a free port without a race.
    with tempfile.TemporaryDirectory() as cwd, subprocess.Popen(
        [sys.executable, str(ROOT / "src/generator.py"), "--port", "0"],
        cwd=cwd, stdout=subprocess.PIPE, text=True,
    ) as proc:
        try:
            with selectors.DefaultSelector() as ready:
                ready.register(proc.stdout, selectors.EVENT_READ)
                if not ready.select(timeout=15):
                    raise AssertionError("Generator startup timed out")
            line = proc.stdout.readline().strip()
            if not line.startswith("Cashdesk generator at http://127.0.0.1:"):
                raise AssertionError(f"Generator failed to start: {line}")
            yield line.split()[-1]
        finally:
            proc.terminate()


class Startup(unittest.TestCase):
    def test_assets(self):
        with server() as url:
            for path, filename, mime in [
                ("/", "index.html", "text/html"), ("/LICENSE", "LICENSE", "text/plain"),
                ("/assets/assembly.png", "assets/assembly.png", "image/png"),
                ("/assets/assembly-mixer.png", "assets/assembly-mixer.png", "image/png"),
            ]:
                with self.subTest(path=path), urlopen(url + path, timeout=10) as response:
                    self.assertEqual(response.status, 200)
                    self.assertEqual(response.headers.get_content_type(), mime)
                    self.assertEqual(response.read(), (ROOT / filename).read_bytes())


class Failures(unittest.TestCase):
    def setUp(self):
        http = ThreadingHTTPServer(("127.0.0.1", 0), partial(generator.Handler, executable="openscad"))
        thread = threading.Thread(target=http.serve_forever)
        thread.start()
        self.addCleanup(http.server_close)
        self.addCleanup(thread.join)
        self.addCleanup(http.shutdown)
        self.url = f"http://127.0.0.1:{http.server_port}"

    def check_error(self, body, status, message):
        req = Request(self.url + "/print-project", json.dumps(body).encode(), {"Content-Type": "application/json"})
        with self.assertRaises(HTTPError) as caught:
            urlopen(req, timeout=10)
        with caught.exception as error:
            self.assertEqual(error.code, status)
            self.assertIn(message, json.load(error)["error"])
        with urlopen(self.url + "/LICENSE", timeout=3) as response:
            self.assertEqual(response.status, 200)

    def test_reject_before_render(self):
        with patch.object(generator, "generate") as render:
            for printer in ["S1", "U1"]:
                self.check_error(dict(printer=printer, material="PLA", settings=settings("mixer")), 400, "277 mm")
            body = dict(printer="S1", material="PLA", settings=settings())
            self.check_error(dict(body, material="ABS"), 400, "PLA")
            self.check_error(dict(body, multicolor=True), 400, "colors")
            render.assert_not_called()

    def test_tool_failures(self):
        body = dict(printer="S1", material="PLA", settings=settings())
        for failure in [FileNotFoundError(), subprocess.TimeoutExpired("openscad", 45)]:
            with self.subTest(failure=failure), patch.object(generator, "generate", side_effect=failure):
                self.check_error(body, 503, "unavailable")

    def test_corrupt_slicer_output(self):
        body = dict(printer="S1", material="PLA", settings=settings())
        for malformed_xml in [False, True]:
            def fake_cli(command, **kwargs):
                target = Path(command[command.index("--export-3mf") + 1])
                if malformed_xml:
                    with ZipFile(target, "w") as archive:
                        archive.writestr("Metadata/model_settings.config", "<config>")
                else:
                    target.write_bytes(b"PK")
                return subprocess.CompletedProcess(command, 0)

            with self.subTest(malformed_xml=malformed_xml), \
                    patch.object(generator, "generate", return_value={"meshes": {}}), \
                    patch("print_project.slicer_command", return_value=["test-slicer"]), \
                    patch("print_project.resolve_profile", return_value=({"layer_height": 0.2}, None)), \
                    patch("print_project.subprocess.run", side_effect=fake_cli):
                self.check_error(body, 503, "complete project")


@unittest.skipUnless(REAL in ("smoke", "full"), "enable real tools with CASHDESK_REAL_TESTS=smoke or full")
class Exports(unittest.TestCase):
    def test_matrix(self):
        with server() as url:
            for printer, controller, style, material, shim, multi in CASES if REAL == "full" else CASES[:1]:
                with self.subTest(printer=printer):
                    params = settings(controller, style)
                    if multi:
                        params["case_colors"] = COLORS
                    result = post(url, "/print-project", dict(settings=params, printer=printer,
                                  material=material, shim_material=shim, multicolor=multi))
                    out = ROOT / "build" / "test-results"
                    out.mkdir(exist_ok=True)
                    path = out / Path(result["name"]).name
                    self.assertEqual(path.suffix, ".3mf")
                    path.write_bytes(base64.b64decode(result["project"], validate=True))
                    check_project(self, path, printer, controller, material, shim, COLORS if multi else [])
                    if printer in ("generic-orca", "S1-next", "U1"):
                        slice_plate(path, printer)

    @unittest.skipUnless(REAL == "full", "concurrent STL downloads run in the full suite")
    def test_concurrent_downloads(self):
        before = set((ROOT / "build").glob("export-*"))
        with server() as url, ThreadPoolExecutor(2) as pool:
            results = list(pool.map(lambda body: post(url, "/generate", body),
                                    [settings(), settings("mixer")]))
        folders = set((ROOT / "build").glob("export-*")) - before
        for result in results:
            matches = [f for f in folders if (f / "cashdesk.scad").read_text() == result["source"]]
            self.assertEqual(len(matches), 1)
            folder = matches[0]
            folders.remove(folder)
            self.assertEqual(len(result["meshes"]), 8)
            self.assertEqual(set(result["preview"]), {"body", "controls", "light", "glass", "trim"})
            files = dict(result["meshes"])
            for layer, data in result["preview"].items():
                files["accent-trim.stl" if layer == "trim" else f"devices-{layer}.stl"] = data
            for name, encoded in files.items():
                data = base64.b64decode(encoded, validate=True)
                triangles, = struct.unpack_from("<I", data, 80)
                self.assertGreater(triangles, 0)
                self.assertEqual(len(data), 84 + 50 * triangles)
                self.assertEqual(data, (folder / name).read_bytes())
