import sys
from fa_base import *
out = sys.argv[1]
W, H = 1000, 470
p = [f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {W} {H}'>", f"<rect width='{W}' height='{H}' fill='{BG}'/>"]
T(p, 20, 28, 'AIR BOARD: tablet app for C2, JFO and air leads', 16, INK, b=True, mono=False)
T(p, 20, 46, 'Full-class devices. One row per aircraft. Data from each aircraft STATE page and auto reports.', 11, DIM, mono=False)
x0, y0, w, h = 20, 60, 960, 380
R(p, x0, y0, w, h, '#55585e', SCR, 1.5, 6)
T(p, x0+12, y0+20, 'AIR BOARD', 11, BLUE, b=True); T(p, x0+w-12, y0+20, '1547Z   5 aircraft   2 on station', 10, DIM, 'end')
cols = [('CALLSIGN', 0), ('TYPE', 100), ('CREW', 190), ('MISSION', 250), ('STATUS', 340), ('FUEL', 450), ('WEAPONS', 520), ('TOS LEFT', 640), ('TASK', 715), ('LAST', 850)]
for n, cx in cols: T(p, x0+12+cx, y0+46, n, 9, DIM, b=True)
L(p, x0+8, y0+52, x0+w-8, y0+52, '#334')
rows = [
 ('HAWG 1', 'AH-99', '2 P', 'CAS', 'ON STATION', '62%', 'HELL 1  DAGR 6', '18 min', 'NOMAD 1 9-LINE', 'IN 1546Z', AMB),
 ('HAWG 2', 'AH-99', '2 P', 'CAS', 'ON STATION', '33% JOKER', 'HELL 4  DAGR 12', '6 min', '-', 'JOKER 1544Z', AMB),
 ('DUSTOFF', 'UH-80', '2 P', 'MEDEVAC', 'EN ROUTE', '71%', '-', '-', 'LZ BRONZE', 'WHEELS UP 1541Z', INK),
 ('REAPER', 'MQ-4', 'AI', 'ISR', 'ON STATION', '80%', '-', '2:10', 'NAI 3', 'ON STN 1450Z', INK),
 ('LIFT 1', 'CH-67', '2 P', 'LIFT', 'ON GROUND', '95%', '-', '-', 'PZ IRON  8 PAX', 'WHEELS DN 1530Z', DIM),
]
for i, r in enumerate(rows):
    y = y0+74+i*30
    if i == 0: R(p, x0+8, y-15, w-16, 24, BLUE, 'none', 1, 2)
    for j, (n, cx) in enumerate(cols):
        c = INK
        if j == 4: c = {'ON STATION': GRN, 'EN ROUTE': BLUE, 'ON GROUND': DIM}[r[4]]
        if j == 5 and 'JOKER' in r[5]: c = AMB
        if j == 9: c = r[10]
        T(p, x0+12+cx, y, r[j], 9.5, c, b=(j == 0))
# map strip and actions
R(p, x0+8, y0+238, 600, 100, '#334', '#121a20', 1, 2); T(p, x0+16, y0+254, 'MAP: hooked aircraft and its task', 9, DIM)
C(p, x0+200, y0+300, 4, BLUE, BLUE); T(p, x0+190, y0+320, 'HAWG 1', 9, BLUE)
L(p, x0+200, y0+300, x0+340, y0+280, AMB, 1, '4 3'); p.append(f"<polygon points='{x0+340},{y0+272} {x0+348},{y0+280} {x0+340},{y0+288} {x0+332},{y0+280}' fill='none' stroke='{RED}'/>"); T(p, x0+352, y0+283, 'TGT 0633 3961', 9, RED)
for i, k in enumerate(['MESSAGE', 'TASK', 'SET MISSION', 'HOOK ON MAP', 'SORT', 'FILTER']):
    R(p, x0+620+(i % 2)*165, y0+240+(i//2)*32, 158, 26, BLUE, 'none', 1, 3); T(p, x0+699+(i % 2)*165, y0+257+(i//2)*32, k, 10, BLUE, 'middle')
for i, n in enumerate(['1 AIR', '2 C2', '3 FIRES', '4 SQD']):
    R(p, x0+8+i*80, y0+h-22, 74, 16, '#556', 'none', 1, 1); T(p, x0+45+i*80, y0+h-10, n, 9, INK, 'middle')
T(p, 20, 462, 'Rows come from the aircraft themselves; AI aircraft fill what the game knows. TASK opens a message template addressed to that aircraft.', 10.5, DIM, mono=False)
p.append('</svg>')
open(f'{out}/flight_apps_air_board.svg', 'w', encoding='utf-8').write('\n'.join(p)); print('ok')
