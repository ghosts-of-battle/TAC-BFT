# Flight apps mockups: shared drawing helpers
BG, FRAME, SCR, INK, DIM, BLUE, RED, AMB, GRN = '#1c1d20', '#3a3c40', '#0e1317', '#e6edf3', '#8b98a5', '#7fb2ff', '#ff6b5b', '#f2b544', '#3ecf8e'
def T(p, x, y, s, size=11, fill=INK, a='start', b=False, mono=True):
    f = "Consolas, 'Courier New', monospace" if mono else "Segoe UI, Arial, sans-serif"
    s = str(s).replace('&', '&amp;').replace('<', '&lt;')
    p.append(f"<text x='{x:.1f}' y='{y:.1f}' font-family=\"{f}\" font-size='{size}' font-weight='{700 if b else 400}' fill='{fill}' text-anchor='{a}'>{s}</text>")
def R(p, x, y, w, h, st='none', fill='none', sw=1, rx=0, op=1, dash=''):
    d = f" stroke-dasharray='{dash}'" if dash else ''
    p.append(f"<rect x='{x:.1f}' y='{y:.1f}' width='{w:.1f}' height='{h:.1f}' rx='{rx}' fill='{fill}' fill-opacity='{op}' stroke='{st}' stroke-width='{sw}'{d}/>")
def L(p, x1, y1, x2, y2, c=INK, sw=1, dash=''):
    d = f" stroke-dasharray='{dash}'" if dash else ''
    p.append(f"<line x1='{x1:.1f}' y1='{y1:.1f}' x2='{x2:.1f}' y2='{y2:.1f}' stroke='{c}' stroke-width='{sw}'{d}/>")
def C(p, x, y, r, c=INK, fill='none', sw=1, dash='', op=1):
    d = f" stroke-dasharray='{dash}'" if dash else ''
    p.append(f"<circle cx='{x:.1f}' cy='{y:.1f}' r='{r}' fill='{fill}' fill-opacity='{op}' stroke='{c}' stroke-width='{sw}'{d}/>")
def panel(p, x, y, page, keys, nets=True, left=False, fnum=True):
    """Portrait air display, keys on the right. Screen area returned."""
    w, h = 250, 380
    R(p, x, y, w, h, '#55585e', FRAME, 1.5, 10)
    R(p, x+40, y+8, 30, 12, '#666', '#2a2c30', 1, 2); T(p, x+55, y+18, '◀', 9, DIM, 'middle')
    R(p, x+140, y+8, 30, 12, '#666', '#2a2c30', 1, 2); T(p, x+155, y+18, '▶', 9, DIM, 'middle')
    sx, sy, sw, sh = (x+48 if left else x+12), y+28, 190, 340
    R(p, sx, sy, sw, sh, '#000', SCR, 1)
    T(p, sx+sw-6, sy+14, page, 10, BLUE, 'end', True)
    p.append(f"<!-- screen {sx} {sy} -->")
    for i, k in enumerate(keys):
        ky = sy+50+i*78
        kx = x+10 if left else x+212
        R(p, kx, ky-14, 28, 28, '#666', '#2a2c30', 1, 3); T(p, kx+14, ky+4, f'F{i+1}' if fnum else '', 10, INK, 'middle', True)
        if k:
            tw = len(k)*6.2+8
            if left:
                R(p, sx+3, ky-8, tw, 15, BLUE, '#0e1317', 1, 2); T(p, sx+7, ky+3, k, 9.5, BLUE)
            else:
                R(p, sx+sw-tw-3, ky-8, tw, 15, BLUE, '#0e1317', 1, 2); T(p, sx+sw-7, ky+3, k, 9.5, BLUE, 'end')
    if nets:
        for i, n in enumerate(['1 AIR', '2 C2', '3 FIRES', '4 SQD']):
            R(p, sx+4+i*46, sy+sh-17, 43, 13, '#556', 'none', 1, 1); T(p, sx+25+i*46, sy+sh-7, n, 8.5, INK if i else BLUE, 'middle')
    return sx, sy, sw, sh
def strip(p, sx, sy, sw, txt='042° 110kt 400ft'):
    T(p, sx+6, sy+14, txt, 10, INK)
