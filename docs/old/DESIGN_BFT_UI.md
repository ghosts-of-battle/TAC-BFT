# DESIGN_BFT_UI

Screen layout, BFT-only mode, tracks, icon menus, target numbers, settings pages.
Pictures: DESIGN_BFT_MOCKUPS.html.

![BFT mockups](images/mockups_bft.png)

## 1. Device classes

| Class | Devices | Net chips across |
|---|---|---|
| Full size | Large tablet, vehicle, UAV, RDC | 6 |
| Small landscape | Phone | 4 |
| Small portrait | Side, side 2 | 4, shown as numbers |
| Aircraft | Aircraft display. See DESIGN_AIR_DISPLAY.md | 4 |

## 2. Screen regions

Top to bottom. Portrait devices stack the same regions narrower.

| # | Region | Content |
|---|---|---|
| 1 | Tile row | Live tiles, then the "BFT only" button at the right end |
| 2 | Map | Map, tracks, control measures, north arrow, view bar when open |
| 3 | Cursor strip | Cursor grid, elevation, bearing and range from own position (2026-12-04, docs/layout-cursor-strip; own grid, heading, date-time group, GPS and link pills are on the device bar; the view chip is at the map's top left) |
| 4 | Notification row | From the host notification system |
| 5 | Net row | Radio / VOIP net chips. Always the bottom row |

The cursor strip is one line, monospace, never hidden.

## 3. Modes

Mode decides how much chrome shows. View decides what is on the map. They are independent.

| Region | Full | BFT only, small devices | BFT only, full size |
|---|---|---|---|
| Tile row | Shown | Hidden | Hidden |
| Side panels | Shown | Hidden | Hidden |
| Map and tracks | Shown | Shown | Shown |
| Cursor strip | Shown | Shown | Shown |
| Notification row | Shown | Hidden | Hidden |
| Net row | Shown | Shown | Hidden (setting can keep it) |
| "Show all" button | — | Map corner, top right | Map corner, top right |

The map takes the space the hidden rows give up. BFT only shows the map only: no tiles, no side panels.

Who's-talking stays on the net chips. Where the chips are hidden it shows on the talking chip over the map.

### 3.1 BFT-only button

| State | Label | Place |
|---|---|---|
| Full | BFT only | Right end of the tile row |
| BFT only | Show all | Top-right corner of the map |

### 3.2 Tile peek

Removed 2026-12-04.

### 3.3 Break-through

In BFT only the notification row is hidden. Two things force it back until acknowledged:

- a FLASH message
- a TIC

The tile row stays hidden. Everything else waits.

### 3.4 Walking view keys

BFT only is a mode of the walking view. It adds no keys and changes none. The device keys keep the jobs they already have: on the tablet F1 to F4 open their apps, and in the walking view they are the keys below. Views change from the view chip or the two unbound keybinds (section 4).

| Key | Walking view job (default) |
|---|---|
| F1 | Map zoom in |
| F2 | Ear for the active net. During a call: quick add |
| F3 | Mute the active net |
| F4 | Map zoom out |
| Left, right | Net page left / right |
| Answer, decline | Answer / hang up, decline |
| Action | Context action on what you look at |

Changed 2026-12-04: F1 and F4 were accept a call and decline, which the answer and decline keys (F7, F8) already do. They are now map zoom in and out. Not built yet: the code defaults still say accept and decline.

Each device button's job is a setting (`tacbft_devices_buttonF1` .. `buttonRight`).

While the wrist watch is up, F1-F4, left and right go to the watch. While the RADIO app is open they are its soft keys.

Key layouts are in README, Keys.

## 4. Switching views

| Way | How |
|---|---|
| View chip | In the readout strip. Shows the current view name. Tap it to open the view bar |
| View bar | A row of buttons along the top of the map, one per view. Tap one and the bar closes |
| Keys | Two unbound keybinds (next, previous) for use anywhere. No device key |
| Quick set | In settings, tick up to four views. The bar and the keys cycle only those |

Views are defined in DESIGN_VIEWS.md.

## 5. BFT tile

| Part | Shows |
|---|---|
| Label | BFT |
| Value | live / stale, for example `12 / 3` |
| Dot | Link state |
| Tap | Opens the BFT page |

If a messaging tile exists, its value becomes counts by precedence: `F·I·P·R`. See README Q1.

## 6. Track symbols

| Track | Symbol |
|---|---|
| Self, on foot | Arrowhead in the Self colour, pointing along heading |
| Self, mounted | Vehicle frame with a highlight ring |
| Own squad | Circle in team colour, role letter inside: TL, +, R, FO, blank = member |
| Other friendly | Rectangle frame, Friendly colour |
| Friendly air | Arch frame, Friendly colour |
| Hostile | Diamond frame, Hostile colour |
| Hostile air | Tent frame, Hostile colour |
| Neutral | Square frame, Neutral colour |
| Unknown | Quatrefoil frame, Unknown colour |
| Suspected, or no line of sight | Same frame, dashed |
| Rolled-up unit | Friendly frame with echelon dots above and a count |

Frame shapes follow MIL-STD-2525 / APP-6 affiliation shapes.

## 7. Track states

| State | Looks like |
|---|---|
| Live | Full colour |
| Stale | Same symbol and colour at the stale fade strength (default 40%). Keeps last position. Age label, for example "4m" |
| No GPS | Diagonal slash through the marker |
| Dropped | Removed from the map |

A stale squad circle keeps its team colour and role letter. It does not turn gray.

| Link dot | Meaning |
|---|---|
| Green | Reporting normally |
| Amber | Degraded: updates late |
| Red | Jammed or no link. Own picture is frozen |
| White | Unknown. Device just powered on |

Jammed: the dot goes red, a "NO LINK" note shows on the map with a frozen-for timer, every track freezes and gains the slash, then each fades at the stale timer. The map never blanks.

## 8. Icon action menus

Tap a track. A small menu opens beside it. Works in every mode and view.

### 8.1 Friendly icon

| Action | Does |
|---|---|
| Message | Opens messaging addressed to that track |
| Tune radio | Switches the active net chip to that unit's squad net |
| Set waypoint | Drops a waypoint on the track's last reported position |
| Set path | Draws a straight route from you to the track |
| Range line | Pins bearing and distance |
| Lock | Map follows the track |
| Details | Callsign, unit, role, speed, heading, report age |

### 8.2 Enemy icon

| Action | Does |
|---|---|
| Marker | Edit the marker: type, size, note |
| Target number | Assigns the next free number |
| Call for fire | Opens the CFF template with grid and target number filled in |
| CAS | Opens the CAS template with grid and target number filled in |
| Range line | Pins bearing and distance |
| Clear | Removes the marker |
| Details | Type, source, report age |

Call for fire and CAS are gated. See README D9. Without a messaging app loaded, Message, Call for fire and CAS are hidden.

### 8.3 Aircraft icon

Friendly menu, with these rules:

- Message is greyed on an aircraft with no player in the pilot or copilot seat.
- A Hatchet aircraft shows a `JVMF` tag in the menu header.

### 8.4 Runway and helipad icons

| Action | Does |
|---|---|
| Set waypoint | As above |
| Range line | As above |
| Send as LZ | Puts the grid into an LZ message (helipads only) |
| Details | Name, heading or pad number, elevation |

## 9. Target numbers

| Rule | Value |
|---|---|
| Format | Squad abbreviation, dash, digit: `NMD-3` |
| Range | 1 to 9 per squad |
| Which number | Lowest one not in use |
| Drawn | Next to the target, in the Target number colour |
| Seen by | Everyone who can see that marker |
| Life | 5 minutes (setting) |
| Fade | Label fades over its last minute, then goes |
| After it expires | The number is free again. The enemy marker stays |
| All nine in use | The oldest is recycled |
| CFF or CAS on an unnumbered target | Assigns one automatically |

## 10. Colours

Every colour below is a CBA colour setting, client side.

| Setting | Default |
|---|---|
| Self | #4A90D9 |
| Friendly | #4A90D9 |
| Hostile | #D9534F |
| Neutral | #5CB85C |
| Unknown | #E8C547 |
| Target number | #E8C547 |
| Selected / hook outline | #9CC7F2 |
| FLASH break-through bar | #4A1C1A |
| Stale fade | 40% of full strength |

Not settings: the four link dot colours, and team colours.

## 11. BFT page

Opened from the tile. This is "edit the current view".

- One toggle per layer in the current view.
- Friendly: all / squad only / none, by echelon.
- Enemy and unknown: all / none, max age.
- Labels: callsign, callsign + age, off.
- Always visible: FILTERING OFF FRIENDLY SA INCREASES RISK OF FRATRICIDE

## 12. Settings pages

SETTINGS > BFT. The full CBA list is in DESIGN_BFT_FUNCTIONS.md section 9.

| Block | Rows |
|---|---|
| Defaults | Default view and default mode, one pair per device class |
| Quick views | Up to four ticked |
| BFT only | Keep net chips on full size, flash breaks through |
| Tracks | Labels, stale fade |
| Colours | Section 10 |
| Server | Stale after, drop after, tick rates, target number life, role gates |

## 13. Real-world basis

| We copy | From |
|---|---|
| Link and GPS status dots | FBCB2 JCR "gumballs" |
| Own grid and date-time group always on screen | FBCB2 JCR |
| Unread count split by precedence | FBCB2 FIPR button |
| Filter page with a fratricide warning | FBCB2 SA Filters |
| Icons fade as they age | FBCB2 |
| Teammates as team-colour circles with a role letter | ATAK |
| Diagonal slash for no GPS | ATAK |
| North arrow toggles north-up / track-up | ATAK |
| Tap an icon for a menu of actions | ATAK radial menu, JBC-P "hook" |

Sources are in RESEARCH.md.

## 14. The BFT bar (TODO)

Not built. Plan only. Build steps for Code are in `TODO_BFT_DRAW_BAR.md`, icons in `ICONS_TO_MAKE.md`. Shareable copy: Claude doc "BFT bar: drawing, markers and icons" (https://claude.ai/artifact/PNLSPwqxHFFHFC7h59hTHK).

In BFT view on full-size devices, the existing map marker card (`ghost_maptools`, the MARK card) becomes a bar docked on the right of the map, always open. The TOOLS drop-down (`LAYOUT_CURSOR_STRIP.md`) moves into it as a row on top. The C2 DRAW drop-down goes: its job is done by the DRAW row and line tags. SHOW ALL stays at the map's top right.

![The BFT bar](images/bft_draw_bar.svg)

One view per draw type: [MARKER](images/bft_bar_marker.svg), [LINE](images/bft_bar_line.svg), [FREE](images/bft_bar_free.svg), [SQUARE](images/bft_bar_square.svg), [CIRCLE](images/bft_bar_circle.svg), [AXIS](images/bft_bar_axis.svg). Pictures under "Views per draw type" at the end of this section.

Top to bottom:

| Part | Contents | New or existing |
|---|---|---|
| Header | MARK and the cursor grid | Existing (card) |
| MAP TOOLS | Icon cells: CENTRE, RULER, PROTRACTOR, GRID / VIEWSHED, ROUTE, RINGS, LOS / GO TO GRID box, CLEAR | Existing tools, moved into the bar; icons are new |
| DRAW | Icon cells: LINE, SQUARE, CIRCLE, FREE, MARKER. MARKER is the default | New row; MARKER is the card as now |
| TAG | Shown after a line or shape is drawn: what it is (list below) | New |
| Tabs | BASIC, MIL, BLU, OPF, IND, CIV, FLAG, Ghost, then AXIS, ATTACK, DEFEND, OBSTACLE | The last four are new |
| Icon grid and pager | The tab's icons. AXIS: main attack, supporting attack, enemy, counterattack | Axis arrows are new |
| Colours | First row: BLUFOR, OPFOR, INDEP, UNKNOWN (side colours, the NATO standard identity colours, below). Then the card's other swatches. Part of the colour block, not a section of its own | First row is new; swatches existing |
| S M L, direction | On AXIS and for lines, S M L set the width | Existing; width use is new |
| TEXT, audience, PLACE, CANCEL | Text and PLACE / CANCEL as now; the channel row lists our custom channels (below) | Custom channels are new |

**DRAW row.** Five tools, nothing more:

| Tool | How | Result |
|---|---|---|
| MARKER | Default. Pick an icon from the tabs, press the map, PLACE | A marker, as the card does now |
| LINE | Press points, right press ends | A line through the points |
| SQUARE | Press one corner, press the other | A rectangle |
| CIRCLE | Press the centre, press the edge | A circle |
| FREE | Hold and drag (free hand), release ends | A free-hand line |

The bar opens on MARKER and goes back to MARKER after each PLACE or CANCEL.

**Tagging.** After a LINE, FREE, SQUARE or CIRCLE is drawn, the TAG row shows what it can be. NONE (a plain drawing) is the default. A tag gives it its meaning: name, look and, for C2 measures, its triggers (`DESIGN_C2_APP.md`). The tag can be changed later with a double-click.

The TAG row is filtered by the draw choice: it only lists tags that fit what was drawn.

| Drawn with | Tags offered |
|---|---|
| LINE | NONE, phase line, LOA, boundary, route, gun-target line, corridor |
| FREE | NONE, phase line, boundary, route |
| SQUARE | NONE, objective, assembly area, kill box, no fire area, no fly area, impact area, LZ/PZ, named area |
| CIRCLE | NONE, objective, ROZ, holding area, no fire area, no fly area, impact area, LZ/PZ, named area |

Then the view filters again: only the tags that view offers (table below) stay.

Air tags (corridor, ROZ, no fly area, holding area, kill box, impact area, no fire area) also carry an altitude band (from / to, ft) and a state (HOT / COLD), set on double-click. The AIRSPACE page and the airspace warnings read them (`DESIGN_FLIGHT_APPS.md` section 4).

**AXIS** (the axis arrows tab): an axis of advance or attack is an arrow from the AXIS tab. Pick one, press 2 to 6 points on the map, right press ends, PLACE. A curved band through the points, tapering to about half width at the head, filled about 28% in its colour, the name along the middle.

| Axis arrow | Default colour | Outline |
|---|---|---|
| Main attack | Blue (friend) | Solid |
| Supporting attack | Blue (friend) | Dashed |
| Enemy | Red (hostile) | Solid |
| Counterattack | Red (hostile) | Dashed |

Any colour pick overrides the default.

**ATTACK, DEFEND and OBSTACLE tabs** (tactical graphics). Three icon tabs after AXIS, under MARKER, so the drawing graphics are sorted by what they are for. US/NATO tactical mission task graphics (reference: user-supplied chart of US/NATO task symbols and their Russian equivalents) plus the common defensive and obstacle graphics.

| Tab | Graphics |
|---|---|
| ATTACK | Attack, seize, clear, breach, bypass, fix, isolate, interdict, neutralize, destroy, suppress, support by fire, follow and assume, follow and support, canalize, contain, turn, disrupt; defeat and reduce as text |
| DEFEND | Defend (battle position), strong point, retain, secure, occupy, block, delay, withdraw, disengage, screen, guard, cover, ambush, engagement area |
| OBSTACLE | Obstacle line, minefield, wire, ditch, abatis, gap or lane, obstacle effects (block, turn, fix, disrupt), contaminated area |

- Hostile forms: attack, destroy and disengage have a Russian form, drawn when the enemy colour is picked. The rest draw the US form in red.
- Placing: pick a graphic, press the start, press the end. The two presses set position, direction and length, so the graphic stretches to fit (a seize arrow from its circle to the objective, a breach across the obstacle, a block across a road). Area graphics (battle position, engagement area, minefield) take the two presses as opposite corners. S M L set line weight.
- The task letter (B, C, D, F, I, N, O, R, S, T...) draws on the graphic as in the chart. Text adds a name.
- These are records like axis arrows (drawn by our handler, stored per mission, editable). Shown in Commander, TAC and Ground views; OBSTACLE also in Vehicle view; none in Airspace, STRIKE or ISR by default.

**Colours.** The first row of colours is the sides, in the NATO joint military symbology (APP-6) standard identity colours: BLUFOR (blue), OPFOR (red), INDEP (green), UNKNOWN (yellow). They are one press away. They sit in the colour block as its first row, not as a separate SIDE section. The other swatches follow (purple and the rest). For markers, lines, shapes and axis arrows.

| Button | Means (APP-6) | Frame shape in APP-6 | Line and marker (medium) | Area fill (light) |
|---|---|---|---|---|
| BLUFOR | Friend | Rectangle | `#00A8DC` (0, 168, 220) | `#80E0FF` (128, 224, 255) |
| OPFOR | Hostile | Diamond | `#FF3031` (255, 48, 49) | `#FF8080` (255, 128, 128) |
| INDEP | Neutral | Square | `#00E26E` (0, 226, 110) | `#AAFFAA` (170, 255, 170) |
| UNKNOWN | Unknown | Quatrefoil | `#FFFF00` (255, 255, 0) | `#FFFF80` (255, 255, 128) |

- The colour names and meanings come from the Wikipedia article on NATO Joint Military Symbology, which gives no RGB values. The light shades are confirmed: Metis Marker's `CfgMarkerColors` uses exactly these (`{0.502, 0.878, 1}`, `{1, 0.502, 0.502}`, `{0.667, 1, 0.667}`, `{1, 1, 0.502}`). The medium shades are not confirmed by any source read; check them against the MIL-STD-2525D colour table before building, or use the light shade for everything.
- Lines, outlines and marker icons use the medium shade. SQUARE and CIRCLE fills use the light shade at the fill alpha.
- In code: one table `GVAR(stdColours)` in `ghost_maptools`, `[name, meaning, medium RGBA, light RGBA]`. Not the game's `ColorWEST` etc., which are different shades.
- APP-6 also uses solid for present and dashed for planned. Lines and shapes keep a DASHED toggle for planned measures.
**Marker information.** A MARKER can carry information, the way an APP-6 symbol does. Reference: the Metis Marker mod (Workshop 1508091616; source at github.com/Metis-Team/mts_marker). It builds NATO symbols from parts instead of a fixed list. Its licence is APL-ND (no derivatives), so we take the field list only, not its code, textures or UI.

A MARKER is built from parts, as in APP-6: a frame, an icon, modifiers and amplifiers. All but the icon are optional.

| Part | Where | What |
|---|---|---|
| Frame | The outline | Identity (colour row: friend, hostile, neutral, unknown), status (solid = present, dashed = planned or anticipated) |
| Icon | Inside the frame | From the icon tabs (infantry, armour, artillery, recon, engineer...) |
| Modifier 1, modifier 2 | Inside the frame, above and below the icon | Pictorial or letters that add to the icon (e.g. wheeled, tracked, mountain) |
| Amplifiers | Outside the frame | Optional text or graphics, below |

Amplifiers, all optional:

| Amplifier | Where it draws | Input |
|---|---|---|
| Echelon | Above the frame | Pick: team, squad, section, platoon, company, battalion, regiment, brigade, division, corps, army, army group |
| Reinforced or reduced | Right of the echelon | Pick: +, -, ± |
| Higher formation | Right of the frame | Text (Metis: max 6 characters) |
| Unique designation | Left of the frame | Text, e.g. 1 (Metis: max 3 characters) |
| Additional information | Right of the frame, above higher formation | Text |
| Date-time group (DTG) | Below the frame | Filled on PLACE from mission date and time with time zone letter; long or short (HHMMZ); editable |
| Operational condition | Bar under the frame | Pick: fully capable, damaged, destroyed |
| Direction of movement arrow | From the bottom of the frame, or the HQ staff | Uses the existing direction (Metis: 16 compass points) |
| Headquarters staff indicator | Staff down from the frame's bottom left | Toggle |

- The icon tabs stay as they are. Modifiers draw inside the frame, amplifiers outside, so any icon can take them.
- Second reference: an APP-6A symbol template (user supplied): echelon marks (••• platoon, I company, II battalion, III regiment, X brigade, XX division), arms icons (infantry X, artillery dot, armour oval, recon slash, engineer, signals), HQ staff, anticipated position as a dotted frame, movement and planned movement (dashed) arrows. The MIL tab should hold at least these arms icons.
- Hover shows the full info.
- **Editable after placing.** Double-click a placed marker (or line, shape, axis): the bar loads it with every field filled in: icon, colour, size, direction, text, info fields, tag, channel. Change anything, press PLACE to save, CANCEL to leave it as it was. Drag a placed item to move it. The server updates the same record (same id), so every reader sees the change; it is not deleted and placed again.
- **Who may edit:** the owner, leaders of the channel's squads, and admins. A LOCKED toggle on the item (as Metis has editable / not editable) stops everyone but the owner and admins.
- **Edited** shows on hover with who and when (DTG of the last change).
- Tags (above) are for lines and shapes. Info is for markers.
- A CBA setting picks APP-6 colours (the table above) or the game's own colours, as Metis does.
- Info goes with the marker on its custom channel, not a game channel.

**Stored per mission.** A marker's extra information (frame, modifiers, amplifiers, tag, channel, owner, edit stamps) is not something an engine marker can hold, so every bar item is a record in our own namespace:

- On the server: one HashMap `ghost_maptools_items` (id → record) in a server-only namespace, the way Metis keeps `mts_markers_namespace`. Clients hold a copy of the items on the channels they read.
- Saved per mission: the key is the mission (`missionName` plus the PAC mission or version name when there is one). Saved on every place, edit, move and delete (batched every few seconds) to the PAC database as `<unit>.mapitems.<mission>`; without the database, to the server's `profileNamespace` under `ghost_mapitems_<mission>`.
- Loaded at mission start for that mission only, so another mission's markers never show. JIP gets the current list for its channels.
- MY MAP items are saved on the player's own machine under the same mission key.
- An admin action clears a mission's saved items.

How Metis does it, and why we differ:

| | Metis Marker | Ours |
|---|---|---|
| Drawing | A family of engine markers per symbol: frame, HQ, direction, echelon, and one marker per text character | One record, drawn by our map draw handler |
| Name / id | `mtsmarker#<random>/<player UID>/<channel id>` | Server record id |
| Sharing | Game channels (global, side, command, group, vehicle) via `remoteExec` | Custom channels, BFT layers |
| Icon | Icon plus modifier 1 and modifier 2, from IDs in their wiki | The card's icon tabs |
| Frame | Identity (blu, red, neu, unk), dashed, HQ | Colour row, status, HQ |
| Colours | CBA setting: APP-6 or vanilla | Same |

Data shape to match, so a Metis-placed marker could be read later: `[[identity, dashed, hq], [icon, mod1, mod2], [echelon, reinforced, reduced], designation, additional, higher, opCondition, [date, timeZone, short], direction]`.

**Custom channels, not the game's.** The bar does not use GLOBAL, SIDE, CMD, GROUP or VEH. Its channel row lists our own channels: MY MAP (only me), then the channels the unit defines. Each item placed from the bar, markers included, goes on one channel.

| Channel field | What it sets | Example |
|---|---|---|
| Name | The button text | FIRES |
| Who reads | Squads, roles, skills, or everyone on the BFT net (same shape as the VON net rows) | JFO skill, HQ |
| Who may place | The same shape | JFO skill |
| Views | Which BFT views show it by default | STRIKE, TAC, Commander, Airspace |

Example set: SQUAD, PLATOON, C2, FIRES, AIR, INTEL.

**Shared, not isolated.** An item is placed once, on one channel, and every view that has that channel on shows the same item. Nothing is copied per view. So air sees the fires icons when the FIRES channel lists air crews in who reads and Airspace in its views: gun-target lines, impact areas, kill boxes, no fire areas and target points then show in Airspace view next to the corridors and ROZs. That is the default for FIRES. The same goes the other way: AIR (corridors, ROZ, holding areas) shows in STRIKE so fires can see where aircraft are. Whether a view shows a channel is a default; the BFT page can switch it on or off per view. Who may place on FIRES stays the fires roles and skills; air crews read it only.

**The view decides what shows.** Each channel is a layer of the BFT: the view's default turns it on or off, and the BFT page toggles it per view like any other layer (section 11). Changing view changes which channels' drawings are on the map. Channels are defined in the mission or the unit's database (PAC), like nets, not in code.

Everything on a channel is our own record held by the server and drawn by our map draw handler, not an engine marker. Sharing, JIP and deleting go through the server.

**By view.** The bar offers what the current view shows (`DESIGN_VIEWS.md` section 2). Switching view swaps the tags offered and the tab the icons open on. MAP TOOLS, the DRAW row, the marker tabs, colours, text and channels stay the same in every view.

| View | Line tags (LINE, FREE) | Shape tags (SQUARE, CIRCLE) | AXIS | Icons open on |
|---|---|---|---|---|
| Commander | Phase line, LOA, boundary | Objective, assembly area | All four | MIL |
| Ground | Phase line, route | Objective, assembly area | All four | BASIC |
| TAC | Phase line, LOA, boundary, route | Objective, assembly area, no fire area | All four | MIL |
| Airspace | Corridor | ROZ, no fly area, holding area, kill box, LZ/PZ | None | Air points |
| STRIKE | Gun-target line | Kill box, impact area, no fire area | None | OPF |
| ISR | None | Named area | Enemy and counterattack only | OPF |
| Vehicle | Route, phase line | None | All four | MIL |

Points (checkpoint, rally point, TRP, IP, waypoint, target point) are markers: MARKER with an icon from the tabs.

No BACK, DONE or DELETE buttons. A right press ends a line; SQUARE and CIRCLE end on the second press; FREE ends on release. Deleting: hover over your own item and press the Delete key, the way the game's own map deletes a marker. A double-click on your own item opens the card on it to change it, tag included. An item drawn in one view stays on the map in every view whose layers show it. In Vehicle view (track-up, crew) the bar starts collapsed.

**Icons to make:** the full list (140: tool cells, AXIS, ATTACK, DEFEND and OBSTACLE thumbnails, APP-6 frames, unit icons, modifiers, echelon marks, C2 point markers) is in `ICONS_TO_MAKE.md`.

**Icons on the tool buttons:** every MAP TOOLS and DRAW cell is an icon cell like the card's icon grid, with its short name under the icon (centre crosshair, ruler, protractor, grid, viewshed cone, route, rings, LOS, go-to pin, clear; line, square, circle, free-hand squiggle, marker pin). The card's existing icons are unchanged. Textures: vanilla UI textures where one fits, else our own, made from `art/` sources the way the buddy star is.

Full view is unchanged: the right tools panel keeps its MAP TOOLS and C2 DRAW, and MARK opens the card beside the point as now.

### Views per draw type

What the bar shows for each draw choice. MAP TOOLS and DRAW are always on top; the part under them changes.

| Draw choice | Under DRAW | Then |
|---|---|---|
| MARKER | Icon tabs and grid | Colours, S M L and direction, modifiers and amplifiers, text, channel |
| LINE | TAG row (line tags for this view) | Colours, width S M L, solid or dashed, text, channel |
| FREE | TAG row (free-hand tags) | Same as LINE |
| SQUARE | TAG row (square tags) | Colours, fill 0 / 25 / 50%, solid or dashed, text, channel |
| CIRCLE | TAG row (circle tags) | Same as SQUARE, plus the radius in metres |
| AXIS (tab under MARKER) | Axis arrows | Colours, width S M L, text, channel |
| ATTACK, DEFEND, OBSTACLE (tabs under MARKER) | Tactical graphics | Colours, weight S M L, text, channel; start and end press |

![MARKER](images/bft_bar_marker.svg)

![LINE](images/bft_bar_line.svg)

![FREE](images/bft_bar_free.svg)

![SQUARE](images/bft_bar_square.svg)

![CIRCLE](images/bft_bar_circle.svg)

![AXIS](images/bft_bar_axis.svg)
