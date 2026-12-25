# DESIGN_C2_APP

2026-12-05. Redesign of TAC//C2: a status board, a drawing tool for lines, shapes and labels, and the measures the BFT airspace view needs. Plan only, no code.

## Short version

TAC//C2 becomes the leader's board for running the plan: who has reached which line, and a place to send the next order.

- **Main screen is a status board**: 8 columns by 12 rows on the tablet, squads down the side, a measure or map marker per column picked from its title, a status per cell.
- **A real drawing tool** inside the app: lines, shapes and labels, edited in place on a map in the app.
- **Measures belong to someone**: a squad, a platoon, or everyone. Each HUD shows its own and the shared ones.
- **Measures come from the order**: drawn ahead, saved with the OPORD, loaded at mission start.
- **Reports send themselves**: one per squad, when the squad leader reaches the measure.
- **Orders go from the board** into the existing message threads.
- **Airspace measures are drawn the same way** and show in the BFT airspace view.

What stays: the measure types already in the addon, the HUD drawing within 1 km, the no fire area check on fires and CAS, and leaders (`isLeader`) as the only editors.

Read from `D:\Git\ghost\addons\c2`, `maptools`, `bft` and `tacpad_apps`, plus `DESIGN_VIEWS.md` and `DESIGN_AIR_DISPLAY.md` in this folder. Nothing was run in game.

## Status board

The board is what a leader opens the app for. It answers "where is everyone against the plan" without asking on the radio.

![Status board mockup: 8 by 12, column menu open, override and TIC on SPECTER 1-1](images/c2_board.svg)

**Tablet only.** The app opens on full-class devices (large tablet, vehicle tablet, UAV tablet, RDC) and uses the whole screen. Phone and side devices get the C2 tile only, showing the last event.

### Grid

- **8 columns by 12 rows**, fixed. Column 0 is the squad name.
- **Rows** are the first 12 squads in the ORBAT order, aircraft included. Empty rows show `empty`.
- **Columns** are 8 slots. At mission start the order's measures with a board number fill the first slots in that order. The rest read `ADD`.

### Clicking a column title

A menu opens: TRACK IN THIS COLUMN.

| Group | Lists |
| --- | --- |
| From the order | The current order's measures not already on the board |
| Measures added in game | Measures drawn this mission |
| Map markers | The side's named map markers. Tracked as a point: AT within 25 m |
| CLEAR | Empties the column back to `ADD` |

Picking one fills the column at once. The choice is the board's, shared by every leader on the side.

**Distance is automatic.** Every cell with no status shows the squad leader's distance to that column's marker, updated every 5 s: the PHANTOM 1-1 cell under PL BLUE reads 1.1 km until the squad gets there. Any status, set by hand or automatically, replaces the distance. Clearing the status brings the distance back.

### Clicking a cell

A menu opens with the squad's status at that measure.

| Status | Means | Set automatically when |
| --- | --- | --- |
| N/A | Not this squad's measure. Cell greyed | The measure is owned by another squad or platoon |
| EN ROUTE | Moving to it | The squad answers WILCO to a MOVE TO for it |
| AT | Arrived | The squad leader enters it, or comes within range of a point |
| SET | In position and ready | Never. Leader only |
| HOLDING | Stopped at or short of it | The squad answers WILCO to a HOLD AT for it |
| CROSSED | Passed it and moving on | The squad leader crosses a line, or leaves a point or area he was AT |
| COMPLETE | The task on it is done | Never. Leader only |

Each set shows its time. A status set by hand is marked with a dot, so automatic and manual can be told apart. When a squad leader sets his own row, it also goes to C2.reports as a report. When a commander sets another squad's row, it is a board note only.

### Clicking a squad name

The menu depends on whose row it is.

| Who clicks | Menu |
| --- | --- |
| A member of that squad | SET OVERRIDE, CLEAR OVERRIDE, TIC ON, TIC OFF, OPEN THREAD |
| A leader of another squad, HQ | OPEN THREAD, MOVE TO, HOLD AT, FRAGO, CLEAR OVERRIDE, TIC OFF |

Orders pick their measure from the board's columns.

### Override status

- A squad sets a line of free text, at most 60 characters: `IN CONTACT N OF RP 1, 1 WIA, NEED SMOKE`.
- It replaces all 8 fields of that row, drawn across them in amber with the time it was set, until cleared.
- The statuses underneath keep updating. Clearing the override shows them again.
- Cleared by the squad, or by HQ and leaders from the same menu.
- Setting one also posts it to C2.reports as one line from that squad.

### TIC symbol

- A red TIC chip next to the squad name means the squad is in contact.
- It turns on when anyone in the squad sends a TIC message (the template flag the messaging already uses), or when the squad picks TIC ON.
- It stays on until the squad picks TIC OFF, or HQ clears it.
- Today a TIC is a message event with no end, so the board keeps its own on/off per squad.
- Rows with TIC on sort to the top of the board. Setting `ticTop`, default on.

### Colours

| Status | Cell |
| --- | --- |
| AT, SET, CROSSED, COMPLETE | Green with time |
| EN ROUTE | EN ROUTE with time |
| HOLDING | Grey with time |
| N/A | Greyed, no text |
| CANTCO answer | Amber |
| Nothing yet | Distance from the squad leader, automatic |

## Drawing tools

The C2 app has no drawing tool of its own. Measures are drawn with the BFT bar (TAC-BFT `DESIGN_BFT_UI.md` section 14, `TODO_BFT_DRAW_BAR.md`). The MAP AND DRAW tab opens the BFT with that bar.

- **DRAW row:** LINE, SQUARE, CIRCLE, FREE (free hand), MARKER. MARKER is the default.
- **Tag:** after a line or shape is drawn, a TAG row says what it is. NONE (a plain drawing) is the default. A C2 tag (phase line, LOA, boundary, route, objective, no fire area, kill box, ROZ...) makes it a measure with the triggers below. The tags offered are filtered on the draw choice (a line only gets line tags, a circle only circle tags), then on the BFT view.
- **Points** (checkpoint, rally point, TRP, LZ, IP, waypoint) are markers with a C2 icon.
- **Axis:** an axis of advance or attack is an arrow from the bar's AXIS tab. Not a measure type.
- **Tasks:** tactical mission task graphics (seize, clear, fix, support by fire...) come from the bar's ATTACK, DEFEND and OBSTACLE tabs. Not a measure type.
- **Markers** carry APP-6 modifiers and amplifiers, can be edited after placing, and are saved per mission (BFT bar, `DESIGN_BFT_UI.md` section 14).
- **Ending, deleting, changing:** a right press ends a line; SQUARE and CIRCLE end on the second press; FREE on release. Hover your own item and press the Delete key to delete; leaders can delete any measure. Double-click to change name, tag, owner, board number or altitude band. No UNDO, DONE or DELETE buttons.
- **Rendering:** drawn by our own map draw handler on every map host, through the BFT, so views can show or hide measures. Not engine markers.

## Measures

A measure is a shape plus a meaning. The BFT bar makes the shape (line, square, circle, free hand, or a marker for points); the tag gives it the meaning, a colour, a BFT layer and a trigger.

### Ground

| Type | Shape | Trigger | BFT layer |
| --- | --- | --- | --- |
| Phase line | Line | Crossed: reportable | Measures |
| LOA | Line | Within 50 m: warning. Crossed: reportable | Measures |
| Boundary | Line | Crossed: warning | Measures |
| Route | Line | None | Measures |
| Objective | Area | Entered: reportable | Measures |
| No fire area | Area | Fires and CAS from inside are refused | Measures |
| Assembly area | Area | Entered: reportable | Measures |
| Rally point | Point | Within 25 m: reportable | Measures |
| Checkpoint | Point | Within 25 m: reportable | Measures |
| Target reference point | Point | None. Usable as a fires target | Measures |

Axis and attack arrows are drawn from the BFT bar's AXIS tab and are not a C2 measure type.

### Air

The BFT airspace view already has layers for air tracks, airspace measures, threat rings, impact areas, runways and helipads. `DESIGN_VIEWS.md` section 9 says corridors, restricted zones, gun-target lines and impact areas are in the mockups but nothing creates them, and section 6 says a leader must be able to draw a strip by hand on terrains with no airport data. No addon in ghost feeds the airspace or threat layers today. These types fill them.

| Type | Shape | Altitude band | Trigger | BFT layer |
| --- | --- | --- | --- | --- |
| Air corridor | Corridor | Yes | Aircraft leaves it: warning to the crew | Airspace |
| Restricted operating zone | Area or circle | Yes | Aircraft enters: warning | Airspace |
| No fly area | Area or circle | Optional | Aircraft enters: warning | Airspace |
| Holding area | Circle | Yes | Arrived: reportable | Airspace |
| Initial point | Point | No | Passed: reportable | Airspace |
| Battle position | Area | No | Arrived: reportable | Airspace |
| Waypoint | Point | Optional | Passed: next waypoint on the NAV page | Airspace |
| Landing strip | Line with a width | No | None. Drawn like an auto-detected runway, with numbers and an approach cone | Runways |
| LZ and PZ | Point, or circle for a large one | No | Within 100 m: reportable. Status shown on the air display STAT page | Measures (shown in airspace view) |
| FARP | Point | No | Within 100 m: reportable | Sustain |
| Kill box | Rectangle | Yes | None. Fires inside it need no extra clearance | Airspace |
| Gun-target line | Line, gun to target | Max ordinate | Aircraft crosses it: warning | Impact |
| Impact area | Circle or ellipse | No | Aircraft enters: warning | Impact |
| Threat ring | Circle | No | Aircraft enters: warning | Threat |

Air measures feed the air display. The NAV page lists waypoints, holding areas, IPs, strips and LZs as points for Direct to and Transmit. A waypoint can be drawn by the pilot or sent from the board.

The altitude band is a floor and a ceiling in metres, shown on the label (`ROZ HAWK 0-300`). Warnings only fire for aircraft inside the band.

### Ownership

Each measure is owned by a squad, a platoon, or nobody (shared). A squad's HUD and triggers use its own measures, its platoon's and the shared ones. Everyone on the side still sees all of them on the map. Air measures default to shared.

### What has to change in the BFT

- The BFT layer feed (`registerLayer`) takes points with a ring only. It needs lines, areas and corridors.
- C2 draws its measures as engine markers, not through the BFT, so the BFT's per-view filtering never sees them.
- The BFT filters routes by the names `route`, `checkpoint`, `phaseline`. C2 uses `phase_line`. One list of type ids for both.

## Measures from the order

Today measures live in server memory and are gone at restart. The plan's measures should be part of the plan.

- **Built ahead.** The mission maker draws them before the op: on the website, or in game with the same tool and SAVE TO ORDER.
- **Saved with the OPORD.** One list per order, in the order's document (`<unit>.opord.<id>`), under a new `measures` field. A measure is `[id, type, name, owner, shape, points, altitude band, sequence]`.
- **Loaded at mission start** with the current order (`currentOpord`). The board's columns come from the order's sequence.
- **Drawn in game for changes.** A measure drawn in game is a change to the plan. It is marked as added, and SAVE TO ORDER writes it back if the leader wants it kept.
- **The OPORD text refers to measures by name** ("cross PL BLUE at H+10"), which matches how the OPORD already names markers.

On the website, the order page gets a map with the same drawing tool. That is new work: the website has no map today. A first version can skip it: draw in game, SAVE TO ORDER, and the website shows the list.

## Reports and orders

Both go through the messaging the suite already has. The board adds no second message system.

![Reports up and orders down, both through the existing threads](images/c2_reports_orders.svg)

### Reports

- **The server checks**, once per squad, against the measures that squad owns plus the shared ones. Today every player checks for himself and every player gets a prompt.
- **The squad leader's position counts.** If he is dead or unconscious, the next man in the group counts.
- **One line to C2.reports** with squad, measure, grid and time, sent by the server. The board cell and the tile update at the same moment.
- **Setting `reportMode`**: `auto` (default), `prompt` (today's F9 prompt, squad leader only) or `off`.
- **Warnings stay personal**: LOA, boundary and air corridor warnings still go to each man, because each man can cross them.

### Orders from the board

- Click a squad name, pick MOVE TO, HOLD AT or FRAGO, then the measure. The message opens with the measure and squad filled in, and is sent into that squad's thread tagged with the squad, so they are notified.
- MOVE TO and HOLD AT are short command templates. FRAGO is the deck's existing FRAGO on the squad's current order.
- The squad leader's reply (WILCO or CANTCO) shows on the board: HOLD in grey, CANTCO in amber.
- Aircraft rows get the air commands instead: MOVE TO (a holding area or IP), HOLD, RTB.

## Build notes for Code

For the ghost repo (`D:\Git\ghost`) and TAC-BFT. Follow `AGENTS.md`: ACE coding guidelines, CBA macros, one function per file with the ACE header, `python tools/check_all.py` before every commit, `python tools/gen_docs.py` after changing an addon, every setting read somewhere. Function names below are proposals. Where this doc and the code disagree, ask.

### Where each part goes

Assumes decision 4 goes the default way. If it does not, the same split moves into `c2`.

| Part | Addon | Why |
| --- | --- | --- |
| Measure type table | `bft`, as config `CfgGhostMeasures` | BFT views filter by type; both addons read one table |
| Shape drawing (render, hit test) | `bft` | It already owns the map draw handler and view layers |
| Drawing tool UI (toolbar, handles, properties) | `c2` | Leaders' tool; uses the `bft` render |
| Measure store, board state, triggers, reports | `c2` | Server side, side-wide |
| MOVE TO and HOLD AT templates | `c2`, registered as builtins through `ghost_messaging_fnc_registerTemplate` | The mod's own cards win over a deck's |
| Measures in the order | `pac` (opord document) and DIVINER_Web (list view) | Orders already live there |

Sync rule: anything changed under `addons/bft` is ported back to TAC-BFT, as the bft README already does for tracks.

### Measure type table

`CfgGhostMeasures`, one class per type, class name = type id. Replaces `MEASURE_TYPES` in `c2/script_component.hpp` and `MEASURE_LZ` / `MEASURES_ROUTE` in `bft/script_component.hpp`. Rename `phaseline` to `phase_line` in bft.

| Property | Type | Example (phase_line) |
| --- | --- | --- |
| `displayName` | text | `PHASE LINE` |
| `short` | text | `PL` (label prefix) |
| `shapes[]` | text array | `{"line"}` - allowed: line, arrow, corridor, rectangle, circle, ellipse, area, point |
| `colour[]` | RGBA | `{0.3,0.5,0.95,1}` |
| `dash` | 0/1 | 0 |
| `fillAlpha` | number | 0 (areas only) |
| `layer` | text | `measures` - one of the bft LAYERS |
| `trigger` | text | `cross` - one of cross, cross_warn, near_warn, enter, near, nofire, air_leave, air_enter, none |
| `range` | number, m | 0 (near and near_warn types use it: 25, 50, 100) |
| `reportable` | 0/1 | 1 |
| `alt` | 0/1/2 | 0 none, 1 optional, 2 required |
| `hudLocked` | 0/1 | 0 (LOA and NFA are 1: always drawn) |
| `board` | 0/1 | 1 (can be a board column) |
| `pointIcon` | text | CfgMarkers class, points only |

### Data shapes

All hashmaps, keyed by string. Published as arrays where noted.

**Measure**

| Key | Value |
| --- | --- |
| `id` | `"M12"`, server serial |
| `type` | type id |
| `name` | upper case, at most 24 characters |
| `owner` | `["squad", "GHOST 1-1"]`, `["platoon", "1PLT"]` or `["shared", ""]` |
| `shape` | one of the shape names |
| `points` | `[[x, y], ...]` world 2D. Circle and ellipse: `[[centre]]` |
| `size` | corridor: width m. circle: radius m. rectangle and ellipse: `[a, b, angle]` |
| `alt` | `[floor, ceiling]` m ATL, or `[]` |
| `board` | 0 none, else its order number |
| `side` | side |
| `by` | `[uid, name]` |
| `source` | `"order"` or `"game"` |
| `created` | `serverTime` |

**Board** (one per side, server: `GVAR(boards)` side -> board)

| Key | Value |
| --- | --- |
| `columns` | 8 entries: `""`, a measure id, or `"mk:<marker name>"` |
| `rows` | up to 12 squad names, from the ORBAT order |
| `status` | `"<squad>|<column key>"` -> `[status, time, uid, manual]` |
| `override` | squad -> `[text, time, uid]` |
| `tic` | squad -> `[on, time, uid]` |
| `orders` | squad -> `[column key, "move"|"hold", reply ""|"wilco"|"cantco", time]` |

Status values: `na`, `enroute`, `at`, `set`, `holding`, `crossed`, `complete`. Display text from a table in `c2`, so the words can change without touching the logic.

### Network

The review rule says requests carry their sender. Today `c2` uses CBA server events for save and delete; change them.

| Client asks | Server function (remoteExecCall, `ghost_common_fnc_senderIs` first) | Checks |
| --- | --- | --- |
| Save or edit a measure | `c2_fnc_srvMeasureSave` | `canEdit`; shape allowed for type; points count; name trimmed, non-empty |
| Delete a measure | `c2_fnc_srvMeasureDelete` | creator or `canEdit` |
| Set a column | `c2_fnc_srvBoardColumn` [slot 0-7, key] | `canEdit` |
| Set a cell | `c2_fnc_srvStatus` [squad, column key, status] | `canEdit`, or a member of that squad for its own row |
| Set or clear an override | `c2_fnc_srvOverride` [squad, text] | member of that squad to set; member, HQ or `canEdit` to clear; text cut to 60 |
| TIC on or off | `c2_fnc_srvTic` [squad, on] | member of that squad; HQ or `canEdit` may only turn off |
| Save to order | `c2_fnc_srvSaveToOrder` [measure ids] | PAC admin or `canEdit`, and the PAC store is ready |

Server publishes with `publicVariable`, only when something changed:

- `ghost_c2_measureList`: array of measures, as today.
- `ghost_c2_board_<side>`: the board for that side. One variable per side so a client only cares about its own.

JIP gets both from the public variables.

### Server tick

`c2_fnc_srvTick`, every 1 s with `CBA_fnc_addPerFrameHandler`. Replaces the per-client `fnc_tick` for reports. Warnings stay client-side in `fnc_tick`.

1. For each squad on the board: pick the reporter. The group leader if alive and not unconscious (`lifeState`), else the first such unit in the group. Keep last position per squad.
2. For each board column the squad owns (owner check above): run the type's trigger against last and current position. Reuse `fnc_intersects`, `fnc_nearest` and `inPolygon`.
3. Trigger fires and the cell has no manual status: set the status (`at` or `crossed`), time, `manual = false`.
4. Report mode `auto`: send one line through `ghost_messaging_fnc_submit` to `C2.reports`: `"<squad> <STATUS> <name> <grid> <hh:mm>"`.
5. Aircraft: for each crewed aircraft on the side, run the air types with the altitude band (`getPosATL`). Air warnings go to the crew by `remoteExecCall`.

Distance is not computed on the server. Each tablet computes it locally every 5 s for its 96 cells from the squad leader's BFT track position (`ghost_bft_fnc_getTracks`), so it follows the BFT's GPS and EW rules.

### Board UI

- Register with `ghost_tacpad_fnc_registerApp`. In the handler, exit with a note unless the open device is full class (`ghost_devices_fnc_deviceClass`).
- Frame: `ghost_tacpad_fnc_appFrame` at the full host size (on a device host the app takes the whole host).
- Layout: name column 16% of the body width, 8 columns of 10.5% each. Header row plus 12 rows plus a foot row: row height = body height / 14. Text size from `ghost_tacpad_textScale`; if a cell's text does not fit, shorten (`1.1 km`, `EN RTE`), never shrink below the tacpad's smallest size.
- One control per cell, made once on open and updated on each publish and each 5 s distance tick. Do not rebuild the controls each refresh.
- Menus: one popup list control, positioned under the clicked title, cell or name, closed by a click elsewhere or ESC. Reuse the BFT icon menu's look (`ghost_bft_fnc_menuOpen`) if it can be shared.
- Override: one text control across the 8 cells of that row, amber, drawn over them.
- TIC: a small red chip left of the squad name. Rows with TIC on sort first when `ticTop` is on.
- Tabs BOARD, MAP AND DRAW, LIST as page buttons (`ghost_tacpad_apps_fnc_appPageButton`).

### Drawing tool

The drawing UI is the BFT bar (TAC-BFT `TODO_BFT_DRAW_BAR.md`). From `c2`, it needs:

- The tag list (`CfgGhostMeasures`): each type's shape (line, area, point), the tag name shown in the TAG row, `draw[]` (which draw tools it fits: LINE, FREE, SQUARE, CIRCLE) and `views[]` (which BFT views offer it). The TAG row shows types matching the current tool and view.
- `c2_fnc_srvMeasureSave` and `c2_fnc_srvMeasureDelete`: the server calls these when a bar record gets, changes or loses a C2 tag, or is deleted.
- SQUARE and CIRCLE records come as a rectangle (centre, half sizes, angle) or circle (centre, radius); triggers test them with `inArea`. LINE and FREE come as point lists.
- No undo or redo stacks; no tool state in `c2`.

### BFT changes

- `registerLayer` rows gain a shape: `[shape, points, size, colour, label, type, dash, fillAlpha]`, keeping the old point-and-ring row working.
- `drawPrepare` passes shaped rows through the view rules (`SHOW_LZ`, `SHOW_ROUTES`, faded) by type id.
- `c2` registers a provider for `measures`, `airspace`, `impact`, `threat`, `runways` and `sustain` that returns the measures of that layer.
- Hand-drawn landing strips draw like auto-detected runways (numbers from heading, approach cone in the airspace view).
- Air display NAV page: list waypoint, holding area, IP, strip and LZ measures as points.

### Measures in the order

- Order document `<unit>.opord.<id>` gets `measures` (array of measure hashmaps with `source = "order"`) and `boardColumns` (the 8 slots).
- At mission start, after PAC is ready (`ghost_pac_fnc_whenReady`), `c2` reads the order named by `currentOpord` from `ghost_pac_structure` and loads both.
- SAVE TO ORDER writes them back through PAC's normal order save, with PAC's backup-before-write.
- DIVINER_Web order page: a read-only table of the order's measures (type, name, owner, board number). No map yet.

### Messaging hooks

- Reports: `ghost_messaging_fnc_submit` with the freetext template on `C2.reports`, as `fnc_report` does today, sent from the server.
- MOVE TO and HOLD AT: new builtin templates, lines Squad, Measure, Time. Sent to the squad's net with the squad as the audience tag. The reply WILCO or CANTCO updates `orders` on the board.
- TIC: in `ghost_messaging_fnc_srvTic`, if `ghost_c2` is loaded, call `c2_fnc_srvTic [squad of sender, true]`.

### Settings

| Setting | Type | Default |
| --- | --- | --- |
| `ghost_c2_reportMode` | LIST auto, prompt, off | auto |
| `ghost_c2_ticTop` | CHECKBOX | on |
| `ghost_c2_distanceTick` | SLIDER s | 5 |
| `ghost_c2_nearRange` | SLIDER m | 25 (points) |
| `ghost_c2_hud` | CHECKBOX | on (exists) |

### Tests

Add to `docs/TESTS.md`:

1. A squad leader crosses a phase line: one report, not one per man; cell goes AT then CROSSED with time.
2. Leader dead: the next man in the group triggers it.
3. A manual status is not overwritten by an automatic one.
4. A measure owned by another squad: cell N/A, no report.
5. Override of 61 characters is cut to 60; clears and the statuses show again.
6. TIC message from a squad member lights the chip; TIC OFF clears it; a non-member cannot turn it on.
7. A phone user cannot open the app; the tile still shows the last event.
8. JIP client sees the board and measures.
9. Save to order, restart, the measures and columns come back.
10. Air: an aircraft inside a ROZ below the floor gets no warning; inside the band does.

## Decisions needed

1. **Drawing on small devices.** Phone and side devices can view measures. Can they draw, or tablets and the vanilla map only? I'd say view only, plus LABEL and POINT.
2. **Who draws air measures.** Leaders today. Add pilots and the JFO skill for air types?
3. **Plain drawings.** Decided: a line or shape with tag NONE in the BFT bar.
4. **Where the code lives.** The drawing engine and the type list belong with the BFT (TAC-BFT repo) so the BFT views can filter them; the board and reports stay in `c2`. Or all of it in `c2`, with the BFT reading C2's list.
5. **Website map.** Build a map into the order page now, or later.

## Order of work

1. One list of measure types (ground and air) with shape, style, layer and trigger, shared by C2 and the BFT.
2. The BFT draw takes lines, areas, corridors, circles, ellipses and labels, not just points with rings. C2 stops using engine markers.
3. The BFT bar's DRAW row and TAG row place, tag and delete measures through `c2` (see TAC-BFT `TODO_BFT_DRAW_BAR.md`).
4. Ownership and the per-squad server check, with `reportMode`.
5. The board tab.
6. Measures saved with the OPORD and loaded at start.
7. Orders from the board: MOVE TO and HOLD AT templates, FRAGO hookup.
8. Air triggers: corridor, ROZ and no fly warnings for crews inside the altitude band.
