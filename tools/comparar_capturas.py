#!/usr/bin/env python3
"""Compara las capturas de tests/visual con las aprobadas y arma un informe para verlas.

    python tools/run_qa.py --group visual --visual        hace las capturas
    python tools/comparar_capturas.py                     las compara; falla si alguna cambió
    python tools/comparar_capturas.py --carpeta DIR       usa las descargadas de GitHub
    python tools/comparar_capturas.py --aprobar           acepta todas las actuales
    python tools/comparar_capturas.py --aprobar mapa zona_1   solo las que empiezan así

Las aprobadas viven en tests/visual/aprobadas/ y deben salir de GitHub Actions: cada equipo dibuja
las letras un poco distinto. Necesita Pillow (pip install pillow).
"""
import argparse
import html
import shutil
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
APPROVED = ROOT / "tests" / "visual" / "aprobadas"
REPORT = ROOT / "build" / "qa" / "visual"
WIDTH = 480
# Diferencia de color (0 a 255) que se nota, y parte de la imagen que puede cambiar.
VISIBLE_CHANGE = 32
MAX_CHANGED = 0.002


def latest_captures():
    folders = [path.parent for path in (ROOT / "build" / "qa").glob("run-*/visual/**/test_screenshots/*.png")]
    return max(set(folders), key=lambda folder: folder.stat().st_mtime, default=None)


def reduce(path):
    with Image.open(path) as image:
        image = image.convert("RGB")
        width = min(WIDTH, image.width)
        return image.resize((width, round(image.height * width / image.width)), Image.LANCZOS)


def compare(current, approved):
    """Devuelve la parte de la imagen que cambió y dónde. Un borde de letra movido no cuenta."""
    if current.size != approved.size:
        return 1.0, current
    blur = ImageFilter.GaussianBlur(1)
    difference = ImageChops.difference(current.filter(blur), approved.filter(blur)).convert("L")
    mask = difference.point(lambda value: 255 if value > VISIBLE_CHANGE else 0)
    marked = Image.blend(current, Image.new("RGB", current.size, "white"), 0.6)
    marked.paste(Image.new("RGB", current.size, "red"), mask=mask.filter(ImageFilter.MaxFilter(3)))
    return mask.histogram()[255] / (current.width * current.height), marked


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description="Compara las capturas con las aprobadas.")
    parser.add_argument("--carpeta", type=Path, help="carpeta con los PNG; por defecto, la última ejecución")
    parser.add_argument("--aprobar", nargs="*", metavar="NOMBRE", help="acepta las actuales")
    args = parser.parse_args()
    folder = args.carpeta or latest_captures()
    captures = sorted(folder.rglob("*.png")) if folder and folder.exists() else []
    if not captures:
        sys.exit("No hay capturas. Ejecuta antes: python tools/run_qa.py --group visual --visual")

    if args.aprobar is not None:
        chosen = [path for path in captures if not args.aprobar or path.stem.startswith(tuple(args.aprobar))]
        for path in chosen:
            reduce(path).save(APPROVED / f"{path.stem}.webp", quality=85, method=6)
        print(f"{len(chosen)} capturas aprobadas en {APPROVED}")
        return

    shutil.rmtree(REPORT, ignore_errors=True)
    REPORT.mkdir(parents=True)
    changed, new, same = [], [], []
    for path in captures:
        name, current = path.stem, reduce(path)
        current.save(REPORT / f"{name}.webp", quality=85)
        approved = APPROVED / f"{name}.webp"
        if not approved.exists():
            new.append((name, 0.0))
            continue
        with Image.open(approved) as image:
            share, marked = compare(current, image.convert("RGB"))
        shutil.copy(approved, REPORT / f"{name}.aprobada.webp")
        marked.save(REPORT / f"{name}.cambio.webp", quality=80)
        (changed if share > MAX_CHANGED else same).append((name, share))
    names = {path.stem for path in captures}
    missing = sorted(path.stem for path in APPROVED.glob("*.webp") if path.stem not in names)
    write_report(changed, new, same)
    for name, share in changed:
        print(f"  FALLA {name}: cambió {share:.1%} de la imagen")
    for name in missing:
        print(f"  FALLA {name}: está aprobada y ya no se captura")
    print(f"Iguales: {len(same)} · cambiadas: {len(changed)} · sin aprobar: {len(new)} · faltan: {len(missing)}")
    print(f"Informe: {REPORT / 'informe.html'}")
    sys.exit(1 if changed or missing else 0)


def write_report(changed, new, same):
    sections = []
    for title, items, suffixes in (("Cambiaron (aprobada, actual, diferencia)", changed, (".aprobada", "", ".cambio")),
                                   ("Sin aprobar", new, ("",)), ("Iguales", same, ("",))):
        figures = "".join(
            f"<figure><figcaption>{html.escape(name)}</figcaption>"
            + "".join(f'<img loading="lazy" src="{name}{suffix}.webp" alt="">' for suffix in suffixes) + "</figure>"
            for name, _ in sorted(items, key=lambda item: -item[1]))
        sections.append(f"<h2>{title}: {len(items)}</h2><div>{figures}</div>")
    (REPORT / "informe.html").write_text(
        '<!doctype html><html lang="es"><meta charset="utf-8"><title>Capturas</title><style>'
        "body{font:16px system-ui;margin:24px;background:#f4efe4;color:#3b2a1a}div{display:flex;flex-wrap:wrap;gap:16px}"
        "figure{margin:0;padding:8px;background:#fff;border-radius:8px}img{height:340px;margin-right:6px}"
        "figcaption{margin-bottom:6px}</style>" + "".join(sections) + "</html>", encoding="utf-8")


if __name__ == "__main__":
    main()
