#!/usr/bin/env python3
"""生成应用商店「置顶」图钉图标（灰色 / 主题蓝各一张 PNG）。

用法：python3 scripts/gen-pin-icons.py
产物：static/pin-gray.png（未置顶）、static/pin-blue.png（已置顶）

造型：斜置 38° 的图钉（圆头在右上、针尖指向左下，与 📌 emoji 观感一致），
纯矢量拼合 + 8 倍超采样抗锯齿，最后按可见区域重新居中。
修改颜色 / 角度 / 尺寸后重跑本脚本即可，无需依赖设计稿。
"""

from PIL import Image, ImageDraw
from pathlib import Path

SIZE = 96  # 输出尺寸（像素，页面按 30rpx 显示）
SS = 8  # 超采样倍数
ANGLE = -38  # 旋转角度（负值为顺时针：圆头朝右上）
SCALE = 0.95  # 图形相对画布的比例（留白 ~10%，且不会被旋转裁切）
ROOT = Path(__file__).resolve().parent.parent

COLORS = {
    'pin-gray.png': '#C4C8D0',
    'pin-blue.png': '#007AFF',
}


def hex_to_rgba(value: str) -> tuple:
    value = value.lstrip('#')
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def draw_pin(color: str) -> Image.Image:
    """竖直图钉：圆头 + 颈圈 + 渐细针尖，绘制后整体旋转并居中。"""
    s = SIZE * SS
    img = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    fill = hex_to_rgba(color)

    # 以画布中心为基准缩放，保证旋转后不被裁切
    def px(v: float) -> float:
        return (0.5 + (v - 0.5) * SCALE) * s

    # 圆头
    d.ellipse([px(0.28), px(0.06), px(0.72), px(0.50)], fill=fill)
    # 颈圈（比圆头略宽的一小圈）
    d.rounded_rectangle([px(0.32), px(0.44), px(0.68), px(0.54)], radius=0.04 * SCALE * s, fill=fill)
    # 针尖（渐细）
    d.polygon(
        [(px(0.46), px(0.52)), (px(0.54), px(0.52)), (px(0.515), px(0.95)), (px(0.485), px(0.95))],
        fill=fill,
    )

    rotated = img.rotate(ANGLE, resample=Image.BICUBIC, fillcolor=(0, 0, 0, 0))
    small = rotated.resize((SIZE, SIZE), Image.LANCZOS)

    # 按可见区域重新居中（旋转会让图形重心偏移）
    box = small.split()[3].getbbox()
    if box is None:
        return small
    cropped = small.crop(box)
    out = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    out.paste(cropped, ((SIZE - cropped.width) // 2, (SIZE - cropped.height) // 2))
    return out


for name, color in COLORS.items():
    out = ROOT / 'static' / name
    draw_pin(color).save(out, 'PNG', optimize=True)
    print(f'生成 {out.relative_to(ROOT)}  {SIZE}x{SIZE}  {color}')
