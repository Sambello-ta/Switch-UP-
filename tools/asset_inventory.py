"""Create a reproducible inventory of the project's image and audio assets."""

from __future__ import annotations

import csv
import sys
import wave
from collections import Counter
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "docs" / "INVENTARIO_RECURSOS.csv"


def classify(path: Path) -> tuple[str, str, str]:
    name = path.name.lower()
    rel = path.relative_to(ROOT).as_posix().lower()
    if path.suffix.lower() == ".wav":
        return "Audio / efecto", "Compartido", "Generado localmente; efecto corto original"

    level = "Compartido"
    for key, value in (
        ("nivel uno/", "Nivel 1 / originales"),
        ("level_2/", "Nivel 2"),
        ("nivel3/", "Nivel 3"),
        ("nivel4/", "Nivel 4"),
        ("level_5/", "Nivel 5"),
        ("level_6/", "Nivel 6"),
        ("level_7_9/", "Niveles 7–9"),
    ):
        if key in rel:
            level = value
            break

    if any(word in name for word in ("laboratorio", "azotea", "campus", "complejo", "cafeteria", "fabrica", "plaza", "panorama")):
        kind = "Escenario / panorama"
    elif any(word in name for word in ("lobo", "ingeniera", "tecnico", "personaje")):
        kind = "Personaje"
    elif any(word in name for word in ("robot", "araña", "avispa", "dron", "monstruo", "enemigo", "guardian")):
        kind = "Enemigo"
    elif "escaler" in name or "ladder" in name:
        kind = "Escalera"
    elif any(word in name for word in ("icon", "branding", "logo")):
        kind = "Interfaz / identidad"
    elif any(word in name for word in ("component", "microchip", "bateria", "board", "servidor", "cable", "kit", "prop")):
        kind = "Objeto / interacción"
    elif any(word in name for word in ("hazard", "peligro", "electricidad", "chisp", "spike")):
        kind = "Peligro"
    else:
        kind = "Tileset / decoración"

    processed = "Procesado / recorte" if "processed" in rel or "frame" in name or "_r" in name else "Original / fuente"
    if "sheet" in name or "sprites" in name or "sprite" in name:
        animation = "Hoja de sprites; límites y secuencia requieren revisión visual"
    elif "frame" in name or "_r" in name:
        animation = "Fotograma o recorte individual"
    elif any(word in name for word in ("idle", "walk", "run", "attack", "damage", "destruction", "patrol", "correr", "reposo", "dano")):
        animation = "Fotograma nombrado por estado"
    else:
        animation = "Imagen estática"
    return kind, level, f"{processed}; {animation}"


def resource_details(path: Path) -> tuple[int, int, str, str, int | str, int | str]:
    if path.suffix.lower() == ".wav":
        with wave.open(str(path), "rb") as sound:
            duration_ms = round(sound.getnframes() * 1000 / sound.getframerate())
            return 0, 0, "WAV mono PCM", "No aplica", sound.getframerate(), duration_ms

    with Image.open(path) as image:
        width, height = image.size
        rgba = image.convert("RGBA")
        alpha = rgba.getchannel("A")
        alpha_min, _alpha_max = alpha.getextrema()
        transparency = "Alfa real" if alpha_min < 255 else "Sin transparencia alfa"
        if alpha_min == 255:
            corners = [rgba.getpixel(point)[:3] for point in ((0, 0), (width - 1, 0), (0, height - 1), (width - 1, height - 1))]
            if all(g > 235 and r < 15 and b < 15 for r, g, b in corners):
                transparency = "Alfa ausente; fondo verde en esquinas"
            elif all(r > 240 and g > 240 and b > 240 for r, g, b in corners):
                transparency = "Alfa ausente; fondo blanco en esquinas"
        return width, height, image.mode, transparency, "", ""


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    paths = sorted([
        *ROOT.glob("assets/**/*.png"),
        *ROOT.glob("assets/**/*.ico"),
        *ROOT.glob("assets/**/*.wav"),
        *ROOT.glob("nivel uno/**/*.png"),
    ])
    rows: list[dict[str, str | int]] = []
    for path in paths:
        width, height, mode, transparency, sample_rate, duration_ms = resource_details(path)
        kind, level, notes = classify(path)
        rows.append({
            "archivo": path.relative_to(ROOT).as_posix(),
            "ancho_px": width,
            "alto_px": height,
            "sample_rate_hz": sample_rate,
            "duracion_ms": duration_ms,
            "tipo": kind,
            "animacion_o_recorte": notes.split("; ", 1)[1],
            "transparencia": transparency,
            "uso_previsto": level,
            "procesamiento": notes.split("; ", 1)[0],
            "modo_imagen": mode,
        })

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with OUTPUT.open("w", newline="", encoding="utf-8-sig") as csv_file:
        writer = csv.DictWriter(csv_file, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)

    counts = Counter(str(row["tipo"]) for row in rows)
    alpha = Counter(str(row["transparencia"]) for row in rows if row["tipo"] != "Audio / efecto")
    print(f"Inventario: {len(rows)} recursos raster y audio -> {OUTPUT.relative_to(ROOT).as_posix()}")
    print("Tipos: " + ", ".join(f"{key}: {value}" for key, value in sorted(counts.items())))
    print("Transparencia: " + ", ".join(f"{key}: {value}" for key, value in sorted(alpha.items())))


if __name__ == "__main__":
    main()
