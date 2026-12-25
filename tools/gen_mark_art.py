"""Draws the walking view's map marks (jmsb docs/DESIGN_PHONE_WALKING.md,
"Map": "targets (orange diamond TGT)"): a hollow diamond, white on clear,
tinted by the draw call. The JAM diamond went with EW (2026-12-07).

Writes:
  art/devices/mark_tgt.png                          the source
  addons/devices/data/mark_tgt_ca.paa                the hollow diamond

addons/devices script_component.hpp names it (TGT_MARK).

Run from the repo root: python tools/gen_mark_art.py
"""
import os
import shutil
import subprocess

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "devices")
DATA = os.path.join(ROOT, "addons", "devices", "data")

SIZE = 32
SS = 8  # supersampling for smooth edges
MARGIN = 1 / 32  # clear rim, so a tip is never cut
STROKE = 4 / 32  # the hollow diamond's line, measured across it
WHITE = (255, 255, 255, 255)
CLEAR = (255, 255, 255, 0)  # white under the alpha, so edges do not darken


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


def diamond(size, inset):
    c = size / 2
    r = c - inset * size
    return [(c, c - r), (c + r, c), (c, c + r), (c - r, c)]


def draw_mark(size, hollow):
    img = Image.new("RGBA", (size, size), CLEAR)
    d = ImageDraw.Draw(img)
    d.polygon(diamond(size, MARGIN), fill=WHITE)
    if hollow:
        d.polygon(diamond(size, MARGIN + STROKE * 2 ** 0.5), fill=CLEAR)
    return img


def main():
    os.makedirs(ART, exist_ok=True)
    os.makedirs(DATA, exist_ok=True)
    for name, hollow in (("mark_tgt", True),):
        img = draw_mark(SIZE * SS, hollow).resize((SIZE, SIZE), Image.LANCZOS)
        png = os.path.join(ART, name + ".png")
        img.save(png)
        to_paa(png, os.path.join(DATA, name + "_ca.paa"))


if __name__ == "__main__":
    main()
