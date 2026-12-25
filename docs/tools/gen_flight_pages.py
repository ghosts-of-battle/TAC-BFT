import sys, math
from fa_base import *
out = sys.argv[1]
W, H = 1120, 470
p = [f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {W} {H}'>", f"<rect width='{W}' height='{H}' fill='{BG}'/>"]
T(p, 20, 28, 'Flight apps: new pages on the air display', 16, INK, b=True, mono=False)
T(p, 20, 46, 'Same portrait frame, F1-F4 soft keys, net chips at the bottom. Content is a placeholder.', 11, DIM, mono=False)
# TASK
sx, sy, sw, sh = panel(p, 20, 70, 'TASK', ['READBACK', 'STEER', 'IN', 'ABORT'])
strip(p, sx, sy, sw)
T(p, sx+6, sy+34, 'CAS 9-LINE  NOMAD 1', 10, AMB, b=True)
for i, l in enumerate(['1 IP  HAMMER', '2 HDG 095  OFFSET L', '3 DIST 6.2 km', '4 ELEV 120 m', '5 BMP x2 IN TREES', '6 0633 3961', '7 MARK  LASER 1688', '8 FRIENDLIES S 600', '9 EGRESS N  ALT 1500']):
    T(p, sx+6, sy+54+i*15, l, 9.5, INK if i not in (3, 5) else '#ffffff', b=i in (3, 5))
T(p, sx+6, sy+200, 'restrictions: run in 080-110', 9.5, DIM)
R(p, sx+6, sy+212, sw-12, 20, AMB, 'none', 1, 2); T(p, sx+sw/2, sy+226, 'TASKED  >  IN  >  CLEARED HOT', 9.5, AMB, 'middle')
T(p, sx+6, sy+252, 'STEER: IP  096°  4.1 km  1:52', 10, BLUE)
T(p, sx+6, sy+270, 'TOT 1545Z', 10, INK)
# STATE
sx, sy, sw, sh = panel(p, 290, 70, 'STATE', ['JOKER', 'BINGO', 'SEND', 'WEAPONS'])
strip(p, sx, sy, sw)
T(p, sx+6, sy+36, 'FUEL', 9, DIM); R(p, sx+6, sy+42, 90, 10, '#556', '#222'); R(p, sx+6, sy+42, 56, 10, 'none', GRN); T(p, sx+100, sy+51, '62%', 10, INK)
T(p, sx+6, sy+68, 'ENDURANCE  41 min  (measured)', 9.5, INK)
L(p, sx+6+90*0.35, sy+40, sx+6+90*0.35, sy+54, AMB, 1.5); L(p, sx+6+90*0.2, sy+40, sx+6+90*0.2, sy+54, RED, 1.5)
T(p, sx+6, sy+84, 'JOKER 35%   BINGO 20%', 9.5, DIM)
T(p, sx+6, sy+106, 'WEAPONS', 9, DIM)
for i, (w, n, c) in enumerate([('20mm', '412', INK), ('DAGR', '6', INK), ('HELLFIRE', '1', AMB), ('FLARE', '24', INK)]):
    T(p, sx+10, sy+122+i*15, w, 9.5, c); T(p, sx+150, sy+122+i*15, n, 9.5, c, 'end')
T(p, sx+6, sy+192, 'DAMAGE', 9, DIM)
for i, (s, c) in enumerate([('ENGINE', GRN), ('MAIN ROTOR', GRN), ('TAIL ROTOR', AMB), ('HYDRAULICS', GRN), ('AVIONICS', GRN), ('FUEL TANK', GRN)]):
    C(p, sx+12+(i % 2)*90, sy+206+(i//2)*15-3, 3.5, c, c); T(p, sx+20+(i % 2)*90, sy+206+(i//2)*15, s, 9, INK)
T(p, sx+6, sy+262, 'ON STATION 12 min  LEFT 18', 9.5, BLUE)
T(p, sx+6, sy+280, 'last sent: STATE 1538Z', 9, DIM)
# AIRSPACE
sx, sy, sw, sh = panel(p, 560, 70, 'AIRSPACE', ['FILTER', 'NEXT', 'MAP', 'REQUEST'])
strip(p, sx, sy, sw)
T(p, sx+6, sy+34, 'NEAR ME   my alt 400 ft', 9.5, DIM)
rows = [('ROZ 1', '0-1500', 'HOT', RED, 'INSIDE'), ('CORR BLUE', '500-2000', 'OPEN', GRN, '1.2 km'), ('NFA OBJ', 'ALL', 'ON', AMB, '3.4 km'), ('KB 07', '0-10000', 'COLD', DIM, '5.0 km'), ('HOLD EAST', '1000-3000', 'OPEN', GRN, '6.8 km')]
for i, (n, b, s, c, d) in enumerate(rows):
    y = sy+52+i*30
    R(p, sx+4, y-11, sw-60, 26, c if i == 0 else '#2a3038', 'none', 1, 2)
    T(p, sx+8, y, n, 9.5, INK, b=True); T(p, sx+8, y+11, b + ' ft', 8.5, DIM)
    T(p, sx+sw-62, y, s, 9, c, 'end'); T(p, sx+sw-62, y+11, d, 8.5, c if i == 0 else DIM, 'end')
R(p, sx+4, sy+210, sw-8, 34, RED, 'none', 1, 2); T(p, sx+8, sy+224, 'IN ROZ 1 (HOT) inside its band', 9.5, RED, b=True); T(p, sx+8, sy+238, 'climb above 1500 or exit west', 9, INK)
# THREAT
sx, sy, sw, sh = panel(p, 830, 70, 'THREAT', ['RANGE', 'FILTER', 'MARK', 'SHARE'])
strip(p, sx, sy, sw)
cx, cy = sx+sw/2-14, sy+150
for r in (40, 80, 110): C(p, cx, cy, r, '#334', dash='3 3')
T(p, cx+112, cy-2, '10', 8, DIM)
p.append(f"<polygon points='{cx},{cy-8} {cx+5},{cy+6} {cx-5},{cy+6}' fill='{BLUE}'/>")
C(p, cx+55, cy-55, 30, RED, RED, 1, '4 2', 0.12); p.append(f"<polygon points='{cx+55},{cy-63} {cx+63},{cy-55} {cx+55},{cy-47} {cx+47},{cy-55}' fill='none' stroke='{RED}'/>"); T(p, cx+55, cy-90, 'SA  4 km', 8.5, RED, 'middle')
for dx, dy in ((-60, -30), (-45, 40)): p.append(f"<polygon points='{cx+dx},{cy+dy-5} {cx+dx+5},{cy+dy} {cx+dx},{cy+dy+5} {cx+dx-5},{cy+dy}' fill='{RED}'/>")
T(p, cx-60, cy-40, 'UAS', 8, RED, 'middle')
L(p, cx, cy, cx+70, cy+45, AMB, 1.5, '5 3'); T(p, cx-10, cy+80, 'LAUNCH 122°', 9, AMB, b=True)
R(p, sx+4, sy+268, sw-8, 32, AMB, 'none', 1, 2); T(p, sx+8, sy+281, 'MISSILE LAUNCH 122° 1546Z', 9.5, AMB, b=True); T(p, sx+8, sy+295, 'MARK sets the bearing line', 9, INK)
T(p, 20, 462, 'TASK: tasking card from MSG with steering.  STATE: own fuel, weapons, damage, joker and bingo.  AIRSPACE: measures by altitude band.  THREAT: air defence, drones, launches.', 10.5, DIM, mono=False)
p.append('</svg>')
open(f'{out}/flight_apps_pages.svg', 'w', encoding='utf-8').write('\n'.join(p)); print('ok')
