"""Builds the TAC//WRIST textures (docs/DESIGN_WATCH.md sections 3a and 3b).

The watch is docs/images/TAC_WRIST_WATCH.png, our own drawing (section 3a):
a round case with the screen cut out. It is downscaled to 512 x 512, like the
ACE3 altimeter's picture, and kept with its alpha.

The screen marks are drawn from docs/DESIGN_WATCH_MOCKUPS.html. The mockup
draws the screen in a -100..100 box, the screen circle's bounding square, and
every shape here uses those same numbers:

  ring    the band round the screen: r 93, stroke 13
  ticks   twelve 30-degree ticks from r 88: N, E, S, W out to 98 at 0.9, the
          rest out to 94 at 0.45; stroke 1.4; north at the top
  range   the Squad radar's two range rings: r 62 and 31, stroke 1
  track   the HALO arc's track: r 78, stroke 5
  disc    a filled circle (every dot)
  notch   the triangle at the top of the ring: (-5,-100) (5,-100) (0,-91)
  arrow   the Nav arrow, in a -20..20 box
  self    the Squad screen's own arrow, in a -9..9 box

All marks are white; the game tints them with the tablet theme.

Writes art/wrist/*.png (sources) and addons/wrist/data/*_ca.paa.
The inventory icon (wrist_icon_ca.paa) is not touched.

Run from the repo root: python tools/gen_wrist_art.py
"""
import math
import os
import shutil
import subprocess

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "wrist")
DATA = os.path.join(ROOT, "addons", "wrist", "data")
WATCH_PNG = os.path.join(ROOT, "docs", "images", "TAC_WRIST_WATCH.png")

FACE_SIZE = 512  # ACE3's altimeter picture is 512 x 512
SS = 4  # supersampling for smooth edges
WHITE = 255


def to_paa(png, paa):
    hemtt = shutil.which("hemtt")
    if not hemtt:
        print("  hemtt not on PATH - %s not written" % os.path.relpath(paa, ROOT))
        return
    # hemtt refuses to overwrite and still exits 0, so the target goes first.
    if os.path.exists(paa):
        os.remove(paa)
    subprocess.run([hemtt, "utils", "paa", "convert", png, paa], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if not os.path.exists(paa):
        raise SystemExit("hemtt did not write %s" % paa)
    print("  wrote %s" % os.path.relpath(paa, ROOT))


def canvas(size):
    img = Image.new("RGBA", (size * SS, size * SS), (WHITE, WHITE, WHITE, 0))
    return img, ImageDraw.Draw(img)


def mapper(size, half):
    """Mockup units in a -half..half box to supersampled pixels."""
    scale = size * SS / (2 * half)
    return lambda x, y: ((x + half) * scale, (y + half) * scale), scale


def annulus(d, to_px, scale, r, stroke, alpha=1.0):
    cx, cy = to_px(0, 0)
    outer = (r + stroke / 2) * scale
    # PIL draws the outline inward from the box: the band is outer - stroke .. outer.
    d.ellipse([cx - outer, cy - outer, cx + outer, cy + outer],
              outline=(WHITE, WHITE, WHITE, round(WHITE * alpha)),
              width=max(1, round(stroke * scale)))


def ring_texture(name, rings, size=512, half=100):
    img, d = canvas(size)
    to_px, scale = mapper(size, half)
    for r, stroke in rings:
        annulus(d, to_px, scale, r, stroke)
    return name, img.resize((size, size), Image.LANCZOS)


def ticks_texture(size=512, half=100):
    img, d = canvas(size)
    to_px, scale = mapper(size, half)
    for i in range(12):
        bearing = math.radians(i * 30)
        cardinal = i % 3 == 0
        outer = 98 if cardinal else 94
        alpha = 0.9 if cardinal else 0.45
        x0, y0 = 88 * math.sin(bearing), -88 * math.cos(bearing)
        x1, y1 = outer * math.sin(bearing), -outer * math.cos(bearing)
        d.line([to_px(x0, y0), to_px(x1, y1)],
               fill=(WHITE, WHITE, WHITE, round(WHITE * alpha)),
               width=max(1, round(1.4 * scale)))
    return "wrist_ticks", img.resize((size, size), Image.LANCZOS)


def polygon_texture(name, points, half, size):
    img, d = canvas(size)
    to_px, _ = mapper(size, half)
    d.polygon([to_px(x, y) for x, y in points], fill=(WHITE, WHITE, WHITE, WHITE))
    return name, img.resize((size, size), Image.LANCZOS)


def disc_texture(size=64):
    img, d = canvas(size)
    d.ellipse([0, 0, size * SS - 1, size * SS - 1], fill=(WHITE, WHITE, WHITE, WHITE))
    return "wrist_disc", img.resize((size, size), Image.LANCZOS)


def notch_texture(size=64):
    # The notch's own box, 10 wide and 9 tall, stretched over the texture.
    img, d = canvas(size)
    s = size * SS
    d.polygon([(0, 0), (s - 1, 0), (s / 2, s - 1)], fill=(WHITE, WHITE, WHITE, WHITE))
    return "wrist_notch", img.resize((size, size), Image.LANCZOS)


def main():
    os.makedirs(ART, exist_ok=True)
    os.makedirs(DATA, exist_ok=True)

    out = []
    watch = Image.open(WATCH_PNG).convert("RGBA")
    out.append(("wrist_face", watch.resize((FACE_SIZE, FACE_SIZE), Image.LANCZOS)))
    out.append(ring_texture("wrist_ring", [(93, 13)]))
    out.append(ticks_texture())
    out.append(ring_texture("wrist_range", [(62, 1), (31, 1)]))
    out.append(ring_texture("wrist_track", [(78, 5)]))
    out.append(disc_texture())
    out.append(notch_texture())
    out.append(polygon_texture("wrist_arrow",
                               [(0, -20), (14, 6), (4, 2), (4, 20), (-4, 20), (-4, 2), (-14, 6)],
                               20, 128))
    out.append(polygon_texture("wrist_self", [(0, -9), (7, 7), (0, 3), (-7, 7)], 9, 64))

    for name, img in out:
        png = os.path.join(ART, name + ".png")
        img.save(png)
        to_paa(png, os.path.join(DATA, name + "_ca.paa"))


if __name__ == "__main__":
    main()
