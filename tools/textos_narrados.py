"""Anota qué texto dice cada voz grabada, en tests/content/textos_narrados.json.

Lo usan generar_trivias.py y generar_voces.py al grabar. `tests/content/content_files_test` lo compara con
los textos del juego y falla si un texto cambió y su voz no.
"""
import json
from pathlib import Path

PATH = Path(__file__).resolve().parent.parent / "tests" / "content" / "textos_narrados.json"


def record_texts(texts):
    """Guarda el texto de cada voz recién grabada (nombre del archivo sin extensión → texto)."""
    if not texts:
        return
    known = json.loads(PATH.read_text(encoding="utf-8")) if PATH.exists() else {}
    known.update(texts)
    PATH.write_text(json.dumps(dict(sorted(known.items())), ensure_ascii=False, indent="\t") + "\n",
                    encoding="utf-8", newline="\n")
