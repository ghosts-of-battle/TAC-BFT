"""Draws the radial menu's wheel (user, 2026-12-24: "get rid of that menu and
replace it with a radial", the ATAK tap wheel): a dark ring round the press,
thin light outer and inner lines, a thin divider between segments, and one
white line icon a segment.

Writes:
  art/radial/ring_<n>.png, hi_<n>_<i>.png      the sources
  art/radial/icons/<id>.png                    each icon, rendered from its SVG
  addons/tacpad/data/radial/ring_<n>_ca.paa    the ring cut in n segments, n = 1
                                               to RADIAL_RING_MAX; segment 0
                                               centred at the top, clockwise
  addons/tacpad/data/radial/hi_<n>_<i>_ca.paa  segment i of n lit (the hover)
  addons/tacpad/data/radial/<id>_ca.paa        the icons RADIAL_ICONS names, and
                                               RADIAL_ICON_GENERIC

The ring's radii and the segment count are read from
addons/tacpad/script_component.hpp (RADIAL_OUTER_PX, RADIAL_INNER_PX,
RADIAL_RING_MAX), so the art matches what fnc_radialOpen lays out.

An icon's SVG is looked for in art/radial/icons (the radial's own), then
art/key_icons (the device keys') and art/bar_icons (the draw bar's), so the
wheel and the keys share one drawing of NAV, R&B, MSG and the rest. SVGs are
rendered with headless Chrome, as the key icons were.

Run from the repo root: python tools/gen_radial_art.py
"""
import math
import os
import re
import shutil
import subprocess
import tempfile

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "radial")
ICON_ART = os.path.join(ART, "icons")
ICON_SOURCES = [ICON_ART, os.path.join(ROOT, "art", "key_icons"), os.path.join(ROOT, "art", "bar_icons")]
DATA = os.path.join(ROOT, "addons", "tacpad", "data", "radial")
HPP = os.path.join(ROOT, "addons", "tacpad", "script_component.hpp")

SIZE = 256  # the ring's texture, square; about 1:1 with the ring at UI scale 1
SS = 4  # supersampling for smooth edges
ICON_SIZE = 64  # an icon's texture, as the key icons
LINE_PX = 1.6  # the outer, inner and divider lines, screen pixels at UI scale 1
FILL = (0, 0, 0, 184)  # the ring, black at 0.72
LINE = (255, 255, 255, 217)  # its lines, white at 0.85
LIT = (255, 255, 255, 56)  # a lit segment, white at 0.22, over the ring
CHROME = [
    os.path.join(os.environ.get("PROGRAMFILES", "C:/Program Files"), "Google", "Chrome", "Application", "chrome.exe"),
    os.path.join(os.environ.get("PROGRAMFILES(X86)", "C:/Program Files (x86)"), "Microsoft", "Edge", "Application", "msedge.exe"),
    os.path.join(os.environ.get("PROGRAMFILES", "C:/Program Files"), "Microsoft", "Edge", "Application", "msedge.exe"),
]


def define(text, name):
    m = re.search(r"^#define %s (.+)$" % name, text, re.M)
    if not m:
        raise SystemExit("%s not found in %s" % (name, HPP))
    return m.group(1).strip()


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


def grid(outer):
    """Radius (screen px) and angle (degrees, 0 = east, clockwise as the
    screen's y runs down) of every supersampled texel."""
    n = SIZE * SS
    c = (np.arange(n) + 0.5) / n * 2 - 1  # -1 .. 1 across the texture
    x, y = np.meshgrid(c, c)
    r = np.hypot(x, y) * outer
    a = np.degrees(np.arctan2(y, x))
    return x * outer, y * outer, r, a


def coverage(mask):
    """A supersampled mask, box-filtered down to the texture: 0 .. 1."""
    m = mask.astype(np.float32).reshape(SIZE, SS, SIZE, SS)
    return m.mean(axis=(1, 3))


def layer(alpha, rgba):
    out = np.zeros((SIZE, SIZE, 4), np.float32)
    out[..., :3] = rgba[:3]
    out[..., 3] = alpha * rgba[3]
    return out


def over(top, bottom):
    """Straight-alpha 'over'."""
    ta = top[..., 3:4] / 255
    ba = bottom[..., 3:4] / 255
    oa = ta + ba * (1 - ta)
    rgb = np.where(oa > 0, (top[..., :3] * ta + bottom[..., :3] * ba * (1 - ta)) / np.maximum(oa, 1e-6), 0)
    return np.concatenate([rgb, oa * 255], axis=-1)


def image(arr):
    return Image.fromarray(np.clip(arr + 0.5, 0, 255).astype(np.uint8), "RGBA")


def in_segment(a, n, i):
    """Within segment i of n: centred on -90 + i * 360 / n, 360 / n wide."""
    if n == 1:
        return np.ones_like(a, bool)
    centre = -90 + i * 360 / n
    d = (a - centre + 540) % 360 - 180
    return np.abs(d) <= 180 / n


def ring(n, outer, inner):
    x, y, r, a = grid(outer)
    half = LINE_PX / 2
    band = (r >= inner) & (r <= outer)
    lines = (np.abs(r - (outer - half - 0.5)) <= half) | (np.abs(r - (inner + half)) <= half)
    if n > 1:
        for k in range(n):
            t = math.radians(-90 + (k + 0.5) * 360 / n)
            # distance to the divider's line, and along it
            along = x * math.cos(t) + y * math.sin(t)
            across = np.abs(-x * math.sin(t) + y * math.cos(t))
            lines |= (across <= half) & (along >= inner) & (along <= outer)
    lines &= band
    fill = layer(coverage(band), FILL)
    return image(over(layer(coverage(lines), LINE), fill))


def lit(n, i, outer, inner):
    x, y, r, a = grid(outer)
    mask = (r >= inner + LINE_PX) & (r <= outer - LINE_PX - 0.5) & in_segment(a, n, i)
    return image(layer(coverage(mask), LIT))


def chrome():
    for path in CHROME:
        if os.path.exists(path):
            return path
    raise SystemExit("no Chrome or Edge to render the icons with")


def render_svg(browser, svg, png):
    url = "file:///" + svg.replace("\\", "/")
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run([browser, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                        "--default-background-color=00000000", "--user-data-dir=" + tmp,
                        "--window-size=%d,%d" % (ICON_SIZE, ICON_SIZE), "--screenshot=" + png, url],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if not os.path.exists(png):
        raise SystemExit("the browser did not render %s" % svg)


def icon_ids(text):
    ids = set(re.findall(r', "(\w+)"\]', define(text, "RADIAL_ICONS")))
    ids.add(define(text, "RADIAL_ICON_GENERIC").strip('"'))
    return sorted(ids)


def main():
    text = open(HPP, encoding="utf-8").read()
    outer = float(define(text, "RADIAL_OUTER_PX"))
    inner = float(define(text, "RADIAL_INNER_PX"))
    most = int(define(text, "RADIAL_RING_MAX"))
    os.makedirs(ICON_ART, exist_ok=True)
    os.makedirs(DATA, exist_ok=True)

    for n in range(1, most + 1):
        png = os.path.join(ART, "ring_%d.png" % n)
        ring(n, outer, inner).save(png)
        to_paa(png, os.path.join(DATA, "ring_%d_ca.paa" % n))
        for i in range(n):
            png = os.path.join(ART, "hi_%d_%d.png" % (n, i))
            lit(n, i, outer, inner).save(png)
            to_paa(png, os.path.join(DATA, "hi_%d_%d_ca.paa" % (n, i)))

    browser = chrome()
    for icon in icon_ids(text):
        svg = next((os.path.join(d, icon + ".svg") for d in ICON_SOURCES if os.path.exists(os.path.join(d, icon + ".svg"))), None)
        if svg is None:
            raise SystemExit("no SVG for the radial icon '%s'" % icon)
        png = os.path.join(ICON_ART, icon + ".png")
        if os.path.exists(png):
            os.remove(png)
        render_svg(browser, svg, png)
        to_paa(png, os.path.join(DATA, icon + "_ca.paa"))


if __name__ == "__main__":
    main()
