"""Build the Windows multi-resolution ICO from the supplied SWITCH-UP icon."""

from __future__ import annotations

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "branding" / "icono_switch_up.png"
OUTPUT = ROOT / "assets" / "branding" / "icono_switch_up.ico"
SIZES = [(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]


def main() -> None:
    with Image.open(SOURCE) as source:
        if source.width != source.height:
            raise ValueError(f"El icono debe ser cuadrado: {source.size}")
        rgba = source.convert("RGBA")
        if rgba.getchannel("A").getextrema()[0] == 255:
            raise ValueError("El PNG de entrada no contiene transparencia alfa.")
        rgba.save(OUTPUT, format="ICO", sizes=SIZES)

    with Image.open(OUTPUT) as generated:
        missing = set(SIZES) - set(generated.info.get("sizes", set()))
        if missing:
            raise ValueError(f"Faltan tamaños en el ICO generado: {sorted(missing)}")
    print(f"ICO creado: {OUTPUT.relative_to(ROOT).as_posix()} · {', '.join(f'{w}x{h}' for w, h in SIZES)}")


if __name__ == "__main__":
    main()
