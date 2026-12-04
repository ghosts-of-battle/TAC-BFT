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
| 3 | Readout strip | View chip, own grid, cursor grid (full size only), date-time group, link dot, GPS dot |
| 4 | Notification row | From the host notification system |
| 5 | Net row | Radio / VOIP net chips. Always the bottom row |

The readout strip is one line, monospace, never hidden.

## 3. Modes

Mode decides how much chrome shows. View decides what is on the map. They are independent.

| Region | Full | BFT only, small devices | BFT only, full size |
|---|---|---|---|
| Tile row | Shown | Hidden, peek available | Hidden, peek available |
| Map and tracks | Shown | Shown | Shown |
| Readout strip | Shown | Shown | Shown |
| Notification row | Shown | Hidden | Hidden |
| Net row | Shown | Shown | Hidden (setting can keep it) |
| "Show all" button | — | Map corner, top right | Map corner, top right |

The map takes the space the hidden rows give up.

Who's-talking stays on the net chips. Where the chips are hidden it shows as one item in the readout strip.

### 3.1 BFT-only button

| State | Label | Place |
|---|---|---|
| Full | BFT only | Right end of the tile row |
| BFT only | Show all | Top-right corner of the map |

### 3.2 Tile peek

Brings the tile row back for a moment without leaving BFT only.

| Rule | Behaviour |
|---|---|
| Open | Hold F3, or tap the handle at the top edge of the map |
| Close | Release F3, tap the handle again, or 5 s with no touch (setting) |
| Looks like | Tile row slides in over the top of the map. Nothing else moves |
| Handle badge | Count of hidden tiles with something new, coloured by the highest precedence waiting |
| Tap a tile while peeking | Opens that app. Closing it returns to BFT only |

### 3.3 Break-through

In BFT only the notification row is hidden. Two things force it back until acknowledged:

- a FLASH message
- a TIC

The tile row stays hidden. Everything else waits and counts on the peek handle.

### 3.4 Keys in BFT only

Device F-keys, numpad 5 to 8.

| Key | Does |
|---|---|
| F1 | Previous view |
| F2 | Next view |
| F3 | Peek tiles (hold) |
| F4 | Show all |

Outside BFT only these keys keep their existing jobs.

## 4. Switching views

| Way | How |
|---|---|
| View chip | In the readout strip. Shows the current view name. Tap it to open the view bar |
| View bar | A row of buttons along the top of the map, one per view. Tap one and the bar closes |
| Keys | F1 and F2 in BFT only. Two unbound keybinds (next, previous) for use anywhere |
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
| BFT only | Keep net chips on full size, flash breaks through, peek timeout |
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
