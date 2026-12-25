"""Draws the TAC-BFT billboards (user, 2026-12-13: "make bilboards use the ghost
branding but put TAC//BFT on them"): Ghost's brown board and logo, as ghost's
tools/gen_signs.py draws it, with TAC//BFT over the title.

NO APP IS NAMED on a key (user, 2026-12-13: "no hard coded apps"): what a key
opens is the player's pick. The words are the default keys in the code. When one of these changes, change the
board and run this again:
  addons/devices/script_component.hpp    KEY_LAYOUT_TABLE
  addons/devices/initSettings.inc.sqf    the key layout, the flight panels
  addons/devices/XEH_postInit.sqf        what each key does

Writes:
  art/signs/<name>.png            the sources
  addons/signs/data/<name>.paa    what addons/signs/CfgVehicles.hpp shows

Run from the repo root: python tools/gen_signs.py
"""
import json
import os
import random
import subprocess

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "signs")
DATA = os.path.join(ROOT, "addons", "signs", "data")
FRAMES = os.path.join(ROOT, "art", "devices", "frames")
LOGO = os.path.join(ART, "ghost_logo.png")

W, H = 2048, 1024

# Ghost's palette (ghost addons/media/images/sign_style_guide.json).
BROWN_MARGIN = (0x42, 0x24, 0x14)
BROWN_FACE = (0x48, 0x29, 0x18)
FRAME_PALE = (0xE6, 0xE6, 0xE9)
EMBER = (0xDE, 0x5C, 0x30)
AMBER = (0xE9, 0xA6, 0x3C)
BONE = (0xEE, 0xE8, 0xDC)
SLATE = (0x9C, 0xAA, 0xBA)
WOOD_RULE = (0x78, 0x5A, 0x3C)
WARN = (0xD0, 0x6A, 0x4A)
SCREEN = (0xD9, 0xD6, 0xCC)  # a device's map, as the old device boards have it
SCREEN_LINE = (0xB9, 0xB6, 0xAC)

F_BLACK = r"C:\Windows\Fonts\ariblk.ttf"
F_BOLD = r"C:\Windows\Fonts\arialbd.ttf"
F_REG = r"C:\Windows\Fonts\arial.ttf"
F_MONO = r"C:\Windows\Fonts\consolab.ttf"

MARGIN = 96
RIGHT = W - MARGIN
EYEBROW_Y, TITLE_Y, SUBLINE_Y = 72, 140, 262
DIVIDER_Y, ROWS_Y = 336, 372
FOOTER_DIV_Y, FOOTER_Y = 876, 900
BODY_BOTTOM = FOOTER_DIV_Y - 12
BADGE = 252

PRODUCT = "TAC//BMS"
OWNER = "GHOSTS OF BATTLE"
PICK = "Pick your apps on the tablet: MENU > SETTINGS > KEYS"
CONTROLS = "Change any key: ESC > Options > Controls > Configure Addons > TAC-BMS"

FILLS = {
    "app": (WARN, BONE),
    "arrow": (FRAME_PALE, BROWN_FACE),
    "watch": (SLATE, BROWN_FACE),
    "tic": (AMBER, BROWN_FACE),
    "radio": (WOOD_RULE, BONE),
    "none": (BROWN_MARGIN, SLATE),
}


def font(path, size):
    return ImageFont.truetype(path, size)


def width(d, text, f):
    return d.textlength(text, font=f)


def fitted(d, text, path, size, room):
    """The face at `size`, or smaller when the text is wider than its room."""
    while size > 18 and width(d, text, font(path, size)) > room:
        size -= 1
    return font(path, size)


def put(d, x, cy, text, path, size, fill, room=W, align="left"):
    """One line of text, its capitals centred on cy."""
    f = fitted(d, text, path, size, room)
    w = width(d, text, f)
    x = {"left": x, "right": x - w, "center": x - w / 2}[align]
    d.text((x, cy + f.getbbox("H")[3] / 2 - f.getbbox("H")[1] / 2), text, font=f, fill=fill, anchor="ls")
    return x + w


def board(title, sub, foot):
    im = Image.new("RGB", (W, H), BROWN_MARGIN)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([14, 14, 2034, 1010], radius=26, fill=FRAME_PALE)
    d.rounded_rectangle([30, 30, 2018, 994], radius=18, fill=BROWN_FACE)
    # The wood grain, seeded so a rebuild matches.
    grain = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grain)
    rnd = random.Random(7)
    for _ in range(260):
        x, y, ln = rnd.randint(40, W - 40), rnd.randint(40, H - 40), rnd.randint(60, 320)
        gd.line([(x, y), (x + rnd.randint(-6, 6), min(y + ln, H - 36))],
                fill=rnd.choice([(0, 0, 0, 10), (0, 0, 0, 14), (200, 210, 180, 6)]), width=rnd.randint(1, 3))
    im = Image.alpha_composite(im.convert("RGBA"), grain).convert("RGB")
    d = ImageDraw.Draw(im)
    logo = Image.open(LOGO).convert("RGBA").resize((BADGE, BADGE), Image.LANCZOS)
    im.paste(logo, (RIGHT - BADGE, 62), logo)

    x = put(d, MARGIN, EYEBROW_Y + 30, PRODUCT, F_BLACK, 60, AMBER)
    put(d, x + 32, EYEBROW_Y + 30, OWNER, F_BOLD, 40, EMBER)
    room = RIGHT - MARGIN - BADGE - 48
    put(d, MARGIN, TITLE_Y + 62, title.upper(), F_BLACK, 92, BONE, room)
    put(d, MARGIN, SUBLINE_Y + 26, sub, F_BOLD, 42, SLATE, room)
    d.line([(MARGIN, DIVIDER_Y), (RIGHT, DIVIDER_Y)], fill=FRAME_PALE, width=4)
    d.line([(MARGIN, FOOTER_DIV_Y), (RIGHT, FOOTER_DIV_Y)], fill=WOOD_RULE, width=3)
    put(d, MARGIN, FOOTER_Y + 22, foot, F_BOLD, 38, SLATE, RIGHT - MARGIN)
    return im, d


def key_cell(d, x, y, w, h, num, caption, group):
    """A key: its own legend over what it does."""
    bg, ink = FILLS[group]
    d.rounded_rectangle([x, y, x + w, y + h], radius=12, fill=bg)
    lines = caption.split("\n")
    size, step = 24, 27
    num_h = 52 if num else 0
    top = y + (h - num_h - step * len(lines)) / 2
    if num:
        put(d, x + w / 2, top + num_h / 2 - 2, num, F_BLACK, 44, ink, w - 8, "center")
    for i, line in enumerate(lines):
        put(d, x + w / 2, top + num_h + step * (i + 0.5), line, F_BOLD, size, ink, w - 10, "center")


# The F keys boards (user, 2026-12-24: "label that for single device, phone
# device, handheld device ... then make a second sign for dual devices"; the
# ATAK's own). Each is the F row, then a row per modifier, then notes.
WATCH_TIC = [("F9", "WATCH\nBACK", "watch"), ("F10", "WATCH\nNEXT", "watch"), ("F11", "TROOPS IN\nCONTACT", "tic")]
SHIFT_WATCH = [("WATCH\nOPTION", "watch"), ("WATCH\nLIGHT", "watch")]
CTRL_ROWS = [
    ("CTRL +", "first radio", [("CH %d" % i, "radio") for i in range(1, 9)]),
    ("CTRL + SHIFT +", "second radio", [("CH %d" % i, "radio") for i in range(1, 9)]),
]


def f_board(title, sub, plain, rows, notes):
    im, d = board(title, sub, CONTROLS)
    label_w, gap, group_gap = 250, 10, 30
    groups = [4, 4, 2, 1]
    n = sum(groups)
    kw = (RIGHT - MARGIN - label_w - gap * (n - len(groups)) - group_gap * (len(groups) - 1)) / n
    xs, x = [], MARGIN + label_w
    for g in groups:
        for _ in range(g):
            xs.append(x)
            x += kw + gap
        x += group_gap - gap
    top_h, row_h, row_gap = 140, 72, 10
    y = ROWS_Y - 12
    put(d, MARGIN, y + top_h / 2, "PRESS", F_BOLD, 34, EMBER)
    for x, (num, caption, group) in zip(xs, plain):
        key_cell(d, x, y, kw, top_h, num, caption, group)
    y += top_h + row_gap
    for label, note, cells in rows:
        put(d, MARGIN, y + row_h / 2 - (15 if note else 0), label, F_BOLD, 32, EMBER, label_w - 14)
        if note:
            put(d, MARGIN, y + row_h / 2 + 18, note, F_REG, 26, BONE, label_w - 14)
        for x, cell in zip(xs, cells):
            if cell:
                key_cell(d, x, y, kw, row_h, "", cell[0], cell[1])
        y += row_h + row_gap
    for line in notes:
        put(d, MARGIN, y + 16, line, F_REG, 28, BONE, RIGHT - MARGIN)
        y += 36
    return im


def f_keys():
    """One device: the handhelds and single panels, and the tablet's own row."""
    plain = [("F1", "APP 1", "app"), ("F2", "APP 2", "app"), ("F3", "APP 3", "app"), ("F4", "APP 4", "app"),
             ("F5", "ZOOM\nIN", "arrow"), ("F6", "ZOOM\nOUT", "arrow"), ("F7", "LEFT\nYES", "arrow"),
             ("F8", "RIGHT\nNO", "arrow")] + WATCH_TIC
    rows = [
        ("SHIFT +", "", [("TABLET\nAPP %d" % i, "app") for i in (5, 6, 7, 8)]
         + [("PICK\nUP", "arrow"), ("PICK\nDOWN", "arrow"), ("REPLIES\nOFF", "arrow"), ("REPLIES\nON", "arrow")]
         + SHIFT_WATCH),
    ] + CTRL_ROWS + [
        ("TABLET", "full screen, vehicle", [None] * 4
         + [("SCROLL\nUP", "arrow"), ("SCROLL\nDOWN", "arrow"), ("PREV APP\nYES", "arrow"), ("NEXT APP\nNO", "arrow")]),
    ]
    return f_board("F keys: one device", "BMS Handheld, BMS Flight Handheld, BMS Flight Panel",
                   plain, rows, ["Hold F7 / F8 for a quick look at the app you set. YES / NO only while a question is up."])


def f_keys_dual():
    """Two flight panels: F1-F8 the app on the F-key panel (user, 2026-12-24:
    "the message reader with the arrow keys"), Shift + F1 / F2 and Alt + F1-F4
    the map on the other. No notes: the Alt row takes their room."""
    plain = [("F%d" % i, "APP %d" % i, "app") for i in range(1, 5)] + [
        ("F5", "UP", "arrow"), ("F6", "DOWN", "arrow"),
        ("F7", "BACK\nYES", "arrow"), ("F8", "DEEPER\nNO", "arrow")] + WATCH_TIC
    rows = [
        ("SHIFT +", "", [("MAP\nZOOM IN", "arrow"), ("MAP\nZOOM OUT", "arrow"), ("PREV\nAPP", "app"), ("NEXT\nAPP", "app")]
         + [("PICK\nUP", "arrow"), ("PICK\nDOWN", "arrow"), ("REPLIES\nOFF", "arrow"), ("REPLIES\nON", "arrow")]
         + SHIFT_WATCH),
        ("ALT +", "the map", [("ZOOM\nOUT", "arrow"), ("ZOOM\nIN", "arrow"), ("LAYER", "arrow"), ("MAP KEY\nAPP", "arrow")]),
    ] + CTRL_ROWS
    return f_board("F keys: two flight panels", "BMS Flight Panels (Left) / (Right): the F keys on that side",
                   plain, rows, [])


def f_keys_atak():
    """The ATAK: the radios on F1-F4, apps from their icons."""
    plain = [("F1", "RADIO 1\nCH BACK", "radio"), ("F2", "RADIO 1\nCH NEXT", "radio"),
             ("F3", "RADIO 2\nCH BACK", "radio"), ("F4", "RADIO 2\nCH NEXT", "radio"),
             ("F5", "ZOOM\nIN", "arrow"), ("F6", "ZOOM\nOUT", "arrow"), ("F7", "LEFT\nYES", "arrow"),
             ("F8", "RIGHT\nNO", "arrow")] + WATCH_TIC
    rows = [("SHIFT +", "", [None] * 8 + SHIFT_WATCH)] + CTRL_ROWS
    return f_board("F keys: ATAK", "ATAK S20, ATAK S23, ATAK Tablet", plain, rows, [
        "Two radio chips on the screen: first radio over second. Apps open from their icons.",
        "F1-F4: with TFAR or ACRE. F3 / F4: with an LR or a second radio.",
        "F7 / F8 step along the top icons. YES / NO only while a question is up.",
    ])


def key_list(d, x0, x1, y, blocks, size=34, step=45):
    """Headed lists: what it does on the left, its key on the right."""
    for heading, items in blocks:
        put(d, x0, y + 20, heading.upper(), F_BOLD, size + 4, EMBER, x1 - x0)
        y += step + 4
        for label, key in items:
            kw = width(d, key, font(F_MONO, size)) if key else 0
            put(d, x0, y + step / 2 - 4, label, F_REG, size, BONE, x1 - x0 - kw - 20)
            put(d, x1, y + step / 2 - 4, key, F_MONO, size, AMBER, align="right")
            y += step
        y += 14


def numpad():
    im, d = board("Numpad", "The same keys on the numpad, Num Lock on",
                  "Turn it on: Addon Options > TAC-BMS Player: Device keys > Key layout, then restart the mission")
    keys = {
        "1": ("APP 1", "app"), "2": ("APP 2", "app"), "3": ("APP 3", "app"), "4": ("APP 4", "app"),
        "5": ("UP", "arrow"), "6": ("DOWN", "arrow"), "7": ("LEFT\nYES", "arrow"), "8": ("RIGHT\nNO", "arrow"),
        "9": ("WATCH\nBACK", "watch"), "0": ("WATCH NEXT", "watch"),
    }
    layout = {
        "NUM": (0, 0, 1, 1), "/": (1, 0, 1, 1), "*": (2, 0, 1, 1), "-": (3, 0, 1, 1),
        "7": (0, 1, 1, 1), "8": (1, 1, 1, 1), "9": (2, 1, 1, 1), "+": (3, 1, 1, 2),
        "4": (0, 2, 1, 1), "5": (1, 2, 1, 1), "6": (2, 2, 1, 1),
        "1": (0, 3, 1, 1), "2": (1, 3, 1, 1), "3": (2, 3, 1, 1), "ENT": (3, 3, 1, 2),
        "0": (0, 4, 2, 1), ".": (2, 4, 1, 1),
    }
    y0, cw, gap = ROWS_Y - 8, 206, 12
    rh = (BODY_BOTTOM - y0 - 4 * gap) / 5
    for label, (c, r, cs, rs) in layout.items():
        caption, group = keys.get(label, ("", "none"))
        bg, ink = FILLS[group]
        x, y = MARGIN + c * (cw + gap), y0 + r * (rh + gap)
        w, h = cs * cw + (cs - 1) * gap, rs * rh + (rs - 1) * gap
        d.rounded_rectangle([x, y, x + w, y + h], radius=12, fill=bg)
        end = put(d, x + 16, y + h / 2, label, F_BLACK, 50 if len(label) < 2 else 30, ink)
        lines = [s for s in caption.split("\n") if s]
        for i, line in enumerate(lines):
            put(d, end + 16, y + h / 2 + (i - (len(lines) - 1) / 2) * 28, line, F_BOLD, 25, ink, x + w - end - 22)
    key_list(d, MARGIN + 4 * cw + 3 * gap + 72, RIGHT, ROWS_Y - 14, [
        ("With Shift", [("Tablet app 5 - 8", "Shift + 1-4"), ("Pick up / down in the page", "Shift + 5 / 6"),
                        ("Replies on / off", "Shift + 8 / 7"), ("Watch option / light", "Shift + 9 / 0")]),
        ("Radio channel 1 - 8", [("First radio", "Ctrl + 1-8"), ("Second radio", "Ctrl + Shift + 1-8")]),
        ("Always", [("Troops in contact", "F11")]),
    ])
    return im


def device_figure(im, d, name, crop, keys, x, y, h, across=False):
    """A device's frame off art/devices/frames, cropped, its screen a plain map,
    and where each key is on the board: its height, or across it."""
    with open(os.path.join(FRAMES, "frames_layout.json"), encoding="utf-8") as fh:
        lay = json.load(fh)[name]
    tex_w, tex_h = lay["texture"]
    frame = Image.open(os.path.join(FRAMES, name)).convert("RGBA")
    face = Image.new("RGBA", frame.size, (0, 0, 0, 0))
    fd = ImageDraw.Draw(face)
    sx, sy, sw, sh = lay["screen_px"]
    fd.rectangle([sx - 4, sy - 4, sx + sw + 4, sy + sh + 4], fill=SCREEN)
    for i in range(1, 12):
        fd.line([(sx + i * 160, sy), (sx + i * 160, sy + sh)], fill=SCREEN_LINE, width=3)
        fd.line([(sx, sy + i * 160), (sx + sw, sy + i * 160)], fill=SCREEN_LINE, width=3)
    face = Image.alpha_composite(face, frame).crop(crop)
    k = h / face.height
    face = face.resize((round(face.width * k), round(h)), Image.LANCZOS)
    im.paste(face, (round(x), round(y)), face)
    if across:
        return x + face.width, [x + ((lay["keys"][n][0] + lay["keys"][n][2] / 2) * tex_w - crop[0]) * k for n in keys]
    return x + face.width, [y + ((lay["keys"][n][1] + lay["keys"][n][3] / 2) * tex_h - crop[1]) * k for n in keys]


def key_rows(d, x, ys, rows, pc_w, name_w, x1, size):
    """Beside a device's printed keys: the key on your keyboard, what it opens
    and what that is."""
    for cy, (pc, name, what) in zip(ys, rows):
        put(d, x, cy, pc, F_MONO, size, AMBER, pc_w - 14)
        put(d, x + pc_w, cy, name, F_BLACK, size - 2, BONE, name_w - 14)
        put(d, x + pc_w + name_w, cy, what, F_REG, size, BONE, x1 - x - pc_w - name_w)


def small_devices():
    im, d = board("Phone and flight panel", "Hold an arrow to look, let go for the BFT", PICK)
    y, h = ROWS_Y - 14, BODY_BOTTOM - ROWS_Y + 16
    x, ys = device_figure(im, d, "side_frame_round.png", (657, 474, 1454, 1569),
                          ["F1", "F2", "F3", "F4", "UP", "DOWN", "LEFT", "RIGHT"], MARGIN, y, h)
    key_rows(d, x + 44, ys, [
        ("F%d" % i, "APP %d" % i, "press: your app.  press again: the BFT") for i in range(1, 5)
    ] + [
        ("F5", "UP", "press: back to the BFT from anywhere"),
        ("F6", "DOWN", "hold: your app.  let go: the BFT"),
        ("F7", "LEFT", "hold: your app.  let go: the BFT"),
        ("F8", "RIGHT", "hold: your app.  let go: the BFT"),
    ], 90, 210, RIGHT, 36)
    put(d, x + 44, y + 22, "YOUR KEY", F_BOLD, 26, EMBER)
    put(d, x + 44, y + h - 22, "Ctrl + End hides the device and shows it again", F_BOLD, 32, SLATE)
    return im


def on_the_map(d, x, cy):
    put(d, x, cy, "ON THE MAP", F_BOLD, 36, EMBER)
    cy += 62
    for head, what in [("HOLD LEFT MOUSE", "the action menu"), ("CLICK THE MAP OR A MARK", "the tap wheel"),
                       ("DRAG", "move the map"), ("WHEEL", "zoom"),
                       ("CROSSHAIR, TOP LEFT", "centre on you and follow")]:
        put(d, x, cy, head, F_BLACK, 30, AMBER, RIGHT - x)
        put(d, x, cy + 38, what, F_REG, 32, BONE, RIGHT - x)
        cy += 86


def tablet():
    im, d = board("The tablet", "Bind Open Tablet yourself, or use the ACE self menu", PICK + "     ESC closes it")
    y, h = ROWS_Y - 16, BODY_BOTTOM - ROWS_Y + 20
    x, ys = device_figure(im, d, "large_frame_round.png", (1430, 570, 1940, 1470),
                          ["F%d" % i for i in range(1, 9)] + ["UP", "DOWN", "LEFT", "RIGHT"], MARGIN, y, h)
    split = 1380
    key_rows(d, x + 30, ys, [
        ("F%d" % i, "APP %d" % i, "your app or map tool.  again: close it") for i in range(1, 5)
    ] + [
        ("Shift + F%d" % i, "APP %d" % (i + 4), "your app or map tool.  again: close it") for i in range(1, 5)
    ] + [
        ("F5", "UP", "zoom in, or scroll up"),
        ("F6", "DOWN", "zoom out, or scroll down"),
        ("F7", "LEFT", "the app before.  a question: yes"),
        ("F8", "RIGHT", "the app after.  a question: no"),
    ], 190, 130, split, 30)
    d.line([(split + 30, ROWS_Y), (split + 30, BODY_BOTTOM - 12)], fill=WOOD_RULE, width=3)
    on_the_map(d, split + 62, ROWS_Y + 20)
    return im


def flight_tablet():
    im, d = board("Flight tablet", "In an aircraft, Open Tablet opens this one", PICK + "     ESC closes it")
    names = ["F%d" % i for i in range(1, 9)] + ["UP", "DOWN", "LEFT", "RIGHT"]
    crop = (128, 1340, 1920, 1690)
    k = (RIGHT - MARGIN) / (crop[2] - crop[0])
    y = ROWS_Y - 18
    xs = device_figure(im, d, "flight_large.png", crop, names, MARGIN, y, (crop[3] - crop[1]) * k, across=True)[1]
    top = y + (crop[3] - crop[1]) * k + 8
    # What to press, under each printed key, in the key's own column.
    press = ["F1", "F2", "F3", "F4", "Shift\n+ F1", "Shift\n+ F2", "Shift\n+ F3", "Shift\n+ F4", "F5", "F6", "F7", "F8"]
    does = ["APP %d" % i for i in range(1, 9)] + ["ZOOM IN", "ZOOM\nOUT", "PREV\nAPP", "NEXT\nAPP"]
    for x, key, what in zip(xs, press, does):
        lines = key.split("\n")
        for i, text in enumerate(lines):
            put(d, x, top + 16 + (i + (2 - len(lines)) / 2) * 28, text, F_MONO, 27, AMBER, 130, "center")
        for i, text in enumerate(what.split("\n")):
            put(d, x, top + 80 + i * 28, text, F_BOLD, 27, BONE, 130, "center")
    return im


def flying_devices():
    im, d = board("Flying devices", "BMS Flight Panels (Left) / (Right): the F keys on that side", PICK)
    y, w = ROWS_Y - 10, 900
    crop = (52, 575, 1996, 1472)
    h = w * (crop[3] - crop[1]) / (crop[2] - crop[0])
    device_figure(im, d, "flight_phone.png", crop, [], MARGIN, y, h)
    put(d, MARGIN, BODY_BOTTOM - 24, "One flight phone, or two flight panels", F_BOLD, 34, SLATE, w)
    x = MARGIN + w + 56
    key_list(d, x, RIGHT, ROWS_Y - 14, [
        ("Flight phone", [("Your apps 1 - 4", "F1 - F4"), ("Zoom in / out", "F5 / F6"),
                          ("Hold to look: your apps", "F7 / F8")]),
        ("Two flight panels", [("Your apps 1 - 4", "F1 - F4"), ("Up, down, back, deeper", "F5 - F8"),
                               ("The app before / after", "Shift + F3 / F4"), ("Map: zoom in / out", "Shift + F1 / F2"),
                               ("Map: layer, app", "Alt + F3 / F4")]),
    ], 34, 46)
    return im


def flight_panels():
    """The two flight panels (user, 2026-12-24: "make a sign for the dual flight
    devices"): both drawn as the (Left) item has them - the F-key panel on the
    left, the map on the right, keys facing each other - and what each key does."""
    im, d = board("Two flight panels", "BMS Flight Panels (Left) / (Right)", PICK)
    y, h = ROWS_Y - 10, 400
    crop = (264, 16, 1784, 2032)
    x0 = MARGIN
    x1, _ = device_figure(im, d, "air_bezel_right.png", crop, [], x0, y, h)
    x2 = x1 + 28
    x3, _ = device_figure(im, d, "air_bezel_arrows_left.png", crop, [], x2, y, h)
    put(d, (x0 + x1) / 2, y + h + 34, "APPS", F_BLACK, 40, EMBER, x1 - x0, "center")
    put(d, (x2 + x3) / 2, y + h + 34, "MAP", F_BLACK, 40, AMBER, x3 - x2, "center")
    put(d, x0, BODY_BOTTOM - 24, "(Left): F keys on the left.  (Right): on the right.", F_BOLD, 30, SLATE, x3 - x0 + 40)
    key_list(d, x3 + 90, RIGHT, ROWS_Y - 14, [
        ("The F-key panel: your apps", [("Messages, flight, reports", "F1 - F3"), ("Up, down, back, read", "F5 - F8"),
                                        ("The app before / after", "Shift + F3 / F4")]),
        ("The map panel: always the map", [("Zoom in / out", "Shift + F1 / F2"), ("Layer on / off (you pick it)", "Alt + F3"),
                                           ("Open an app (you pick it)", "Alt + F4")]),
        ("Radios: chips on both panels", [("First radio, channel 1 - 8", "Ctrl + F1 - F8"),
                                          ("Second radio", "Ctrl + Shift + F1 - F8")]),
    ], 32, 41)
    return im


def apps():
    im, d = board("Your apps", "You pick what every key opens", "The list has every app the loaded mods add")
    mid = W / 2
    key_list(d, MARGIN, mid - 40, ROWS_Y - 10, [
        ("Set your keys", [("1  Open the tablet", ""), ("2  Click MENU, then SETTINGS", ""), ("3  Click KEYS", ""),
                           ("4  Pick the device", ""), ("5  Pick an app for each key", "")]),
        ("Not on a key?  Press MORE", [("The keys change to the next page", "")]),
    ], 37, 53)
    key_list(d, mid + 40, RIGHT, ROWS_Y - 10, [
        ("Each device has its own", [("Tablet", "8 keys"), ("Phone", "4 keys, 3 arrows"),
                                     ("Side devices", "4 keys, 3 arrows"), ("Radio chips", "8 channels")]),
        ("Key labels", [("What each key does, on the screen", ""), ("On or off for each kind of device", "")]),
    ], 37, 53)
    d.line([(mid, ROWS_Y), (mid, BODY_BOTTOM - 10)], fill=WOOD_RULE, width=3)
    return im


def map_tools():
    im, d = board("Marks and lines", "On the tablet's map", "Not on a key?  Press MORE: the keys change to the next page")
    mid = W / 2
    key_list(d, MARGIN, mid - 40, ROWS_Y - 10, [
        ("Drop mark", [("1  Press one of your 8 marks", ""), ("2  Press the map", ""), ("Pick your 8:  SETTINGS, MARKS", "")]),
        ("Range line", [("1  Press NEW LINE", ""), ("2  Press the start:  map or unit", ""), ("3  Press the end:  map or unit", "")]),
    ], 37, 53)
    key_list(d, mid + 40, RIGHT, ROWS_Y - 10, [
        ("Draw", [("1  Pick what it is for", ""), ("2  Pick the side and the icon", ""), ("3  Press the map, then PLACE", "")]),
        ("Map tools", [("Ruler, rings, route, line of sight", ""), ("Press the tool, then the map", ""), ("Press it again to stop", "")]),
    ], 37, 53)
    d.line([(mid, ROWS_Y), (mid, BODY_BOTTOM - 10)], fill=WOOD_RULE, width=3)
    return im


def messages():
    im, d = board("Messages", "TAC//MSG, on the key you gave it", CONTROLS)
    mid = W / 2
    key_list(d, MARGIN, mid - 40, ROWS_Y - 10, [
        ("On the tablet", [("Write one", "NEW"), ("Put a report in it", "+ TEMPLATE"), ("Pick who gets it", "CHANGE"),
                           ("Send it", "SEND"), ("Answer the open one", "QUICK REPLY")]),
        ("From anywhere", [("Troops in contact", "F11")]),
    ], 37, 53)
    key_list(d, mid + 40, RIGHT, ROWS_Y - 10, [
        ("On the phone and flight panels", [("Pick a message", "Shift + F5 / F6"),
                                           ("Replies on the keys", "Shift + F8"), ("Take them off", "Shift + F7")]),
        ("When a question comes in", [("Pick an answer", "F1 - F4"), ("Yes / no", "F7 / F8")]),
    ], 37, 53)
    d.line([(mid, ROWS_Y), (mid, BODY_BOTTOM - 10)], fill=WOOD_RULE, width=3)
    return im


BOARDS = {"f_keys": f_keys, "f_keys_dual": f_keys_dual, "f_keys_atak": f_keys_atak, "numpad": numpad, "small_devices": small_devices, "tablet": tablet,
          "flight_tablet": flight_tablet, "flying_devices": flying_devices, "flight_panels": flight_panels, "apps": apps, "map_tools": map_tools,
          "messages": messages}


def main():
    os.makedirs(DATA, exist_ok=True)
    for name, draw in BOARDS.items():
        png, paa = os.path.join(ART, name + ".png"), os.path.join(DATA, name + ".paa")
        draw().save(png)
        if os.path.exists(paa):
            os.remove(paa)
        subprocess.run(["hemtt", "utils", "paa", "convert", png, paa], check=True, stdin=subprocess.DEVNULL,
                       stdout=subprocess.DEVNULL)
        print(name, os.path.getsize(paa))


if __name__ == "__main__":
    main()
