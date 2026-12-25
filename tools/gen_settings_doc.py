"""Write docs/SETTINGS.md: every CBA setting of the mod, read from the
addons' initSettings*.sqf - its name, tab, who sets it, default, values and
description. The same list goes into the game's diary (user, 2026-12-24:
"all settings need to be listed and described in the diary"): a page per
tab in addons/devices/diary_settings.inc.sqf, read by fnc_diary.

    python tools/gen_settings_doc.py

Generated; never edit docs/SETTINGS.md or diary_settings.inc.sqf by hand.
Run it again after a setting changes.
"""

import io
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDONS = os.path.join(ROOT, "addons")
OUT = os.path.join(ROOT, "docs", "SETTINGS.md")
DIARY = os.path.join(ADDONS, "devices", "diary_settings.inc.sqf")
PREFIX = "tacbft"


class Raw(str):
    """An expression the reader could not work out: kept as written."""


# The apps and map tools a key setting can open, id -> name, and the built-in
# list its default index counts in (devices SOFT_KEY_*, set by main()).
KEY_NAMES = {}
SOFT_NAMES = []


def read(path):
    with io.open(path, encoding="utf-8-sig") as f:
        return f.read().replace("\r\n", "\n")


def defines_of(text):
    out = {}
    lines = text.split("\n")
    i = 0
    while i < len(lines):
        line = lines[i]
        m = re.match(r"\s*#define\s+([A-Za-z_]\w*)(\s|$)(.*)", line)
        if m and not re.match(r"\s*#define\s+\w+\(", line):
            body = m.group(3)
            while body.endswith("\\") and i + 1 < len(lines):
                i += 1
                body = body[:-1] + " " + lines[i]
            body = strip_comments(body).strip()
            out[m.group(1)] = body
        i += 1
    return out


def all_defines():
    found = {}
    paths = []
    for dirpath, _, files in os.walk(ADDONS):
        for name in files:
            if name.endswith(".hpp"):
                paths.append(os.path.join(dirpath, name))
    for path in sorted(paths):
        for key, value in defines_of(read(path)).items():
            found.setdefault(key, value)
    return found


def component_of(addon_dir):
    path = os.path.join(addon_dir, "script_component.hpp")
    if os.path.exists(path):
        m = re.search(r"#define\s+COMPONENT\s+(\w+)", read(path))
        if m:
            return m.group(1)
    return os.path.basename(addon_dir)


def strip_comments(text):
    out, i, n = [], 0, len(text)
    while i < n:
        c = text[i]
        if c == '"' or c == "'":
            j = i + 1
            while j < n:
                if text[j] == c:
                    if j + 1 < n and text[j + 1] == c:
                        j += 2
                        continue
                    break
                j += 1
            out.append(text[i:j + 1])
            i = j + 1
        elif text.startswith("//", i):
            while i < n and text[i] != "\n":
                i += 1
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            i = n if j < 0 else j + 2
        else:
            out.append(c)
            i += 1
    return "".join(out)


def expand(text, comp, defines):
    def egvar(m, quoted):
        name = "%s_%s_%s" % (PREFIX, m.group(1).strip(), m.group(2).strip())
        return '"%s"' % name if quoted else name

    for _ in range(8):
        before = text
        text = re.sub(r"\bQEGVAR\(\s*(\w+)\s*,\s*(\w+)\s*\)", lambda m: egvar(m, True), text)
        text = re.sub(r"\bEGVAR\(\s*(\w+)\s*,\s*(\w+)\s*\)", lambda m: egvar(m, False), text)
        text = re.sub(r"\bQGVAR\(\s*(\w+)\s*\)", lambda m: '"%s_%s_%s"' % (PREFIX, comp, m.group(1)), text)
        text = re.sub(r"\bGVAR\(\s*(\w+)\s*\)", lambda m: "%s_%s_%s" % (PREFIX, comp, m.group(1)), text)
        text = re.sub(r"\bQUOTE\(([^()]*)\)", lambda m: '"%s"' % m.group(1).strip(), text)

        def obj(m):
            word = m.group(0)
            if word in defines and defines[word] != "":
                return defines[word]
            return word

        text = re.sub(r"(?<![\w\"'])[A-Z][A-Z0-9_]+\b(?!\s*\()", obj, text)
        if text == before:
            break
    return text


class Parser:
    def __init__(self, text, env):
        self.t = text
        self.i = 0
        self.env = env

    def ws(self):
        while self.i < len(self.t) and self.t[self.i] in " \t\r\n":
            self.i += 1

    def peek(self):
        self.ws()
        return self.t[self.i] if self.i < len(self.t) else ""

    def skip_to_end(self, stops):
        """Raw text to the next top-level stop character."""
        start, depth = self.i, 0
        while self.i < len(self.t):
            c = self.t[self.i]
            if c in "\"'":
                self.string()
                continue
            if c in "[{(":
                depth += 1
            elif c in "]})":
                if depth == 0:
                    break
                depth -= 1
            elif depth == 0 and c in stops:
                break
            self.i += 1
        return Raw(self.t[start:self.i].strip())

    def string(self):
        q = self.t[self.i]
        j = self.i + 1
        out = []
        while j < len(self.t):
            if self.t[j] == q:
                if j + 1 < len(self.t) and self.t[j + 1] == q:
                    out.append(q)
                    j += 2
                    continue
                break
            out.append(self.t[j])
            j += 1
        self.i = j + 1
        return "".join(out)

    def block(self):
        start, depth = self.i, 0
        while self.i < len(self.t):
            c = self.t[self.i]
            if c in "\"'":
                self.string()
                continue
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    self.i += 1
                    break
            self.i += 1
        return Raw(self.t[start:self.i])

    def array(self):
        self.i += 1
        items = []
        while True:
            c = self.peek()
            if c == "]":
                self.i += 1
                return items
            if c == "":
                return items
            items.append(self.expr())
            if self.peek() == ",":
                self.i += 1

    def primary(self):
        c = self.peek()
        if c in "\"'":
            return self.string()
        if c == "[":
            return self.array()
        if c == "{":
            return self.block()
        if c == "(":
            self.i += 1
            value = self.expr()
            if self.peek() == ")":
                self.i += 1
            return value
        m = re.compile(r"-?\d+(\.\d+)?(e-?\d+)?").match(self.t, self.i)
        if m:
            self.i = m.end()
            text = m.group(0)
            return float(text) if ("." in text or "e" in text) else int(text)
        m = re.compile(r"[A-Za-z_]\w*").match(self.t, self.i)
        if m:
            word = m.group(0)
            if word == "true":
                self.i = m.end()
                return True
            if word == "false":
                self.i = m.end()
                return False
            if word == "format":
                self.i = m.end()
                if self.peek() == "[":
                    args = self.array()
                    if args and isinstance(args[0], str) and not isinstance(args[0], Raw):
                        out = args[0]
                        for n, a in reversed(list(enumerate(args[1:], 1))):
                            out = out.replace("%%%d" % n, show(a))
                        return out
                    return Raw("format " + show(args))
            if word in self.env:
                self.i = m.end()
                return self.env[word]
        return None

    def postfix(self, value):
        # The two the settings use: LIST apply {_x # N} and LIST find X.
        while isinstance(value, list):
            m = re.compile(r"\s*(apply|find)\b").match(self.t, self.i)
            if not m:
                break
            self.i = m.end()
            if m.group(1) == "apply":
                self.peek()
                code = self.block()
                pick = re.search(r"_x\s*#\s*(\d+)", code)
                if not pick:
                    return None
                n = int(pick.group(1))
                value = [v[n] if isinstance(v, list) and len(v) > n else None for v in value]
            else:
                item = self.primary()
                value = value.index(item) if item in value else -1
        return value

    def expr(self):
        start = self.i
        value = self.postfix(self.primary())
        while value is not None and self.peek() == "+":
            self.i += 1
            right = self.primary()
            if isinstance(value, str) and isinstance(right, str):
                value = Raw(value + right) if isinstance(value, Raw) or isinstance(right, Raw) else value + right
            elif isinstance(value, list) and isinstance(right, list):
                value = value + right
            else:
                value = None
        nxt = self.peek()
        if value is None or nxt not in (",", "]", ")", ""):
            self.i = start
            return self.skip_to_end(",")
        return value


def show(value):
    if isinstance(value, bool):
        return "on" if value else "off"
    if isinstance(value, float):
        return ("%g" % value)
    if isinstance(value, list):
        return "[" + ", ".join(show(v) for v in value) + "]"
    return str(value)


def matching(text, i, open_c, close_c):
    depth, n = 0, len(text)
    while i < n:
        c = text[i]
        if c in "\"'":
            j = i + 1
            while j < n:
                if text[j] == c:
                    if j + 1 < n and text[j + 1] == c:
                        j += 2
                        continue
                    break
                j += 1
            i = j + 1
            continue
        if c == open_c:
            depth += 1
        elif c == close_c:
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def setting_blocks(text):
    """(start, end) of each [ ... ] call CBA_fnc_addSetting."""
    out = []
    for m in re.finditer(r"\]\s*call\s+CBA_fnc_addSetting", text):
        end = m.start()
        depth, i = 0, end
        while i >= 0:
            c = text[i]
            if c == "]":
                depth += 1
            elif c == "[":
                depth -= 1
                if depth == 0:
                    break
            i -= 1
        out.append((i, end + 1))
    return out


def loops(text):
    """(body start, body end, rows text) of each { ... } forEach [ ... ]."""
    out = []
    for m in re.finditer(r"\}\s*forEach\s*\[", text):
        close = m.start()
        depth, i = 0, close
        while i >= 0:
            c = text[i]
            if c == "}":
                depth += 1
            elif c == "{":
                depth -= 1
                if depth == 0:
                    break
            i -= 1
        rows_start = m.end() - 1
        rows_end = matching(text, rows_start, "[", "]")
        out.append((i, close + 1, text[rows_start:rows_end + 1]))
    return out


def parse_setting(text, env):
    p = Parser(text, env)
    args = p.array() if p.peek() == "[" else []
    return args


def describe(args, addon):
    get = lambda n, d=None: args[n] if len(args) > n else d
    name, kind, title, cat, value, glob = get(0, ""), get(1, ""), get(2, ""), get(3, ""), get(4), get(5, 0)
    label, tip = (title[0], title[1] if len(title) > 1 else "") if isinstance(title, list) else (title, "")
    tab, sub = (cat[0], cat[1] if len(cat) > 1 else "") if isinstance(cat, list) else (cat, "")
    default, values = "", ""
    if kind == "CHECKBOX":
        default, values = show(value), "on / off"
    elif kind == "LIST" and isinstance(value, list) and len(value) >= 3 and isinstance(value[0], Raw):
        # A list the game builds (the apps and map tools a key can open).
        pick = re.search(r'find\s+"([^"]+)"', str(value[2]))
        if pick:
            default = KEY_NAMES.get(pick.group(1), pick.group(1).replace("tool:", "map tool: ").upper())
        elif isinstance(value[2], int) and 0 <= value[2] < len(SOFT_NAMES):
            default = SOFT_NAMES[value[2]]
        else:
            default = show(value[2])
        values = "any app or map tool"
    elif kind == "LIST" and isinstance(value, list) and len(value) >= 3:
        labels = value[1] if isinstance(value[1], list) else []
        idx = value[2]
        default = show(labels[idx]) if isinstance(idx, int) and 0 <= idx < len(labels) else show(idx)
        values = " / ".join(show(v) for v in labels) if labels else show(value[0])
    elif kind in ("SLIDER", "TIME") and isinstance(value, list) and len(value) >= 3:
        lo, hi, d = value[0], value[1], value[2]
        pct = len(value) > 4 and value[4] is True and kind == "SLIDER" and isinstance(hi, (int, float)) and hi <= 1
        if pct:
            default, values = "%g %%" % (d * 100) if isinstance(d, (int, float)) else show(d), "%s - %s %%" % (show(lo * 100 if isinstance(lo, (int, float)) else lo), show(hi * 100))
        else:
            default, values = show(d), "%s - %s" % (show(lo), show(hi))
    elif kind == "EDITBOX":
        default = '"%s"' % show(value) if isinstance(value, str) and not isinstance(value, Raw) else show(value)
        values = "text"
    elif kind == "COLOR":
        default, values = show(value), "colour"
    else:
        default = show(value)
    who = "Player" if glob in (0, False, None) else "Server"
    return {"addon": addon, "name": show(name), "kind": kind, "label": show(label), "tip": show(tip),
            "tab": show(tab), "sub": show(sub), "default": default, "values": values, "who": who}


def settings_of(addon_dir, defines):
    comp = component_of(addon_dir)
    defines = dict(defines)
    for dirpath, _, files in os.walk(addon_dir):
        for name in sorted(files):
            if name.endswith(".hpp"):
                defines.update(defines_of(read(os.path.join(dirpath, name))))
    found = []
    for fname in sorted(os.listdir(addon_dir)):
        if not (fname.startswith("initSettings") and fname.endswith(".sqf")):
            continue
        source = read(os.path.join(addon_dir, fname))
        local = dict(defines)
        local.update(defines_of(source))
        source = "\n".join(l for l in source.split("\n") if not l.lstrip().startswith("#"))
        text = expand(strip_comments(source), comp, local)
        blocks = setting_blocks(text)
        known = {}
        for m in re.finditer(r"(?m)^\s*private\s+(_\w+)\s*=\s*([^;]+);", text):
            value = Parser(m.group(2), known).expr()
            if not isinstance(value, Raw):
                known[m.group(1)] = value
        in_loop = set()
        for body_start, body_end, rows_text in loops(text):
            body = text[body_start:body_end]
            pm = re.search(r"_x\s+params\s*(\[[^;]*?\])\s*;", body)
            names = []
            if pm:
                names = [n if isinstance(n, str) else (n[0] if n else "") for n in Parser(pm.group(1), {}).array()]
            rows = Parser(rows_text, {}).array()
            inner = [(s, e) for s, e in blocks if body_start <= s and e <= body_end]
            for s, e in inner:
                in_loop.add((s, e))
                for row in rows:
                    env = dict(known)
                    env.update(zip(names, row if isinstance(row, list) else [row]))
                    env["_x"] = row
                    found.append(describe(parse_setting(text[s:e], env), comp))
        for s, e in blocks:
            if (s, e) not in in_loop:
                found.append(describe(parse_setting(text[s:e], known), comp))
    return found


def cell(text):
    return str(text).replace("|", "\\|").replace("\n", " ").strip()


def tab_key(tab):
    m = re.search(r":\s*(\d+)", tab)
    return (0 if "Server" in tab else 1, int(m.group(1)) if m else 99, tab)


def key_names(defines):
    """KEY_NAMES and SOFT_NAMES from the devices' key lists."""
    def listed(name):
        value = Parser(expand(defines.get(name, "[]"), "devices", defines), {}).expr()
        return [show(v) for v in value] if isinstance(value, list) else []
    for ids, names in (("SOFT_KEY_IDS", "SOFT_KEY_NAMES"), ("WALK_KEY_IDS", "WALK_KEY_NAMES"),
                       ("TABLET_KEY_IDS", "TABLET_KEY_NAMES"), ("TOOL_KEY_IDS", "TOOL_KEY_NAMES"),
                       ("LOOK_PAGE_IDS", "LOOK_PAGE_NAMES")):
        KEY_NAMES.update(zip(listed(ids), listed(names)))
    SOFT_NAMES[:] = listed("SOFT_KEY_NAMES")


def main():
    defines = all_defines()
    key_names(defines)
    rows = []
    for name in sorted(os.listdir(ADDONS)):
        path = os.path.join(ADDONS, name)
        if os.path.isdir(path):
            rows.extend(settings_of(path, defines))
    tabs = {}
    for r in rows:
        tabs.setdefault(r["tab"], []).append(r)
    out = ["# TAC-BMS settings", "",
           "Every setting in the mod, by its tab in Addon Options. Generated by `tools/gen_settings_doc.py` from the addons' `initSettings*.sqf`; do not edit by hand.", "",
           "- **Where:** ESC > Options > Addon Options, then the tab named below.",
           "- **Server:** set by the mission or the server, the same for every player.",
           "- **Player:** each player sets their own.",
           "- **Default** is the value with nothing set.", "",
           "%d settings." % len(rows), ""]
    for tab in sorted(tabs, key=tab_key):
        out.append("## " + tab)
        out.append("")
        subs = {}
        for r in tabs[tab]:
            subs.setdefault(r["sub"], []).append(r)
        for sub in subs:
            if sub:
                out.append("### " + sub)
                out.append("")
            out.append("| Setting | Who | Default | Values | What it does | Variable |")
            out.append("|---|---|---|---|---|---|")
            for r in subs[sub]:
                out.append("| %s | %s | %s | %s | %s | `%s` |" % (cell(r["label"]), r["who"], cell(r["default"]), cell(r["values"]), cell(r["tip"]), cell(r["name"])))
            out.append("")
    with io.open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out))
    print("%s: %d settings in %d tabs" % (os.path.relpath(OUT, ROOT), len(rows), len(tabs)))
    write_diary(tabs)


def diary_text(text):
    """A diary line: XML escaped (the diary is structured text), SQF quoted."""
    text = cell(text).replace("\\|", "|")
    text = text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    return text.replace('"', '""')


def write_diary(tabs):
    """The diary's settings pages: the player's tabs first, then the server's."""
    order = sorted(tabs, key=lambda t: (0 if "Player" in t else 1, tab_key(t)))
    pages = []
    for tab in order:
        lines = ["Addon Options > %s." % tab,
                 "Set by the server for everyone." if "Server" in tab else "Your own.", ""]
        sub_seen = None
        for r in tabs[tab]:
            if r["sub"] and r["sub"] != sub_seen:
                if sub_seen is not None:
                    lines.append("")
                lines.append(r["sub"].upper())
                sub_seen = r["sub"]
            what = r["tip"].strip()
            line = "- %s: %s" % (r["label"], what) if what else "- %s." % r["label"]
            if r["default"] != "":
                line += " Default: %s." % r["default"]
            lines.append(line)
        title = "Settings: " + tab.replace("TAC-BMS ", "")
        pages.append((title, lines))
    out = ["// Generated by tools/gen_settings_doc.py from the addons' initSettings*.sqf;",
           "// do not edit by hand. fnc_diary adds a page per Addon Options tab.", "["]
    for i, (title, lines) in enumerate(pages):
        out.append('    ["%s", [' % diary_text(title))
        for j, line in enumerate(lines):
            out.append('        "%s"%s' % (diary_text(line), "," if j < len(lines) - 1 else ""))
        out.append("    ]]%s" % ("," if i < len(pages) - 1 else ""))
    out.append("]")
    with io.open(DIARY, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print("%s: %d pages" % (os.path.relpath(DIARY, ROOT), len(pages)))


if __name__ == "__main__":
    main()
