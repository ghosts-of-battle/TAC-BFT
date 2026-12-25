"""Draws the leader's menu icons (addons/bft fnc_leaderMenu, fnc_leaderChoices):
six signs and a tile for each letter A to Z. Our own drawings, stroke by stroke
from the tables below - no font, nothing copied or traced.

White on clear: the menu tints a picture with the group's colour. A letter is cut
out of a white tile, so the colour is the tile's.

Writes, for each icon:
  art/menu_icons/<id>.png              the source, 64 x 64
  addons/bft/data/menu/<id>_ca.paa     the texture

Run from the repo root: python tools/gen_menu_icons.py
"""
import os

from PIL import ImageChops

from gen_status_icons import ROOT, SIZE, Pen, to_paa

ART = os.path.join(ROOT, "art", "menu_icons")
DATA = os.path.join(ROOT, "addons", "bft", "data", "menu")

# The letters' box: left, middle, right; top, middle, bottom.
L, C, R = 0.31, 0.5, 0.69
T, M, B = 0.24, 0.5, 0.76
RAD = 0.13                      # the bowls of B, D, P, R, S
TILE = (0.03, 0.03, 0.97, 0.97, 0.2)


def tile_mask():
    p = Pen()
    x0, y0, x1, y1, r = (v * p.s for v in TILE)
    p.d.rounded_rectangle([x0, y0, x1, y1], radius=r, fill=255)
    return p.mask


def bowl(p, y0, y1, x=R):
    """A bowl on the left stem, from y0 to y1, out to x."""
    r = (y1 - y0) / 2
    p.line((L, y0), (x - r, y0))
    p.line((L, y1), (x - r, y1))
    p.arc((x - r, y0 + r), r, 270, 450)


def ring(p, start, end):
    """Part of the round letters' outline: two half circles and their sides."""
    r = (R - L) / 2
    p.arc((C, T + r), r, max(start, 180), 360)
    p.arc((C, B - r), r, 0, min(end, 180))
    p.line((L, T + r), (L, B - r))


STROKES = {
    "a": [[(L, B), (C, T), (R, B)], [(0.38, 0.59), (0.62, 0.59)]],
    "e": [[(R, T), (L, T), (L, B), (R, B)], [(L, M), (0.63, M)]],
    "f": [[(R, T), (L, T), (L, B)], [(L, M), (0.63, M)]],
    "h": [[(L, T), (L, B)], [(R, T), (R, B)], [(L, M), (R, M)]],
    "i": [[(C, T), (C, B)], [(0.38, T), (0.62, T)], [(0.38, B), (0.62, B)]],
    "k": [[(L, T), (L, B)], [(R, T), (L, 0.55)], [(0.44, 0.45), (R, B)]],
    "l": [[(L, T), (L, B), (R, B)]],
    "m": [[(0.27, B), (0.27, T), (C, 0.56), (0.73, T), (0.73, B)]],
    "n": [[(L, B), (L, T), (R, B), (R, T)]],
    "t": [[(L, T), (R, T)], [(C, T), (C, B)]],
    "v": [[(L, T), (C, B), (R, T)]],
    "w": [[(0.25, T), (0.37, B), (C, 0.42), (0.63, B), (0.75, T)]],
    "x": [[(L, T), (R, B)], [(R, T), (L, B)]],
    "y": [[(L, T), (C, M), (R, T)], [(C, M), (C, B)]],
    "z": [[(L, T), (R, T), (L, B), (R, B)]],
}


def curved(p, letter):
    r = (R - L) / 2
    if letter == "b":
        p.line((L, T), (L, B))
        bowl(p, T, M, 0.66)
        bowl(p, M, B)
    elif letter in "cg":
        p.arc((C, T + r), r, 180, 330)
        p.arc((C, B - r), r, 0 if letter == "g" else 30, 180)
        p.line((L, T + r), (L, B - r))
        if letter == "g":
            p.line((C + 0.03, 0.54), (R, 0.54), (R, B - r))
    elif letter == "d":
        p.line((L, T), (L, B))
        p.line((L, T), (R - r, T))
        p.line((L, B), (R - r, B))
        p.arc((R - r, T + r), r, 270, 360)
        p.arc((R - r, B - r), r, 0, 90)
        p.line((R, T + r), (R, B - r))
    elif letter == "j":
        p.line((R, T), (R, B - r))
        p.arc((C, B - r), r, 0, 170)
    elif letter in "oq":
        ring(p, 0, 360)
        p.line((R, T + r), (R, B - r))
        if letter == "q":
            p.line((0.55, 0.62), (0.73, 0.81))
    elif letter in "pr":
        p.line((L, T), (L, B))
        bowl(p, T, 0.52)
        if letter == "r":
            p.line((0.5, 0.52), (R, B))
    elif letter == "s":
        q = (M - T) / 2
        p.arc((C + 0.04, T + q), q, 270, 335)
        p.line((C - 0.05, T), (C + 0.04, T))
        p.arc((C - 0.05, T + q), q, 90, 270)
        p.line((C - 0.05, M), (C + 0.05, M))
        p.arc((C + 0.05, B - q), q, 270, 450)
        p.line((C - 0.04, B), (C + 0.05, B))
        p.arc((C - 0.04, B - q), q, 90, 155)
    elif letter == "u":
        p.line((L, T), (L, B - r))
        p.line((R, T), (R, B - r))
        p.arc((C, B - r), r, 0, 180)


def letter_image(letter):
    p = Pen()
    if letter in STROKES:
        for stroke in STROKES[letter]:
            p.line(*stroke)
    else:
        curved(p, letter)
    p.mask = ImageChops.subtract(tile_mask(), p.mask)
    return p.image()


def mark(p):
    """A unit's frame with a dot in it."""
    p.frame(0.06, 0.2, 0.94, 0.8, 0.05)
    p.dot((0.5, 0.5), 0.11)


def name(p):
    """A name tag: the tag, its hole, a line of writing."""
    p.line((0.3, 0.2), (0.92, 0.2), (0.92, 0.8), (0.3, 0.8), (0.07, 0.5), (0.3, 0.2))
    p.dot((0.32, 0.5), 0.07)
    p.line((0.52, 0.5), (0.76, 0.5))


def colour(p):
    """Three discs, one over two."""
    for c in ((0.5, 0.28), (0.26, 0.7), (0.74, 0.7)):
        p.dot(c, 0.21)


def more(p):
    """Three dots in a row."""
    for x in (0.18, 0.5, 0.82):
        p.dot((x, 0.5), 0.11)


def switch(lit):
    """A slide switch: filled with its knob right, or hollow with it left."""
    def draw(p):
        if lit:
            p.d.rounded_rectangle([0.04 * p.s, 0.24 * p.s, 0.96 * p.s, 0.76 * p.s], radius=0.26 * p.s, fill=255)
            p.d.ellipse([0.53 * p.s, 0.33 * p.s, 0.87 * p.s, 0.67 * p.s], fill=0)
        else:
            p.frame(0.04, 0.24, 0.96, 0.76, 0.26)
            p.dot((0.3, 0.5), 0.12)
    return draw


SIGNS = {"mark": mark, "name": name, "colour": colour, "more": more, "on": switch(True), "off": switch(False)}


def main():
    os.makedirs(ART, exist_ok=True)
    os.makedirs(DATA, exist_ok=True)
    images = {k: letter_image(k) for k in "abcdefghijklmnopqrstuvwxyz"}
    for key, draw in SIGNS.items():
        p = Pen()
        draw(p)
        images[key] = p.image()
    for key, image in images.items():
        assert image.size == (SIZE, SIZE)
        png = os.path.join(ART, key + ".png")
        image.save(png)
        to_paa(png, os.path.join(DATA, key + "_ca.paa"))


if __name__ == "__main__":
    main()
