"""Validate and prepare generated Level 7-9 pixel-art assets with Pillow."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "level_7_9" / "generated"
OUTPUT = ROOT / "assets" / "level_7_9" / "processed"
LEVEL_ONE_SOURCE = ROOT / "nivel uno"

BACKGROUNDS = [
    "Escenario Nivel 7.png",
    "Escenario Nivel 8.png",
    "Escenario Nivel 9.png",
]
TRANSPARENT_SOURCES = {
    "Plataformas Nivel 7.png": (1, 1),
    "Plataformas Nivel 8.png": (1, 1),
    "Plataformas Nivel 9.png": (1, 1),
    "Villano NEXUS.png": (1, 1),
    "Animaciones NEXUS.png": (5, 2),
    "Peligros NEXUS.png": (4, 2),
    "Objetos Nivel Final.png": (3, 2),
}
ANIMATION_NAMES = [
    "idle",
    "activate",
    "walk_a",
    "walk_b",
    "windup",
    "attack",
    "shield",
    "vulnerable",
    "hurt",
    "defeated",
]
HAZARD_NAMES = [
    "laser_horizontal",
    "electric_strike",
    "shockwave",
    "pulse_orb",
    "floor_arc",
    "warning_beacon",
    "guardian_projectile",
    "energy_shield",
]
OBJECT_NAMES = [
    "access_credential",
    "reactor_cell",
    "repair_kit",
    "generator_module",
    "shutdown_console",
    "code_shard",
]
MONSTER_ANIMATION_NAMES = [
    f"{animation}_{frame}"
    for animation in ("idle", "move", "attack", "action", "hurt", "destroy")
    for frame in range(7)
]


def inspect_assets() -> list[dict[str, object]]:
    rows: list[dict[str, object]] = []
    for path in sorted(SOURCE.glob("*.png")):
        with Image.open(path) as image:
            image.load()
            has_alpha = "A" in image.getbands()
            alpha_extrema = image.getchannel("A").getextrema() if has_alpha else None
            rows.append(
                {
                    "file": path.name,
                    "width": image.width,
                    "height": image.height,
                    "mode": image.mode,
                    "alpha": "yes" if has_alpha and alpha_extrema and alpha_extrema[0] < 255 else "no",
                    "alpha_min": alpha_extrema[0] if alpha_extrema else "",
                    "alpha_max": alpha_extrema[1] if alpha_extrema else "",
                }
            )
    return rows


def alpha_crop(image: Image.Image, margin: int = 2) -> Image.Image:
    rgba = image.convert("RGBA")
    bounds = rgba.getchannel("A").getbbox()
    if bounds is None:
        raise ValueError("Generated sprite is fully transparent.")
    left, top, right, bottom = bounds
    return rgba.crop(
        (
            max(0, left - margin),
            max(0, top - margin),
            min(rgba.width, right + margin),
            min(rgba.height, bottom + margin),
        )
    )


def paste_fit(image: Image.Image, canvas: Image.Image, cell: tuple[int, int, int, int], padding: int = 10) -> None:
    x0, y0, x1, y1 = cell
    sprite = alpha_crop(image, 1)
    max_width = x1 - x0 - padding * 2
    max_height = y1 - y0 - padding * 2
    ratio = min(max_width / sprite.width, max_height / sprite.height, 1.0)
    size = (max(1, round(sprite.width * ratio)), max(1, round(sprite.height * ratio)))
    sprite = sprite.resize(size, Image.Resampling.NEAREST)
    px = x0 + (x1 - x0 - sprite.width) // 2
    py = y1 - padding - sprite.height
    canvas.alpha_composite(sprite, (px, py))


def split_sheet(filename: str, columns: int, rows: int, names: list[str], destination: Path) -> None:
    with Image.open(SOURCE / filename) as source:
        sheet = source.convert("RGBA")
        normalized = Image.new("RGBA", (columns * 256, rows * 256), (0, 0, 0, 0))
        cell_width = sheet.width / columns
        cell_height = sheet.height / rows
        for index, name in enumerate(names):
            row, column = divmod(index, columns)
            left = round(column * cell_width)
            top = round(row * cell_height)
            right = round((column + 1) * cell_width)
            bottom = round((row + 1) * cell_height)
            cell_image = sheet.crop((left, top, right, bottom))
            crop = alpha_crop(cell_image, 1)
            destination.mkdir(parents=True, exist_ok=True)
            crop.save(destination / f"{name}.png", optimize=True)
            paste_fit(cell_image, normalized, (column * 256, row * 256, (column + 1) * 256, (row + 1) * 256))
        normalized.save(OUTPUT / f"{destination.name}.png", optimize=True)


def process_assets() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for filename in BACKGROUNDS:
        with Image.open(SOURCE / filename) as image:
            image.convert("RGBA").save(OUTPUT / filename, optimize=True)

    for filename in ("Plataformas Nivel 7.png", "Plataformas Nivel 8.png", "Plataformas Nivel 9.png", "Villano NEXUS.png"):
        with Image.open(SOURCE / filename) as image:
            alpha_crop(image, 4).save(OUTPUT / filename, optimize=True)

    split_sheet("Animaciones NEXUS.png", 5, 2, ANIMATION_NAMES, OUTPUT / "nexus_frames")
    split_sheet("Peligros NEXUS.png", 4, 2, HAZARD_NAMES, OUTPUT / "nexus_hazards")
    split_sheet("Objetos Nivel Final.png", 3, 2, OBJECT_NAMES, OUTPUT / "final_objects")

    monster_sheets = {
        "Hoja de sprites del monstruo basurero.png": OUTPUT / "trash_monster_frames",
        "Hoja de sprites del monstruo PC retro.png": OUTPUT / "retro_pc_monster_frames",
    }
    for filename, destination in monster_sheets.items():
        with Image.open(LEVEL_ONE_SOURCE / filename) as image:
            image.load()
            if image.mode != "RGBA" or image.getchannel("A").getextrema()[0] == 255:
                raise ValueError(f"Se esperaba alfa real en la hoja del monstruo: {filename}")
        split_sheet_from_path(LEVEL_ONE_SOURCE / filename, 7, 6, MONSTER_ANIMATION_NAMES, destination)

    report = OUTPUT / "asset_dimensions.csv"
    rows = inspect_assets()
    for filename in monster_sheets:
        with Image.open(LEVEL_ONE_SOURCE / filename) as image:
            image.load()
            alpha_extrema = image.getchannel("A").getextrema()
            rows.append({
                "file": f"nivel uno/{filename}",
                "width": image.width,
                "height": image.height,
                "mode": image.mode,
                "alpha": "yes" if alpha_extrema[0] < 255 else "no",
                "alpha_min": alpha_extrema[0],
                "alpha_max": alpha_extrema[1],
            })
    with report.open("w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=["file", "width", "height", "mode", "alpha", "alpha_min", "alpha_max"])
        writer.writeheader()
        writer.writerows(rows)


def split_sheet_from_path(source_path: Path, columns: int, rows: int, names: list[str], destination: Path) -> None:
    with Image.open(source_path) as source:
        sheet = source.convert("RGBA")
        normalized = Image.new("RGBA", (columns * 256, rows * 256), (0, 0, 0, 0))
        cell_width = sheet.width / columns
        cell_height = sheet.height / rows
        destination.mkdir(parents=True, exist_ok=True)
        for index, name in enumerate(names):
            row, column = divmod(index, columns)
            cell_image = sheet.crop((
                round(column * cell_width),
                round(row * cell_height),
                round((column + 1) * cell_width),
                round((row + 1) * cell_height),
            ))
            alpha_crop(cell_image, 1).save(destination / f"{name}.png", optimize=True)
            paste_fit(cell_image, normalized, (column * 256, row * 256, (column + 1) * 256, (row + 1) * 256))
        normalized.save(OUTPUT / f"{destination.name}.png", optimize=True)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--inspect", action="store_true", help="print dimensions and alpha metadata")
    args = parser.parse_args()
    rows = inspect_assets()
    for row in rows:
        print(
            f"{row['file']}: {row['width']}x{row['height']} px, "
            f"mode={row['mode']}, alpha={row['alpha']} ({row['alpha_min']}..{row['alpha_max']})"
        )
    if not args.inspect:
        process_assets()
        print(f"Processed sprites and report written under {OUTPUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
