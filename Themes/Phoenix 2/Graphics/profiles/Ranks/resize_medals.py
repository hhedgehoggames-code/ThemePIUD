#!/usr/bin/env python3
"""
resize_medals.py - Redimensiona medallas (PNG con transparencia) en lote.

Requisitos:  pip install pillow

Ejemplos:
  # Todas las imagenes de una carpeta a lienzos cuadrados de 512x512
  python resize_medals.py medallas/ --size 512

  # Elegir carpeta de salida
  python resize_medals.py medallas/ -o salida/ --size 256

  # Escalar por factor (0.5 = mitad, 2 = doble), sin lienzo cuadrado
  python resize_medals.py medallas/ --scale 0.5

  # Que el lado mas largo mida 400 px, sin agregar margen transparente
  python resize_medals.py medallas/ --size 400 --no-pad

  # Incluir subcarpetas (ej. Rank_1/, Rank_2/...) conservando la estructura
  python resize_medals.py medallas/ --size 512 --recursive

  # Un solo archivo
  python resize_medals.py Rank_1_1.png --size 512

Los originales NO se tocan: todo se guarda en la carpeta de salida
(por defecto "<entrada>/resized").
"""

import argparse
import sys
from pathlib import Path

from PIL import Image

EXTS = {".png", ".webp", ".jpg", ".jpeg", ".bmp", ".tga"}


def resize_image(im, size=None, scale=None, pad=True):
    """Devuelve la imagen redimensionada (RGBA), conservando proporciones."""
    im = im.convert("RGBA")
    w, h = im.size

    if scale is not None:
        new_w = max(1, round(w * scale))
        new_h = max(1, round(h * scale))
        return im.resize((new_w, new_h), Image.LANCZOS)

    # Modo --size: el lado mas largo pasa a medir "size"
    ratio = size / max(w, h)
    new_w = max(1, round(w * ratio))
    new_h = max(1, round(h * ratio))
    resized = im.resize((new_w, new_h), Image.LANCZOS)

    if not pad:
        return resized

    # Lienzo cuadrado transparente, imagen centrada
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.paste(resized, ((size - new_w) // 2, (size - new_h) // 2))
    return canvas


def collect_files(src, recursive):
    if src.is_file():
        return [src]
    pattern = "**/*" if recursive else "*"
    return sorted(
        p for p in src.glob(pattern)
        if p.is_file() and p.suffix.lower() in EXTS
    )


def main():
    ap = argparse.ArgumentParser(
        description="Redimensiona medallas en lote conservando la transparencia."
    )
    ap.add_argument("input", help="Archivo o carpeta con las medallas")
    ap.add_argument("-o", "--output", help="Carpeta de salida (por defecto <entrada>/resized)")
    group = ap.add_mutually_exclusive_group()
    group.add_argument("--size", type=int, default=None,
                       help="Tamano objetivo en px del lado mas largo (por defecto 512)")
    group.add_argument("--scale", type=float, default=None,
                       help="Factor de escala (0.5 = mitad, 2 = doble)")
    ap.add_argument("--no-pad", action="store_true",
                    help="No crear lienzo cuadrado (solo usado con --size)")
    ap.add_argument("-r", "--recursive", action="store_true",
                    help="Incluir subcarpetas")
    args = ap.parse_args()

    src = Path(args.input)
    if not src.exists():
        sys.exit(f"No existe: {src}")

    if args.size is None and args.scale is None:
        args.size = 512
    if args.size is not None and args.size < 1:
        sys.exit("--size debe ser mayor que 0")
    if args.scale is not None and args.scale <= 0:
        sys.exit("--scale debe ser mayor que 0")

    base = src.parent if src.is_file() else src
    out_dir = Path(args.output) if args.output else base / "resized"

    files = collect_files(src, args.recursive)
    # Evita reprocesar la carpeta de salida si esta dentro de la entrada
    out_resolved = out_dir.resolve()
    files = [f for f in files if out_resolved not in f.resolve().parents]

    if not files:
        sys.exit("No encontre imagenes para procesar.")

    ok = 0
    for f in files:
        rel = f.relative_to(base) if f != src else Path(f.name)
        dest = (out_dir / rel).with_suffix(".png")
        dest.parent.mkdir(parents=True, exist_ok=True)
        try:
            with Image.open(f) as im:
                before = im.size
                result = resize_image(im, args.size, args.scale, pad=not args.no_pad)
            result.save(dest, "PNG", optimize=True)
            print(f"{rel}: {before[0]}x{before[1]} -> {result.size[0]}x{result.size[1]}")
            ok += 1
        except Exception as e:  # noqa: BLE001
            print(f"ERROR en {rel}: {e}")

    print(f"\nListo: {ok}/{len(files)} imagenes en {out_dir}")


if __name__ == "__main__":
    main()
