"""Device frames: art/devices/frames -> addons/devices/data/*.paa + frames.hpp.

Run from the repo root: python tools/gen_devices.py

What it does, per device class:
  - reads the frame PNG and its rectangles from art/devices/frames/frames_layout.json
    (screen hole and each printed key, fractions of the texture, measured off the art);
  - finds the device body (what the shell fits to the monitor) from the alpha;
  - fits the screen canvas: the largest rectangle of the class's exact ratio
    (full 16:10, landscape 16:7, portrait 3:5 - the only three, owner 2026-12-06)
    centred in the hole, and paints the rest of the hole the recess colour, so a
    hole drawn off-ratio (flight panels 1174 x 1744, phone 1754 x 766) still shows
    an exact-ratio screen;
  - takes the NET 1-8 words printed under the keys off the frame (owner,
    2026-12-12: the key labels inside the screen say the nets while a radio
    modifier is held), filling each row from the bezel either side of them;
  - pads the texture to a power of two (the engine needs one) and writes the
    texture's aspect, so the shell draws a 4096 x 2048 texture 2:1;
  - converts it to PAA with `hemtt utils paa convert`;
  - writes a night copy of it, <name>_night.paa (user, 2026-12-20: "night
    version of each device and tablet and make sure the f keys are back
    lit"): the body dimmed and greyed, and each key's legend lit from behind
    with a soft halo round it;
  - writes every class into addons/devices/frames.hpp.

The UAV tablet and the RDC were not redrawn: their source is art/devices/uav.png
and rdc.png (exported once from the shipped PAA when missing) and their rectangles
are the ones the old generator measured, kept below.
"""

import json
import os
import shutil
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FRAMES = os.path.join(ROOT, "art", "devices", "frames")
ART = os.path.join(ROOT, "art", "devices")
DATA = os.path.join(ROOT, "addons", "devices", "data")
OUT = os.path.join(ROOT, "addons", "devices", "frames.hpp")

# The three screen classes and their exact ratios (w / h).
RATIO = {"full": 16 / 10, "landscape": 16 / 7, "portrait": 3 / 5}

# The screen recess colour, devices COLOUR_RECESS [0.149, 0.153, 0.157].
RECESS = (38, 39, 40, 255)

# What counts as the device in the alpha.
ALPHA_MIN = 8

# The word under a key: this far either side of the key's middle and down from
# its foot, as shares of the key's width and height, and how many columns of
# bezel beside it are averaged to fill it.
WORD_HALF_W = 0.40
WORD_H = 0.50
WORD_SIDE_PX = 4
# The word's first and last rows run this share of the key's height into the
# rectangles of the key above and the key below, outside their art.
WORD_OVER = 0.03

# THE NIGHT FRAME. The body at this share of its brightness, with this share of
# its colour kept, so the device does not glow brighter than the screen in it.
NIGHT_DIM = 0.30
NIGHT_SAT = 0.55
# The key backlight: a soft NVIS-type green (the builder's pick, one constant).
KEY_GLOW = (150, 235, 115)
# The legend is looked for in a square centred on the key, its side the key's
# shorter side less this share at each edge, so the key's light rim is not
# taken for it (the flight panels' keys are taller than their caps).
KEY_INSET = 0.17
# A pixel is legend from this far above the key cap's own brightness (the
# median of the inside), fully lit this far above.
LEGEND_FROM = 35
LEGEND_FULL = 110
# The glow round the legend: blur radius as a share of the key's height, and
# how strongly it is added.
HALO_R = 0.07
HALO_GAIN = 0.55

# Key names in the order the shell indexes them (devices KEY_NAMES). POWER is
# no soft key: a frame printed with one closes the device on it (devices
# fnc_keyButtons).
KEY_ORDER = ["F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "UP", "DOWN", "LEFT", "RIGHT", "POWER"]

# class, source PNG, paa name, screen class, body height cap as a multiple of
# the screen width (the vehicle's cable is decoration and does not count,
# DESIGN_DEVICES section 4: DH 0.758).
DEVICES = [
    ("large", "large_frame_round.png", "large", "full", None),
    # The vehicle tablet: the user's tan frame (user, 2026-12-24,
    # art/vehicle_tablet_tan), the art as he made it. Every land vehicle wears
    # it; an aircraft's tablet wears the flight frame, a boat's the boat frame.
    ("vehicle", "vehicle_frame_tan.png", "vehicle", "full", None),
    # The boat and sub tablet: the user's grey maritime frame (user,
    # 2026-12-24, art/boat_tablet: "device for boats and subs"), day and his
    # own night art.
    ("boat", "boat_frame.png", "boat", "full", None),
    ("flight", "flight_large.png", "flight", "full", None),
    ("phone", "phone_frame_round.png", "phone", "landscape", None),
    ("flightPhone", "flight_phone.png", "flight_phone", "landscape", None),
    ("airLeft", "air_bezel_left.png", "air_left", "portrait", None),
    ("airRight", "air_bezel_right.png", "air_right", "portrait", None),
    ("airArrowsLeft", "air_bezel_arrows_left.png", "air_arrows_left", "portrait", None),
    ("airArrowsRight", "air_bezel_arrows_right.png", "air_arrows_right", "portrait", None),
    # THE ATAK DEVICES (user, 2026-12-24: tacbft_atak): the two phones. No ATAK
    # tablet (user, 2026-12-24: "There should be no such thing as that").
    ("atakS20", "atak_s20.png", "atak_s20", "landscape", None),
    ("atakJugg", "atak_jugg.png", "atak_jugg", "landscape", None),
]

# Frames with no NET words printed under their keys: nothing is taken off the
# art there (blank_words would smear the bezel under each key).
NO_WORDS = {"atakS20", "atakJugg", "vehicle", "boat"}

# Frames whose screen fills the whole hole (owner, 2026-12-24, the ATAK:
# "gaps ... between the case and the screen"): the canvas is the smallest
# rectangle of the ratio that covers the hole, the overflow under the case, and
# no recess band is painted. The hole is written too (hole[]), so the shell
# keeps its content inside the opening.
COVER = {"atakS20", "atakJugg"}

# Not redrawn: rectangles the old generator measured (fractions of 2048 x 2048).
LEGACY = {
    "uav": {
        "png": "uav.png",
        "class": "full",
        "body": [0.002930, 0.226562, 0.994141, 0.546387],
        "hole": [0.105957, 0.264160, 0.750977, 0.474609],
        "keys": [
            ("F1", [0.867676, 0.350586, 0.028320, 0.028320]),
            ("F2", [0.867676, 0.393066, 0.028320, 0.028320]),
            ("F3", [0.867676, 0.436035, 0.028320, 0.027832]),
            ("F4", [0.867676, 0.478516, 0.028320, 0.027832]),
            ("LEFT", [0.867676, 0.521484, 0.028320, 0.027344]),
            ("RIGHT", [0.867676, 0.563477, 0.028320, 0.027832]),
        ],
    },
    "rdc": {
        "png": "rdc.png",
        "class": "full",
        "body": [0.024414, 0.210938, 0.951172, 0.577637],
        "hole": [0.145996, 0.297363, 0.710938, 0.419922],
        "keys": [
            ("F1", [0.898438, 0.440430, 0.046387, 0.046387]),
            ("F2", [0.898438, 0.494141, 0.043945, 0.043945]),
            ("F3", [0.899902, 0.543945, 0.048340, 0.048340]),
            ("F4", [0.895508, 0.596680, 0.051758, 0.051758]),
            ("LEFT", [0.033203, 0.324219, 0.087891, 0.087891]),
            ("RIGHT", [0.874512, 0.317383, 0.097656, 0.097656]),
        ],
    },
}


def pow2(n):
    p = 1
    while p < n:
        p *= 2
    return p


def body_px(img, cap_h):
    """The device's bounding box in pixels, [x, y, w, h]."""
    box = img.getchannel("A").point(lambda a: 255 if a >= ALPHA_MIN else 0).getbbox()
    x0, y0, x1, y1 = box
    h = y1 - y0
    if cap_h is not None:
        h = min(h, cap_h)
    return [x0, y0, x1 - x0, h]


def fit_canvas(hole, ratio, cover=False):
    """The largest rectangle of the ratio centred in the hole, [x, y, w, h] in px;
    with cover, the smallest centred one that covers the hole."""
    hx, hy, hw, hh = hole
    if (hw / hh > ratio) != cover:
        w, h = hh * ratio, hh
    else:
        w, h = hw, hw / ratio
    return [hx + (hw - w) / 2, hy + (hh - h) / 2, w, h]


def paint_bands(img, hole, canvas):
    """The hole outside the canvas, in the recess colour."""
    hx, hy, hw, hh = [int(round(v)) for v in hole]
    cx0 = int(round(canvas[0]))
    cy0 = int(round(canvas[1]))
    cx1 = int(round(canvas[0] + canvas[2]))
    cy1 = int(round(canvas[1] + canvas[3]))
    bands = [
        (hx, hy, cx0, hy + hh),
        (cx1, hy, hx + hw, hy + hh),
        (cx0, hy, cx1, cy0),
        (cx0, cy1, cx1, hy + hh),
    ]
    for x0, y0, x1, y1 in bands:
        if x1 > x0 and y1 > y0:
            img.paste(RECESS, (x0, y0, x1, y1))


def blank_words(img, keys_px):
    """Takes the word under each key off the art, row by row: what is there
    becomes the bezel beside it, left to right."""
    px = img.load()
    rects = [k for _, k in keys_px]
    for kx, ky, kw, kh in rects:
        foot = ky + kh
        # Down to the next key in the same column, if that comes first.
        below = [r[1] for r in rects if r[1] >= foot - 1 and abs(r[0] - kx) < kw / 2]
        y1 = min([foot + WORD_H * kh] + [b + WORD_OVER * kh for b in below] + [img.size[1]])
        x0 = int(round(kx + kw / 2 - WORD_HALF_W * kw))
        x1 = int(round(kx + kw / 2 + WORD_HALF_W * kw))
        for y in range(int(round(foot - WORD_OVER * kh)), int(round(y1))):
            sides = []
            for x in (x0 - WORD_SIDE_PX, x1 + 1):
                cols = [px[x + i, y] for i in range(WORD_SIDE_PX)]
                sides.append([sum(c[i] for c in cols) / WORD_SIDE_PX for i in range(4)])
            for x in range(x0, x1 + 1):
                t = (x - x0) / max(1, x1 - x0)
                px[x, y] = tuple(int(round(sides[0][i] + (sides[1][i] - sides[0][i]) * t)) for i in range(4))


def key_edge(key, screen):
    """Which edge of the screen a key sits on, from where its centre is."""
    kx, ky, kw, kh = key
    sx, sy, sw, sh = screen
    cx, cy = kx + kw / 2, ky + kh / 2
    if cx >= sx + sw:
        return "right"
    if cx <= sx:
        return "left"
    if cy >= sy + sh:
        return "bottom"
    return "top"


def night(img, keys_px):
    """The night copy: the body dimmed and greyed, each key's legend lit from
    behind in KEY_GLOW with a halo round it. The alpha is untouched."""
    a = np.asarray(img, dtype=np.float32)
    rgb, alpha = a[..., :3], a[..., 3:]
    lum = rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    grey = lum[..., None]
    out = (grey + (rgb - grey) * NIGHT_SAT) * NIGHT_DIM

    h, w = lum.shape
    lit = np.zeros((h, w), dtype=np.float32)
    halo = np.zeros((h, w), dtype=np.float32)
    for kx, ky, kw, kh in [k for _, k in keys_px]:
        half = min(kw, kh) * (0.5 - KEY_INSET)
        cx, cy = kx + kw / 2, ky + kh / 2
        x0, x1 = int(round(cx - half)), int(round(cx + half))
        y0, y1 = int(round(cy - half)), int(round(cy + half))
        if x1 <= x0 or y1 <= y0:
            continue
        inner = lum[y0:y1, x0:x1]
        cap = float(np.median(inner))
        weight = np.clip((inner - cap - LEGEND_FROM) / (LEGEND_FULL - LEGEND_FROM), 0, 1)
        lit[y0:y1, x0:x1] = np.maximum(lit[y0:y1, x0:x1], weight)

        # The halo, blurred inside the whole key so it reaches the rim.
        bx0, by0 = int(kx), int(ky)
        bx1, by1 = int(round(kx + kw)), int(round(ky + kh))
        mask = Image.fromarray((lit[by0:by1, bx0:bx1] * 255).astype(np.uint8), "L")
        blur = np.asarray(mask.filter(ImageFilter.GaussianBlur(max(1.0, HALO_R * kh))), dtype=np.float32) / 255
        halo[by0:by1, bx0:bx1] = np.maximum(halo[by0:by1, bx0:bx1], blur)

    glow = np.array(KEY_GLOW, dtype=np.float32)
    out = out + glow * np.clip(halo * HALO_GAIN, 0, 1)[..., None]
    out = out + (glow - out) * lit[..., None]
    out = np.clip(out, 0, 255)
    return Image.fromarray(np.concatenate([out, alpha], axis=-1).astype(np.uint8), "RGBA")


def to_paa(img, name, tmp):
    png = os.path.join(tmp, name + ".png")
    img.save(png)
    paa = os.path.join(DATA, name + ".paa")
    if os.path.exists(paa):
        os.remove(paa)
    subprocess.run(["hemtt", "utils", "paa", "convert", png, paa], check=True)


def build(name, img, hole_px, ratio, body, keys_px, tmp, paa_name, night_img=None):
    """Pads, paints, converts; returns the class's fields. A hand-made night
    frame (night_img, <art>_night.png beside the day art; user, 2026-12-24)
    is used as it is, else the night copy is made from the day art."""
    tw, th = img.size
    canvas = fit_canvas(hole_px, ratio, name in COVER)
    pw, ph = pow2(tw), pow2(th)

    def prepare(im):
        paint_bands(im, hole_px, canvas)
        if (pw, ph) != (tw, th):
            padded = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
            padded.paste(im, (0, 0))
            im = padded
        return im

    img = prepare(img)
    to_paa(img, paa_name, tmp)
    to_paa(prepare(night_img) if night_img is not None else night(img, keys_px), paa_name + "_night", tmp)

    def frac(r):
        return [r[0] / pw, r[1] / ph, r[2] / pw, r[3] / ph]

    screen = frac(canvas)
    keys = []
    for kname, kpx in keys_px:
        kf = frac(kpx)
        keys.append((kname, key_edge(kf, frac(hole_px)), kf))
    return {
        "frame": paa_name,
        "aspect": pw / ph,
        "body": frac(body),
        "screen": screen,
        "hole": frac(hole_px) if name in COVER else None,
        "keys": keys,
        "canvas_px": canvas,
    }


def fmt(v):
    return "{" + ", ".join("%.6f" % x for x in v) + "}"


def write_class(lines, cls, d, dclass):
    lines.append("class %s {" % cls)
    lines.append("    frame = QPATHTOF(data\\%s.paa);" % d["frame"])
    lines.append("    frameNight = QPATHTOF(data\\%s_night.paa);" % d["frame"])
    lines.append('    deviceClass = "%s";' % dclass)
    lines.append("    aspect = %s;" % ("%.6f" % d["aspect"]).rstrip("0").rstrip("."))
    lines.append("    body[] = %s;" % fmt(d["body"]))
    lines.append("    screen[] = %s;" % fmt(d["screen"]))
    if d.get("hole") is not None:
        lines.append("    hole[] = %s;" % fmt(d["hole"]))
    keys = ", ".join('{"%s", "%s", %s}' % (k, e, fmt(r)[1:-1]) for k, e, r in d["keys"])
    lines.append("    keys[] = {%s};" % keys)
    lines.append("};")


def main():
    if shutil.which("hemtt") is None:
        sys.exit("hemtt is not on PATH")
    with open(os.path.join(FRAMES, "frames_layout.json"), encoding="utf-8") as f:
        layout = json.load(f)

    built = {}
    with tempfile.TemporaryDirectory() as tmp:
        for cls, png, paa, dclass, cap in DEVICES:
            entry = layout[png]
            img = Image.open(os.path.join(FRAMES, png)).convert("RGBA")
            tw, th = img.size
            if [tw, th] != entry["texture"]:
                sys.exit("%s: texture %sx%s, layout says %s" % (png, tw, th, entry["texture"]))
            hole = entry["screen_px"]
            cap_h = None if cap is None else round(cap * hole[2])
            body = body_px(img, cap_h)
            keys = []
            for k in KEY_ORDER:
                if k in entry["keys"]:
                    x, y, w, h = entry["keys"][k]
                    keys.append((k, [x * tw, y * th, w * tw, h * th]))
            if cls not in NO_WORDS:
                blank_words(img, keys)
            night_png = os.path.join(FRAMES, png[:-len(".png")] + "_night.png")
            night_img = None
            if os.path.exists(night_png):
                night_img = Image.open(night_png).convert("RGBA")
                if list(night_img.size) != [tw, th]:
                    sys.exit("%s: night art %sx%s, day art %sx%s" % (night_png, night_img.size[0], night_img.size[1], tw, th))
            d = build(cls, img, hole, RATIO[dclass], body, keys, tmp, paa, night_img)
            built[cls] = (d, dclass)
            print("%-14s hole %s -> canvas %.1f x %.1f (%.4f)" % (
                cls, hole, d["canvas_px"][2], d["canvas_px"][3], d["canvas_px"][2] / d["canvas_px"][3]))

        for cls, spec in LEGACY.items():
            src = os.path.join(ART, spec["png"])
            if not os.path.exists(src):
                subprocess.run(["hemtt", "utils", "paa", "convert",
                                os.path.join(DATA, cls + ".paa"), src], check=True)
            img = Image.open(src).convert("RGBA")
            tw, th = img.size

            def px(r):
                return [r[0] * tw, r[1] * th, r[2] * tw, r[3] * th]

            keys = [(k, px(r)) for k, r in spec["keys"]]
            d = build(cls, img, px(spec["hole"]), RATIO[spec["class"]], px(spec["body"]), keys, tmp, cls)
            built[cls] = (d, spec["class"])
            print("%-14s legacy -> canvas %.1f x %.1f" % (cls, d["canvas_px"][2], d["canvas_px"][3]))

    lines = [
        "// GENERATED by tools/gen_devices.py - do not edit.",
        "// frameNight is the same device at night, keys lit (FUNC(frameTexture) picks).",
        "// Per frame texture, as fractions of its canvas, x y w h:",
        "//   aspect   the texture's width over its height (1 square, 2 for 4096 x 2048):",
        "//            the shell draws it at that shape",
        "//   body[]   the device itself inside the transparent padding - what",
        "//            the shell fits to the screen",
        "//   screen[] the screen: the largest rectangle of the class's exact ratio",
        "//            (full 16:10, landscape 16:7, portrait 3:5) centred in the hole;",
        "//            the rest of the hole is painted the recess colour",
        "//   keys[]   each key printed on the frame: name, the screen edge it sits",
        "//            on, x y w h",
        "//   deviceClass  full, landscape or portrait: the rows switch on it",
        "",
    ]
    order = [c for c, *_ in DEVICES] + list(LEGACY)
    for cls in order:
        d, dclass = built[cls]
        write_class(lines, cls, d, dclass)
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
