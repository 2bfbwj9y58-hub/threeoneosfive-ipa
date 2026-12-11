#!/usr/bin/env python3
"""TQD brand asset generator: app icon + launch logo (no external deps beyond Pillow)."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "ThreeOneOSFive", "Assets.xcassets")
FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf"
S = 1024

BG_TOP = (10, 12, 17)
BG_BOTTOM = (23, 27, 38)
AMBER_L = (255, 186, 102)
AMBER_R = (230, 117, 58)


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def diagonal_gradient(size, c0, c1):
    img = Image.new("RGB", (size, size), c0)
    px = img.load()
    for y in range(size):
        for x in range(0, size, 2):
            t = (x + y) / (2.0 * size - 2.0)
            col = lerp(c0, c1, t)
            px[x, y] = col
            if x + 1 < size:
                px[x + 1, y] = col
    return img


def icon():
    base = diagonal_gradient(S, BG_TOP, BG_BOTTOM).convert("RGBA")

    # warm glow behind the mark
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([S * 0.14, S * 0.28, S * 0.86, S * 1.02], fill=(230, 117, 58, 90))
    glow = glow.filter(ImageFilter.GaussianBlur(S * 0.11))
    base.alpha_composite(glow)

    # subtle inner hairline frame
    frame = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    fd = ImageDraw.Draw(frame)
    fd.rounded_rectangle([S * 0.045, S * 0.045, S * 0.955, S * 0.955],
                         radius=S * 0.20, outline=(255, 255, 255, 34), width=int(S * 0.006))
    base.alpha_composite(frame)

    # gradient text mask (drawn on its own canvas, then optically centred)
    font = ImageFont.truetype(FONT_BOLD, int(S * 0.42))
    text = "TQD"
    spacing = int(S * 0.030)
    canvas = Image.new("L", (S * 2, S), 0)
    cd = ImageDraw.Draw(canvas)
    widths = [cd.textlength(ch, font=font) for ch in text]
    cx = S * 0.5
    for ch, w in zip(text, widths):
        cd.text((cx, S * 0.5), ch, font=font, fill=255, anchor="lm")
        cx += w + spacing
    bbox = canvas.getbbox()
    tmp = Image.new("L", (S, S), 0)
    tmp.paste(canvas.crop(bbox), ((S - (bbox[2] - bbox[0])) // 2, (S - (bbox[3] - bbox[1])) // 2))

    grad = diagonal_gradient(S, AMBER_L, AMBER_R).convert("RGBA")
    mark = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    mark.paste(grad, (0, 0), tmp)

    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    shadow.paste((0, 0, 0, 150), (0, 0), tmp)
    shadow = shadow.filter(ImageFilter.GaussianBlur(S * 0.018))

    base.alpha_composite(shadow, (0, int(S * 0.012)))
    base.alpha_composite(mark)

    out = base.convert("RGB")
    out.save(os.path.join(ASSETS, "AppIcon.appiconset", "AppIcon-1024.png"), "PNG")
    print("icon ok", out.size)


def launch_logo():
    w, h = 900, 320
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    font = ImageFont.truetype(FONT_BOLD, 150)
    text = "TQD"
    spacing = 14
    widths = [d.textlength(c, font=font) for c in text]
    total = sum(widths) + spacing * (len(text) - 1)
    x = (w - total) / 2
    asc, desc = font.getmetrics()
    y = (h - (asc + desc)) / 2
    canvas = Image.new("L", (w * 2, h), 0)
    md = ImageDraw.Draw(canvas)
    cx = w * 0.5
    for c, cw in zip(text, widths):
        md.text((cx, h * 0.5), c, font=font, fill=255, anchor="lm")
        cx += cw + spacing
    bb = canvas.getbbox()
    mask = Image.new("L", (w, h), 0)
    mask.paste(canvas.crop(bb), ((w - (bb[2] - bb[0])) // 2, (h - (bb[3] - bb[1])) // 2))
    grad = diagonal_gradient(max(w, h), AMBER_L, AMBER_R).convert("RGBA").crop((0, 0, w, h))
    img.paste(grad, (0, 0), mask)

    iset = os.path.join(ASSETS, "LaunchLogo.imageset")
    os.makedirs(iset, exist_ok=True)
    for scale, name in ((1, "LaunchLogo.png"), (2, "LaunchLogo@2x.png"), (3, "LaunchLogo@3x.png")):
        img.resize((w // 3 * scale if scale else w, h // 3 * scale)).save(os.path.join(iset, name))
    import json
    json.dump({
        "images": [
            {"filename": "LaunchLogo.png", "idiom": "universal", "scale": "1x"},
            {"filename": "LaunchLogo@2x.png", "idiom": "universal", "scale": "2x"},
            {"filename": "LaunchLogo@3x.png", "idiom": "universal", "scale": "3x"},
        ],
        "info": {"author": "xcode", "version": 1},
    }, open(os.path.join(iset, "Contents.json"), "w"), indent=2)
    print("launch logo ok")


def launch_bg():
    cset = os.path.join(ASSETS, "LaunchBackground.colorset")
    os.makedirs(cset, exist_ok=True)
    import json
    json.dump({
        "colors": [{
            "color": {
                "color-space": "srgb",
                "components": {"alpha": "1.000", "blue": "0x11", "green": "0x0C", "red": "0x0A"},
            },
            "idiom": "universal",
        }],
        "info": {"author": "xcode", "version": 1},
    }, open(os.path.join(cset, "Contents.json"), "w"), indent=2)
    print("launch bg ok")


if __name__ == "__main__":
    icon()
    launch_logo()
    launch_bg()
