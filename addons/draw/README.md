# Draw

`tacbft_draw`

Drawing, markers and tactical graphics on the BFT, in four panes of the tablet: DRAW, DROP MARK, RANGE LINE and MAP TOOLS.

## DROP MARK

- Eight buttons, the player's own (settings `tacbft_draw_mark1`-`8`; on the tablet SETTINGS > MARKS). Press one, then the map. The mark stays picked.
- ON LAYER: the layer drop-down, the LAYERS pane's names (`fnc_layerPick`); then DIRECTION and DISTANCE, each a field to type in over its buttons (N to NW; 50 M to 250 M).
- Without a press on the map: DIRECTION (degrees, empty = where you face) and DISTANCE (metres, typed or one of 50, 100, 150, 200, 250; empty = at your feet), then the DROP button.

## NAV

A route of points (`fnc_navStore`), kept through the tablet closing. ADD POINTS, then press the map for each; drag a point to move it; drag the line between two to bend it with a new point. The list has each leg's distance, an X per point and the total. A point reached (10 m on foot, 50 m in a vehicle) is taken off and the next one leads. The radial's ADD TO NAV adds a spot or a mark. Another addon can add a button that sends the route on (`tacbft_draw_navSends`, `[label, shown code, press code]`). The line is 4 pixels wide. Its colours are the settings Active leg and Remaining legs (Addon Options, and SETTINGS > MARKS), Ghost orange until changed (`fnc_navColours`).

INTERCEPT: when the point you go to is a unit moving faster than 1 m/s, a line to where you meet it and `INTERCEPT <range bearing> <m:ss>` under NAV's readout, on the map and on the walking NAV page (`fnc_intercept`, `fnc_interceptText`). Worked out at your speed now, never under 4 m/s; NO INTERCEPT when you cannot catch it.

## The press menu

On top of the other addons' items:

- **POINT HERE**: a pointer your whole squad sees for 10 s, a pulsing ring with your name (`fnc_srvPoint`, `fnc_pointShow`, `fnc_pointDraw`). One every 2 s a man.
- **On a marker**: CALL FOR FIRE and MEDEVAC open the call for fire and 9-line CASEVAC cards on its grid (the marker's text into the call for fire's description); TEMPLATE opens the template picker, and the card picked takes the marker's grid on its location line (`tacbft_tacpad_fnc_composeOpen`'s point). Anyone, with messaging loaded.

## RANGE LINE

Three numbered steps, the one to do now lit: NEW LINE, the start, the end. An end on a unit follows the unit.

## MAP TOOLS

`tacbft_maptools`' tools. Press the tool, then the map; press it again to stop it.

## DRAW, top to bottom

- **Header**: MARK or EDIT, and the grid of the first press.
- **DRAW**: LINE (press points, right press ends), SQUARE (two corners), CIRCLE (centre, edge), FREE (hold and drag), MARKER (the default; the bar goes back to it after PLACE or CANCEL).
- **MARKER**: nine tabs by what the mark is for: UNITS, AIR, SUPPORT, POINTS, ATTACK, DEFEND, OBSTACLES, WATER, PLACES (`TABS_ICONS`). Every tab's icons are on one page, the picked one's name over them. PLACES shows at most 30 flags (`FLAGS_MAX`). The game's hand-drawn icons are not listed; a saved one still draws.
- **SIDE AND COLOUR**: a side gives a unit its shape: FRIEND the rectangle, HOSTILE the diamond, NEUTRAL the square (`fnc_unitIcon`).
- **UNIT SIZE**, DESTROYED, and a point CONTROL (below).
- **CONTROL** (LINE, FREE, SQUARE, CIRCLE): a drop-down, NONE or a control type the tool can carry (DESIGN_OS.md 7.2, `CfgTacbftMeasures`, `fnc_controls`): lines on LINE / FREE, areas on SQUARE / CIRCLE. The hover is the control's meaning. An air control shows FLOOR and CEILING. Then DASHED, and FILL for shapes.
- **A marker is its own control** (`tacbft_bft_fnc_markerControl`): the LZ marker is an LZ, the checkpoint marker a checkpoint, with the next number. There is nothing to pick.
- **Colours**: FRIEND, HOSTILE, NEUTRAL, UNKNOWN first (APP-6, or the game's side colours with the setting off), then the game's colours.
- **S M L**: a marker's size, a line's or an axis's width. A marker's direction.
- **TEXT**: a name or a number in place of the one it would get ("NOMA LZ7": the squad's short name, the control, the next number). Enter places.
- **DRAW ON LAYER**, over the colours: a drop-down of ME (MY MAP) and the layers the player is on, with the LAYERS pane's names and notes (`fnc_channelName`, `fnc_layerChoices`, `fnc_layerPick`; 2026-12-20). One he has off in LAYERS is dim.
- **PLACE, CANCEL**. An admin deletes every mark and drawing in SETTINGS > MARKS (two presses, `fnc_clearAll`).
- **UNDO, REDO**: your last change, a whole mark or drawing at a time - placed, changed or deleted, on a layer or MY MAP. Also Ctrl+Z and Ctrl+Y with the bar open. The last 20 a player. A layer's are the server's (`fnc_srvHistory`, `fnc_srvUndo`), MY MAP's this machine's (`fnc_undo`, `fnc_mineRestore`); one changed by anyone since is not undone. DELETE EVERY MARK is not undone.

On the map: the Delete key over your own item deletes it; a double-click on it loads it into the bar to change it (same id); dragging it moves it.

## Items

- Every item is a record the server holds, drawn by this addon's map handler on the tablet, the vanilla map and the phone's walking view. Not an engine marker.
- **Map layers** (channels in the code): MY MAP (kept on the player's machine), then a set-up a storage addon put in `tacbft_db_web`, else SQUAD, PLATOON, COMMAND, FIRES, AIR, INTEL by the names in the server's CBA settings (`layerSquad` and the rest, TAC-BFT Server: 5 Layers & tools; empty drops the layer). No roles (user, 2026-12-20: "there is no role set up in bft", "its a subscribe thing"): SQUAD is the squad, every other layer the side; a player follows a layer by turning it on in LAYERS. Rules: `all`, `own_squad`, `own_platoon`, `squad:<NAME>` (`fnc_ruleMatch`). Two ways ("leaders down and players send up"): a leader's mark reaches everyone on the layer, anyone else's his squad and the leaders on it (`fnc_canRead`). A leader is his group's leader (`fnc_leads`), as he was when he placed it (`by` holds it). With no platoon source `own_platoon` is the side. Not checked in game.
- Each channel is a BFT layer, on until switched off in the LAYERS pane. A drawing is also on the layer of its control or its marker: IP, AP and the other air points on AIRSPACE, naval symbols and dive points on SEA.
- **Who may change one** (move it, change its layer, delete it): its owner and admins; anyone of the side unless it is LOCKED (user, 2026-12-20: "can every one").
- **Saved per mission** in the server's profile (`tacbft_draw_<mission>`), written every 10 s when something changed and at the mission's end; loaded at start. With a storage addon (the PAC addon, providing `tacbft_db_fnc_*`; TAC-BFT has none since 2026-12-20) also written there (`draw.tacbft_draw_<mission>`) and read from there first (`fnc_srvLoad`, `fnc_srvLoadRows`); no answer, or nothing there, and the profile's is used. Until they are in, nothing is placed. MY MAP in the player's own profile.

## Link to C2

An item with a control is also a C2 measure: the server hands it to `tacbft_c2_fnc_srvMeasureSave`, so the board, the triggers and the reports see it, and C2 draws it (a marker as a point, with its own icon in the control's colour). Changing the control updates the measure; NONE or deleting the item removes it, by the item's own rules (`fnc_canEdit`: anyone on the side for an unlocked item, an admin on any side). Only an item with a control is in C2. The item keeps the measure id and the measure keeps the item id (`item`); the link holds only while both name each other (`fnc_measureOf`). Items come back from the server's profile while C2 without the database starts empty and numbers from M1 again, so an old item's id can name a new measure: it then draws as a plain item and does not touch that measure, and its next change makes it a new one. Until then it is not a control: no crossings are reported for it. A control C2 refuses (an air control with no floor or ceiling) refuses the whole save or move, and C2 says why: the old item stays, linked as it was. The record keeps the control under its old key `tag`, so saved missions still load. The C2 app's MAP AND DRAW tab opens the bar.

## Not done

- The AXIS, ATTACK, DEFEND and OBSTACLE cells show icons drawn from each graphic's own shape (`tools/gen_bar_icons.py`); the name is the hover. Re-run it after changing `CfgTaskShapes.hpp` or `AXES`.
- The task graphics are drawn from memory of the common forms, not checked against MIL-STD-2525.
- The medium shades of the APP-6 colours are not confirmed by a source.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). Marked "restart": read once at start, so a change waits for the next mission. The variable is `tacbft_draw_<name>`.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Map and messages | on | Drawing on the map. Off: no DRAW, DROP MARK, RANGE LINE or NAV; no drawings kept or shown. Restart. |
| `layerSquad` | 5 Layers & tools, Layer names | `SQUAD` | The squad layer's name: his own squad only. Empty: no such layer. Restart. |
| `layerPlatoon` | 5 Layers & tools, Layer names | `PLATOON` | The platoon layer's name: his own platoon only. Empty: no such layer. Restart. |
| `layerC2`, `layerFires`, `layerAir`, `layerIntel` | 5 Layers & tools, Layer names | `COMMAND`, `FIRES`, `AIR`, `INTEL` | The other layers' names: everyone on the side may follow them (LAYERS). Empty: no such layer. Restart. |

Everything in `XEH_postInit` runs once the settings are in.

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_draw_app6` | CHECKBOX | Draw bar: APP-6 side colours |
| `tacbft_draw_navActive` | LIST | Active leg |
| `tacbft_draw_navRest` | LIST | Remaining legs |
| `tacbft_draw_mark1` | LIST | Mark 1 |
| `tacbft_draw_mark2` | LIST | Mark 2 |
| `tacbft_draw_mark3` | LIST | Mark 3 |
| `tacbft_draw_mark4` | LIST | Mark 4 |
| `tacbft_draw_mark5` | LIST | Mark 5 |
| `tacbft_draw_mark6` | LIST | Mark 6 |
| `tacbft_draw_mark7` | LIST | Mark 7 |
| `tacbft_draw_mark8` | LIST | Mark 8 |
