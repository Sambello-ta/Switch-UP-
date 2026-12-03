"""Report literal res:// paths that do not exist in this Godot project."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
SOURCE_SUFFIXES = {".gd", ".tscn", ".tres", ".godot", ".cfg"}
RESOURCE_PATTERN = re.compile(r"['\"](res://[^'\"]+)['\"]")

references: dict[str, set[str]] = {}
for source in ROOT.rglob("*"):
    if not source.is_file() or source.suffix.lower() not in SOURCE_SUFFIXES or ".godot" in source.parts:
        continue
    try:
        contents = source.read_text(encoding="utf-8")
    except (OSError, UnicodeError):
        continue
    for resource_path in RESOURCE_PATTERN.findall(contents):
        references.setdefault(resource_path, set()).add(source.relative_to(ROOT).as_posix())

missing: list[tuple[str, str]] = []
conditional_or_dynamic: list[tuple[str, str]] = []
for resource_path, sources in sorted(references.items()):
    target = ROOT / resource_path.removeprefix("res://")
    if not target.exists():
        source_path = sorted(sources)[0]
        if "%" in resource_path or resource_path in {
            "res://nivel uno/nivel_1.tscn",
            "res://nivel uno/Nivel 1.tscn",
        }:
            conditional_or_dynamic.append((resource_path, source_path))
        else:
            missing.append((resource_path, source_path))

print(f"Literal resource paths: {len(references)}")
print(f"Missing literal resource paths: {len(missing)}")
print(f"Expected conditional/dynamic candidates skipped: {len(conditional_or_dynamic)}")
for resource_path, source_path in missing:
    print(f"MISSING {resource_path} (referenced by {source_path})")
raise SystemExit(1 if missing else 0)
