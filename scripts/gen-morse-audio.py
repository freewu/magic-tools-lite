#!/usr/bin/env python3
"""生成摩斯码播放用的点（dot）与划（dash）音（纯标准库）。

用法：python3 scripts/gen-morse-audio.py
产物：
  static/audio/morse-dot.wav  点：1 个单位时长（60ms）
  static/audio/morse-dah.wav  划：3 个单位时长

按 20 WPM 的国际标准，1 个单位 = 1200 / 20 = 60ms，所以点 60ms、划 180ms。
音高 620Hz，前后各 5ms 淡入淡出，避免爆音；单声道 16bit PCM、22050Hz。
"""

import math
import struct
import wave
from pathlib import Path

RATE = 22050
OUT_DIR = Path(__file__).resolve().parent.parent / "static" / "audio"

FREQ = 620.0
DOT_MS = 60
DAH_MS = DOT_MS * 3
FADE_MS = 5
VOLUME = 0.55


def tone(duration_ms: int) -> list[float]:
    """生成一段带淡入淡出的正弦音。"""
    total = int(RATE * duration_ms / 1000)
    fade = max(1, int(RATE * FADE_MS / 1000))
    samples: list[float] = []
    for i in range(total):
        value = math.sin(2 * math.pi * FREQ * i / RATE)
        # 线性淡入淡出
        if i < fade:
            value *= i / fade
        elif i > total - fade:
            value *= (total - i) / fade
        samples.append(value * VOLUME)
    return samples


def write_wav(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    frames = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples)
    with wave.open(str(path), "wb") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(RATE)
        handle.writeframes(frames)


def main() -> None:
    write_wav(OUT_DIR / "morse-dot.wav", tone(DOT_MS))
    write_wav(OUT_DIR / "morse-dah.wav", tone(DAH_MS))
    print(f"生成完成：morse-dot.wav（{DOT_MS}ms）、morse-dah.wav（{DAH_MS}ms），{FREQ}Hz")


if __name__ == "__main__":
    main()
