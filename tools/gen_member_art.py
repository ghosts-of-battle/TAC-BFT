"""Draws the BFT member textures the walking view's map adds (jmsb
docs/DESIGN_PHONE_WALKING.md, "Map": "Player: large icon, centre, dark
pointer = facing" and "Dashed icon = no link to him"). White on transparent,
128 x 128, to sit over the hand-made member_body_ca / member_outline_ca: same
centre, same circle radii, pointer up.

Writes:
  art/bft/member_disc_ca.png, member_arrow_ca.png, member_dashed_ca.png   the sources
  addons/bft/data/member_disc_ca.paa      the player's own circle: the body's, no pointer
  addons/bft/data/member_arrow_ca.paa     the arrow inside it, drawn dark, turned to his facing
  addons/bft/data/member_dashed_ca.paa    the outline of a member there is no link to

addons/bft script_component.hpp names them (MEMBER_DISC, MEMBER_ARROW,
MEMBER_DASHED); fnc_drawMembers.sqf draws them.

Run from the repo root: python tools/gen_member_art.py
"""
import os
import shutil
import subprocess

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "bft")
DATA = os.path.join(ROOT, "addons", "bft", "data")

SIZE = 128
SS = 4  # supersampling for smooth edges
WHITE = (255, 255, 255, 255)

# Pixels of the 128 canvas, measured off member_body_ca / member_outline_ca.
CENTRE = 64
BODY_R = 27  # the body's circle
# The arrow inside the disc: tip, right barb, notch, left barb.
ARROW = [(64, 42), (79, 82), (64, 73), (49, 82)]
# The dashed outline: a ring whose outer edge is the outline's circle, broken
# into dashes over the arc clear of the pointer, and the pointer's two sides.
DASH_R_OUT = 30.5
DASH_W = 7
DASHES = 7
DASH_DUTY = 0.6  # share of each period that is drawn
POINTER_TIP = (64, 18)
POINTER_FEET = [(50, 39), (78, 39)]
POINTER_HALF_DEG = 29  # the pointer's feet, either side of straight up
POINTER_W = 6
UP_DEG = 270  # PIL angles: 0 is east, clockwise


def canvas():
    img = Image.new("RGBA", (SIZE * SS, SIZE * SS), (255, 255, 255, 0))
    return img, ImageDraw.Draw(img)


def finish(img):
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def ring_box(radius):
    return [(CENTRE - radius) * SS, (CENTRE - radius) * SS, (CENTRE + radius) * SS, (CENTRE + radius) * SS]


def draw_disc():
    img, d = canvas()
    d.ellipse(ring_box(BODY_R), fill=WHITE)
    return finish(img)


def draw_arrow():
    img, d = canvas()
    d.polygon([(x * SS, y * SS) for x, y in ARROW], fill=WHITE)
    return finish(img)


def draw_dashed():
    img, d = canvas()
    start = UP_DEG + POINTER_HALF_DEG
    period = (360 - 2 * POINTER_HALF_DEG) / DASHES
    dash = period * DASH_DUTY
    for i in range(DASHES):
        a0 = start + i * period + (period - dash) / 2
        d.arc(ring_box(DASH_R_OUT), a0, a0 + dash, fill=WHITE, width=DASH_W * SS)
    tip = (POINTER_TIP[0] * SS, POINTER_TIP[1] * SS)
    for x, y in POINTER_FEET:
        d.line([(x * SS, y * SS), tip], fill=WHITE, width=POINTER_W * SS)
    return finish(img)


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


def main():
    os.makedirs(ART, exist_ok=True)
    os.makedirs(DATA, exist_ok=True)
    for name, draw in (("member_disc_ca", draw_disc), ("member_arrow_ca", draw_arrow), ("member_dashed_ca", draw_dashed)):
        png = os.path.join(ART, name + ".png")
        draw().save(png)
        to_paa(png, os.path.join(DATA, name + ".paa"))


if __name__ == "__main__":
    main()
