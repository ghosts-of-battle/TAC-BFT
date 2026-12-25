import sys, math
out = sys.argv[1]
INK, QUIET, EDGE, ACC, RED, LINE, BG = '#1f1e1d', '#6b6a66', '#8a8880', '#2a78d6', '#c8372d', '#3a3f4a', '#0f1620'
W2 = '#e8eef5'
p = ["<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 760 700' font-family='Segoe UI, Arial, sans-serif' font-size='9.5'>", "<rect width='760' height='700' fill='#ffffff'/>"]
def t(x, y, w, size=9.5, bold=False, fill=W2, a='start'): p.append(f"<text x='{x:.1f}' y='{y:.1f}' font-size='{size}' font-weight='{600 if bold else 400}' fill='{fill}' text-anchor='{a}'>{w}</text>")
def r(x, y, w, h, c=LINE, fill='none', op=1, sw=1, rx=2): p.append(f"<rect x='{x:.1f}' y='{y:.1f}' width='{w:.1f}' height='{h:.1f}' rx='{rx}' fill='{fill}' fill-opacity='{op}' stroke='{c}' stroke-width='{sw}'/>")
def band(p0, p1, p2, w0, w1, col, dash=False, sc=1):
    n = 24; pts = [((1-s)**2*p0[0]+2*(1-s)*s*p1[0]+s*s*p2[0], (1-s)**2*p0[1]+2*(1-s)*s*p1[1]+s*s*p2[1]) for s in [i/n for i in range(n+1)]]
    L, R = [], []
    for i, (x, y) in enumerate(pts):
        a, b = pts[max(i-1,0)], pts[min(i+1,n)]; dx, dy = b[0]-a[0], b[1]-a[1]; d = math.hypot(dx,dy); ux, uy = dx/d, dy/d; nx, ny = -uy, ux
        w = w0+(w1-w0)*i/n; L.append((x+nx*w/2, y+ny*w/2)); R.append((x-nx*w/2, y-ny*w/2))
    hw = w1*1.8; x, y = pts[-1]
    poly = L + [(x+nx*hw/2, y+ny*hw/2), (x+ux*hw*1.1, y+uy*hw*1.1), (x-nx*hw/2, y-ny*hw/2)] + R[::-1]
    da = f" stroke-dasharray='{5*sc} {3*sc}'" if dash else ""
    p.append(f"<polygon points='{' '.join(f'{a:.1f},{b:.1f}' for a,b in poly)}' fill='{col}' fill-opacity='0.3' stroke='{col}' stroke-width='{1.25*sc}'{da}/>")
t(24, 26, 'BFT view: the marker card as a bar on the right, with map tools, draw and axis', 15, True, INK)
y0, H = 44, 630
mx, mw = 24, 450; r(mx, y0, mw, H, EDGE, '#c9d6e3', 1, 1.25, 4)
t(mx+10, y0+18, 'BFT MAP', 10, True, '#41505f')
r(mx+mw-82, y0+6, 76, 20, '#9fb3c8', W2, 1, 1, 2); t(mx+mw-44, y0+20, 'SHOW ALL', 9, True, '#2a78d6', 'middle')
band((mx+60, y0+460), (mx+130, y0+250), (mx+310, y0+220), 46, 20, ACC); t(mx+150, y0+350, 'AXIS STEEL', 10.5, True, INK)
band((mx+420, y0+90), (mx+350, y0+100), (mx+330, y0+190), 30, 14, RED, True); t(mx+300, y0+76, 'ENEMY CATK', 10.5, True, RED)
bx, bw = 484, 252
p.append(f"<rect x='{bx}' y='{y0}' width='{bw}' height='{H}' fill='{BG}' stroke='{EDGE}' stroke-width='1.25'/>")
p.append(f"<rect x='{bx}' y='{y0}' width='{bw}' height='22' fill='#cfe0f0'/>"); t(bx+10, y0+15, 'MARK', 10, True, INK); t(bx+bw-10, y0+15, '00851 12184', 10, False, INK, 'end')
def grid(y, labels, cols, sel=None, red=()):
    cw = (bw-16-(cols-1)*3)/cols
    for i, lab in enumerate(labels):
        x = bx+8+(i%cols)*(cw+3); yy = y+(i//cols)*21
        on = lab == sel
        r(x, yy, cw, 18, '#2a3340', W2 if on else '#141c27', 1, 1, 1)
        t(x+cw/2, yy+12.5, lab, 8.5, on, INK if on else ('#ff6b5b' if lab in red else W2), 'middle')
    return y + ((len(labels)-1)//cols+1)*21

def glyph(kind, cx, cy, c='#e8eef5'):
    sw = 1.4; S = 7
    L = lambda x1,y1,x2,y2: p.append(f"<line x1='{x1:.1f}' y1='{y1:.1f}' x2='{x2:.1f}' y2='{y2:.1f}' stroke='{c}' stroke-width='{sw}'/>")
    C = lambda rr, fill='none': p.append(f"<circle cx='{cx:.1f}' cy='{cy:.1f}' r='{rr}' fill='{fill}' stroke='{c}' stroke-width='{sw}'/>")
    if kind=='CENTRE': C(S); C(2, c); L(cx, cy-S-3, cx, cy-S+2); L(cx, cy+S-2, cx, cy+S+3); L(cx-S-3, cy, cx-S+2, cy); L(cx+S-2, cy, cx+S+3, cy)
    elif kind=='RULER': p.append(f"<rect x='{cx-9}' y='{cy-3}' width='18' height='6' fill='none' stroke='{c}' stroke-width='{sw}' transform='rotate(-30 {cx} {cy})'/>")
    elif kind=='PROTRACTOR': p.append(f"<path d='M{cx-8} {cy+4} A8 8 0 0 1 {cx+8} {cy+4} Z' fill='none' stroke='{c}' stroke-width='{sw}'/>"); L(cx, cy+4, cx+4, cy-3)
    elif kind=='GRID':
        for k in (-4, 4): L(cx+k, cy-8, cx+k, cy+8); L(cx-8, cy+k, cx+8, cy+k)
    elif kind=='VIEWSHED': p.append(f"<path d='M{cx-8} {cy+6} L {cx+8} {cy-4} A 10 10 0 0 1 {cx+8} {cy+8} Z' fill='{c}' fill-opacity='0.3' stroke='{c}' stroke-width='{sw}'/>"); C(0)
    elif kind=='ROUTE': p.append(f"<polyline points='{cx-8},{cy+6} {cx-2},{cy-2} {cx+3},{cy+3} {cx+8},{cy-6}' fill='none' stroke='{c}' stroke-width='{sw}'/>")
    elif kind=='RINGS': C(3); C(6); C(9)
    elif kind=='LOS': p.append(f"<circle cx='{cx-7}' cy='{cy+4}' r='2' fill='{c}'/>"); L(cx-7, cy+4, cx+8, cy-5); p.append(f"<circle cx='{cx+8}' cy='{cy-5}' r='2' fill='none' stroke='{c}' stroke-width='{sw}'/>")
    elif kind=='GO TO GRID': p.append(f"<path d='M{cx} {cy+9} C {cx-7} {cy+1}, {cx-7} {cy-8}, {cx} {cy-8} C {cx+7} {cy-8}, {cx+7} {cy+1}, {cx} {cy+9} Z' fill='none' stroke='{c}' stroke-width='{sw}'/>"); C(2)
    elif kind=='CLEAR': p.append(f"<path d='M{cx-6} {cy-6} L {cx+6} {cy-6} L {cx+5} {cy+8} L {cx-5} {cy+8} Z' fill='none' stroke='#ff6b5b' stroke-width='{sw}'/>"); L(cx-8, cy-6, cx+8, cy-6)
    elif kind=='LINE': L(cx-9, cy+6, cx+9, cy-6)
    elif kind=='SQUARE': p.append(f"<rect x='{cx-7}' y='{cy-7}' width='14' height='14' fill='none' stroke='{c}' stroke-width='{sw}'/>")
    elif kind=='CIRCLE': C(8)
    elif kind=='FREE': p.append(f"<path d='M{cx-9} {cy+4} C {cx-6} {cy-8}, {cx-2} {cy+8}, {cx+1} {cy-2} S {cx+7} {cy-6}, {cx+9} {cy+3}' fill='none' stroke='{c}' stroke-width='{sw}'/>")
    elif kind=='MARKER': p.append(f"<path d='M{cx} {cy+9} C {cx-7} {cy+1}, {cx-7} {cy-8}, {cx} {cy-8} C {cx+7} {cy-8}, {cx+7} {cy+1}, {cx} {cy+9} Z' fill='{c}' fill-opacity='0.35' stroke='{c}' stroke-width='{sw}'/>")
    elif kind=='PHASE LINE': p.append(f"<path d='M{cx-9} {cy+3} Q {cx-3} {cy-6} {cx+2} {cy+1} T {cx+9} {cy-2}' fill='none' stroke='{c}' stroke-width='1.8'/>")
    elif kind=='BOUNDARY': p.append(f"<line x1='{cx-9}' y1='{cy}' x2='{cx+9}' y2='{cy}' stroke='{c}' stroke-width='{sw}' stroke-dasharray='4 2'/>"); L(cx, cy-5, cx, cy+5)
    elif kind=='AXIS': p.append(f"<polygon points='{cx-9},{cy+4} {cx+2},{cy+4} {cx+2},{cy+8} {cx+9},{cy} {cx+2},{cy-8} {cx+2},{cy-4} {cx-9},{cy-4}' fill='none' stroke='{c}' stroke-width='{sw}'/>")
    elif kind=='AREA': p.append(f"<polygon points='{cx-8},{cy-3} {cx-1},{cy-8} {cx+8},{cy-4} {cx+6},{cy+7} {cx-5},{cy+7}' fill='{c}' fill-opacity='0.2' stroke='{c}' stroke-width='{sw}'/>")
    elif kind=='POINT': p.append(f"<path d='M{cx-5} {cy+8} L {cx-5} {cy-8} L {cx+7} {cy-4} L {cx-5} {cy}' fill='none' stroke='{c}' stroke-width='{sw}'/>")
    elif kind=='BACK': p.append(f"<path d='M{cx+7} {cy+6} A 7 7 0 1 0 {cx-6} {cy-2}' fill='none' stroke='{c}' stroke-width='{sw}'/>"); p.append(f"<polygon points='{cx-9},{cy-6} {cx-3},{cy-6} {cx-6},{cy+1}' fill='{c}'/>")
    elif kind=='DONE': p.append(f"<polyline points='{cx-7},{cy} {cx-2},{cy+6} {cx+8},{cy-6}' fill='none' stroke='{c}' stroke-width='1.8'/>")
    elif kind=='DELETE': L(cx-6, cy-6, cx+6, cy+6); L(cx+6, cy-6, cx-6, cy+6)
def igrid(y, labels, cols, red=(), sel=None):
    cw = (bw-16-(cols-1)*3)/cols; h = 32
    for i, lab in enumerate(labels):
        x = bx+8+(i%cols)*(cw+3); yy = y+(i//cols)*(h+3)
        r(x, yy, cw, h, '#2a78d6' if lab==sel else '#2a3340', '#1d3550' if lab==sel else '#141c27', 1, 2 if lab==sel else 1, 1)
        if lab:
            glyph(lab, x+cw/2, yy+12, '#ff6b5b' if lab in red else W2)
            t(x+cw/2, yy+28, lab if len(lab) < 11 else 'GO TO', 7.5, False, '#ff6b5b' if lab in red else '#b9c6d3', 'middle')
    return y + ((len(labels)-1)//cols+1)*(h+3)
def head(y, s): t(bx+8, y+10, s, 8.5, True, '#8fa3b8'); return y+14
y = y0+28
y = head(y, 'MAP TOOLS')
y = igrid(y, ['CENTRE','RULER','PROTRACTOR','GRID','VIEWSHED','ROUTE','RINGS','LOS','GO TO GRID','','','CLEAR'], 4, red=('CLEAR',))
y = head(y+3, 'DRAW')
y = igrid(y, ['LINE','SQUARE','CIRCLE','FREE','MARKER'], 5, sel='MARKER')
y = head(y+3, 'TAG  (after a line or shape)')
y = grid(y, ['NONE','PHASE LN','LOA','BOUNDARY','ROUTE'], 5, 'NONE')
y += 4; p.append(f"<line x1='{bx+8}' y1='{y}' x2='{bx+bw-8}' y2='{y}' stroke='#2a3340'/>"); y += 6
y = grid(y, ['BASIC','MIL','BLU','OPF','IND','CIV','FLAG','Ghost','AXIS'], 5, 'AXIS')
iw = (bw-16-15)/6
for i, (col, dash) in enumerate([(ACC, False), (ACC, True), (RED, False), (RED, True)]):
    x = bx+8+i*(iw+3); r(x, y+2, iw, iw*0.8, '#2a3340', '#141c27', 1, 1, 1)
    band((x+5, y+2+iw*0.8-6), (x+iw*0.35, y+2+iw*0.25), (x+iw-11, y+2+iw*0.3), 6, 3.5, col, dash, 0.6)
for i in range(4, 6): r(bx+8+i*(iw+3), y+2, iw, iw*0.8, '#2a3340', '#141c27', 1, 1, 1)
y += iw*0.8 + 8
t(bx+bw/2, y+8, '1 / 1', 9, False, '#8fa3b8', 'middle'); y += 14
t(bx+8, y+9, 'COLOUR', 8.5, True, '#8fa3b8'); y += 12
sides = [('BLUFOR','#00A8DC'),('OPFOR','#FF3031'),('INDEP','#00E26E'),('UNKNOWN','#FFFF00')]
sw4 = (bw-16-9)/4
for i, (lab, c) in enumerate(sides):
    x = bx+8+i*(sw4+3); r(x, y, sw4, 16, '#2a3340', c, 1, 2 if i == 0 else 1, 1); t(x+sw4/2, y+11.5, lab, 8.5, True, '#000000', 'middle')
y += 20
cols = ['#000000','#000000','#808080','#e00000','#804000','#e07000','#e0d000','#80a060','#00c000','#0000e0','#e000e0','#ffffff','#80d0ff','#ff8080','#90f090','#600090','#ffff70','#c04020']
sw = (bw-16-16)/9
for i, c in enumerate(cols):
    x = bx+8+(i%9)*(sw+2); yy = y+(i//9)*(sw*0.6+3); r(x, yy, sw, sw*0.6, '#2a3340', c, 1, 1, 1)
y += 2*(sw*0.6+3) + 3
y = grid(y, ['S','M','L','&lt;','000°','&gt;'], 6, 'M')
y += 2; r(bx+8, y, bw-16, 18, '#2a3340', '#141c27', 1, 1, 1); t(bx+14, y+12.5, 'TEXT', 8.5, False, '#8fa3b8'); y += 23
y = grid(y, ['MY MAP','SQUAD','PLATOON','C2','FIRES','AIR'], 6, 'C2')
y += 3
pw = (bw-19)/2
r(bx+8, y, pw, 20, '#2a78d6', '#2a78d6', 1, 1, 1); t(bx+8+pw/2, y+14, 'PLACE', 9.5, True, INK, 'middle')
r(bx+11+pw, y, pw, 20, '#cfe0f0', 'none', 1, 1, 1); t(bx+11+pw*1.5, y+14, 'CANCEL', 9.5, True, W2, 'middle')
y += 26
t(24, 692, 'New: MAP TOOLS and DRAW (LINE, SQUARE, CIRCLE, FREE, MARKER; MARKER default) on top, TAG row, AXIS tab, main colours first. Icons are placeholders.', 9.5, False, QUIET)
p.append('</svg>')
open(f'{out}/bft_draw_bar.svg','w',encoding='utf-8').write('\n'.join(p)); print(y)
