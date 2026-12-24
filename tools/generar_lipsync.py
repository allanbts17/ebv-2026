#!/usr/bin/env python3
"""Genera timelines de visemas tipo caricatura para los audios de diálogo en español.

Lee los textos de `data/dialogos/*.tres` y los `.ogg` de `assets/audio/dialogues/`,
alinea los fonemas del español con la envolvente de voz real de cada clip usando ffmpeg
y guarda `assets/audio/dialogues/lipsync.json`.

Frames en `bocas.svg`:
  0 = M / B / P / cerrada (silencio o pausa)
  1 = L / T / D / N / S / R (consonante entreabierta)
  2 = A media
  3 = A grande (vocal abierta con alta energía / exclamación)
  4 = O (redondeada grande)
  5 = U / W (pequeña redondeada)
  6 = E / I (sonrisa ancha con dientes)
  7 = F / V (dientes superiores sobre labio inferior)
"""
from __future__ import annotations

import json
import math
import re
import struct
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DIALOGUES_DIR = ROOT / "data" / "dialogos"
AUDIO_DIR = ROOT / "assets" / "audio" / "dialogues"
OUTPUT_PATH = AUDIO_DIR / "lipsync.json"

SAMPLE_RATE = 16000
FRAME_MS = 20
FRAME_SAMPLES = SAMPLE_RATE * FRAME_MS // 1000
MIN_HOLD_FRAMES = 3  # 60 ms mínimo por visema para evitar parpadeo frenético

# Mapeo de letras españolas a (visema, peso de duración)
VOWEL_MAP = {
    "a": (2, 2.6),
    "á": (2, 3.0),
    "o": (4, 2.7),
    "ó": (4, 3.1),
    "u": (5, 2.5),
    "ú": (5, 2.9),
    "ü": (5, 2.3),
    "e": (6, 2.4),
    "é": (6, 2.8),
    "i": (6, 2.3),
    "í": (6, 2.7),
}

CONSONANT_MAP = {
    "m": (0, 1.0),
    "b": (0, 0.9),
    "p": (0, 0.9),
    "f": (7, 1.2),
    "v": (7, 1.1),
    "w": (5, 1.4),
}


def decode_ogg_rms(ogg_path: Path) -> list[float]:
    cmd = [
        "ffmpeg",
        "-v",
        "error",
        "-i",
        str(ogg_path),
        "-ac",
        "1",
        "-ar",
        str(SAMPLE_RATE),
        "-f",
        "s16le",
        "-",
    ]
    pcm = subprocess.check_output(cmd)
    total_samples = len(pcm) // 2
    samples = struct.unpack(f"<{total_samples}h", pcm[: total_samples * 2])
    rms_frames: list[float] = []
    for start in range(0, total_samples, FRAME_SAMPLES):
        chunk = samples[start : start + FRAME_SAMPLES]
        if not chunk:
            break
        mean_sq = sum(s * s for s in chunk) / len(chunk)
        rms_frames.append(math.sqrt(mean_sq) / 32768.0)
    return rms_frames


def text_to_viseme_tokens(text: str) -> list[tuple[int, float]]:
    clean = re.sub(r"\[/?[a-zA-Z0-9_=]+\]", "", text).lower()
    tokens: list[tuple[int, float]] = []
    i = 0
    n = len(clean)
    while i < n:
        ch = clean[i]
        # Dígrafos españoles con u muda (que, qui, gue, gui)
        if ch in ("q", "g") and i + 2 < n and clean[i + 1] == "u" and clean[i + 2] in ("e", "é", "i", "í"):
            tokens.append((1, 0.8))
            i += 2
            continue
        if ch == "h":
            i += 1
            continue
        if ch == "c" and i + 1 < n and clean[i + 1] == "h":
            tokens.append((1, 1.0))
            i += 2
            continue
        if ch == "l" and i + 1 < n and clean[i + 1] == "l":
            tokens.append((1, 0.9))
            i += 2
            continue
        if ch == "y":
            prev_is_space = i == 0 or not clean[i - 1].isalpha()
            next_is_space = i + 1 >= n or not clean[i + 1].isalpha()
            if prev_is_space and next_is_space:
                tokens.append((6, 2.2))  # conjunción "y" -> E/I
            else:
                tokens.append((1, 0.9))
            i += 1
            continue
        if ch in VOWEL_MAP:
            tokens.append(VOWEL_MAP[ch])
        elif ch in CONSONANT_MAP:
            tokens.append(CONSONANT_MAP[ch])
        elif ch.isalpha():
            tokens.append((1, 0.85))
        elif ch in (".", "!", "?", "…"):
            tokens.append((-1, 3.2))  # pausa de oración
        elif ch in (",", ";", ":"):
            tokens.append((-1, 1.6))  # pausa breve
        i += 1
    return tokens


def build_cues(text: str, rms_frames: list[float]) -> list[list]:
    if not rms_frames:
        return [[0.0, 0]]
    peak = max(rms_frames)
    if peak < 1e-4:
        return [[0.0, 0]]

    # Detectar frames con voz activa (umbral adaptativo al volumen del clip)
    silence_thr = max(0.012, peak * 0.075)
    loud_thr = peak * 0.48
    voiced = [r >= silence_thr for r in rms_frames]

    # Rellenar micro-silencios de 1-2 frames (< 40 ms) que son solo oclusiones consonánticas
    for idx in range(1, len(voiced) - 1):
        if not voiced[idx] and voiced[idx - 1] and voiced[idx + 1]:
            voiced[idx] = True

    active_indices = [idx for idx, is_v in enumerate(voiced) if is_v]
    if not active_indices:
        return [[0.0, 0]]

    # Filtrar tokens de fonemas (las pausas reales ya las marca `voiced == False`)
    phonemes = [(v, w) for v, w in text_to_viseme_tokens(text) if v >= 0]
    if not phonemes:
        phonemes = [(2, 1.0)]

    total_weight = sum(w for _, w in phonemes)
    cum_weights: list[float] = []
    acc = 0.0
    for _, w in phonemes:
        acc += w
        cum_weights.append(acc / total_weight)

    # Mapear cada frame con voz al visema correspondiente de la secuencia española
    raw_frames = [0] * len(rms_frames)
    n_active = len(active_indices)
    p_idx = 0
    for rank, f_idx in enumerate(active_indices):
        progress = (rank + 0.5) / n_active
        while p_idx + 1 < len(cum_weights) and cum_weights[p_idx] < progress:
            p_idx += 1
        viseme = phonemes[p_idx][0]
        # Si es vocal abierta 'A' y la energía del audio es fuerte -> boca grande (3)
        if viseme == 2 and rms_frames[f_idx] >= loud_thr:
            viseme = 3
        raw_frames[f_idx] = viseme

    # Suavizar micro-cambios menores a MIN_HOLD_FRAMES manteniendo siempre silencios (0)
    smoothed = list(raw_frames)
    i = 0
    while i < len(smoothed):
        j = i + 1
        while j < len(smoothed) and smoothed[j] == smoothed[i]:
            j += 1
        run_len = j - i
        if run_len < MIN_HOLD_FRAMES and smoothed[i] != 0:
            # Conservar vocales distintivas (O=4, U=5, E/I=6, A=3) si duran al menos 2 frames
            if not (run_len >= 2 and smoothed[i] in (3, 4, 5, 6)):
                replacement = smoothed[i - 1] if i > 0 else (smoothed[j] if j < len(smoothed) else 0)
                for k in range(i, j):
                    smoothed[k] = replacement
        i = j

    # Comprimir a pares [tiempo_en_seg, frame]
    cues: list[list] = []
    last_frame = -1
    for idx, frame in enumerate(smoothed):
        if frame != last_frame:
            cues.append([round(idx * FRAME_MS / 1000.0, 3), frame])
            last_frame = frame
    if cues and cues[-1][1] != 0:
        cues.append([round(len(smoothed) * FRAME_MS / 1000.0, 3), 0])
    return cues


def parse_dialogue_tres(path: Path) -> list[tuple[str, str]]:
    content = path.read_text(encoding="utf-8")
    seq_match = re.search(r'id\s*=\s*&"([^"]+)"', content)
    if not seq_match:
        return []
    seq_id = seq_match.group(1)

    ext_speakers: dict[str, str] = {}
    for ext_id, res_path in re.findall(r'\[ext_resource[^\]]*path="([^"]+)"[^\]]*id="([^"]+)"', content):
        pass
    for match in re.finditer(r'\[ext_resource\s+type="Resource"\s+path="res://data/dialogos/(mateo|sofia)\.tres"\s+id="([^"]+)"\]', content):
        ext_speakers[match.group(2)] = match.group(1)

    results: list[tuple[str, str]] = []
    blocks = re.split(r'\[sub_resource\s+type="Resource"\s+id="([^"]+)"\]', content)
    line_num = 0
    for idx in range(1, len(blocks), 2):
        block_body = blocks[idx + 1]
        sp_match = re.search(r'speaker\s*=\s*ExtResource\("([^"]+)"\)', block_body)
        txt_match = re.search(r'text\s*=\s*"((?:[^"\\]|\\.)*)"', block_body, re.S)
        if not sp_match or not txt_match:
            continue
        line_num += 1
        speaker = ext_speakers.get(sp_match.group(1), "")
        if not speaker:
            continue
        clip_key = f"{seq_id}_{line_num:02d}_{speaker}"
        text = txt_match.group(1).replace('\\"', '"').replace("\\n", " ")
        results.append((clip_key, text))
    return results


def main() -> None:
    clips: dict[str, list[list]] = {}
    for tres_path in sorted(DIALOGUES_DIR.glob("*.tres")):
        for clip_key, text in parse_dialogue_tres(tres_path):
            ogg_path = AUDIO_DIR / f"{clip_key}.ogg"
            if not ogg_path.exists():
                print(f"  [omitido] falta audio: {ogg_path.name}")
                continue
            rms = decode_ogg_rms(ogg_path)
            cues = build_cues(text, rms)
            clips[clip_key] = cues
            used_visemes = sorted({c[1] for c in cues})
            print(f"  ok  {clip_key}: {len(cues)} cues, visemas={used_visemes}")

    payload = {
        "version": 1,
        "format": "viseme_cues_v1",
        "clips": clips,
    }
    OUTPUT_PATH.write_text(json.dumps(payload, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"\nGuardado {OUTPUT_PATH.relative_to(ROOT)} ({len(clips)} clips, {OUTPUT_PATH.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
