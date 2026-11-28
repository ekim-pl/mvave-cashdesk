"""Load slicer profiles for machine-specific 3MF exports."""
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HOME = Path.home()
KINDS = ("machine", "process", "filament")
DEFAULTS = {
    "backends": {
        "orca": {
            "executable": "OrcaSlicer",
            "config": str(HOME / ".config/OrcaSlicer"),
        },
        "anycubic": {
            "executable": "AnycubicSlicerNext",
            "config": str(HOME / ".config/AnycubicSlicerNext"),
            "system_profiles": "/usr/share/AnycubicSlicerNext/resources/profiles",
        },
        "snapmaker": {
            "executable": "Snapmaker_Orca",
            "config": str(HOME / ".config/Snapmaker_Orca"),
        },
    },
}


def configuration():
    path = Path(os.environ.get("MVAVE_CASHDESK_CONFIG", ROOT / ".local-config.json")).expanduser()
    shared = os.environ.get("SLICER_BACKENDS_CONFIG")
    paths = [Path(shared).expanduser()] if shared else []
    if path.exists():
        paths.append(path)
    result = {"backends": {name: dict(spec) for name, spec in DEFAULTS["backends"].items()}}
    for source in paths:
        for name, overrides in json.loads(source.read_text(encoding="utf-8")).get("backends", {}).items():
            if name in result["backends"]:
                result["backends"][name].update(overrides)
    return result


def stock_profile_roots(backend):
    config = Path(backend["config"]).expanduser()
    user = (config / "user").resolve()
    system = Path(backend.get("system_profiles", config / "system")).expanduser()
    roots = (system, config / "system", config / "ota" / "profiles")
    return list(dict.fromkeys(root.resolve() for root in roots
                              if not root.resolve().is_relative_to(user)))


def resolve_profile(path, backend, kind):
    """Flatten stock profile inheritance without consulting user presets."""
    if kind not in KINDS:
        raise ValueError(f"Unknown slicer profile kind: {kind}")
    source = Path(path).expanduser().resolve(strict=True)
    if source.suffix.lower() != ".json":
        raise ValueError("Profiles must be JSON files")
    roots = stock_profile_roots(backend)

    def load(current, seen):
        current = current.resolve(strict=True)
        if not any(current.is_relative_to(root) for root in roots):
            raise ValueError(f"{current.name} is outside the slicer's stock profile folders")
        if current in seen:
            raise ValueError(f"Profile inheritance cycle: {current.name}")
        obj = json.loads(current.read_text(encoding="utf-8-sig"))
        if not isinstance(obj, dict):
            raise ValueError(f"Invalid profile object: {current}")
        if obj.get("from") != "system":
            raise ValueError(f"{current.name} is not marked as a stock profile")
        parent = obj.get("inherits") or ""
        if not isinstance(parent, str):
            raise ValueError(f"Unsupported inheritance in {current}")
        merged, chain = {}, []
        if parent:
            candidates = {p.resolve() for root in roots if root.is_dir()
                          for p in root.rglob("*.json")
                          if p.stem == parent and kind in p.parts and p.resolve().is_relative_to(root)}
            candidates.discard(current)
            same_dir = [p for p in candidates if p.parent == current.parent]
            pool = same_dir
            if not pool:
                kind_root = next((p for p in current.parents if p.name == kind), None)
                if kind_root:
                    pool = [p for p in candidates if p.is_relative_to(kind_root)]
            if not pool:
                for root in roots:
                    pool = [p for p in candidates if p.is_relative_to(root)]
                    if pool:
                        break
            unique = list(dict.fromkeys(pool))
            if len(unique) != 1:
                raise ValueError(
                    f"Parent {parent!r} of {current.name} has {len(unique)} matches; "
                    "install the corresponding stock profiles in the slicer"
                )
            merged, chain = load(unique[0], seen | {current})
        merged.update(obj)
        merged["inherits"] = ""
        return merged, chain + [str(current)]

    return load(source, set())
