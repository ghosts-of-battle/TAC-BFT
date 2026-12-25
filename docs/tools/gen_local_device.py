import sys
from fa_base import *
out = sys.argv[1]
W, H = 1180, 600
p = [f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {W} {H}'>", f"<rect width='{W}' height='{H}' fill='{BG}'/>"]
T(p, 20, 28, "Local device: the flight device, one or two at a time (rules from cTab's TAD and FBCB2)", 16, INK, b=True, mono=False)
T(p, 20, 46, 'No new device. Dual screen = two flight devices, keys facing the middle. Small = one floating panel.', 11, DIM, mono=False)
# dual screen
x0, y0 = 20, 64
R(p, x0, y0, 600, 500, '#333', '#0b0b0c', 1, 4)
R(p, x0+90, y0+10, 420, 22, '#444', '#16181b', 1, 2); T(p, x0+300, y0+25, 'HDG 042   ALT 400 ft   SPD 110 kt   VS +0', 10, INK, 'middle')
sx, sy, sw, sh = panel(p, x0+40, y0+44, 'MAP', ['VIEW', 'RANGE', 'HOOK', 'MARK'])
R(p, x0+40, y0+44, 250, 380, BLUE, 'none', 2, 10)
cx, cy = sx+sw/2-15, sy+sh*0.6
for r in (40, 80): C(p, cx, cy, r, '#2c3a44', dash='3 3')
p.append(f"<polygon points='{cx},{cy-8} {cx+6},{cy+7} {cx-6},{cy+7}' fill='{BLUE}'/>")
C(p, cx-50, cy-60, 5, GRN, GRN); T(p, cx-42, cy-57, 'NOMAD', 8.5, GRN)
p.append(f"<polygon points='{cx+40},{cy-90} {cx+47},{cy-83} {cx+40},{cy-76} {cx+33},{cy-83}' fill='none' stroke='{RED}' stroke-width='1.5'/>")
sx, sy, sw, sh = panel(p, x0+310, y0+44, 'TASK', ['READBACK', 'STEER', 'IN', 'ABORT'], nets=False, left=True, fnum=False)
T(p, sx+6, sy+34, 'CAS 9-LINE NOMAD 1', 9.5, AMB, b=True)
for i, l in enumerate(['1 IP HAMMER', '2 HDG 095', '3 DIST 6.2 km', '4 ELEV 120 m', '5 BMP x2', '6 0633 3961', '7 LASER 1688', '8 FRND S 600', '9 EGRESS N']):
    T(p, sx+80, sy+56+i*15, l, 9, INK, b=i in (3, 5))
T(p, sx+80, sy+210, 'STEER IP 096°', 9, BLUE); T(p, sx+80, sy+224, '4.1 km 1:52', 9, BLUE)
R(p, x0+90, y0+436, 420, 20, '#444', '#16181b', 1, 2); T(p, x0+100, y0+450, '> 0633 3961_      scratchpad', 9.5, DIM)
T(p, x0+300, y0+480, 'Keys face the middle. One F1-F4 set: numbers only on the active (blue) device.', 10, DIM, 'middle', mono=False)
T(p, x0, y0+520, 'DUAL SCREEN (full screen). Different page on each. F1-F4 act on the active one; the mouse clicks any key.', 10, DIM, mono=False)
# small
ox, oy, ow, oh = 650, 64, 510, 300
R(p, ox, oy, ow, oh, '#4a6075', '#5b7a96', 1, 4); R(p, ox, oy+oh*0.55, ow, oh*0.45, 'none', '#4d5b3a')
T(p, ox+ow/2-80, oy+60, 'outside view', 11, '#dfe8f0', 'middle', mono=False)
g = ["<g transform='translate(" + str(ox+ow-170) + "," + str(oy+40) + ") scale(0.62)'>"]
q = []
sx, sy, sw, sh = panel(q, 0, 0, 'MAP', ['VIEW', 'RANGE', 'HOOK', 'MARK'])
cx, cy = sx+sw/2-15, sy+sh*0.6
C(q, cx, cy, 50, '#2c3a44', dash='3 3'); q.append(f"<polygon points='{cx},{cy-8} {cx+6},{cy+7} {cx-6},{cy+7}' fill='{BLUE}'/>")
p.extend(g + q + ['</g>'])
T(p, ox, oy+oh+20, 'SMALL. One flight device as a floating panel: drag, resize, keys as now.', 10, DIM, mono=False)
ty = 420
T(p, 650, ty, 'Who gets it', 12, INK, b=True, mono=False)
rows = [('Aircraft', 'Pilot, copilot, gunner. Cabin crew: MAP, MSG, LOAD, THREAT'), ('Ground vehicle', 'Driver, commander, gunner, seats flagged co-driver'), ('Not', 'Passengers in the back, static weapons, parachutes'), ('Leaving the seat', 'Closes; pages and positions are kept')]
for i, (a, b) in enumerate(rows):
    T(p, 650, ty+24+i*20, a, 10, BLUE, mono=False); T(p, 790, ty+24+i*20, b, 10, INK, mono=False)
p.append('</svg>')
open(f'{out}/local_device.svg', 'w', encoding='utf-8').write('\n'.join(p)); print('ok')
