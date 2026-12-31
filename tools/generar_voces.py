"""Genera con ElevenLabs las voces de los diálogos en assets/audio/dialogues/.

Lee los textos de data/dialogos/*.tres y la clave ELEVENLABS_API_KEY de .env. Necesita ffmpeg.
Las líneas que ya tienen audio se omiten, para no gastar créditos.

    python tools/generar_voces.py --simular              muestra qué generaría, sin gastar
    python tools/generar_voces.py intro_juego            solo esa escena
    python tools/generar_voces.py n2_inicio_02_mateo --rehacer
    python tools/generar_voces.py                        todas las que falten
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
DIALOGUES = ROOT / "data" / "dialogos"
OUTPUT = ROOT / "assets" / "audio" / "dialogues"
VOICES = {"sofia": "IGmG6mZrUhcmIvTWKzOt", "mateo": "FEfe5XY3TEf192kvoMQ2"}
MODEL = "eleven_flash_v2_5"
SETTINGS = {"stability": 0.45, "similarity_boost": 0.8}
PARALLEL = 2


def read_lines():
    """Devuelve (nombre de archivo, personaje, texto) de cada línea, en orden."""
    result = []
    for path in sorted(DIALOGUES.glob("*.tres")):
        content = path.read_text(encoding="utf-8")
        if 'script_class="DialogueSequence"' not in content:
            continue
        speakers = {ref: name for name, ref in re.findall(
            r'path="res://data/dialogos/(\w+)\.tres" id="(\w+)"', content)}
        blocks = dict(re.findall(
            r'\[sub_resource type="Resource" id="(\w+)"\]\n(.*?)(?=\n\[(?:sub_)?resource)',
            content.replace("\r\n", "\n"), re.S))
        order = re.findall(r'SubResource\("(\w+)"\)', content.split("\nlines = ")[1])
        for number, block_id in enumerate(order, 1):
            block = blocks[block_id]
            speaker = speakers[re.search(r'speaker = ExtResource\("(\w+)"\)', block)[1]]
            text = re.search(r'^text = "((?:[^"\\]|\\.)*)"', block, re.M)[1]
            text = re.sub(r"\[/?\w+\]", "", text.replace('\\"', '"').replace("\\n", " "))
            result.append((f"{path.stem}_{number:02d}_{speaker}", speaker, text))
    return result


def read_key():
    match = re.search(r"^ELEVENLABS_API_KEY\s*=\s*[\"']?([^\"'\s]+)",
                      (ROOT / ".env").read_text(encoding="utf-8"), re.M)
    if match is None:
        sys.exit("Falta ELEVENLABS_API_KEY en .env")
    return match[1]


def generate(line, key):
    name, speaker, text = line
    body = {"text": text, "model_id": MODEL, "language_code": "es", "voice_settings": SETTINGS}
    request = urllib.request.Request(
        f"https://api.elevenlabs.io/v1/text-to-speech/{VOICES[speaker]}?output_format=mp3_44100_128",
        data=json.dumps(body).encode(),
        headers={"xi-api-key": key, "Content-Type": "application/json"})
    target = OUTPUT / f"{name}.ogg"
    partial = OUTPUT / f"{name}.part"
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            audio = response.read()
        # Mismo volumen en todas las líneas; mono para que pesen poco.
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", "pipe:0",
                        "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "44100", "-ac", "1",
                        "-c:a", "libvorbis", "-q:a", "3", "-f", "ogg", str(partial)],
                       input=audio, check=True)
        partial.replace(target)
    except urllib.error.HTTPError as error:
        return f"ERROR {name}: HTTP {error.code} {error.read().decode(errors='replace')[:300]}"
    except (OSError, subprocess.CalledProcessError) as error:
        return f"ERROR {name}: {error}"
    finally:
        partial.unlink(missing_ok=True)
    return f"ok    {name} ({target.stat().st_size / 1024:.0f} KB)"


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description="Genera las voces de los diálogos.")
    parser.add_argument("filtros", nargs="*", help="escena o archivo; vacío, todas")
    parser.add_argument("--rehacer", action="store_true", help="reemplaza las que ya existen")
    parser.add_argument("--simular", action="store_true", help="no genera ni gasta créditos")
    args = parser.parse_args()
    if args.rehacer and not args.filtros:
        parser.error("--rehacer necesita indicar qué escenas o archivos")

    lines = [line for line in read_lines()
             if not args.filtros or any(line[0] == f or line[0].startswith(f + "_") for f in args.filtros)]
    if not lines:
        sys.exit("Ninguna línea coincide.")
    if not args.rehacer:
        lines = [line for line in lines
                 if not any((OUTPUT / f"{line[0]}.{ext}").exists() for ext in ("ogg", "mp3", "wav"))]
    print(f"{len(lines)} líneas, {sum(len(line[2]) for line in lines)} caracteres")
    if args.simular:
        for name, _, text in lines:
            print(f"  {name}: {text}")
        return
    key = read_key()
    with ThreadPoolExecutor(PARALLEL) as pool:
        results = list(pool.map(lambda line: generate(line, key), lines))
    record_texts({item[0]: item[2] for item, result in zip(lines, results) if result.startswith("ok")})
    print("\n".join(results))
    sys.exit(any(result.startswith("ERROR") for result in results))


if __name__ == "__main__":
    main()
