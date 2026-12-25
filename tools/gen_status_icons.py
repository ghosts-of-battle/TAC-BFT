"""Draws the walking view's status-cell icons (docs/DESIGN_PHONE_WALKING.md,
"Status row"): signal for NET, linked nodes for MESH, a pulse for JAM, a map
pin for GPS, a drone for DRONES, an envelope for MSG, a battery for BATT. Our
own line drawings - nothing is copied or traced from an icon set.

White on clear: the engine tints a picture by its text colour, so the walking
view (addons/devices fnc_overlayDraw) gives each icon its cell's colour - dim,
normal, amber, or light on the red alert cell.

Writes, for each id in ICONS:
  art/status/status_<id>.png                   the source, 64 x 64
  addons/devices/data/status_<id>_ca.paa       the texture

addons/devices script_component.hpp STATUS_ICONS names the textures by the
status provider's key. centre is not a cell: it is the crosshair button on the
tablet's map (MF_CENTRE_TEX, fnc_mfTop).

Run from the repo root: python tools/gen_status_icons.py
"""
import math
import os
import shutil
import subprocess

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "status")
DATA = os.path.join(ROOT, "addons", "devices", "data")

SIZE = 64      # power of two, as the engine requires
SS = 8         # supersampling for smooth edges
STROKE = 0.11  # line weight, a fraction of the image


class Pen:
    """Draws on a mask in fractions of the image; every line has round ends."""

    def __init__(self):
        self.s = SIZE * SS
        self.mask = Image.new("L", (self.s, self.s), 0)
        self.d = ImageDraw.Draw(self.mask)
        self.w = max(1, round(STROKE * self.s))

    def dot(self, c, r=STROKE / 2):
        x, y, r = c[0] * self.s, c[1] * self.s, r * self.s
        self.d.ellipse([x - r, y - r, x + r, y + r], fill=255)

    def line(self, *pts):
        self.d.line([(x * self.s, y * self.s) for x, y in pts], fill=255, width=self.w)
        for p in pts:
            self.dot(p)

    def arc(self, c, r, start, end):
        """Degrees clockwise from three o'clock; r is to the line's middle."""
        x, y, o = c[0] * self.s, c[1] * self.s, r * self.s + self.w / 2
        self.d.arc([x - o, y - o, x + o, y + o], start, end, fill=255, width=self.w)
        for a in (math.radians(start), math.radians(end)):
            self.dot((c[0] + r * math.cos(a), c[1] + r * math.sin(a)))

    def frame(self, x0, y0, x1, y1, radius):
        """A rounded outline; the corners given are the line's outer edge."""
        self.d.rounded_rectangle([x0 * self.s, y0 * self.s, x1 * self.s, y1 * self.s],
                                 radius=radius * self.s, outline=255, width=self.w)

    def block(self, x0, y0, x1, y1):
        self.d.rectangle([x0 * self.s, y0 * self.s, x1 * self.s, y1 * self.s], fill=255)

    def image(self):
        alpha = self.mask.resize((SIZE, SIZE), Image.LANCZOS)
        white = Image.new("L", (SIZE, SIZE), 255)
        return Image.merge("RGBA", (white, white, white, alpha))


def net(p):
    """Signal: a dot and two waves fanning up from it."""
    foot = (0.5, 0.84)
    p.dot(foot, 0.1)
    p.arc(foot, 0.32, 225, 315)
    p.arc(foot, 0.6, 225, 315)


def mesh(p):
    """Linked nodes: three, each joined to the other two."""
    nodes = [(0.5, 0.2), (0.18, 0.78), (0.82, 0.78)]
    p.line(*nodes, nodes[0])
    for n in nodes:
        p.dot(n, 0.15)


def gps(p):
    """A map pin: a round head drawn down to a point, a dot in the head."""
    head, r, tip = (0.5, 0.38), 0.27, (0.5, 0.93)
    p.arc(head, r, 150, 390)
    for a in (math.radians(150), math.radians(30)):
        p.line((head[0] + r * math.cos(a), head[1] + r * math.sin(a)), tip)
    p.dot(head, 0.1)


def msg(p):
    """An envelope: the outline and the flap."""
    p.frame(0.05, 0.18, 0.95, 0.82, 0.06)
    p.line((0.12, 0.26), (0.5, 0.56), (0.88, 0.26))


def batt(p):
    """A battery: the case, its terminal, the charge in its left half."""
    p.frame(0.04, 0.26, 0.84, 0.74, 0.06)
    p.block(0.88, 0.4, 0.96, 0.6)
    p.block(0.1, 0.32, 0.48, 0.68)


def batt_level(share):
    """A battery filled to share (0..1) of its inside: the icon matches the
    percentage beside it (user, 2026-12-24: "one for 100%, one for 75, 50,
    25. And zero-ish")."""
    def draw(p):
        p.frame(0.04, 0.26, 0.84, 0.74, 0.06)
        p.block(0.88, 0.4, 0.96, 0.6)
        if share > 0:
            p.block(0.1, 0.32, 0.1 + 0.68 * share, 0.68)
    return draw


def centre(p):
    """A crosshair: a ring, a tick out of it each way, you in the middle."""
    p.arc((0.5, 0.5), 0.29, 0, 360)
    for a, b in ((0.07, 0.21), (0.79, 0.93)):
        p.line((a, 0.5), (b, 0.5))
        p.line((0.5, a), (0.5, b))
    p.dot((0.5, 0.5), 0.11)


# Icon id -> its drawing. The id is the file's name: status_<id>.
ICONS = {"net": net, "mesh": mesh, "gps": gps, "msg": msg, "batt": batt, "centre": centre,
         "batt_0": batt_level(0), "batt_25": batt_level(0.25), "batt_50": batt_level(0.5),
         "batt_75": batt_level(0.75), "batt_100": batt_level(1)}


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

    for name, draw in ICONS.items():
        pen = Pen()
        draw(pen)
        png = os.path.join(ART, "status_%s.png" % name)
        pen.image().save(png)
        to_paa(png, os.path.join(DATA, "status_%s_ca.paa" % name))


if __name__ == "__main__":
    main()
