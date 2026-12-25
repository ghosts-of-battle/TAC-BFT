# Icons to make for the BFT bar

2026-12-05. Plan only. Goes with `DESIGN_BFT_UI.md` section 14 and `TODO_BFT_DRAW_BAR.md`.

How they are made: our own `.paa` textures from sources in `art/`, the way the buddy star is. Vanilla UI textures where one already fits (noted below). White on transparent so the draw handler can colour them. Tool cells 64x64; symbol parts 256x256 (frames, unit icons, modifiers) so they stay sharp when zoomed.

Already there and not remade: the card's existing tabs (BASIC `hd_`, MIL `mil_`, BLU/OPF/IND `b_`/`o_`/`n_`, CIV, FLAG, Ghost). Those come from `CfgMarkers` through `markerCardCatalog`.

Drawn by code, no texture needed: lines, squares, circles, free hand, axis bands, task graphics on the map, the operational condition bar, the direction of movement arrow, the HQ staff, the text amplifiers.

## 1. Tool cells (15)

| Row | Icon | Picture | Vanilla to try first |
|---|---|---|---|
| MAP TOOLS | CENTRE | Crosshair in a circle | — |
| MAP TOOLS | RULER | Ruler at 30° | — |
| MAP TOOLS | PROTRACTOR | Half circle with a needle | — |
| MAP TOOLS | GRID | 3x3 grid | — |
| MAP TOOLS | VIEWSHED | Eye with a cone | — |
| MAP TOOLS | ROUTE | Zig-zag line with dots | — |
| MAP TOOLS | RINGS | Three rings | — |
| MAP TOOLS | LOS | Two points and a line | — |
| MAP TOOLS | GO TO GRID | Map pin | — |
| MAP TOOLS | CLEAR | Bin | — |
| DRAW | LINE | Diagonal line | — |
| DRAW | SQUARE | Square outline | — |
| DRAW | CIRCLE | Circle outline | — |
| DRAW | FREE | Squiggle | — |
| DRAW | MARKER | Map pin, filled | — |

## 2. AXIS tab thumbnails (4)

Main attack (solid), supporting attack (dashed), enemy (solid), counterattack (dashed). Same shape, outline only; colour comes from the colour row.

## 3. ATTACK, DEFEND, OBSTACLE tab thumbnails (51)

Thumbnails for the tabs only; on the map the graphics are drawn by code from `TASK_SHAPES`.

| Tab | Thumbnails | Count |
|---|---|---|
| ATTACK | Attack, seize, clear (C), breach (B), bypass (B), fix (F), isolate (I), interdict (I), neutralize (N), destroy (D), suppress (S), support by fire, follow and assume, follow and support, canalize (C), contain (C), turn (T), disrupt (D); hostile attack, hostile destroy; text DEFEAT, REDUCE | 22 |
| DEFEND | Defend (battle position), strong point, retain (R), secure (S), occupy (O), block, delay, withdraw, disengage (DIS), hostile disengage, screen (S), guard (G), cover (C), ambush, engagement area | 15 |
| OBSTACLE | Obstacle line, minefield, wire, ditch, abatis, gap or lane, block effect, turn effect, fix effect, disrupt effect, contaminated area, minefield (planned), obstacle belt, obstacle zone | 14 |

## 4. APP-6 frames (12)

The quatrefoil can't be drawn with map draw commands, so frames are textures.

| Identity | Shape | Textures |
|---|---|---|
| Friend | Rectangle | Fill, solid outline, dashed outline |
| Hostile | Diamond | Fill, solid outline, dashed outline |
| Neutral | Square | Fill, solid outline, dashed outline |
| Unknown | Quatrefoil | Fill, solid outline, dashed outline |

Fill is drawn in the light colour, the outline in black on top.

## 5. Unit icons, inside the frame (MIL tab additions, 26)

Icon only, no frame, so any frame can take it. Black lines. The base game's `b_` symbols have the frame baked in, so they can't be reused for built symbols.

Infantry, mechanised infantry, motorised infantry, armour, armoured cavalry, reconnaissance / cavalry, artillery, self-propelled artillery, mortar, rocket artillery, air defence, anti-tank, engineer, signals, medical, maintenance, supply, transport, military police, CBRN, EOD, sniper, special forces, rotary wing, fixed wing, UAV.

## 6. Modifiers (10)

Small, drawn above (modifier 1) or below (modifier 2) the icon inside the frame.

Modifier 1: airborne, air assault, mountain, amphibious, light, heavy.
Modifier 2: wheeled, tracked, towed, over-snow.

## 7. Echelon marks (12)

Can be text, but dots and bars look better as textures: team (Ø), squad (•), section (••), platoon (•••), company (I), battalion (II), regiment (III), brigade (X), division (XX), corps (XXX), army (XXXX), army group (XXXXX).

## 8. C2 point markers (10, Ghost tab)

New `CfgMarkers` classes with the `ghost_` prefix so they land in the Ghost tab: checkpoint, rally point, target reference point, initial point, waypoint, target point, landing zone, pickup zone, FARP, contact point.

## Count

| Group | Count |
|---|---|
| Tool cells | 15 |
| AXIS thumbnails | 4 |
| ATTACK, DEFEND, OBSTACLE thumbnails | 51 |
| APP-6 frames | 12 |
| Unit icons | 26 |
| Modifiers | 10 |
| Echelon marks | 12 |
| C2 point markers | 10 |
| Total | 140 |
