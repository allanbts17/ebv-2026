"""Genera con ElevenLabs las narraciones de consignas de trivia en assets/audio/trivias/.

Lee el campo `prompt` de data/expedicion/nivel_*/n*.tres y la clave ELEVENLABS_API_KEY de .env.
Necesita ffmpeg. Las consignas que ya tienen audio se omiten, para no gastar créditos.

Reparto de voces:
- Niveles impares (1, 3, 5): Emma Trivia
- Niveles pares (2, 4): Lucca Trivia

    python tools/generar_trivias.py --simular           muestra qué generaría, sin gastar
    python tools/generar_trivias.py n1                  solo el nivel 1
    python tools/generar_trivias.py n1_p1_e1 --rehacer  regenera un reto puntual
    python tools/generar_trivias.py                     todas las que falten
"""
import argparse
import json
import re
import subprocess
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from textos_narrados import record_texts

ROOT = Path(__file__).resolve().parent.parent
EXPEDITION = ROOT / "data" / "expedicion"
OUTPUT = ROOT / "assets" / "audio" / "trivias"
VOICES = {
    "emma_trivia": "RDIb7S7YbhX3wFarytqj",
    "lucca_trivia": "Dk4apaDaRm1cFsz00m7u",
}
MODEL = "eleven_flash_v2_5"
SETTINGS = {"stability": 0.55, "similarity_boost": 0.8}
PARALLEL = 3


def speaker_for_level(level_num: int) -> str:
    return "emma_trivia" if level_num % 2 == 1 else "lucca_trivia"


def read_prompts():
    """Devuelve (id de audio, voz, texto) de cada consigna única, en orden."""
    grouped = {}
    for path in sorted(EXPEDITION.glob("nivel_*/n*.tres")):
        content = path.read_text(encoding="utf-8")
        match = re.search(r'^prompt\s*=\s*"((?:[^"\\]|\\.)*)"', content, re.M)
        if not match:
            continue
        text = match[1].replace('\\"', '"').replace("\\n", " ").strip()
        if not text:
            continue
        level_match = re.match(r"n(\d+)_", path.stem)
        if not level_match:
            continue
        level_num = int(level_match[1])
        base_id = re.sub(r"_(facil|reto)$", "", path.stem)
        grouped.setdefault(base_id, []).append((path.stem, level_num, text))

    result = []
    for base_id, entries in grouped.items():
        unique_texts = {text for _, _, text in entries}
        if len(unique_texts) == 1:
            _, level_num, text = entries[0]
            result.append((base_id, speaker_for_level(level_num), text))
        else:
            for stem, level_num, text in entries:
                result.append((stem, speaker_for_level(level_num), text))
    return result


def read_key():
    match = re.search(
        r"^ELEVENLABS_API_KEY\s*=\s*[\"']?([^\"'\s]+)",
        (ROOT / ".env").read_text(encoding="utf-8"),
        re.M,
    )
    if match is None:
        sys.exit("Falta ELEVENLABS_API_KEY en .env")
    return match[1]


def generate(item, key):
    name, speaker, text = item
    body = {
        "text": text,
        "model_id": MODEL,
        "language_code": "es",
        "voice_settings": SETTINGS,
    }
    request = urllib.request.Request(
        f"https://api.elevenlabs.io/v1/text-to-speech/{VOICES[speaker]}?output_format=mp3_44100_128",
        data=json.dumps(body).encode("utf-8"),
        headers={"xi-api-key": key, "Content-Type": "application/json"},
    )
    OUTPUT.mkdir(parents=True, exist_ok=True)
    target = OUTPUT / f"{name}.ogg"
    partial = OUTPUT / f"{name}.part"
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            audio = response.read()
        # Mismo volumen en todas las consignas; mono para que pesen poco.
        subprocess.run(
            [
                "ffmpeg", "-v", "error", "-y", "-i", "pipe:0",
                "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "32000", "-ac", "1",
                "-c:a", "libvorbis", "-q:a", "1", "-f", "ogg", str(partial),
            ],
            input=audio,
            check=True,
        )
        partial.replace(target)
    except urllib.error.HTTPError as error:
        return f"ERROR {name}: HTTP {error.code} {error.read().decode(errors='replace')[:300]}"
    except (OSError, subprocess.CalledProcessError) as error:
        return f"ERROR {name}: {error}"
    finally:
        partial.unlink(missing_ok=True)
    return f"ok    {name} [{speaker}] ({target.stat().st_size / 1024:.0f} KB)"


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description="Genera las narraciones de consignas de trivia.")
    parser.add_argument("filtros", nargs="*", help="nivel o reto (ej. n1, n1_p1_e1); vacío, todas")
    parser.add_argument("--rehacer", action="store_true", help="reemplaza las que ya existen")
    parser.add_argument("--simular", action="store_true", help="no genera ni gasta créditos")
    args = parser.parse_args()
    if args.rehacer and not args.filtros:
        parser.error("--rehacer necesita indicar qué niveles o retos")

    items = [
        item for item in read_prompts()
        if not args.filtros or any(item[0] == f or item[0].startswith(f + "_") for f in args.filtros)
    ]
    if not items:
        sys.exit("Ninguna consigna coincide.")
    if not args.rehacer:
        items = [
            item for item in items
            if not any((OUTPUT / f"{item[0]}.{ext}").exists() for ext in ("ogg", "mp3", "wav"))
        ]
    print(f"{len(items)} consignas, {sum(len(item[2]) for item in items)} caracteres")
    if args.simular:
        for name, speaker, text in items:
            print(f"  {name} [{speaker}]: {text}")
        return
    key = read_key()
    with ThreadPoolExecutor(PARALLEL) as pool:
        results = list(pool.map(lambda item: generate(item, key), items))
    record_texts({item[0]: item[2] for item, result in zip(items, results) if result.startswith("ok")})
    print("\n".join(results))
    sys.exit(any(result.startswith("ERROR") for result in results))


if __name__ == "__main__":
    main()
