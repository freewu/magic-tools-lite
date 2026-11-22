#!/usr/bin/env python3
"""生成抽奖转盘的音效（纯标准库，无需第三方依赖）。

用法：python3 scripts/gen-wheel-audio.py
产物：
  static/audio/tick.wav  转盘转动时每经过一个扇区的「哒」声（约 30ms）
  static/audio/win.wav   中奖提示音（上行三音琶音，约 520ms）

参数集中在下面的常量里，想更长/更高/更慢直接改常量后重跑即可。
两个文件都是单声道 16bit PCM、22050Hz，安卓 / iOS / HarmonyOS 都能直接播。
"""

import math
import struct
import wave
from pathlib import Path

RATE = 22050  # 采样率
OUT_DIR = Path(__file__).resolve().parent.parent / "static" / "audio"

# 转盘 tick：短促、明亮、快速衰减
TICK_FREQ = 2400.0
TICK_MS = 30
# 中奖音：上行琶音（C5 E5 G5 C6），每音时长与整体音量
WIN_NOTES = [523.25, 659.25, 783.99, 1046.50]
WIN_NOTE_MS = 130
WIN_VOLUME = 0.5


def envelope(i: int, total: int, attack: float = 0.01, release: float = 0.9) -> float:
    """线性起音 + 指数式衰减包络，避免爆音（点击声）。"""
    pos = i / max(1, total - 1)
    a = min(1.0, pos / attack) if attack > 0 else 1.0
    r = math.exp(-pos / release) if release > 0 else 1.0
    return a * r


def write_wav(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    frames = b"".join(
        struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples
    )
    with wave.open(str(path), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(frames)
    print(f"{path.relative_to(OUT_DIR.parent.parent)}  {len(samples) / RATE * 1000:.0f}ms  {len(frames) + 44} bytes")


def make_tick() -> list[float]:
    total = int(RATE * TICK_MS / 1000)
    out = []
    for i in range(total):
        t = i / RATE
        # 基频 + 一点二倍泛音，听起来更像塑料拨片
        s = math.sin(2 * math.pi * TICK_FREQ * t) * 0.8
        s += math.sin(2 * math.pi * TICK_FREQ * 2 * t) * 0.2
        out.append(s * envelope(i, total, attack=0.002, release=0.18) * 0.55)
    return out


def make_win() -> list[float]:
    per = int(RATE * WIN_NOTE_MS / 1000)
    out = []
    for n, freq in enumerate(WIN_NOTES):
        last = n == len(WIN_NOTES) - 1
        # 最后一个音拖长一点，收得完整
        total = per * 3 if last else per
        for i in range(total):
            t = i / RATE
            s = math.sin(2 * math.pi * freq * t) * 0.7
            s += math.sin(2 * math.pi * freq * 2 * t) * 0.2
            s += math.sin(2 * math.pi * freq * 3 * t) * 0.1
            out.append(s * envelope(i, total, attack=0.01, release=0.55 if last else 0.3) * WIN_VOLUME)
    return out


if __name__ == "__main__":
    write_wav(OUT_DIR / "tick.wav", make_tick())
    write_wav(OUT_DIR / "win.wav", make_win())
