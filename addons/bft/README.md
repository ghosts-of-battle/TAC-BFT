# BFT

`tacbft_bft`

Blue Force Tracking. Every group that has its tracker on draws a marker on the
map for everyone entitled to see it, updated on a server-time tick so two people
looking at the same map see the same picture.

Entitlement is a NETWORK, not a side. A group transmits on a list of codes and
listens on another; a marker is drawn when one of the viewer's codes appears in
the target's transmit list. A group nobody has configured transmits on its own
side's name, so out of the box it behaves like a side tracker - and the moment a
mission calls `tacbft_bft_fnc_networkAdd`, that group is off the side net and on
whatever nets it was given. Faded markers are the other half of that contract:
they mean you can see them and they cannot see you.

Position is deliberately not the truth. Tracking picks where the group is - the
leader, or an average pulled towards the rest of the group - and trailing decides
how far behind that the marker is allowed to lag, so a tracker reads like a radio
report rather than a live feed. All of it is drawn locally off group variables:
the update rate costs nothing on the network.

**The tracker switch is a property of the group, not of the man**, and that is
right — a group is what gets a marker — but it means the answer follows the group
you are in. Move into another group, get given your own team, slot somewhere
else, and you arrive in a group nobody has switched on: your marker vanishes and
the tracker looks broken while doing exactly what it was told. `autoEnable` runs
on CBA's `group` and `unit` player events as well as at start, so a group with no
answer gets the default one. A group whose visibility somebody *has* set — a
mission init field, its leader through the map menu, an admin — keeps it.

Group leaders own their own marker through ACE self interaction with the map
open - name, icon, colour, tracker on or off. A logged-in admin sees every group
regardless of nets, tracker state or side obfuscation, and drives the whole
system from chat with `#tacbft bft.*`; `#tacbft help` lists them.

Not tacbft's design. This is **Jacco Douma's** BFT, ported over from Team
Collaboration Aides - see Credits.

## Tracks

Since TAC-BFT stage 3 (docs/DESIGN_BFT_FUNCTIONS.md, PORT.md P7) the map shows
**one track per device carrier or crewed vehicle**, not one marker per group.
The group marker is still there behind the `groupMarkers` setting (off by
default). Who you may see is the same network rule as above (`canRead`).

- **Sampled, not live.** `trackTick` runs every second on each client. Your squad
  reports every `tickSquad` seconds (2), everyone else every `tickOther` (5).
  Tracks jump between reports. Nothing is sent: positions are on every client.
- **Who reports.** A man on foot with a device - the phone, a side device, the
  RDC or the Android (`carriesDevice`) - or any crewed vehicle. With `aiCarry`
  on (default), AI soldiers count as carrying one. Your own squad stays one
  circle per man, mounted or not. A dead man keeps reporting while he holds a
  device (README D3).
- **States.** Live; stale after `staleAfter` seconds (60) - drawn at `staleFade`
  (40%) with an age label, a squad circle keeps its team colour; dropped after
  `dropAfter` minutes (10).
- **Link.** White for 10 s after a device is equipped, green, red (no device:
  no samples, every track freezes with a slash, a `NO LINK` note with a
  frozen-for timer). The map never blanks.
- **Reported tracks.** Hostile, neutral and unknown tracks a person reports
  (`addReportedTrack`), held by the server and synced to all, JIP included.
  They show their age and stay until cleared (`clearTrack`).
- **Target numbers.** `assignTargetNumber`: squad abbreviation, dash, lowest free
  1-9 (`NMD-3`), oldest recycled at nine. They last `targetNumberLife` minutes
  and fade over the last one.
- **Draw.** Frames are the vanilla NATO markers (`b_`/`o_`/`n_` plus type) in
  the colour settings. Labels go when zoomed out. At most `maxTracksDrawn`
  tracks; the farthest outside your squad go first.
- **Look (2026-12-24).** Over the stock map only. One icon size and the one
  text size; labels outlined on a faint dark strip (`drawLabel`). Zoomed out,
  other squads' men roll up into one mark, `1-1 x6`. Your own mark has a soft
  facing cone, no arrow. Talking rings are green: radio darker, direct
  lighter.
- **Height shading (2026-12-24, for pilots).** A layer, LAYERS > MAP DATA >
  HEIGHT SHADING, off until switched on, on every device (`LAYERS_OFF`). The
  ground in view in square cells, tinted low to high, green through yellow to
  tan, see-through over the stock map and under every mark (`drawHeight`).
  The bands span the lowest to highest ground in view. Sea is not tinted.

## Menus, tile (phase 1)

DESIGN_BFT_UI.md sections 4, 5, 8, 11. The tablet is MAP FIRST, its one
design (docs/new/PLAN_ATAK_STYLE.md); BFT ONLY, its break-through line and
its settings were removed 2026-12-12 (user: "the old design is not part of the
new design").

- **Readout.** Over the foot of the tablet's map, always: own grid, altitude,
  heading and speed, then the grid under the cursor, its elevation, bearing
  (degrees / mils) and range from own position.
- **Icon menus.** Click a track or squad circle on the vanilla map or the
  tablet's map. Friendly: MESSAGE (to its squad), TUNE RADIO (suite voice, its
  squad net), SET WAYPOINT (a local marker, and ACE MicroDAGR's list - not
  checked), SET PATH, RANGE LINE, LOCK, DETAILS. Enemy: MARKER (type), TARGET
  NUMBER, CALL FOR FIRE and CAS (`support`'s cards, grid and target number
  filled in; anyone may call them),
  RANGE LINE, CLEAR, DETAILS.
- **BFT tile.** Link state, live / stale. It opens SETTINGS > BFT. The tile and
  SETTINGS > BFT are offered in `XEH_postInit`, so they do not depend on
  `tacpad_apps` loading first.

Not done: the phone and side devices have no tile or notification row to
hide (user, 2026-10-21) and keep their status row. Nothing here has been run
in game.

## Layers and terrain

- **Layers** replace the old views. Each is on or off per device class (tablet,
  phone, side device, vehicle tablet), kept in the profile (`setLayer`,
  `layerShow`). The rows of the LAYERS pane and of SETTINGS > LAYERS, set in
  from their headings (`layerGroups`; layout B, 2026-12-20); a row may switch two
  layers together, and may have a dim note:
  - UNITS, one row per side: the player's squad by its group's name (YOUR
    SQUAD), FRIENDLY, ENEMY (with target numbers), NEUTRAL, UNKNOWN. Aircraft
    and boats go with their side.
  - MAP DATA: RUNWAYS AND HELIPADS, CONTROL MEASURES (control and airspace
    measures), DANGER AREAS (threat rings, impact areas), SUPPLY POINTS,
    SENSORS. Except for the runways, a row is listed only once an addon feeds
    it (`LAYERS_FED`).
  - MARKS BY: one row a drawing channel, in the order registered, named and
    noted by its registration (`registerChannelLayer` takes a name or code).
  Off by default on the phone and the side device: RUNWAYS AND HELIPADS,
  DANGER AREAS, SUPPLY POINTS.
- **Default layer of an icon.** A track is on its side's layer (the squad,
  FRIENDLY, ENEMY, NEUTRAL, UNKNOWN). Friendly aircraft show their altitude and
  heading and are never rolled up. A marker (`markerLayer`): the CAS points,
  drop and landing zones and downed aircrew on AIRSPACE. A marker class can
  name its own with `tacbft_layer`.
- **SETTINGS > BFT** (`fnc_settingsRows`; 2026-12-13, an app before): friendlies,
  enemy, each man or one icon per group, any range or inside `nearbyRadius`, the
  age of enemy reports, names (the Track labels setting), how far old marks
  fade, your own group's marker, approach cones. The fratricide warning is
  always on it.
- **Layers with no data** draw nothing until an addon registers rows
  (`registerLayer`): control measures, airspace measures, threat rings, impact
  areas, sensor footprints, sustain.
- **Runways** (`scanAirfields`): the terrain's airports and placed dynamic
  airports (rescanned every minute). A bar along the landing heading with
  `09 / 27` and the nearest place, with a thin approach cone
  (`showRunways`, `showApproachCones`). Length from the taxi points, else
  1500 m.
- **Helipads** (`scanHelipads`): every helipad object, invisible ones with
  `helipadsInvisible`, labelled place plus number ("MOLOS H3"). Pads within
  `helipadClusterSize` show as one marker with a count until zoomed in.
  Menu: SET WAYPOINT, RANGE LINE, SEND AS LZ (the INSERTION card, LZ filled),
  DETAILS.
- **MARKER** on a reported enemy: TYPE, SIZE (echelon), NOTE (typed, 40
  characters). Shown in the label and in DETAILS.
- **MSG tile** value: unread by precedence, F·I·P·R, when the BFT is loaded.

Not checked: airport `ilsDirection` meaning and the length estimate on modded
terrains, helipad objects on terrains, sizes of the chip and bar.
Nothing here has been run in game.

## Measures and shapes (C2 part 1)

DESIGN_C2_APP.md "Measure type table" and "BFT changes". The BFT side only;
the board, store, triggers and drawing tool are C2's.

- **Type table** `CfgTacbftMeasures` (`CfgMeasures.hpp`), one class per type,
  read once by `measureTypes` (keys all lower case) and `measureType`. Ground:
  `phase_line`, `loa`, `boundary`, `route`, `axis`, `objective`,
  `no_fire_area`, `assembly_area`, `rally_point`, `checkpoint`, `trp`. Air:
  `air_corridor`, `roz`, `no_fly_area`, `holding_area`, `initial_point`,
  `battle_position`, `waypoint`, `landing_strip`, `lz`, `pz`, `farp`,
  `kill_box`, `gun_target_line`, `impact_area`, `threat_ring`. Red only for
  no-fire, no-fly and the threat ring.
- **Shaped layer rows**: `registerLayer` providers may return
  `[shape, points, size, colour, label, type, dash, fillAlpha]` (optionally
  `[floor, ceiling]` after) beside the old point rows. `[]` / `-1` take the
  type's colour, dash and fill. They skip the draw budget and
  draw under the tracks.
- **Geometry**: `shapeOutline`, `shapeContains`, `shapeCrossed`,
  `shapeDistance` (2D, world metres). Rectangle and ellipse are
  `[a, b, angle]` round `points#0`: half sizes / radii, angle clockwise from
  north.
- **Drawing** (`shapeDraw`): fills with `drawTriangle` (the wiki: `drawPolygon`
  never fills), outlines with `drawPolygon` / `drawEllipse` / `drawLine`,
  dashes as short lines, the arrow head with `drawArrow`, points as their
  CfgMarkers icon. Names (+ altitude band) hide past the track label zoom.
- **Landing strips** (`landing_strip`, first point to last, size = width)
  draw like terrain runways through `drawRunway`: numbers from the heading
  (`runwayNumbers`), the approach cone off the first point. The `showRunways` setting does not hide them.

Not done: the air display NAV page does not exist in TAC-BFT, so nothing
lists waypoints there. Not checked: which way `drawRectangle` turns its angle
(strips use it as terrain runways do); `distance2D` on 2D positions. Nothing
here has been run in game.

## Buddy

A man picks his buddy by ACE interaction on a man of his own group (user,
2026-11-05): **Buddy up** pairs them, **End buddy pair** on his buddy ends it.
A pair is both ways and a man is in one pair at most - pairing with someone
else lets the old buddy go (`buddySet`). It lasts while both are alive and in
the same group (`buddyOf`, public). Your buddy gets a yellow star over the
upper left of his member icon on every map (`drawMembers`) and after his name
in the phone and side devices' squad list (tacbft_devices). The star is a
texture (`data\member_buddy_ca.paa`, source `art/images/member_buddy_ca.png`),
not a font glyph.

## Admin commands

| Command | What it does |
|---|---|
| `#tacbft bft.list [group\|side\|all]` | Tracker state, icon, colour and nets of every matching group |
| `#tacbft bft.on <group>` / `bft.off <group>` | Force a group's tracker on or off |
| `#tacbft bft.name <group> <new name>` | Rename a group |
| `#tacbft bft.icon <group> <icon>` | Set its marker icon |
| `#tacbft bft.color <group> <class>` | Set its marker colour, a `CfgMarkerColors` class |
| `#tacbft bft.net add\|remove\|clear <group> [net]` | Nets the group transmits on |
| `#tacbft bft.obs add\|remove\|clear <group> [net]` | Nets the group only listens to |
| `#tacbft bft.view` | Toggle your own god view, to see what the players see |
| `#tacbft bft.tracks` | Your track table: link state, live and stale counts, reported tracks |
| `#tacbft bft.spot [hostile\|neutral\|unknown] [type]` | Report a track 200 m ahead of you |
| `#tacbft bft.tn [id]` | Give a reported track a target number (default: your last report) |
| `#tacbft bft.clear [id]` | Clear a reported track (default: your last report) |

The group token is a fragment of a call sign - `alpha` finds `B Alpha 1-1` - or
a side name (`west`, `east`, `guer`, `civ`), or `all`.

## Mission maker

Group variables, all public, all safe to set from an init field:

- `tacbft_bft_visible` BOOL - tracker on
- `tacbft_bft_type` STRING - `CfgMarkers` icon suffix, e.g. `"recon"`
- `tacbft_bft_color` STRING - `CfgMarkerColors` class
- `tacbft_bft_encryptCodes` ARRAY - nets it transmits on
- `tacbft_bft_decryptCodes` ARRAY - nets it only listens to

The TCA names (`BFT_groupMarker_visible`, `_type`, `_color`) are NOT read here -
a mission written against TCA has to be renamed to these.

## Credits

**Jacco Douma** wrote this. The original is the `TCA_bft` addon of
[Team Collaboration Aides](https://github.com/Jaccodouma/TCA-A3) (TCA, by Jacco
& Hightower) - the tracker loop, the weighted-average and trailing position
model, the encrypt/decrypt network idea, the ACE map settings menu and every icon
in [ui/icons/](ui/icons/) are all theirs, carried over as they were.

TCA ships no licence file. It is here with attribution and nothing more: ask
before redistributing it further.

TAC-BFT's part is the port and the plumbing around it:

- re-prefixed to `tacbft_bft` on tacbft's macros, settings categories and the
  `initSettings.inc.sqf` layout
- group variables renamed `BFT_groupMarker_*` -> `tacbft_bft_*`
- `TCA_BFT_Interact_Icons` config class dropped; the icons are addressed
  directly with `QPATHTOF`
- the menu moved off the player object onto `CAManBase` with inheritance, so it
  survives respawn and unit switching
- markers named by index rather than by call sign - two groups can share a
  `groupId`, and `createMarkerLocal` returns `""` on a name already taken
- `mapSettings` was declared but never read upstream; it gates the menu here
- the unreachable `projected` trailing mode dropped
- the admin surface: god view, `#tacbft bft.*`, gated on `tacbft_common_isAdmin`
- no EW: positions are where the men are (EW removed, user 2026-12-07)

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `ace_interact_menu` _(external)_
- `ace_common` _(external)_
- `cba_xeh` _(external)_

## Ships

87 functions.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_bft_<name>`. Marked "restart": read once at start, so a change waits for the next mission.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Map and messages | on | Map tracks (BFT). Off: nothing on the map from BFT. Restart. |
| `aiCarry` | 3 Map tracks, Who shows | on | AI soldiers show as if they carry a device. Crewed vehicles always show. |
| `fuzzOtherSides` | 3 Map tracks, Who shows | on | Another side's groups show only as unknown, with their side's name and colour. |
| `adminGodView` | 3 Map tracks, Who shows | on | An admin sees every group. Each admin can turn it off for himself with `#tacbft bft.view`. |
| `memberMarkers` | 3 Map tracks, Who shows | Own squad | Which men get their own mark: none or own squad (2026-12-24: own group only). |
| `nearbyRadius` | 3 Map tracks, Who shows | `2000` (250-10000) | Metres. The NEAR choice of HOW FAR on the tablet's SETTINGS > BFT. |
| `groupMarkers` | 3 Map tracks, Group marks | off | On: one mark per group (the older map). Off: one mark per device or crewed vehicle. |
| `autoEnable` | 3 Map tracks, Group marks | All | Groups nobody turned on or off, which show: none, player groups, all. |
| `markerShape` | 3 Map tracks, Group marks | By side | The group marks' shape: by side, BLUFOR, OPFOR or independent. Not by side changes enemy groups too. |
| `trackingMode` | 3 Map tracks, Group marks | The middle of the men | Where a group's mark sits: on the leader, or the middle of its men. |
| `mapSettings` | 3 Map tracks, Leader's menu | on | Group leaders change their own mark with ACE self interaction on the map. |
| `nameOptions` | 3 Map tracks, Leader's menu | `Zulu,Lima,Uniform,Echo,Whiskey,Tango` | Names a leader can pick, a comma between. |
| `preferredIcons` | 3 Map tracks, Leader's menu | `inf, motor_inf, mech_inf, air, armor, recon` | Icons shown first in the leader's menu. |
| `iconsBlacklist` | 3 Map tracks, Leader's menu | `unknown, uav` | Icons a leader cannot pick. |
| `preferredColors` | 3 Map tracks, Leader's menu | `ColorBLUFOR, ColorOPFOR, ColorIndependent, ColorCivilian, ColorUNKNOWN` | Marker colours shown first in the leader's menu. |
| `colorsBlacklist` | 3 Map tracks, Leader's menu | `Default, ColorWEST, ColorEAST, ColorGUER, ColorCIV, Color1_FD_F ... Color6_FD_F` | Marker colours a leader cannot pick. |
| `helipadsInvisible` | 3 Map tracks, Helipads | on | Invisible helipads show on the map too. Restart. |
| `helipadClusterSize` | 3 Map tracks, Helipads | `100` (0-500) | Metres. Helipads this close show as one mark until you zoom in. 0: never. Restart. |
| `tickSquad` | 7 Tuning, Track updates | `2` (1-30) | Seconds between updates of your own squad. |
| `tickOther` | 7 Tuning, Track updates | `5` (1-60) | Seconds between updates of everyone else. |
| `staleAfter` | 7 Tuning, Track updates | `60` (10-600) | Seconds without an update before a mark shows as old. |
| `dropAfter` | 7 Tuning, Track updates | `10` (0-60) | Minutes without an update before a mark leaves the map. 0: never. |
| `targetNumberLife` | 7 Tuning, Track updates | `5` (1-30) | Minutes a target number lasts. |
| `maxTracksDrawn` | 7 Tuning, Track updates | `150` (10-500) | Above this, the farthest marks outside your squad are not drawn. |
| `updateDelay` | 7 Tuning, Group mark motion | `5` (1-60) | Seconds between group mark updates. |
| `trailingMode` | 7 Tuning, Group mark motion | Smoothed | How the mark lags behind the group: at once, smoothed or delayed. |
| `trailingCount` | 7 Tuning, Group mark motion | `5` (1-25) | How many recent positions the lag uses. |
| `trailingWeight` | 7 Tuning, Group mark motion | `0.75` (0-1) | How fast older positions count less. Lower: the mark follows faster. |

## Player settings

The player's own CBA settings, in Addon Options, tab "TAC-BFT Player: Map BFT".

| Setting | Type | Name |
|---|---|---|
| `tacbft_bft_memberVoiceRings` | CHECKBOX | Member voice rings |
| `tacbft_bft_hideOwnGroup` | CHECKBOX | Hide own group marker |
| `tacbft_bft_memberLabel` | LIST | Squad labels |
| `tacbft_bft_trackLabels` | LIST | Track labels |
| `tacbft_bft_staleFade` | SLIDER | Stale fade |
| `tacbft_bft_colourFriendly` | COLOR | Friendly colour |
| `tacbft_bft_colourHostile` | COLOR | Hostile colour |
| `tacbft_bft_colourNeutral` | COLOR | Neutral colour |
| `tacbft_bft_colourUnknown` | COLOR | Unknown colour |
| `tacbft_bft_colourTargetNumber` | COLOR | Target number colour |
| `tacbft_bft_colourSelected` | COLOR | Selected colour |
| `tacbft_bft_showRunways` | CHECKBOX | Show runways |
| `tacbft_bft_showApproachCones` | CHECKBOX | Show approach cones |
| `tacbft_bft_showHelipads` | CHECKBOX | Show helipads |

## Functions

<details><summary>26</summary>

- `tacbft_bft_fnc_autoEnable`
- `tacbft_bft_fnc_buddyAdd`
- `tacbft_bft_fnc_buddyOf`
- `tacbft_bft_fnc_buddySet`
- `tacbft_bft_fnc_describeGroup`
- `tacbft_bft_fnc_draw`
- `tacbft_bft_fnc_drawMembers`
- `tacbft_bft_fnc_findGroups`
- `tacbft_bft_fnc_getGroupMarkerShape`
- `tacbft_bft_fnc_getGroupPosition`
- `tacbft_bft_fnc_init`
- `tacbft_bft_fnc_isAdmin`
- `tacbft_bft_fnc_loop`
- `tacbft_bft_fnc_memberNumber`
- `tacbft_bft_fnc_networkAdd`
- `tacbft_bft_fnc_networkAddObserver`
- `tacbft_bft_fnc_networkClear`
- `tacbft_bft_fnc_networkClearObserved`
- `tacbft_bft_fnc_networkRemove`
- `tacbft_bft_fnc_networkRemoveObserver`
- `tacbft_bft_fnc_remove`
- `tacbft_bft_fnc_settingsAdd`
- `tacbft_bft_fnc_settingsColors`
- `tacbft_bft_fnc_settingsIcons`
- `tacbft_bft_fnc_settingsNames`

</details>
