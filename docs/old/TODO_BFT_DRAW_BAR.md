# TODO: the BFT bar

2026-12-05. Plan only, no code. Summary in `DESIGN_BFT_UI.md` section 14.

In BFT view on full-size devices, the existing map marker card in `ghost_maptools` becomes a bar docked on the right of the map, always open. The TOOLS drop-down moves into it as a row on top. New on the card: the DRAW row (LINE, SQUARE, CIRCLE, FREE, MARKER), tags for lines and shapes, the AXIS tab, and a first row of main colours.

![The BFT bar](images/bft_draw_bar.svg)

## What changes

| Part | Change |
| --- | --- |
| Where | BFT view, full-size devices: the card is a bar docked right, always open. Full view unchanged |
| MAP TOOLS row | The TOOLS panel's cells (`ghost_tacpad_apps_fnc_panelTools`), drawn at the top of the bar. The BFT view TOOLS drop-down goes |
| DRAW row | New, under MAP TOOLS: LINE, SQUARE, CIRCLE, FREE (free hand), MARKER. MARKER is the default and is the card as it works now |
| No C2 DRAW | The BFT view C2 DRAW drop-down and its cells (phase line, boundary, axis, area, point) go from the bar. A C2 measure is a line or shape with a tag |
| TAG row | New. Shows after a line or shape is drawn. NONE (plain drawing) is the default. Lists the tags the view offers |
| Tabs | Four more after the existing tabs (`CARD_CATEGORIES`): AXIS, ATTACK, DEFEND, OBSTACLE |
| Icon grid | On AXIS: main attack, supporting attack, enemy, counterattack |
| Colours | New first row of the colour block (not its own section): BLUFOR, OPFOR, INDEP, UNKNOWN, the APP-6 standard identity colours (friend, hostile, neutral, unknown). Values and shades in `DESIGN_BFT_UI.md` section 14. One table `GVAR(stdColours)` in `ghost_maptools`; not the game's `ColorWEST` etc. The other swatches follow |
| No UNDO, DONE, DELETE buttons | A right press ends a line or axis; SQUARE and CIRCLE end on the second press; FREE ends on release. Delete with the Delete key while hovering over your own item, as on the game's map. A double-click on your own item opens the card on it to change it, tag included |
| Tool icons | MAP TOOLS and DRAW cells are icon cells (icon, short name under it), drawn with the card's icon cell style. Textures: vanilla UI where one fits, else our own from `art/` |
| S, M, L | For lines and on AXIS they set the width instead of the icon size |
| Channels | Not the game's text channels. Custom channels instead: MY MAP, then the unit's channels (name, who reads, who may place, default views), defined in the mission or PAC like nets. Each channel is a BFT layer, so views show or hide it and the BFT page toggles it. Everything placed from the bar, markers included, is a server-held record drawn by our handler |
| Everything else | Unchanged: direction, text, PLACE, CANCEL |

## DRAW row

| Tool | Input | Ends on |
| --- | --- | --- |
| MARKER | Pick an icon, press the map | PLACE |
| LINE | Press points | Right press |
| SQUARE | Press a corner, press the opposite corner | Second press |
| CIRCLE | Press the centre, press the edge | Second press |
| FREE | Hold and drag | Release |

The bar opens on MARKER and returns to MARKER after each PLACE or CANCEL.

## Tags

The TAG row is filtered on the draw choice: each tag lists the draw tools it fits, and only those tags show. Then the view filters again.

| Drawn with | Tags offered |
| --- | --- |
| LINE | NONE, phase line, LOA, boundary, route, gun-target line, corridor |
| FREE | NONE, phase line, boundary, route |
| SQUARE | NONE, objective, assembly area, kill box, no fire area, no fly area, impact area, LZ/PZ, named area |
| CIRCLE | NONE, objective, ROZ, holding area, no fire area, no fly area, impact area, LZ/PZ, named area |

In `CfgGhostMeasures` each type gets `draw[] = {"LINE","FREE"}` (the tools it fits) and `views[]`. TAG row = types where the current tool is in `draw` and the current view is in `views`, plus NONE.

The tag sets the name prefix, the look (dash, fill) and, for C2 measures, the triggers in `CfgGhostMeasures` (`DESIGN_C2_APP.md`). Points (checkpoint, rally point, TRP, IP, waypoint, target point) are markers.

**By view:** the tags offered and the opening icon tab follow the current BFT view (`ghost_bft_fnc_view`); the table is in `DESIGN_BFT_UI.md` section 14. Redraw the bar when the view changes. The rule: offer only what that view's layers show (`VIEW_LAYERS`, `ghost_bft_fnc_layerShow`).

Reuse the existing functions for each part: `markerCardDraw`, `markerCardIcons`, `markerCardCells`, `markerCardCatalog`, `panelTools` (with its body-not-panel mode, as `tabletDrop` already uses it). The bar is a host for them, not new UI.

## Marker information

A MARKER is frame + icon + modifiers (inside the frame: modifier 1, modifier 2) + amplifiers (outside: echelon, reinforced or reduced, higher formation, unique designation, additional information, DTG, operational condition, direction of movement arrow, HQ staff indicator). Full table in `DESIGN_BFT_UI.md` section 14. Idea from the Metis Marker mod (Workshop 1508091616; github.com/Metis-Team/mts_marker, APL-ND); do not depend on it or copy its code.

- Store as fields on the marker record, in Metis Marker's order so the shapes match: `info = [[identity, dashed, hq], [icon, mod1, mod2], [echelon, reinforced, reduced], designation, additional, higher, opCondition, [date, timeZone, short], direction]` (from `mts_markers_fnc_createMarkerLocal`). Metis is APL-ND: read it, do not copy code or textures.
- Draw around the icon in the map draw handler: echelon above, designation right, op condition bar under, dashed frame when planned.
- DTG filled on PLACE from mission date and time.
- CBA setting: APP-6 colours or game colours.

## Storage: namespace, saved per mission

- Server: HashMap `ghost_maptools_items` (id → record) in a server-only namespace. Clients keep a copy of the channels they read.
- Record: `[id, kind, channel, owner, points, style, tag, text, info, locked, editedBy, editedAt]`; `info` as above for markers.
- Save per mission: key = `missionName` (+ PAC mission or version name). Write on place, edit, move, delete, batched every few seconds, to PAC `<unit>.mapitems.<mission>` through `ghostd_pacdb`; fallback server `profileNamespace` `ghost_mapitems_<mission>` + `saveProfileNamespace`.
- Load at mission start for that key only. JIP: send the list for the player's channels.
- MY MAP: player's `profileNamespace`, same key.
- Admin: clear a mission's items.

## Views per draw type

Pictures: `images/bft_bar_marker.svg`, `bft_bar_line.svg`, `bft_bar_free.svg`, `bft_bar_square.svg`, `bft_bar_circle.svg`, `bft_bar_axis.svg` (generator `docs/tools/gen_views.py`, which reads `docs/tools/gen_bar5.py`; run from `docs/tools` with the images folder as the argument). Under DRAW: MARKER shows icon tabs, modifiers and amplifiers; LINE and FREE show the TAG row, width, solid or dashed; SQUARE and CIRCLE show the TAG row, fill, solid or dashed (CIRCLE adds radius); AXIS shows the arrows and width.

## ATTACK, DEFEND, OBSTACLE tabs

Tactical graphics, three tabs after AXIS. Lists in `DESIGN_BFT_UI.md` section 14.

- ATTACK: attack, seize, clear, breach, bypass, fix, isolate, interdict, neutralize, destroy, suppress, support by fire, follow and assume, follow and support, canalize, contain, turn, disrupt; defeat and reduce as text. Hostile forms for attack, destroy, disengage.
- DEFEND: defend (battle position), strong point, retain, secure, occupy, block, delay, withdraw, disengage, screen, guard, cover, ambush, engagement area.
- OBSTACLE: obstacle line, minefield, wire, ditch, abatis, gap or lane, obstacle effects (block, turn, fix, disrupt), contaminated area.
- Each graphic is a shape in unit space (start 0,0, end 1,0; area graphics corner to corner), scaled and rotated to the two presses; drawn with `drawLine`, `drawArrow`, `drawPolygon`, `drawIcon` for letters. Built once on place or edit.
- Table `TASK_SHAPES` in `ghost_maptools`: `[id, tab, name, letter, kind (line or area), parts, hostileParts]`.
- Record kind `task`, same storage, channel and edit rules as axis arrows.

## AXIS

| Axis arrow | Default colour | Outline |
| --- | --- | --- |
| Main attack | Blue (friend) | Solid |
| Supporting attack | Blue (friend) | Dashed |
| Enemy | Red (hostile) | Solid |
| Counterattack | Red (hostile) | Dashed |

Pick one, press 2 to 6 points, right press ends, PLACE. A colour pick overrides the default.

## For Code

1. Engine markers cannot draw a filled, tapering band, a rotated filled shape with a dash, or a free-hand line with width. So lines, shapes, free hand and axis arrows are records, not markers: kind, points, width, colour, dashed, tag, text, channel, owner.
2. One record, many views: an item lives on one channel and is drawn in every view that has that channel's layer on. Never copy per view. Default channels: FIRES read by fires and air crews, views STRIKE, TAC, Commander, Airspace; AIR read by air and fires, views Airspace, STRIKE. Share by custom channel, never a game channel: MY MAP stays local; any other channel goes through the server to its readers. JIP gets the current list. Register each channel as a BFT layer so `layerShow` and the BFT page's toggles apply.
3. A record with a C2 tag is also a C2 measure: the server hands it to `c2_fnc_srvMeasureSave`, so triggers and the status board see it. Changing or clearing the tag updates or removes the measure.
4. Draw in the map draw handler `ghost_maptools` already hangs on every host (`fnc_attach`, `fnc_draw`), so it shows on the vanilla map, the tablet and the BFT alike.
5. FREE: sample the cursor while held, drop points closer than a few metres, simplify on release (Douglas-Peucker), store as a line.
6. Axis shape: smooth the points (Catmull-Rom), offset left and right by half the width at each point (tapering to half at the head), add the head triangle. Fill as a triangle strip, outline as one polygon. Build it on PLACE or edit, not every frame. Check on the wiki which map draw commands fill before choosing.
7. Delete with the Delete key while the cursor is over your own item (hit test on the hover position).
8. Edit after placing: double-click loads the item into the bar with all its fields (`markerCardDraw` filled from the record). PLACE sends `srvItemUpdate [id, fields]`; drag sends `srvItemMove [id, pos]`. The server checks owner, leader or admin and the LOCKED flag, writes the same record id, stamps `editedBy` and `editedAt`, and sends the update to the channel's readers. Never delete and re-place. A tag change on a C2 measure goes on to `c2_fnc_srvMeasureSave`.
9. Preview: while drawing or editing, the item draws at the points, like the card's marker preview (`cardPreview`).

## Icons

Every new texture is listed in `ICONS_TO_MAKE.md` (140). Make them before the bar is built; placeholders until then.

## Open questions

- Should other players be able to delete an item on a shared channel, as with markers, or only its owner and admins?
- Width handle on the map as well as S, M, L, or presets only?
