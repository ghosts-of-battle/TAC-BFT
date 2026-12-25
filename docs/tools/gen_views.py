import sys, math
src = open('gen_bar5.py').read()
helpers = src[src.index('INK, QUIET'):src.index("t(24, 26,")]
gsrc = src[src.index('def grid('):src.index('y = y0+28')]
out = sys.argv[1]
FR, HO, NE, UN = '#80E0FF', '#FF8080', '#AAFFAA', '#FFFF80'
FRd, HOd = '#0078a8', '#c8372d'
VIEWS = ['MARKER', 'LINE', 'FREE', 'SQUARE', 'CIRCLE', 'AXIS']
TITLES = {'MARKER': 'MARKER (default): icon, colour, info fields',
          'LINE': 'LINE: press points, right press ends, then tag',
          'FREE': 'FREE: hold and drag, release ends, then tag',
          'SQUARE': 'SQUARE: two corners, then tag',
          'CIRCLE': 'CIRCLE: centre, then edge, then tag',
          'AXIS': 'AXIS tab: 2 to 6 points, right press ends'}
TAGS = {'LINE': (['NONE','PHASE LN','LOA','BOUNDARY','ROUTE','GT LINE','CORRIDOR'], 'PHASE LN'),
        'FREE': (['NONE','PHASE LN','BOUNDARY','ROUTE'], 'ROUTE'),
        'SQUARE': (['NONE','OBJECTIVE','ASSY AREA','KILL BOX','NFA','NO FLY','IMPACT','LZ/PZ','NAMED'], 'OBJECTIVE'),
        'CIRCLE': (['NONE','OBJECTIVE','ROZ','HOLDING','NFA','NO FLY','IMPACT','LZ/PZ','NAMED'], 'ROZ')}
def unit(p, t, r, cx, cy, col, INK, lab='', hi='', dashed=False, info=True):
    da = " stroke-dasharray='4 3'" if dashed else ''
    p.append(f"<rect x='{cx-26}' y='{cy-17}' width='52' height='34' fill='{col}' stroke='{INK}' stroke-width='1.5'{da}/>")
    p.append(f"<line x1='{cx-26}' y1='{cy-17}' x2='{cx+26}' y2='{cy+17}' stroke='{INK}' stroke-width='1.5'/><line x1='{cx-26}' y1='{cy+17}' x2='{cx+26}' y2='{cy-17}' stroke='{INK}' stroke-width='1.5'/>")
    for k in (-8, 0, 8): p.append(f"<circle cx='{cx+k}' cy='{cy-24}' r='2.6' fill='{INK}'/>")
    t(cx-32, cy+5, lab, 11, True, INK, 'end'); t(cx+32, cy+14, hi, 11, True, INK)
    if info:
        t(cx+32, cy-4, 'BIBER', 9, False, INK); t(cx-26, cy+34, '051200ZDEC26', 9, False, INK)
def mapex(v, g, p, t, r, band, INK, QUIET, mx, y0, H):
    if v == 'MARKER':
        unit(p, t, r, 180, 300, FR, INK, '1', 'C')
        cx, cy = 180, 300
        p.append(f"<line x1='{cx}' y1='{cy+17}' x2='{cx}' y2='{cy+46}' stroke='{INK}' stroke-width='1.5'/><line x1='{cx}' y1='{cy+46}' x2='{cx+40}' y2='{cy+46}' stroke='{INK}' stroke-width='1.5'/><polygon points='{cx+40},{cy+42} {cx+48},{cy+46} {cx+40},{cy+50}' fill='{INK}'/>")
        cx, cy = 340, 200
        p.append(f"<polygon points='{cx},{cy-24} {cx+24},{cy} {cx},{cy+24} {cx-24},{cy}' fill='{HO}' stroke='{INK}' stroke-width='1.5'/>")
        unit(p, t, r, 330, 440, FR, INK, '2', 'C', dashed=True, info=False)
        t(330, 480, 'planned / anticipated: dashed frame', 9, False, INK, 'middle')
        t(mx+12, y0+H-14, 'Echelon above, designation left, higher formation and info right, DTG below, HQ staff and direction.', 8.5, False, QUIET)
    elif v == 'LINE':
        pts = [(70, 420), (170, 360), (280, 380), (420, 300)]
        p.append(f"<polyline points='{' '.join(f'{a},{b}' for a,b in pts)}' fill='none' stroke='{FRd}' stroke-width='2.5'/>")
        for a, b in pts: p.append(f"<circle cx='{a}' cy='{b}' r='3.5' fill='#ffffff' stroke='{FRd}' stroke-width='1.5'/>")
        t(80, 412, 'PL BLUE', 11, True, FRd); t(400, 292, 'PL BLUE', 11, True, FRd, 'end')
        t(mx+12, y0+H-14, 'Tag PHASE LINE: name at both ends, crossed = reportable on the C2 board.', 8.5, False, QUIET)
    elif v == 'FREE':
        p.append(f"<path d='M70 470 C 110 400, 150 460, 190 390 S 260 330, 300 360 S 380 300, 430 230' fill='none' stroke='{FRd}' stroke-width='2.5'/>")
        t(200, 380, 'RTE IRON', 11, True, FRd)
        t(mx+12, y0+H-14, 'Free hand, simplified on release. Tag ROUTE.', 8.5, False, QUIET)
    elif v == 'SQUARE':
        r(150, 220, 200, 140, FRd, FR, 0.35, 2, 0); t(250, 296, 'OBJ IRON', 12, True, INK, 'middle')
        t(mx+12, y0+H-14, 'Tag OBJECTIVE: light fill, entered = reportable.', 8.5, False, QUIET)
    elif v == 'CIRCLE':
        p.append(f"<circle cx='250' cy='300' r='110' fill='{UN}' fill-opacity='0.45' stroke='#b0a000' stroke-width='2'/>")
        p.append(f"<line x1='250' y1='300' x2='360' y2='300' stroke='{INK}' stroke-dasharray='4 3'/>"); t(305, 294, '450 m', 9, False, INK, 'middle')
        t(250, 270, 'ROZ 1', 12, True, INK, 'middle'); t(250, 330, '0 - 1500 ft', 9, False, INK, 'middle')
        t(mx+12, y0+H-14, 'Tag ROZ: radius shown while dragging, altitude band set on edit.', 8.5, False, QUIET)
    else:
        band((mx+60, y0+460), (mx+130, y0+250), (mx+310, y0+220), 46, 20, FRd); t(mx+150, y0+350, 'AXIS STEEL', 10.5, True, INK)
        band((mx+420, y0+90), (mx+350, y0+100), (mx+330, y0+190), 30, 14, HOd, True); t(mx+300, y0+76, 'ENEMY CATK', 10.5, True, HOd)
        t(mx+12, y0+H-14, 'Main attack solid blue, counterattack dashed red. S M L set the width.', 8.5, False, QUIET)
for v in VIEWS:
    g = {}
    g['math'] = math; exec(helpers, g); exec(gsrc, g)
    p, t, r, band, grid, igrid, head = g['p'], g['t'], g['r'], g['band'], g['grid'], g['igrid'], g['head']
    INK, EDGE, BG, W2, QUIET = g['INK'], g['EDGE'], g['BG'], g['W2'], g['QUIET']
    t(24, 26, 'BFT bar, ' + TITLES[v], 15, True, INK)
    y0, H = 44, 630; mx, mw = 24, 450
    r(mx, y0, mw, H, EDGE, '#c9d6e3', 1, 1.25, 4); t(mx+10, y0+18, 'BFT MAP', 10, True, '#41505f')
    bx, bw = 484, 252; g['bx'], g['bw'] = bx, bw
    mapex(v, g, p, t, r, band, INK, QUIET, mx, y0, H)
    p.append(f"<rect x='{bx}' y='{y0}' width='{bw}' height='{H}' fill='{BG}' stroke='{EDGE}' stroke-width='1.25'/>")
    p.append(f"<rect x='{bx}' y='{y0}' width='{bw}' height='22' fill='#cfe0f0'/>"); t(bx+10, y0+15, 'MARK', 10, True, INK); t(bx+bw-10, y0+15, '00851 12184', 10, False, INK, 'end')
    y = y0+28
    y = head(y, 'MAP TOOLS')
    y = igrid(y, ['CENTRE','RULER','PROTRACTOR','GRID','VIEWSHED','ROUTE','RINGS','LOS','GO TO GRID','','','CLEAR'], 4, red=('CLEAR',))
    y = head(y+3, 'DRAW')
    y = igrid(y, ['LINE','SQUARE','CIRCLE','FREE','MARKER'], 5, sel=('MARKER' if v == 'AXIS' else v))
    y += 3; p.append(f"<line x1='{bx+8}' y1='{y}' x2='{bx+bw-8}' y2='{y}' stroke='#2a3340'/>"); y += 5
    if v in TAGS:
        labs, sel = TAGS[v]; y = head(y, 'TAG  (' + v + ' tags in this view)'); y = grid(y, labs, 4, sel) + 4
    else:
        y = grid(y, ['BASIC','MIL','BLU','OPF','IND','CIV','FLAG','Ghost','AXIS'], 5, 'AXIS' if v == 'AXIS' else 'MIL')
        iw = (bw-16-15)/6
        for i in range(6):
            x = bx+8+i*(iw+3); r(x, y+2, iw, iw*0.8, '#2a3340', '#141c27', 1, 1, 1)
            if v == 'AXIS' and i < 4:
                col, dash = [(FRd, False), (FRd, True), (HOd, False), (HOd, True)][i]
                band((x+5, y+2+iw*0.8-6), (x+iw*0.35, y+2+iw*0.25), (x+iw-11, y+2+iw*0.3), 6, 3.5, col, dash, 0.6)
            elif v == 'MARKER':
                cx, cy = x+iw/2, y+2+iw*0.4
                r(cx-10, cy-7, 20, 14, '#e8eef5', FR, 1, 1, 0)
                if i == 0: p.append(f"<line x1='{cx-10}' y1='{cy-7}' x2='{cx+10}' y2='{cy+7}' stroke='{INK}'/><line x1='{cx-10}' y1='{cy+7}' x2='{cx+10}' y2='{cy-7}' stroke='{INK}'/>")
                if i == 1: p.append(f"<circle cx='{cx}' cy='{cy}' r='2.5' fill='{INK}'/>")
                if i == 2: p.append(f"<ellipse cx='{cx}' cy='{cy}' rx='6' ry='3' fill='none' stroke='{INK}'/>")
                if i == 3: p.append(f"<line x1='{cx-10}' y1='{cy+7}' x2='{cx+10}' y2='{cy-7}' stroke='{INK}'/>")
        y += iw*0.8 + 6
    t(bx+8, y+9, 'COLOUR', 8.5, True, '#8fa3b8'); y += 12
    sw4 = (bw-16-9)/4
    for i, (lab, c) in enumerate([('BLUFOR','#00A8DC'),('OPFOR','#FF3031'),('INDEP','#00E26E'),('UNKNOWN','#FFFF00')]):
        sel = (3 if v == 'CIRCLE' else 0) == i
        x = bx+8+i*(sw4+3); r(x, y, sw4, 16, '#ffffff' if sel else '#2a3340', c, 1, 2 if sel else 1, 1); t(x+sw4/2, y+11.5, lab, 8.5, True, '#000000', 'middle')
    y += 20
    sw = (bw-16-16)/9
    for i, c in enumerate(['#000000','#808080','#e00000','#804000','#e07000','#e0d000','#80a060','#00c000','#8000c0']): r(bx+8+i*(sw+2), y, sw, sw*0.6, '#2a3340', c, 1, 1, 1)
    y += sw*0.6 + 5
    if v == 'MARKER':
        y = grid(y, ['S','M','L','&lt;','090°','&gt;'], 6, 'M')
        y = head(y+2, 'MODIFIERS (inside) / AMPLIFIERS (outside)')
        y = grid(y, ['MOD 1: -','MOD 2: -'], 2)
        y = grid(y, ['PRESENT','PLANNED','HQ','LOCKED'], 4, 'PRESENT')
        y = grid(y, ['ECH: PLT','+','-','OP: OK'], 4)
        for lab, val in [('DESIG', '1'), ('HIGHER', 'C'), ('INFO', 'BIBER'), ('DTG', '051200ZDEC26')]:
            r(bx+8, y, bw-16, 16, '#2a3340', '#141c27', 1, 1, 1); t(bx+14, y+11.5, lab, 8, False, '#8fa3b8'); t(bx+70, y+11.5, val, 8.5, False, W2); y += 19
    elif v in ('LINE', 'FREE'):
        y = head(y, 'WIDTH / STYLE'); y = grid(y, ['S','M','L','SOLID','DASHED'], 5, 'M')
    elif v in ('SQUARE', 'CIRCLE'):
        y = head(y, 'FILL / STYLE'); y = grid(y, ['0%','25%','50%','SOLID','DASHED'], 5, '25%')
        if v == 'CIRCLE':
            r(bx+8, y, bw-16, 16, '#2a3340', '#141c27', 1, 1, 1); t(bx+14, y+11.5, 'RADIUS', 8, False, '#8fa3b8'); t(bx+70, y+11.5, '450 m', 8.5, False, W2); y += 19
    else:
        y = head(y, 'WIDTH'); y = grid(y, ['S','M','L'], 3, 'L')
    r(bx+8, y+2, bw-16, 18, '#2a3340', '#141c27', 1, 1, 1)
    t(bx+14, y+14.5, {'MARKER':'1 PLT','LINE':'PL BLUE','FREE':'RTE IRON','SQUARE':'OBJ IRON','CIRCLE':'ROZ 1','AXIS':'AXIS STEEL'}[v], 9, False, W2); y += 25
    y = grid(y, ['MY MAP','SQUAD','PLATOON','C2','FIRES','AIR'], 6, {'CIRCLE':'AIR'}.get(v, 'C2'))
    y += 3; pw = (bw-19)/2
    r(bx+8, y, pw, 20, '#2a78d6', '#2a78d6', 1, 1, 1); t(bx+8+pw/2, y+14, 'PLACE', 9.5, True, INK, 'middle')
    r(bx+11+pw, y, pw, 20, '#cfe0f0', 'none', 1, 1, 1); t(bx+11+pw*1.5, y+14, 'CANCEL', 9.5, True, W2, 'middle')
    y += 26
    t(24, 692, 'Double-click any placed item to load it back into the bar and edit. Delete key over it deletes. Icons are placeholders.', 9.5, False, QUIET)
    p.append('</svg>')
    open(f'{out}/bft_bar_{v.lower()}.svg', 'w', encoding='utf-8').write('\n'.join(p)); print(v, round(y))
