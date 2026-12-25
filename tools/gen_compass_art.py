"""Draws the compass needle (user, 2026-12-24: "The arrow is supposed to be a
compass that always points north depending on where I turn"; the old arrow was
"kind of ugly ... hard to see"): a navigation arrow pointing up, white on
clear, tinted in game by the player's day / night compass colour
(tacbft_tacpad_compassDay / compassNight) and turned to north by
tacbft_tacpad_fnc_compassTick.

Writes:
  art/tacpad/compass_needle.png                the source
  addons/tacpad/data/compass_needle_ca.paa     COMPASS_ARROW

Run from the repo root: python tools/gen_compass_art.py
"""
import os
import shutil
import subprocess

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "tacpad")
DATA = os.path.join(ROOT, "addons", "tacpad", "data")

SIZE = 128
SS = 4  # supersampling for smooth edges
CLEAR = (255, 255, 255, 0)  # white under the alpha, so edges do not darken
WHITE = (255, 255, 255, 255)
# The arrow, shares of the icon: the tip, the right wing, the notch, the left wing.
NEEDLE = [(0.5, 0.06), (0.84, 0.92), (0.5, 0.74), (0.16, 0.92)]


def to_paa(png, paa):
    hemtt = shutil.which("hemtt")
    if not hemtt:
        raise SystemExit("hemtt not on PATH - %s not written" % os.path.relpath(paa, ROOT))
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
    big = SIZE * SS
    im = Image.new("RGBA", (big, big), CLEAR)
    ImageDraw.Draw(im).polygon([(x * big, y * big) for x, y in NEEDLE], fill=WHITE)
    im = im.resize((SIZE, SIZE), Image.LANCZOS)
    png = os.path.join(ART, "compass_needle.png")
    im.save(png)
    to_paa(png, os.path.join(DATA, "compass_needle_ca.paa"))


if __name__ == "__main__":
    main()
