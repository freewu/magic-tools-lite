#!/usr/bin/env python3
"""生成应用商店「置顶」图钉图标（灰色 / 主题蓝各一张 PNG）。

用法：python3 scripts/gen-pin-icons.py
产物：static/pin-gray.png（未置顶）、static/pin-blue.png（已置顶）

图形为纯矢量拼合（圆头 + 法兰 + 针尖），8 倍超采样后缩小以抗锯齿；
修改颜色或尺寸后重跑本脚本即可，无需依赖设计稿。
"""

from PIL import Image, ImageDraw
from pathlib import Path

SIZE = 96  # 输出尺寸（像素，页面按 30rpx 显示）
SS = 8  # 超采样倍数
ROOT = Path(__file__).resolve().parent.parent

COLORS = {
    'pin-gray.png': '#C4C8D0',
    'pin-blue.png': '#007AFF',
}


def hex_to_rgba(value: str) -> tuple:
    value = value.lstrip('#')
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def draw_pin(color: str) -> Image.Image:
    """竖直图钉：圆头（顶部）+ 法兰托盘（中间宽条）+ 针尖（下方渐细）。"""
    s = SIZE * SS
    img = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    fill = hex_to_rgba(color)

    def px(v: float) -> float:
        return v * s

    # 圆头
    d.ellipse([px(0.26), px(0.06), px(0.74), px(0.54)], fill=fill)
    # 法兰（宽托盘，圆角）
    d.rounded_rectangle([px(0.20), px(0.50), px(0.80), px(0.64)], radius=px(0.06), fill=fill)
    # 针尖（梯形，保持小尺寸下仍可见）
    d.polygon(
        [(px(0.44), px(0.60)), (px(0.56), px(0.60)), (px(0.52), px(0.93)), (px(0.48), px(0.93))],
        fill=fill,
    )

    return img.resize((SIZE, SIZE), Image.LANCZOS)


for name, color in COLORS.items():
    out = ROOT / 'static' / name
    draw_pin(color).save(out, 'PNG', optimize=True)
    print(f'生成 {out.relative_to(ROOT)}  {SIZE}x{SIZE}  {color}')
