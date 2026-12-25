"""Copy the TAC-BFT core out to a host mod (jmsb, ghost, DIVINER) under its prefix.

TAC-BFT is the master (docs/PORT.md P3). Host mods keep their own branding and
their own integrations; this only carries the shared core across.

    python tools/sync_out.py <jmsb|ghost|diviner>            dry run: report only
    python tools/sync_out.py <target> --apply                write, with backups
    python tools/sync_out.py <target> --apply --add-addons   also add whole addons the host lacks
    python tools/sync_out.py <target> --apply --add-addon wrist   add only that addon

Rules (docs/PORT.md "Sync"):
- Line merge, not file copy. Each host file is renamed forward to tacbft and
  diffed against TAC-BFT line by line. Equal lines keep the host's own text
  (branding, long names, its own wording); only changed lines are taken from
  TAC-BFT, renamed back to the host prefix.
- Never deletes. Files the host has and TAC-BFT does not are listed.
- Never overwrites a binary the host already has (logos, signs, art differ per
  mod). New binaries are added.
- Host-only files and lines (HOST_ONLY, KEEP_LINES) are never written.
- A host's own integration in a shared file is marked: a line holding `@host`,
  or lines from `@host-begin` to `@host-end` (in a comment). Kept as is, after
  the host line it followed.
- PREP / #include / #define lines that serve the host's own files are kept.
- A host file changed after the last sync (or, before the first sync, after
  TAC-BFT was copied) is a conflict: listed, not written.
- Every overwritten file is backed up to BACKUP_ROOT/<target>/<time>/ first.
"""
import argparse
import datetime
import difflib
import hashlib
import json
import os
import re
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDONS = os.path.join(ROOT, 'addons')
STATE_DIR = os.path.join(ROOT, 'tools', 'sync_state')
GIT_ROOT = os.path.dirname(ROOT)  # the other mods' repos sit beside this one
BACKUP_ROOT = os.path.join(GIT_ROOT, '_tacbft_sync_backup')

# When TAC-BFT was copied from jmsb (Dec 3 2026, 12:20 local). Before a
# target's first sync, a host file newer than this was edited after the copy.
COPY_TIME = datetime.datetime(2026, 12, 3, 12, 20).timestamp()

TEXT_EXT = {'.sqf', '.hpp', '.cpp', '.inc', '.ext', '.h', '.txt', '.md', '.xml', '.csv',
            '.sqm', '.json', '.html', '.toml', '.cfg', '.fsm', '.bikb', '.rhai', ''}

TARGETS = {
    'jmsb': {
        'path': os.path.join(GIT_ROOT, 'jmsb-custom-mod'),
        'prefix': 'jmfsb', 'PREFIX': 'JMFSB', 'Prefix': 'Jmfsb', 'brand': 'JMSB',
        'fwd': [('1st Joint Multi-Functional Strike Battalion', 'TAC-BFT'), ('JMSB', 'TAC-BFT')],
        'rev': [],
    },
    'ghost': {
        'path': os.path.join(GIT_ROOT, 'ghost'),
        'prefix': 'ghost', 'PREFIX': 'GHOST', 'Prefix': 'Ghost', 'brand': 'Ghost',
        'fwd': [('Ghosts of Battle', 'TAC-BFT'), ('Ghost', 'TAC-BFT')],
        'rev': [],
    },
    'diviner': {
        'path': os.path.join(GIT_ROOT, 'DIVINER'),
        'prefix': 'ghostD', 'PREFIX': 'GHOST', 'Prefix': 'Ghost', 'brand': 'Ghosts of Battle',  # macros are GHOST_ (GHOST_CATEGORY)
        # radio_mesh and the mission contract still say ghost_ in DIVINER.
        # Its brand icon kept ghost's name: media\images\Icons\ghosticon.paa.
        'fwd': [('Ghosts of Battle', 'TAC-BFT'), ('ghosticon', 'tacbfticon'), ('ghost_', 'tacbft_'), ('GHOST_', 'TACBFT_')],
        # DIVINER's rule: mission-side globals stay ghost_, never ghostD_.
        'rev': [('tacbfticon', 'ghosticon'), ('tacbft_missionConfig_', 'ghost_missionConfig_'), ('tacbft_radio_', 'ghost_radio_'),
                ('TACBFT_Nets', 'GHOST_Nets')],
    },
}

# Never written, in any host: brand, version, and the ACE requirement (P10 is
# TAC-BFT's; the hosts decide their own).
HOST_ONLY = {
    'main/script_mod.hpp', 'main/script_version.hpp', 'main/config.cpp',
    'compatibility/config.cpp', 'compatibility/README.md', 'compatibility/script_component.hpp',
}
# Whole addons each host owns: art, signs, logos, loading screens, the main
# menu's servers. TAC-BFT's copies are jmsb's art.
HOST_ADDONS = {'media', 'loading', 'main_menu'}
# Host-only when the host has the first file: jmsb/ghost's Aegis vehicle import.
HOST_ONLY_IF = {'vehicle/config.cpp': 'vehicle/imported_config.hpp'}
# Lines the host keeps whatever TAC-BFT says (regex on the host line).
KEEP_LINES = [
    # common/gui.hpp's brand text control: class JMSB / Ghost / TACBFT.
    re.compile(r'^\s*class\s+(TACBFT|JMFSB|JMSB|GHOSTD|GHOST|Ghost|Ghosts of Battle)\s*:\s*RscText\b'),
]


def rename(text, pairs):
    for a, b in pairs:
        text = text.replace(a, b)
    return text


def fwd_pairs(t):
    # Mixed case (CfgTacbftDevices, honourTacbftAdmin) after the brand words,
    # so "Ghosts of Battle" is not read as a prefix.
    return [(t['PREFIX'], 'TACBFT'), (t['prefix'], 'tacbft')] + t['fwd'] + [(t['Prefix'], 'Tacbft')]


def rev_pairs(t):
    return t['rev'] + [('TACBFT', t['PREFIX']), ('tacbft', t['prefix']), ('Tacbft', t['Prefix']), ('TAC-BFT', t['brand'])]


def path_pairs(t):
    return [('TACBFT', t['PREFIX']), ('tacbft', t['prefix'])]


def sha(data):
    return hashlib.sha256(data).hexdigest()


def is_text(path):
    return os.path.splitext(path)[1].lower() in TEXT_EXT


RX_PREP = re.compile(r'^\s*PREP\((\w+)\)')
RX_INCLUDE = re.compile(r'^\s*#include\s+"([^"]+)"')
RX_DEFINE = re.compile(r'^\s*#define\s+(\w+)')


def line_names(lines):
    """The PREP, #include and #define names a file's lines declare."""
    names = set()
    for line in lines:
        for rx in (RX_PREP, RX_INCLUDE, RX_DEFINE):
            m = rx.match(line)
            if m:
                names.add(m.group(1))
    return names


def host_serving(h, i1, i2, extra_names, extra_text, taken):
    """Host lines in h[i1:i2] that serve the host's own files, so the merge keeps them.

    - PREP(x) where the host has functions/fnc_x.sqf and TAC-BFT does not.
    - #include "p" where p is a host-only file.
    - #define NAME (with its continuation lines) where a host-only file of the
      addon names NAME.
    Never one TAC-BFT's version of the file already declares (taken).
    """
    keep = []
    i = i1
    while i < i2:
        line = h[i]
        m = RX_PREP.match(line)
        if m and m.group(1) not in taken and ('fnc_' + m.group(1) + '.sqf').lower() in extra_names:
            keep.append(line)
        m = RX_INCLUDE.match(line)
        if m and m.group(1) not in taken and os.path.basename(m.group(1).replace('\\', '/')).lower() in extra_names:
            keep.append(line)
        m = RX_DEFINE.match(line)
        if m:
            wanted = m.group(1) not in taken and re.search(r'\b' + re.escape(m.group(1)) + r'\b', extra_text)
            block = [line]
            while line.rstrip('\r\n').endswith('\\') and i + 1 < i2:
                i += 1
                line = h[i]
                block.append(line)
            if wanted:
                keep += block
        i += 1
    return keep


def host_blocks(h):
    """Split host lines into the ones the diff sees and the host's marked blocks.

    A line holding `@host` is the host's own integration in a shared file; so is
    every line from one holding `@host-begin` to one holding `@host-end`. Each
    block is put back after the host line it followed (its anchor).
    Returns (clean lines, their indices in h, [(anchor index in h or -1, block lines)]).
    """
    clean, idx, blocks = [], [], []
    i = 0
    while i < len(h):
        line = h[i]
        if '@host-begin' in line:
            j = i
            while j < len(h) and '@host-end' not in h[j]:
                j += 1
            blocks.append((idx[-1] if idx else -1, h[i:j + 1]))
            i = j + 1
            continue
        if '@host' in line:
            blocks.append((idx[-1] if idx else -1, [line]))
            i += 1
            continue
        clean.append(line)
        idx.append(i)
        i += 1
    return clean, idx, blocks


def merge(host_text, core_text, t, extra_names=frozenset(), extra_text=''):
    """Host lines where they match TAC-BFT after the forward rename, TAC-BFT's (renamed back) elsewhere."""
    # Compared without line endings; lines taken from TAC-BFT get the host's
    # (a Windows checkout has CRLF, TAC-BFT LF).
    eol = '\r\n' if '\r\n' in host_text else '\n'
    full = host_text.splitlines(keepends=True)
    h, h_idx, blocks = host_blocks(full)
    hf = [rename(x.rstrip('\r\n'), fwd_pairs(t)) for x in h]
    c = core_text.splitlines(keepends=True)
    ck = [x.rstrip('\r\n') for x in c]
    taken = line_names(rename(x, rev_pairs(t)) for x in ck)
    out = []
    src = []  # per output line, the host index it came from, or None
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, hf, ck, autojunk=False).get_opcodes():
        if tag == 'equal':
            out += h[i1:i2]
            src += h_idx[i1:i2]
        else:
            new = [rename(ck[j], rev_pairs(t)) + (eol if c[j] != ck[j] else '') for j in range(j1, j2)]
            new += host_serving(h, i1, i2, extra_names, extra_text, taken)
            out += new
            src += [None] * len(new)
    for rx in KEEP_LINES:
        keep = [x for x in full if rx.match(x)]
        if keep:
            out = [keep[0] if rx.match(x) else x for x in out]
    # The host's marked blocks, back after their anchor - or after the nearest
    # earlier host line that survived, or at the top.
    for anchor, block in reversed(blocks):
        pos = 0
        for k in range(len(src) - 1, -1, -1):
            if src[k] is not None and src[k] <= anchor:
                pos = k + 1
                break
        if block and not block[-1].endswith('\n'):
            block = block[:-1] + [block[-1] + eol]
        if pos == len(out) and out and not out[-1].endswith('\n'):
            out[-1] += eol
        out[pos:pos] = block
        src[pos:pos] = [None] * len(block)
    return ''.join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('target', choices=sorted(TARGETS))
    ap.add_argument('--apply', action='store_true')
    ap.add_argument('--add-addons', action='store_true')
    ap.add_argument('--add-addon', action='append', default=[], help='add this one addon the host lacks (repeatable)')
    ap.add_argument('--path', help='host repo, overrides the default')
    ap.add_argument('--skip-addon', action='append', default=[], help='leave this addon out of the run (repeatable) - work in progress')
    a = ap.parse_args()

    t = TARGETS[a.target]
    host = a.path or t['path']
    host_addons = os.path.join(host, 'addons')
    state_file = os.path.join(STATE_DIR, a.target + '.json')
    state = json.load(open(state_file, encoding='utf-8')) if os.path.exists(state_file) else {}
    stamp = datetime.datetime.now().strftime('%Y%m%d-%H%M%S')
    backup = os.path.join(BACKUP_ROOT, a.target, stamp)

    report = {k: [] for k in ('write', 'add', 'conflict', 'binary_kept', 'host_only', 'new_addon', 'host_extra')}
    new_state = dict(state)

    for addon in sorted(os.listdir(ADDONS)):
        src_dir = os.path.join(ADDONS, addon)
        if not os.path.isdir(src_dir):
            continue
        if addon in HOST_ADDONS:
            report['host_only'].append(addon + '/ (whole addon)')
            continue
        if addon in a.skip_addon:
            continue
        dst_dir = os.path.join(host_addons, rename(addon, path_pairs(t)))
        if not os.path.isdir(dst_dir) and not a.add_addons and addon not in a.add_addon:
            report['new_addon'].append(addon)
            continue
        core_rels = []
        for dp, _, fs in os.walk(src_dir):
            for f in fs:
                core_rels.append(os.path.relpath(os.path.join(dp, f), ADDONS).replace('\\', '/'))
        core_files = {rename(r, path_pairs(t)).lower() for r in core_rels}
        # The host's own files in this addon: kept, and the merge keeps the
        # PREP / #include / #define lines that serve them.
        extras = []
        if os.path.isdir(dst_dir):
            for dp, _, fs in os.walk(dst_dir):
                for f in fs:
                    rel = os.path.relpath(os.path.join(dp, f), host_addons).replace('\\', '/')
                    if rel.lower() not in core_files:
                        extras.append(rel)
        report['host_extra'] += extras
        extra_names = frozenset(os.path.basename(x).lower() for x in extras)
        extra_text = '\n'.join(open(os.path.join(host_addons, x), encoding='utf-8', errors='ignore').read()
                               for x in extras if is_text(x))
        for rel in core_rels:
            host_rel = rename(rel, path_pairs(t))
            # Addon READMEs: each host regenerates its own (jmsb gen_addon_readmes.py).
            readme = rel.count('/') == 1 and rel.endswith('/README.md')
            if readme or rel in HOST_ONLY or (rel in HOST_ONLY_IF and os.path.exists(os.path.join(host_addons, HOST_ONLY_IF[rel]))):
                report['host_only'].append(rel)
                continue
            src = os.path.join(ADDONS, rel)
            dst = os.path.join(host_addons, host_rel)
            core = open(src, 'rb').read()
            exists = os.path.exists(dst)
            hostb = open(dst, 'rb').read() if exists else b''

            if is_text(src):
                try:
                    core_t = core.decode('utf-8')
                    host_t = hostb.decode('utf-8')
                except UnicodeDecodeError:
                    report['binary_kept'].append(host_rel + ' (not utf-8)')
                    continue
                out = (merge(host_t, core_t, t, extra_names, extra_text) if exists else rename(core_t, rev_pairs(t))).encode('utf-8')
            else:
                if exists:
                    if hostb != core:
                        report['binary_kept'].append(host_rel)
                    continue
                if b'tacbft' in core.lower():
                    report['binary_kept'].append(host_rel + ' (names tacbft inside; not added)')
                    continue
                out = core

            if exists and out == hostb:
                new_state[host_rel] = sha(hostb)
                continue
            if exists:
                known = state.get(host_rel)
                edited = (sha(hostb) != known) if known else (os.path.getmtime(dst) > COPY_TIME)
                if edited:
                    report['conflict'].append(host_rel)
                    continue
            report['write' if exists else 'add'].append(host_rel)
            if a.apply:
                if exists:
                    b = os.path.join(backup, host_rel)
                    os.makedirs(os.path.dirname(b), exist_ok=True)
                    shutil.copy2(dst, b)
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                with open(dst, 'wb') as fh:
                    fh.write(out)
                new_state[host_rel] = sha(out)

    if a.apply:
        os.makedirs(STATE_DIR, exist_ok=True)
        with open(state_file, 'w', encoding='utf-8') as fh:
            json.dump(new_state, fh, indent=0, sort_keys=True)

    print(f"{'APPLIED' if a.apply else 'DRY RUN'}: TAC-BFT -> {a.target} ({host})")
    for k, label in (('write', 'changed'), ('add', 'new files'), ('conflict', 'CONFLICT - host edited after the copy, not written'),
                     ('binary_kept', 'binaries kept as the host has them'), ('host_only', 'host-only, skipped'),
                     ('new_addon', 'addons the host lacks (--add-addons)'), ('host_extra', 'host files TAC-BFT does not have (kept)')):
        print(f"\n== {label}: {len(report[k])}")
        for x in report[k]:
            print('  ' + x)
    if a.apply and (report['write']):
        print(f"\nBackups: {backup}")
    return 0


if __name__ == '__main__':
    sys.exit(main())
