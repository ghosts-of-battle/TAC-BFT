"""Draws the control points' own markers (user, 2026-12-13: "same with any marker
named after its control point, if there are any markers missing we can make
them"): white on clear, tinted by the draw call, in the two frames the set
already has - the pin of the downed aircrew mark for a point on the ground, the
ring of the drop zone mark for a zone or an air point.

Writes:
  art/markers/<name>.png                 the sources
  addons/markers/data/<name>_ca.paa      named by addons/markers/CfgMarkers.hpp

Run from the repo root: python tools/gen_point_marks.py
"""
import os
import shutil
import subprocess

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "markers")
DATA = os.path.join(ROOT, "addons", "markers", "data")
FONT = os.path.join(os.environ.get("WINDIR", "C:/Windows"), "Fonts", "arialbd.ttf")

SIZE = 64
SS = 8  # supersampling for smooth edges
STROKE = 5 / 64
WHITE = (255, 255, 255, 255)
CLEAR = (255, 255, 255, 0)  # white under the alpha, so edges do not darken
# The pin: its box's left, right, top and bottom, and its tip, shares of the icon.
PIN = (0.07, 0.93, 0.05, 0.63, 0.97)
RING = 0.03  # the ring's rim
PIN_TEXT = (0.68, 0.40)  # the letters' room, width and height
RING_TEXT = (0.64, 0.42)

# [file, frame, letters]; no letters: the coordinating point's cross.
MARKS = [
    ("pt_lz", "ring", "LZ"),
    ("pt_pz", "ring", "PZ"),
    ("pt_wp", "ring", "WP"),
    ("pt_pop", "ring", "POP"),
    ("pt_coord", "ring", ""),
    ("pt_rly", "pin", "RLY"),
    ("pt_ckp", "pin", "CKP"),
    ("pt_trp", "pin", "TRP"),
    ("pt_axp", "pin", "AXP"),
    ("pt_contact", "pin", "CT"),
    ("pt_dp", "pin", "DP"),
    ("pt_lu", "pin", "LU"),
    ("pt_pp", "pin", "PP"),
    ("pt_pd", "pin", "PD"),
    ("pt_rp", "pin", "RP"),
    ("pt_sp", "pin", "SP"),
    ("pt_farp", "pin", "FARP"),
]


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


def letters(img, text, centre, room):
    """The letters as big as their room takes, centred by their ink."""
    size = img.size[0]
    px = size
    while px > 1:
        font = ImageFont.truetype(FONT, px)
        box = font.getbbox(text)
        if box[2] - box[0] <= room[0] * size and box[3] - box[1] <= room[1] * size:
            break
        px -= SS // 2
    x = centre[0] * size - (box[0] + box[2]) / 2
    y = centre[1] * size - (box[1] + box[3]) / 2
    ImageDraw.Draw(img).text((x, y), text, font=font, fill=WHITE)


def draw_mark(frame, text):
    size = SIZE * SS
    img = Image.new("RGBA", (size, size), CLEAR)
    d = ImageDraw.Draw(img)
    width = round(STROKE * size)
    if frame == "ring":
        box = [RING * size, RING * size, (1 - RING) * size, (1 - RING) * size]
        d.ellipse(box, outline=WHITE, width=width)
        if text:
            letters(img, text, (0.5, 0.5), RING_TEXT)
        else:
            a, b = 0.17 * size, 0.83 * size
            d.line([(a, a), (b, b)], fill=WHITE, width=width)
            d.line([(a, b), (b, a)], fill=WHITE, width=width)
    else:
        left, right, top, bottom, tip = [v * size for v in PIN]
        path = [(left, top), (right, top), (right, bottom), (size / 2, tip), (left, bottom)]
        d.line(path + path[:2], fill=WHITE, width=width, joint="curve")
        letters(img, text, (0.5, (PIN[2] + PIN[3]) / 2 + 0.02), PIN_TEXT)
    return img


def main():
    os.makedirs(ART, exist_ok=True)
    os.makedirs(DATA, exist_ok=True)
    for name, frame, text in MARKS:
        img = draw_mark(frame, text).resize((SIZE, SIZE), Image.LANCZOS)
        png = os.path.join(ART, name + ".png")
        img.save(png)
        to_paa(png, os.path.join(DATA, name + "_ca.paa"))


if __name__ == "__main__":
    main()
