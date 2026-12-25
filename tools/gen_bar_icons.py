"""Draws the BFT bar's graphic-tab icons (user, 2026-12-05: "word for icons
why ... i only want to see icons not words"): one icon per AXIS arrow and per
ATTACK, DEFEND and OBSTACLE task graphic, white on clear, tinted by the cell.

The task icons are drawn from the graphic's own parts[] in
addons/draw/CfgTaskShapes.hpp, so an icon is the shape the map draws. The axis
icons are the curved arrow of docs/images/bft_draw_bar.svg, solid or dashed as
AXES in addons/draw/script_component.hpp has them.

Writes:
  art/draw/<name>.png                         the sources
  addons/draw/data/icons/<name>_ca.paa        task_<class>, axis_<id>

addons/draw fnc_catalog names them (BAR_GRAPHIC_ICON).

Run from the repo root: python tools/gen_bar_icons.py
"""
import json
import math
import os
import re
import shutil
import subprocess

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "draw")
DATA = os.path.join(ROOT, "addons", "draw", "data", "icons")
SHAPES = os.path.join(ROOT, "addons", "draw", "CfgTaskShapes.hpp")

SIZE = 128
SS = 4  # supersampling for smooth edges
MARGIN = 0.1  # clear rim, a share of the icon
STROKE = 7 / 128  # line width, a share of the icon
HEAD = 0.16  # arrow head length, a share of the icon
TEXT = 0.24  # letter height, a share of the icon
DASH = (0.09, 0.06)  # dash and gap, shares of the icon
WHITE = (255, 255, 255, 255)
CLEAR = (255, 255, 255, 0)  # white under the alpha, so edges do not darken
FONT = os.path.join(os.environ.get("WINDIR", "C:/Windows"), "Fonts", "arialbd.ttf")

# [id, dashed] - AXES in addons/draw/script_component.hpp
AXES = [("main", False), ("support", True), ("enemy", False), ("counter", True)]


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


def read_shapes():
    """[(class, kind, parts)] from CfgTaskShapes.hpp."""
    text = open(SHAPES, encoding="utf-8").read()
    out = []
    for m in re.finditer(r"\n    class (\w+) \{(.*?)\n    \};", text, re.S):
        body = m.group(2)
        kind = re.search(r'kind = "(\w+)"', body).group(1)
        raw = re.search(r"parts\[\] = (\{.*?\});\n", body, re.S).group(1)
        parts = json.loads(raw.replace("{", "[").replace("}", "]"))
        out.append((m.group(1), kind, parts))
    return out


def bounds(parts):
    xs, ys = [], []
    for p in parts:
        if p[0] == "c":
            (x, y), r = p[1], p[2]
            xs += [x - r, x + r]
            ys += [y - r, y + r]
        elif p[0] == "t":
            xs.append(p[2][0])
            ys.append(p[2][1])
        else:
            for x, y in p[1]:
                xs.append(x)
                ys.append(y)
    return min(xs), min(ys), max(xs), max(ys)


def dashed(d, pts, width, size):
    dash, gap = DASH[0] * size, DASH[1] * size
    on, left = True, dash
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        seg = math.hypot(x1 - x0, y1 - y0)
        at = 0.0
        while at < seg:
            step = min(left, seg - at)
            a, b = at / seg, (at + step) / seg
            if on:
                d.line([(x0 + (x1 - x0) * a, y0 + (y1 - y0) * a),
                        (x0 + (x1 - x0) * b, y0 + (y1 - y0) * b)], fill=WHITE, width=width)
            at += step
            left -= step
            if left <= 1e-6:
                on = not on
                left = dash if on else gap


def head(d, tip, back, size):
    ang = math.atan2(tip[1] - back[1], tip[0] - back[0])
    length = HEAD * size
    spread = math.radians(28)
    d.polygon([tip,
               (tip[0] - length * math.cos(ang - spread), tip[1] - length * math.sin(ang - spread)),
               (tip[0] - length * math.cos(ang + spread), tip[1] - length * math.sin(ang + spread))],
              fill=WHITE)


def draw_task(kind, parts):
    size = SIZE * SS
    img = Image.new("RGBA", (size, size), CLEAR)
    d = ImageDraw.Draw(img)
    x0, y0, x1, y1 = bounds(parts)
    span = max(x1 - x0, y1 - y0, 1e-6)
    scale = size * (1 - 2 * MARGIN) / span
    ox = (size - (x1 - x0) * scale) / 2
    oy = (size - (y1 - y0) * scale) / 2
    width = max(1, round(STROKE * size))

    # y is to the left of the line (up on the icon): the image's y runs down.
    def pt(x, y):
        return (ox + (x - x0) * scale, size - (oy + (y - y0) * scale))

    font = ImageFont.truetype(FONT, round(TEXT * size))
    for p in parts:
        tag = p[0]
        if tag in ("l", "a", "z", "d"):
            pts = [pt(x, y) for x, y in p[1]]
            if tag == "z":
                pts.append(pts[0])
            if tag == "d":
                dashed(d, pts, width, size)
            else:
                d.line(pts, fill=WHITE, width=width, joint="curve")
            if tag == "a" and len(pts) > 1:
                head(d, pts[-1], pts[-2], size)
        elif tag == "c":
            (cx, cy), r, a0, a1 = p[1], p[2], p[3], p[4]
            c = pt(cx, cy)
            rr = r * scale
            box = [c[0] - rr, c[1] - rr, c[0] + rr, c[1] + rr]
            if a1 - a0 >= 360:
                d.ellipse(box, outline=WHITE, width=width)
            else:
                # anticlockwise from +x with y up = clockwise on the image
                d.arc(box, -a1, -a0, fill=WHITE, width=width)
        elif tag == "t":
            # a long word is set smaller until it fits, and kept inside the icon
            room = size * (1 - 2 * MARGIN)
            f = font
            while d.textlength(p[1], font=f) > room and f.size > 8:
                f = ImageFont.truetype(FONT, f.size - 4)
            half = d.textlength(p[1], font=f) / 2
            cx, cy = pt(*p[2])
            cx = min(max(cx, size * MARGIN + half), size * (1 - MARGIN) - half)
            d.text((cx, cy), p[1], fill=WHITE, font=f, anchor="mm")
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def draw_axis(dashed_line):
    """The mockup's curved band: a quarter bend, wide tail, arrow head."""
    size = SIZE * SS
    img = Image.new("RGBA", (size, size), CLEAR)
    d = ImageDraw.Draw(img)
    width = max(1, round(STROKE * size))
    m = MARGIN * size
    # the centre line: from lower left, bending up to the right
    steps = 24
    centre = []
    for i in range(steps + 1):
        t = i / steps
        ang = math.radians(180 - 90 * t)
        centre.append((m + (size - 2 * m) * 0.62 * (1 + math.cos(ang)) * 0.95,
                       size - m - (size - 2 * m) * 0.62 * math.sin(ang)))
    half0, half1 = 0.12 * size, 0.06 * size
    left, right = [], []
    for i, (x, y) in enumerate(centre):
        nx_, ny_ = centre[min(i + 1, steps)]
        px, py = centre[max(i - 1, 0)]
        ang = math.atan2(ny_ - py, nx_ - px)
        half = half0 + (half1 - half0) * i / steps
        left.append((x - half * math.sin(ang), y + half * math.cos(ang)))
        right.append((x + half * math.sin(ang), y - half * math.cos(ang)))
    tip_x, tip_y = centre[-1]
    ang = math.atan2(centre[-1][1] - centre[-2][1], centre[-1][0] - centre[-2][0])
    hw, hl = 0.16 * size, 0.2 * size
    tip = (tip_x + hl * math.cos(ang), tip_y + hl * math.sin(ang))
    wing_l = (tip_x - hw * math.sin(ang), tip_y + hw * math.cos(ang))
    wing_r = (tip_x + hw * math.sin(ang), tip_y - hw * math.cos(ang))
    outline = right + [wing_r, tip, wing_l] + left[::-1] + [right[0]]
    # fit: shift so the shape sits in the middle
    xs = [p[0] for p in outline]
    ys = [p[1] for p in outline]
    k = (size - 2 * m) / max(max(xs) - min(xs), max(ys) - min(ys))
    cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    outline = [((x - cx) * k + size / 2, (y - cy) * k + size / 2) for x, y in outline]
    fill = Image.new("RGBA", (size, size), CLEAR)
    ImageDraw.Draw(fill).polygon(outline, fill=(255, 255, 255, 90))
    img = Image.alpha_composite(img, fill)
    d = ImageDraw.Draw(img)
    if dashed_line:
        dashed(d, outline, width, size)
    else:
        d.line(outline, fill=WHITE, width=width, joint="curve")
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def save(img, name):
    png = os.path.join(ART, name + ".png")
    img.save(png)
    to_paa(png, os.path.join(DATA, name + "_ca.paa"))


def main():
    os.makedirs(ART, exist_ok=True)
    os.makedirs(DATA, exist_ok=True)
    for axis_id, dash in AXES:
        save(draw_axis(dash), "axis_" + axis_id)
    for cls, kind, parts in read_shapes():
        save(draw_task(kind, parts), "task_" + cls.lower())


if __name__ == "__main__":
    main()
