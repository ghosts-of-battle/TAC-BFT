# C2

`tacbft_c2`

Control measures, plain drawings, the status board per side, and the reports and orders that move it (TAC-BFT `docs/DESIGN_C2_APP.md`, 2026-12-05). The measure types, their shapes and the drawing on the map are `tacbft_bft`'s (`CfgTacbftMeasures`); this addon keeps the store, the board and the server side.

## Measures and drawings

- A **measure** has a type: a meaning, a fixed style, a BFT layer and a trigger. Ground: phase line, LOA, boundary, route, axis, objective, no fire area, assembly area, rally point, checkpoint, TRP. Air: corridor, ROZ, no fly area, holding area, IP, battle position, waypoint, landing strip, LZ, PZ, FARP, kill box, gun-target line, impact area, threat ring.
- A **plain drawing** has no type: its own colour and dash, no triggers, for my squad, my platoon or the side.
- **Who draws:** plain drawings anyone. Measures, and the board's columns, a group's leader or a BFT admin (`fnc_canEdit`), air measures too. Phones and side devices place only points and labels.
- **Names on the map** (`fnc_measureLabel`): the control's short word goes in front of the name only when the name does not already have it: "LZ7", not "LZ LZ7".
- **Owner:** a squad, a platoon, or shared. Everyone on the side sees every measure on the map; a squad's HUD, warnings and board triggers use its own, its platoon's and the shared ones. Air measures default to shared.
- **Controls** (DESIGN_OS.md 7.2): the owner's list of control types is in the same table. A BFT drawing or marker with a control is a measure here; a marker is a point, drawn with its own icon. MAP AND DRAW picks the control from a drop-down.
- **Filters** (O45): GROUND PLATOON, GROUND SQUAD, ALL GROUND, AIR, EVERYONE, on the LIST tab. The pick is kept in the profile and carried to the small devices' C2 page (`fnc_pageView`: the measures nearest first, distance and bearing).
- **View** (2026-12-24): PLATOON or SQUAD, a row under the tabs on BOARD and LIST, kept in the profile (`fnc_viewNow`). SQUAD: the board shows only your squad's row and LIST only your squad's measures, with no filter row ("you only see your squad"). PLATOON: your platoon's squads when a platoon source (`tacbft_players_fnc_platoonOf`) is loaded, else the whole side's board. Another addon forces one with `tacbft_c2_viewForced` ("squad" on the ATAK); the row is hidden then. The key "C2 view: platoon / squad" (TAC-BFT keys, unbound until set) flips it (`fnc_viewToggle`).
- **Map:** through the BFT layers (measures, airspace, impact, threat, runways, sustain), no engine markers.
- **World** (AiTR goggles): the squad's lines and outlines within 1 km, points as a dot beyond 250 m. LOA and no fire area always draw.

## The order

At mission start, once TAC//PAC is ready, the current order's (`currentOpord`) `measures` and `boardColumns` are loaded. SAVE TO ORDER writes measures drawn in game back into the order through TAC//PAC's order save; the order as it stood is backed up into the server's .rpt first.

## Kept in the database

With a storage addon (the PAC addon, providing `tacbft_db_fnc_*`; TAC-BFT has none since 2026-12-20) the server writes the mission's C2 there (`c2.<mission>.<map>`) every 10 s when it changed, and at the mission's end (`fnc_srvStateSave`): the measures and plain drawings made in game (an order's come from the order again), and each side's board - columns, the squads' own picks, statuses, overrides, orders and the last report. TIC is not kept. At the next start of the same mission on the same map it is read back (`fnc_srvStateLoad`); until it is in, no measure is saved. Without a database the C2 starts empty, as before.

## The board

One per side. A column title too wide for its column stands on two lines. A change made on the board is drawn as soon as the server answers (`fnc_boardWait`). Rows: the first 12 squads of the ORBAT, aircraft included. Columns: 8, filled from the order, set by leaders (ADD in the column's head: a measure or a map marker; nobody else sees ADD). Each squad may track its own measure or map marker in a column (OWN MARKER in the cell's menu, `fnc_srvBoardTrack`, 2026-12-20); a cell shows the name of what it tracks over its status: N/A, EN ROUTE, AT, SET, HOLDING, CROSSED, COMPLETE, with the time; a status set by hand is never overwritten. Per squad an override line (60 characters) and a TIC chip.

## What the server does

Once a second, per squad on the board, the leader's position (the next man if he is down) against the columns that squad owns:

| Trigger | AT | CROSSED |
|---|---|---|
| Line (phase line, LOA, boundary) | within the point range (25 m) | crossed it |
| Area, point | inside it, or within its range | left after AT |
| Map marker | within 25 m | left after AT |

A reportable one sends one line to C2.reports, `<squad> <STATUS> <name> <grid> <hh:mm>` - setting **C2: automatic reports**: AUTO, PROMPT (the squad leader's action key, F9 or numpad 9) or OFF. A squad member setting his own row or override always reports.

Aircraft with players aboard: entering a ROZ, no fly area, impact area or threat ring, or crossing a gun-target line, inside the altitude band - a warning to the crew.

Each man still gets his own warnings: LOA within 50 m and past it, boundary crossed, leaving an air corridor, and on the ground entering and leaving an objective or assembly area.

## Orders and TIC

- MOVE TO and HOLD AT are the mod's own cards (lines Squad, Measure, Time). The squad's WILCO sets EN ROUTE or HOLDING; WILCO and CANTCO show on the board.
- A TIC message from a squad member lights its chip; the squad or HQ turns it off.
- No fire areas refuse fires and CAS requested from inside them (`tacbft_c2_fnc_inNoFire`, read by the support system).

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_notify`
- `tacbft_tacpad`
- `tacbft_tacpad_apps`
- `tacbft_bft`
- `cba_settings` _(external)_

## Ships

62 functions.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_c2_<name>`. Marked "restart": read once at start, so a change waits for the next mission.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Map and messages | on | C2 board and measures. Off: no C2 app, no measures, no C2 board, no C2 lines in the world. Restart. |
| `reportMode` | 4 Messages, C2 board | Send by itself | A squad leader reaches a measure on the C2 board: the report goes to C2.reports by itself, he is asked to send it, or only the board is marked. |
| `nearRange` | 4 Messages, C2 board | `25` (5-200) | Metres: this close to a point, a marker or a line on the board counts as AT it. |

`on` is read once the settings are in (XEH_postInit, which also puts up the C2 tile).

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name | Tab |
|---|---|---|---|
| `tacbft_c2_hud` | CHECKBOX | HUD: C2 measures | TAC-BFT Player: Map BFT > C2 |
| `tacbft_c2_ticTop` | CHECKBOX | C2 board: TIC rows first | TAC-BFT Player: Map BFT > C2 |
| `tacbft_c2_distanceTick` | SLIDER | C2 board: distance refresh (s) | TAC-BFT Player: Map BFT > C2 |

## Functions

<details><summary>48</summary>

- `tacbft_c2_fnc_airWarn`
- `tacbft_c2_fnc_app`
- `tacbft_c2_fnc_board`
- `tacbft_c2_fnc_boardKeyValid`
- `tacbft_c2_fnc_boardOptions`
- `tacbft_c2_fnc_boardRows`
- `tacbft_c2_fnc_canEdit`
- `tacbft_c2_fnc_canPlace`
- `tacbft_c2_fnc_clock`
- `tacbft_c2_fnc_columnFind`
- `tacbft_c2_fnc_columnName`
- `tacbft_c2_fnc_draw`
- `tacbft_c2_fnc_drawAction`
- `tacbft_c2_fnc_inNoFire`
- `tacbft_c2_fnc_isHQ`
- `tacbft_c2_fnc_isMember`
- `tacbft_c2_fnc_layerRows`
- `tacbft_c2_fnc_measureCheck`
- `tacbft_c2_fnc_measureGet`
- `tacbft_c2_fnc_measureLabel`
- `tacbft_c2_fnc_measureList`
- `tacbft_c2_fnc_nearest`
- `tacbft_c2_fnc_orbatSide`
- `tacbft_c2_fnc_owns`
- `tacbft_c2_fnc_promptReport`
- `tacbft_c2_fnc_publish`
- `tacbft_c2_fnc_registerTemplates`
- `tacbft_c2_fnc_report`
- `tacbft_c2_fnc_reportLine`
- `tacbft_c2_fnc_reporter`
- `tacbft_c2_fnc_sendReport`
- `tacbft_c2_fnc_squadGroup`
- `tacbft_c2_fnc_squadKeys`
- `tacbft_c2_fnc_srvBoard`
- `tacbft_c2_fnc_srvBoardColumn`
- `tacbft_c2_fnc_srvBoardPublish`
- `tacbft_c2_fnc_srvBoardTrack`
- `tacbft_c2_fnc_srvFiled`
- `tacbft_c2_fnc_srvMeasureDelete`
- `tacbft_c2_fnc_srvMeasureSave`
- `tacbft_c2_fnc_srvOrderLoad`
- `tacbft_c2_fnc_srvOverride`
- `tacbft_c2_fnc_srvReport`
- `tacbft_c2_fnc_srvSaveToOrder`
- `tacbft_c2_fnc_srvSetStatus`
- `tacbft_c2_fnc_srvStateLoad`
- `tacbft_c2_fnc_srvStateSave`
- `tacbft_c2_fnc_srvStatus`
- `tacbft_c2_fnc_srvTic`
- `tacbft_c2_fnc_srvTick`
- `tacbft_c2_fnc_statusText`
- `tacbft_c2_fnc_tick`
- `tacbft_c2_fnc_tile`

</details>
