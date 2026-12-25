# Devices

`tacbft_devices`

The device shells: a rugged tablet, a vehicle set, a phone and the flight
panels, on the same mechanism. In TABLET display mode
(`tacbft_tacpad_displayMode`) the tacpad suite comes off the map screen and is
drawn inside a device instead; the vanilla map becomes a plain map.

## How a device hosts the suite

The shell (`tacbft_tacpad`) draws wherever its **host** says: a display and a
rectangle, set by `tacbft_tacpad_fnc_setHost`. On the vanilla map that is display
12 and the safe zone. A device is a dialog with a frame texture and a map
control; at open it computes where its screen rectangle lands on this monitor,
hands the dialog and that rectangle to the shell, and calls the shell's own
`open`. Every panel, app and reader then lays itself out inside the screen the
way it does inside the safe zone, scaled by the ratio of the two - see
`HOST_*` in `tacpad/shared.inc.hpp`. Nothing in the suite was rewritten for the
device; it was taught where it is.

The map control carries idc 51, which is the map's idc on the vanilla map
display, so the shell's `displayCtrl 51` finds the right map on either host
without knowing which one it is on.

## The tablet screen: MAP FIRST

Every tablet - large, UAV, vehicle (with its flight frame) and RDC - is MAP
FIRST (docs/new/PLAN_ATAK_STYLE.md), the one tablet design: the old layout
(live tiles, side panels, BFT ONLY, the view chip, the talking chip) was
removed 2026-12-12 (user: "the old design is not part of the new design").
`fnc_tabletRows` cuts the screen (design px of 1600 x 1000, 16:10):

- **Device bar** (34) - TAC//APP, heading, grid, callsign and group; the
  date-time group; the LINK pill and gauges; MY STATUS (`tacbft_app_squad`),
  the device, MENU and ESC CLOSES.
- **Notification line** (30) - the unseen count, the newest entry, its time;
  the weather at its right end. A mirror: the popups stay upper right.
  Clicking it opens the log.
- **Live tiles** (96, 2026-12-24) - one row of tiles, each opening its app
  (`tacbft_tacpad_apps_fnc_panelTiles`). On with `tacbft_tacpad_apps_show_tiles`
  (default); which tiles and their order in SETTINGS > LIVE TILES. Off, the map
  has the room.
- **Map** (the rest) - the map control and the shell's host. No shell panel
  is built on it (`tacbft_tacpad_mapOnly`); the crosshair button, drawers and app panes float over it
  (`fnc_mfBuild`), one window at a time. The crosshair centres the map on you; a drag stops it following.
- **Readout** (26, over the map's foot; `fnc_tabletCursor`) - two groups: you,
  then the cursor.
- **Key labels** (on the frame's key edge, `fnc_hintDraw`) - what each key
  does, at the one text size (`tacbft_tacpad_fnc_fontH`), wrapped only between
  words. Clickable. Off with `tacbft_devices_hintsBasic`,
  and the map takes the room. The phone and the flight panels have their own
  setting, `tacbft_devices_hintsSmall`, off by default. `tacbft_devices_keyLabels`
  shows each as an icon (default), words and icon, or words (`fnc_keyIcon`,
  icons in `data/keys`, sources in `art/key_icons`); an answer, a net or an app
  with no icon stays words. While a radio modifier
  is held they are the nets or channels (`fnc_keyNets`).
- **Net row** (32) - all eight net buttons (`fnc_overlayNets`); no pages.

The rows are drawn by `fnc_tabletChrome` and kept by `fnc_tabletTick` every
half second, each redrawn only when what it says has changed. Only the
tablets wear this dialog - `fnc_open` refuses the phone and flight panels,
which are the walking view only. A change of display mode closes the tablet.

## The tablet's keys

F1-F8 open an app or a map tool, each the player's pick in SETTINGS > KEYS
(`tacbft_devices_tabF1`..`8`): MSG, DROP, DRAW, RANGE AND BEARING, NAV,
CONTACTS, LAYERS, MORE by default. MORE opens no window: it turns the keys to
the next page of apps and tools, then back to the player's own
(`fnc_keyPage`). What is on those pages, and what F3 / F4 step through on
two devices, is the player's order too, NONE for an empty place (`moreOrder`,
`cycleOrder`, `fnc_appOrder`). The phone (`keyF1`..`4`) and the side
devices (`sideF1`..`4`) have their own. F5-F8 on the keyboard are the arrows;
Shift + F1-F4 are the tablet's keys 5-8.

**Zoom on the large tablets** (BMS Tablet, vehicle and flight tablets): the
frame's UP / DOWN with no app open (`fnc_softKey` -> `fnc_mfKey`, `MF_ZOOM_K`).
No on-screen zoom (user, 2026-12-24: "It does not need an on-screen zoom. It
needs its zoom and zoom out buttons to actually work"). The keybinds **Map zoom
in** / **Map zoom out** (`tacbft_devices_mapZoomIn` / `mapZoomOut`) do the same,
with no key until the player sets one (`fnc_keyDown`); they are the two-panel
map zoom keybinds too. The handhelds and panels zoom on their keys as before.

**POWER** (the vehicle tablet's printed power key, left of the screen above
the arrows): a press closes the tablet, as ESC does (`fnc_keyButtons`,
`KEY_POWER`). Hover help: POWER: close. No label beside it. Any frame whose
`keys[]` names POWER gets it.

## Hints

A card on the screen the first time something is used (`fnc_tipShow`,
`fnc_tips`): GOT IT closes it for good, HINTS OFF stops them all. SETTINGS >
SETUP turns them on again and shows them from the start.

## Batteries

With `tacbft_power` loaded (2026-12-24), each device item has a battery that
runs down while its screen is up and is filled from a charging pack (see
`addons/power/README.md`). A flat tablet does not open (the tablet key brings
up the walking device big instead); a flat walking device stays down; each
says so once. The gate is `POWER_FLAT` (`fnc_open`, `fnc_fullScreen`,
`fnc_overlayTick`, `fnc_overlayToggle`). The BATT cell and the header bar's
BATT read `tacbft_power_fnc_level`. Without the power addon nothing changes.

## The vehicle tablet

**ACE self-interaction > Vehicle System / Aircraft System**, from a seat that
opens the vehicle's system: the seat words `CfgTacbftVehicles` gives the
vehicle's class (`CfgTacbftVehicles.hpp`, cTab's list; a mission's
`tac\bft\vehicles.hpp` adds or changes classes; `fnc_vehicleSystemSeats`,
`fnc_crewSeat`). Not a static weapon or a parachute (`VEHICLE_TABLET_EXCLUDED`;
`fnc_open` refuses them too). In an aircraft it wears the flight frame, in a boat or a sub the
boat frame (`fnc_frameClass`; ACE self > Boat System). It opens the
`vehicle` frame for that vehicle and closes when the player leaves it, on
GROUND with the VEHICLE side pane open.

**VEHICLE STATUS** (`fnc_appVehicle`) is the vehicle tablet's own app, and
it exists only there: `fnc_onLoad` registers it with the shell when the
dialog wears the vehicle frame and `fnc_onUnload` takes it out, so the large
and UAV tablets, the phone and the native map have no tile for it, no F-key
opens it and the arrows (with no voice addon, when they step the apps) do not
pass through it. The **VEHICLE** live
tile (`fnc_vehicleTile`, through tacpad_apps' `tileProviders`; the vehicle
tablet is its gate) opens it, as does an F-key set to it. One
page, three columns, read-only, redrawn every two seconds while open:

- **Damage** by part group from `getAllHitPointsDamage` (hull, engine, fuel,
  optics, turret, gun, tracks / wheels, rotors, avionics, controls, armour,
  glass, other), each group as bad as its worst part, worst group first.
  **Fuel** and a rough **range**, measured from fuel burnt over ground covered
  since the last refill, partial ones included (`fnc_vehicleFuel`; MEASURING
  until there is enough of both).
- **Ammunition** per turret and weapon from `magazinesAllTurrets`, rounds and
  magazines; the `[-1]` seat reads DRIVER, or PILOT on an aircraft.
  **Countermeasures** (smoke, flares) counted apart: a `shotCM` magazine is
  smoke when a `SmokeLauncher` takes it, a flare otherwise.
- **APS**: fit, charges by side, launcher and RF holds and the burst's
  cooldown, read off the vehicle (`tacbft_aps_fnc_charges` and its variables);
  the switches stay on the APS panel. **Voice nets**: the nets the player is
  on while aboard, from the voice API (`fnc_vehicleRf`) - VEH, the crew
  intercom on VON's Vehicle channel, among them - each ACTIVE / INTERCOM / MON
  or NO ROUTE. There is no radio rack any more: VON has channels, not sets.
  **Crew** last, from `fnc_vehicleSystemSeats`
  (the read ON BOARD draws too): the crew seats one row each, passengers
  folded into one PAX row with only the hurt ones listed, worst first.

Green and amber are the theme's swatches, drawn only as fills (a bar, a square
beside an ink value); red is an inverted accent block with a word in the value
(CRIT, LOW, EMPTY, KIA, NO ROUTE, DESTROYED), because the accent is red only on
some schemes.

## Frames

`data/<device>.paa` are 2048² RGBA textures: the render at native resolution,
centred, with the background and the screen interior cut to transparent.
`frames.hpp` carries, per device, where the device body sits inside the canvas
and where its screen is, as canvas fractions. Both files are **generated** by
`tools/gen_devices.py` from the renders in `art/devices`; the screen
rectangle is measured off the image rather than typed. The RDC's render is
not a render: `tools/gen_rdc_src.py` cuts its front face out of the MPU5
asset's own texture (gitignored, like the radios' sources), repaints the
screen white in a black ring, and finds its round keys - A B X Y by their
letters, the sticks as the discs above them - into `rdc_src.json`, which
`gen_devices.py` takes instead of looking for printed keys. The hole is cut square out to the
frame's straight inner edge, through the black bezel band, so the screen meets the frame on
four sides with no dark gap and no rounded corner over it (user, 2026-10-20). Re-run the
generator after replacing a render; never hand-edit either output.
A key named POWER in `frames_layout.json` (the vehicle frame's) is written into
`keys[]` like the others (`KEY_ORDER`); it closes the device rather than
pressing a soft key.

**Night frames.** The generator also writes `data/<device>_night.paa` for every
frame (`frameNight` in `frames.hpp`): the body dimmed and greyed, and each key's
legend lit green from behind with a soft halo, so the F keys and arrows read in
the dark. `fnc_frameTexture` picks day or night by **Device frame light**: Auto
wears the night frame while the sun is down (the watch backlight's test), Day and
Night hold one. The tablet and the walking view swap it in place at dusk and
dawn.

The device **body** is what is fitted to the monitor, not the canvas - the
large tablet is 64% of its canvas tall, and fitting the canvas would draw it at
two thirds of the size it could be.

## Keys and the way in

THE DEVICE KEYS ARE THE F ROW (the numpad layout is gone, user 2026-12-24). Every key is a CBA keybind in the
TAC-BFT category, rebindable in Configure Addons. The source is `KEY_LAYOUT_TABLE` in
`script_component.hpp`; the plan is `docs/new/DESIGN_OS.md` section 3 (2026-12-06).

| Action | Key |
|---|---|
| App keys 1-4 | F1-F4 |
| Up / down: zoom, or scroll the open app | F5, F6 |
| Left / right: quick looks; two devices: back / deeper; tablet: the app before / after; yes / no while a question is up | F7, F8 |
| Quick replies page up / down | Shift + F5, F6 |
| Watch previous / next | F9, F10 |
| Watch option / backlight | Shift + F9, F10 |
| Watch pin | Shift + Alt + O |
| Troops in contact | F11 |
| Select net 1-8 | Ctrl + F1-F8 |
| Mute net 1-8 | Ctrl + Shift + F1-F8 |
| Raise wrist watch | O |
| Context action, open tablet | no default |

Ctrl + F9 / F10 are left free for TAC-VOIP's call keys: the base BFT has no calling (answer / decline and the call camera are TAC-VOIP's keybinds). F12 is not
bound (Steam's screenshot key). Numpad Enter is never ours. Alt + the mouse wheel scrolls the
open workspace like up / down (not run in game). With TFAR or ACRE, select net N sets
channel N.

A stored bind that is one of the earlier standards' defaults moves to today's at mission start
(`XEH_preInit`); a bind the player chose is kept.

Walking view (phone and one flight panel; two flight panels: below):

| Key | Job |
|---|---|
| App key 1-4 | The page of the app set for it (Device key 1-4 opens); again for MAP |
| Left, right | The previous / next page: MAP, then each app's page (its live tile drawn large, or its own view) |
| Up, down | MSG: move the pick. TIMER: start / stop. SQUAD: the filter. Elsewhere nothing |

The pages (`fnc_pageTiles`, DESIGN_OS.md 7.3): the player's live tiles, less the apps in
`tacbft_devices_pageNone` (ARTY, INTEL: no view), plus the apps in
`tacbft_devices_pageProviders` (SQUAD, SCANNER: a page, no tile). An app draws its own page
through `tacbft_devices_pageViews` (MSG, C2, SQUAD, SCANNER) and gives it keys through
`tacbft_devices_pageKeys` (TIMER, SQUAD: up / down, with their hints). The app addons fill
these at postInit.

A question on the device takes the app keys for its answers and left / right for a yes / no;
Shift + up / down page its answers. While the RADIO app is open, the app keys and left / right
are its soft keys. With two flight panels up, the item decides which panel has the F keys
and shows the app; the other is the map (below).

Tablet open (the full screen tablet, the vehicle tablet, the flight tablet): the app keys open
the app each is set to; up / down scroll the open app (no app: zoom, or the live tiles' page);
left / right step to the app before / after (user, 2026-12-24: on the large tablets "next and
previous app"; `tacbft_devices_fnc_workspaces`: the map, then the player's F3 / F4 order
when he set one, else every tile that is an app). A two-answer question waiting takes left /
right as yes / no first. TAC-VOIP's call window takes left / right while
one is up (the "arrows" call hook).

CBA's keys do not reach the mission display under a dialog, so the tablet's
`fnc_keyDown` matches each press against the player's own bindings
(`CBA_fnc_getKeybind`) and runs the same action; a focused text box keeps
every key, numpad digits included.

- **Open Tablet** - no default key. Bind it in Configure Addons. Toggles.
- **ACE self-interaction > Tablet** (top level) - shown only in tablet mode. With
  **Vehicle tablet** on a vehicle, the only ACE actions this addon adds.
- ESC closes it, like any dialog. The first ESC closes an open app, the second
  the tablet - the shell's own ESC handler runs first.

- The F1-F8 and arrow keys printed on the frame are mouse buttons over the
  art, and the device keys press them: F1-F8 open the app or tool each is set
  to (SETTINGS > KEYS), the arrows turn the live tiles' page, or with one page scroll the open screen (`fnc_softKey`; user, 2026-10-31). The
  keyboard's own arrows and F1-F4 are not taken any more.
- **The bind is on hover** (user, 2026-11-01: "way too small, put the F1 F2
  etc back, then the keybind on hover"): the frame's printed F1-F4 and arrows
  show, and each key's tooltip names its CBA bind as RADIO > Nets > KEYS
  writes it (`fnc_keyLabel`) - NUM 6 by default, the new key after a rebind,
  the next time the tablet opens. The four app settings read
  "Device key 1 opens" .. 4.
- The **map** is placed with `ctrlMapSetPosition`, not `ctrlSetPosition`: the
  control is declared 0 x 0, and a map moved with `ctrlSetPosition` keeps its
  declared viewport, so a centre put on it lands off the middle.

## The walking view: phone and flight panels

Six GPS-slot items - `tacbft_devices_phone`, `_rdc`, `_flightPhone` (BMS Flight Handheld), `_flightSide` (BMS Flight Panel, one) and `_flightDualLeft` / `_flightDualRight` (BMS Flight Panels (Left) / (Right), two; user, 2026-12-24: the infantry side devices are gone, "the flight panels should be the only ones") - each
the vanilla `ItemGPS` under a TAC-BFT name, so they replace the vanilla GPS in the
slot and keep its behaviour. The RDC (user, 2026-10-30) is Persistent Systems'
Rugged Display Controller, the MPU5's chest screen: its walking view sits
where the phone's does. Its tablet frame - a 16:9 screen, A B X Y as F1-F4,
the two sticks as the arrows - is worn only when the Tablet frame setting
forces it: the tablet opens in the large frame whatever is carried, and in an
aircraft in the flight frame (user, 2026-12-22). While one is **assigned** and the display mode is
TABLET, its frame is drawn on screen as a **title layer** (`overlay.hpp`,
`tacbft_devices_overlay`): read-only, no clicks, over the world. The phone is
bottom centre at the **Phone size** setting; a flight panel sits in a lower
corner at the **Flight panel size** setting.
`fnc_overlayLayout` places it the way `fnc_layout` places the tablet - body
fitted, canvas square via pixelW/pixelH, screen rect from `CfgTacbftDevices`.

On the screen, rows cut from the design's units (`fnc_overlayRows`;
docs/DESIGN_PHONE_WALKING.md, DESIGN_SIDE_DEVICES.md):

- **No status cells and no notification line** (user, 2026-10-21). The rows
  sit inside a rim, clear of the frame's corner bumpers.
- **Header bar** on top, the tablet bar's facts (`fnc_deviceFacts`, shared
  with `fnc_tabletBar`): TAC//APP, time, the grid (`fnc_overlayGrid`: 6 or 8
  figures by **Device grid digits**),
  name . group, and the custom-channel gauge `CH n/10 %` (`fnc_channelText`,
  `tacbft_voice_fnc_channelUse`). One line on the phone, two on a flight panel.
- **Call strip** along the map's bottom - only what the "line" call hook
  answers (`tacbft_tacpad_callHooks`; TAC-VOIP's `tacbft_app_voip_fnc_voiceLine`:
  a ring, dialling, a callback, the quick-add list, a call's last word).
  Without TAC-VOIP it is never shown; notifications pop up top right only.
- **Map** - centred on the player every frame at **Phone map zoom**, which
  UP / DOWN zoom in / out (`fnc_overlayZoom`; user, 2026-12-20; LEFT / RIGHT
  stay the quick looks), his own
  icon, BFT's member icons, 25 m / 50 m rings, and Point Man's route
  (`tacbft_pointman_fnc_attach`, hung by `fnc_overlayOpen`; 2026-11-01):
  numbered dots and legs, and while navigating the leg from you to the next
  waypoint in the accent - with a PM cell (waypoint, distance, bearing) at
  the front of the status row. Over it on the phone: the
  **squad list** top left (`<N> <NAME>`, number in team colour from
  `tacbft_bft_fnc_memberNumber`; flags TX red / VOX magenta from the voice
  API's talking list (`fnc_voiceTalkers`; a net of kind `direct` is VOX),
  `+` wounded, `··` no RF link, a yellow star your buddy - `tacbft_bft_fnc_buddyOf`) and the **talking box** top right: the last
  speaker's number and name, `on <NET>` and the net's ear, held four seconds;
  with TAC-VOIP, RINGING and the caller while a call rings and the live
  call's clock when nobody talks (the "talker" call hook).
  On a flight panel the chip is top left and the squad list sits under the map
  in two columns of three.
- **Nets** - one square cell per voice net the player is on, and only those
  (`fnc_overlayNets` over `tacbft_voice_fnc_netState`: VEH inside a vehicle,
  CALL while a call is live; a captured key's net is not built), never a
  frequency. Outline green when the net is reachable, red when not - a net
  out of reach is never hidden; the active net filled light; a muted net's
  name dim; the ear (L / B / R) as a small tag at the cell's right; a grey R
  at the cell's left on a receive-only net (EMCON 3, as on the tablet); a RING
  cell in the alert colour while a call rings, only from TAC-VOIP (the
  "netRing" call hook). Two columns on a flight panel.
- **Net buttons** (user, 2026-11-07) - eight net
  buttons, two pages of four (`fnc_netButtons`). The tablets show all eight.
  The phone and the flight panels show one page and the page marker `1/2` while
  both have nets: at the phone row's right end, in its own row under a flight
  panel's 2 x 2 cells. Select
  net 1-8 (Ctrl + F1-F8) picks net buttons 1-8 straight, turning the rows to
  that button's page (`fnc_netChip`); pages with no nets are skipped. The
  device arrows no longer turn the net page (2026-12-06: left / right change
  the workspace).
  - Which net sits on which button is the player's, set on the tablet's
    RADIO app, NETS > BUTTONS (`fnc_netAssign`): `tacbft_devices_netButtons`
    in his profile, eight net ids, `""` = AUTO. A set net sits on its button
    while he is on it; every other net fills the AUTO buttons in order, quick
    first. A set net he is not on leaves its button empty (dim) so the rest
    keep their keys; left-over nets take those empty buttons only when every
    AUTO button is taken.
  - With TFAR or ACRE a chip row per radio carried, up to 3
    (`fnc_netChannels`, `tacbft_common_fnc_netRadios`). Each row starts with the
    radio's short name, 4 characters at most (`152`, `343`, `7800`, `VEH`;
    `tacbft_common_fnc_radioShort`). Each chip is a channel of the player's
    radio set-up (`tacbft_common_fnc_radioPlan`: the Radio CBA settings), by its name; a radio the
    set-up leaves out shows `CH 1`-`CH 8`. The tablet shows 9 a row
    (`fnc_radioRowsDraw`), the phone and flight panels 3, the arrows turning the
    page (`fnc_overlayRadioRows`). The channel a radio is on is lit; pressing a
    chip puts that radio on it (`fnc_radioChip`). Ctrl + F1-F8 works the first
    row, Ctrl + Shift + F1-F8 the second.
  - A ringing call's RING cell is always on the page shown: its first empty
    cell, else its last cell while it rings.

**Drawn on change, not on the tick** (code review R8). The layer's controls are
made once; `fnc_overlayDraw` sets the status row, the call strip, the squad
list, the talking box and the nets only when what each would show differs from
what it set last (`tacbft_tacpad_fnc_changed`, keyed with the placement, the rows
and the scheme). The RADIO app (`fnc_radioDraw`) is rebuilt only when its rows,
tab, cursor, scheme, geometry or fade change. `fnc_overlayTick` draws at most
once a frame: a second ask in the same frame (a ring, a call state and the nets
changing together) becomes one more tick next frame; a new placement is drawn
at once.

Only one player carries one of the three; the phone wins if he has more.
**Device opacity** (0.4 - 1) fades frame and screen together. The shown /
hidden state and the flight panel's edge are kept in the player's profile
(`fnc_overlaySetShown`, `fnc_overlaySetEdge`).

**Centred on the player, every frame.** `fnc_overlayFollow` runs on the map's
Draw event and puts the map's centre on the man at **Phone map zoom**; his own
icon (`fnc_overlayDrawPlayer`) is drawn there. The map control is moved with
`ctrlMapSetPosition` (`fnc_overlayPlace`) - it is declared 0 x 0 at the top
left, and moved with `ctrlSetPosition` it kept that viewport, so the centre
landed on the old origin and the player was off the phone. With
`DEBUG_MODE_FULL` the follow logs the world position under the control's own
centre against the player's (`ctrlMapScreenToWorld`).

The layer is cut - not hidden - whenever a dialog or the map is up, an
arsenal (ACE or vanilla) or a spectator (ACE or vanilla) is open, the player
is dead, the item is unassigned, in native mode, and at mission end: a title
layer draws over every dialog and outlives the mission otherwise.
`fnc_overlayTick` (a CBA per-frame handler at half a second) is the one place
that decides.

- **Toggle Device** - CBA keybind, Ctrl+End by default (no numpad key was
  given to it). Hides and shows.
- **No ACE actions.** The phone and flight panels have no ACE menu (user,
  2026-10-20); everything about them is on the tablet, in SETTINGS. This addon
  gives it six pages (`fnc_settingsRows`, registered into tacpad_apps' settings
  app): **SETUP** (one press sets the keys and marks for a job; hints), **KEYS**
  (what each key opens, one page a device), **LAYERS** (the layers each device
  shows), **MARKS** (DROP MARK's eight), **RADIO** (the eight chips) and
  **PHONE** (size, edge, zoom, opacity). CBA settings are changed through
  CBA's setter, so they persist as Addon Options keeps them; one the server or
  mission forces reads LOCKED.
- **Device app key 1-4, Device up / down / left / right** - eight CBA
  keybinds (see Keys above). The walking view is a title layer and takes no
  mouse, so the keybind is the only way to press one; it acts only while the
  walking view is up (`fnc_overlayButton`). Their jobs are fixed (2026-12-06);
  the arrows' old settings (`buttonLeft` / `buttonRight`) are gone.
  Push-to-talk is the voice addon's and not offered.

## Game voice on the devices

Voice is Arma 3's own VON through `tacbft_voice`'s API (docs/DESIGN_VOICE.md);
this addon reads that API and names no radio mod. Every call into it is
guarded: without the voice addon the net rows are empty, the flags never show
and the voice keys fall through. When this machine cannot run the server's
voice (`tacbft_voice_system` "none") the net row reads VOICE UNAVAILABLE. On
no net the tablet's row keeps its six cells, the first a dim NO NET
(review 2026-11-01). TFAR and ACRE were removed on 2026-10-31 (DEC1).

- **RADIO app on the phone and flight panels** (`fnc_radioApp`,
  `fnc_radioRows`, `fnc_radioKey`, `fnc_radioDraw`): full screen on the
  carried device, drawn on the walking view over the map, squad list and net
  row, so the player keeps walking. The cursor, the tab keys and the device
  keys as soft keys shown along the bottom (phone) or in a 2 x 2 grid (flight
  panels, whose rows stack onto two lines). NETS is this addon's: F1 MUTE,
  F2 EAR, F3 SET ACTIVE, F4 BACK, and a PTT column (1 the active net, 2-4 the
  key a net talks on; set on the tablet's RADIO app). Every other tab is one
  an addon added (`tacbft_devices_radioPages`); TAC-VOIP adds CALLS and
  MANAGE and, through the call hooks, the ring's ACCEPT / DECLINE on F1 / F4
  and where the app opens.

## Calling: TAC-VOIP's (DESIGN_OS.md O27)

The base BFT has no calling. Every call key, line, window and button is
TAC-VOIP's (`tacbft_app_voip`), put into the places this addon keeps for it:

| Place | Hook | With nothing registered |
|---|---|---|
| Call strip | `tacbft_tacpad_callHooks` "line" | never shown |
| Call's picture over the walking view / the tablet | "walkWindow" / "tabletWindow" | none |
| Tablet left / right while the call window is up | "arrows" | the app before / after |
| RING cell on the net row | "netRing" | none |
| Talking box: RINGING, the live call's clock, `<n> on` | "talker", "callSize" | nets only |
| Small RADIO app: opening tab, the ring's F1 / F4 | "radioOpen", "radioView", "radioKey" | NETS, no ring |
| Small RADIO app's tabs after NETS | `tacbft_devices_radioPages` [id, rows code, key code] | NETS only |
| Other addons' keys on the tablet | `tacbft_devices_tabletKeys` [action, code, also while typing] | none |
| Rows on SETTINGS > DEVICE KEYS | `tacbft_devices_keyRows` [label, [actions]] | none |

The call keys keep their ids (`tacbft_devices_answerKey`, `_declineKey`,
`_callCamKey`), registered by TAC-VOIP. The key hints still read the call
window's controls off the tablet's display as `tacbft_devices_callCtrls`
(`fnc_hintWords`: MOVE CALL while it is up).

## Carried devices, the tablet item (2026-12-24)

- A device works from the GPS slot or from anywhere in the uniform, vest or
  backpack; the slot wins (`overlayItem`, `carries`).
- **[TAC-BFT] Tablet** is an item. The tablet key and ACE Tablet
  (`fullScreen`): in an aircraft's crew the vehicle tablet; a carried tablet,
  the tablet; otherwise the walking device enlarged to the screen, pressed
  again to shrink it. Without any device: "No device carried." A mission must
  hand out the tablet item for players to get the tablet.

## Not yet

The small devices' RADIO app takes no mouse (the walking view is a title
layer), and its MANAGE has no member actions: the voice API has no call for
them. Per-net beep volume is not on the devices. The tablet has no battery in
the bar and no link dot on the rails. Map tools are `tacbft_maptools`', in their own pane, MAP TOOLS
(`tacbft_draw_fnc_toolsPanel`). The vehicle tablet has no VEHICLE SET panel yet (VEHICLE STATUS shows
the voice nets aboard but not gateway, power, relays or mast). FIRES has no provider and BATT has no model. Targets are not marked
on the walking map. The
walking view, the device keys (2026-12-06 layout, Alt + wheel included) and the RADIO apps have not been run in game. The support-request dialog keeps its
monitor-size geometry on both hosts.

## Quick answers on the app keys

While a support asset asks this player something, the walking view shows it
above the call strip (user, 2026-11-06). The first line is who asks, red when
FLASH, and what. The second is each app key (F1-F4, numpad 1-4 in the numpad
layout) with its answer; a yes / no is on left / right. Shift + up / down
(`fnc_replyPage`) page when there are more than four answers. The strip stays
until the answer comes back into the thread. The RADIO app keeps its keys
while it is open. The data is tacbft_tacpad's `askView`.

## Side panels: app pages in layout A

Owner, 2026-12-23: "the side devices need a completely different layout for
apps, you can not take the phone layout and make it fit"; layout A (LIST) on
the design board. The flight panels (3:5) draw an app's
page with `fnc_sidePage` / `fnc_sideDraw`; the phone keeps `fnc_overlayPage`.
The side MAP screen is unchanged.

- The page takes the room between the status row and the radio chips. The
  chips stay.
- A one-line header on a lifted band: the app's name in bold, its qualifier
  dim, its count at the right.
- Full-width rows: an item is two lines (title and what stands right of it,
  then a dim second line), a label / value pair one line, a section name one
  dim line. A rule under each row. The picked row is outlined. The list
  scrolls to keep the pick in sight.
- A foot line: the list's own, else what Shift + up / down do on the page.
- With **Phone and flight panel key labels** on, the labels keep a column on
  the key edge (`SIDE_KEYS_U`) and the rows stop short of it.
- One text size. Words wider than their room are cut with `...`.

A page view (`tacbft_devices_pageViews`) is called with a sixth argument,
`true`, and `tacbft_devices_pageAskList` is true while it runs. A view that
knows layout A answers a list HashMap:

| Key | What |
|---|---|
| `head` | `[name, qualifier, count]`, plain text |
| `rows` | `[kind, ...]` each: `["item", title, right, sub, sub right, right RGBA or [], dim, bold]`, `["pair", label, value, RGBA or []]`, `["head", name]`, `["text", structured]`, `["rich", line 1 left, line 1 right, line 2 left, line 2 right]` (structured) |
| `pick` | the picked row, -1 for none |
| `foot` | plain text, "" for the Shift keys |
| `detail` | the pick in full, shown by DEEPER on two devices: `head`, `big` `[what, title, value, RGBA or []]`, `rows` |

MSG (`fnc_msgList`), RADIO (`fnc_radioList`) and the flight apps (through
`tacbft_flight_fnc_viewLines`) answer one. Any other view is turned into a
list by `fnc_sideList`: a table's rows become items (the first two cells the
title, the third the right word, the rest the second line; a row of column
names is left out), structured lines become one-line rows under the first
line, no view at all shows the live tile.

## Two flight panels: one map, one app

User, 2026-12-24: "when it's dual panels, the one is going to be map, one is going to be
app" (`fnc_overlayPair`); for a pilot, the map on one, messages and apps on the other.
The item picks the side of the F keys (`FLY_DUAL_KEYS_EDGE`, `fnc_overlayKeysEdge`):
**BMS Flight Panels (Left)** has the F-key panel in the lower left, **(Right)** in the
lower right. The F-key panel always shows an app (`fnc_pairApp`: the first of its F1-F4
apps, else the first of the Shift + F3 / F4 order; TAC//MSG first); the other panel is always the map,
centred on the aircraft, with no status row and no squad key.

| Key | Two flight panels (`fnc_sideKey`) |
|---|---|
| F1-F4 | the F-key panel: the app set for the key (**Flight panel key 1-4 opens**; F1 TAC//MSG, F2 FLIGHT, F3 REPORTS by default). REPORTS opens the report cards |
| Device up / down (F5 / F6) | the F-key panel: move the app's pick, or scroll a page without one or the pick in full |
| Device left (F7) | BACK: from the pick in full to its list |
| Device right (F8) | DEEPER: the pick in full (MSG: the thread, scrolled with F5 / F6) |
| Shift + F1 / F2 | the map panel: zoom in / out |
| Shift + F3 / F4 | the F-key panel's app before / after (**Two flight panels: Shift + F3 / F4 apps**, TAC//MSG and FLIGHT by default) |
| Alt + F1 / F2 | the map panel: zoom out / in |
| Alt + F3 | the map panel: the layer set in **Map panel key 3 turns** on / off (height shading by default; `fnc_mapLayerToggle`) |
| Alt + F4 | the app set in **Map panel key 4 opens**, on the F-key panel (none by default) |
| Ctrl + F1-F4 | radio channels, as on one panel |

- Alt + F1-F4 are their own keybinds (**Flight panels: map zoom out / map zoom in / map layer / map key app**).
- FLIGHT (`tacbft_flight_fnc_pageView`) is a walking page made for the 3:5 panel, there only
  while you crew an aircraft: status, speed, height, heading, fuel and endurance against
  JOKER / BINGO, weapons, damaged parts.
- A question waiting takes F1-F4 and left / right first (yes / no on left / right).
- The same order (`cycleOrder`) is the tablet's F7 / F8 app before / after once the player sets it;
  unset, the tablet steps every tile that is an app.
- Every radio row is on both panels (`fnc_pairRadioRows`, `fnc_overlayRadioRows`): its first
  two channel chips under the F-key panel, the next two under the map, one row per radio
  (three at most). Game voice's page of four net buttons: 1-2 F-key panel, 3-4 map.
- The F-key panel's status row is plain words (GRID, NEW MSG, BATTERY), no icons; a cell
  with no value is left out.

## Transmit risk on the net chips

Owner, 2026-12-24. Every net and channel chip, on the tablet and the walking
devices, has a bar along its inside bottom: green the channel is clear and
safe, yellow transmitting is risky, red transmitting is dangerous. TAC-BFT has
no electronic-warfare source: another mod (a Spectrum Warfare mod) sets it.
Every net is green until one does.

```sqf
// Net: a voice net's id or name (tacbft_common_fnc_netState), or with TFAR /
// ACRE a radio channel's name as the radio set-up names it. Case does not matter.
// Level: 0 clear, 1 risky, 2 dangerous. Local: call it on the player's machine.
["PLT", 2] call tacbft_devices_fnc_setNetRisk;   // true
["PLT"] call tacbft_devices_fnc_netRisk;         // 2
["PLT", 0] call tacbft_devices_fnc_setNetRisk;   // back to clear
```

A change raises the local CBA event `tacbft_devices_netRiskChanged`
`[net, level]` and redraws the chips. The RADIO page's detail (DEEPER on two
devices) shows the level as TX RISK.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## How to use, in the diary

The map screen's diary has a **TAC-BMS** subject (`fnc_diary`, from the CBA
`unit` player event, so a respawned unit gets it too; off with the server
setting `tacbft_devices_diary`): Start here, Keys, The
tablet, Vehicle tablets, Handheld and flight panel, Two flight panels, ATAK,
Watch, Messages, Marks and drawing, Batteries, Settings, then a **Settings:**
page per Addon Options tab with every setting, what it does and its default
(`diary_settings.inc.sqf`, written by `tools/gen_settings_doc.py` with
`docs/SETTINGS.md`; run it after a setting changes). Short lines, the
default keys; a key change in Configure Addons is not reflected there.

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_tacpad`
- `tacbft_tacpad_apps`
- `cba_xeh` _(external)_

## Ships

4 weapon/item classes, 96 functions.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_devices_<name>`. Marked "restart": read once at start, so a change waits for the next mission.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `diary` | 1 Parts, Devices and radios | on | TAC-BMS diary: the how-to and settings pages in the map screen's diary (`fnc_diary`). Off: none. Restart. |
| `unit` | 1 Parts, Unit | Infantry | Kind of unit: special forces, mech / armor or infantry. With the role each player picks it sets his first keys, layers and quick mark (PRESET_UNITS); he changes them after as he likes. At start, a player whose saved unit is another gets this unit's (`fnc_presetUnit`). Restart. |

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_devices_keyF1` | LIST | Phone key 1 opens |
| `tacbft_devices_keyF2` | LIST | Phone key 2 opens |
| `tacbft_devices_keyF3` | LIST | Phone key 3 opens |
| `tacbft_devices_keyF4` | LIST | Phone key 4 opens |
| `tacbft_devices_sideF1` | LIST | Flight panel key 1 opens |
| `tacbft_devices_sideF2` | LIST | Flight panel key 2 opens |
| `tacbft_devices_sideF3` | LIST | Flight panel key 3 opens |
| `tacbft_devices_sideF4` | LIST | Flight panel key 4 opens |
| `tacbft_devices_mapKey3` | LIST | Map panel key 3 turns |
| `tacbft_devices_mapKey4` | LIST | Map panel key 4 opens |
| `tacbft_devices_lookLeft` | LIST | Phone Left arrow shows |
| `tacbft_devices_lookRight` | LIST | Phone Right arrow shows |
| `tacbft_devices_sideLookLeft` | LIST | Flight panel Left arrow shows |
| `tacbft_devices_sideLookRight` | LIST | Flight panel Right arrow shows |
| `tacbft_devices_tabF1` | LIST | Tablet key 1 opens |
| `tacbft_devices_tabF2` | LIST | Tablet key 2 opens |
| `tacbft_devices_tabF3` | LIST | Tablet key 3 opens |
| `tacbft_devices_tabF4` | LIST | Tablet key 4 opens |
| `tacbft_devices_tabF5` | LIST | Tablet key 5 opens |
| `tacbft_devices_tabF6` | LIST | Tablet key 6 opens |
| `tacbft_devices_tabF7` | LIST | Tablet key 7 opens |
| `tacbft_devices_tabF8` | LIST | Tablet key 8 opens |
| `tacbft_devices_hintsBasic` | CHECKBOX | Tablet key labels |
| `tacbft_devices_hintsSmall` | CHECKBOX | Phone and flight panel key labels |
| `tacbft_devices_keyLabels` | LIST | Key label style |
| `tacbft_devices_tipsOn` | CHECKBOX | Pop-up hints |
| `tacbft_devices_squadList` | CHECKBOX | Squad list |
| `tacbft_devices_tabletFill` | SLIDER | Tablet size |
| `tacbft_devices_phoneFill` | SLIDER | Phone size |
| `tacbft_devices_squadNamesSize` | SLIDER | Squad names size |
| `tacbft_devices_phonePosition` | LIST | Phone position |
| `tacbft_devices_phoneZoom` | SLIDER | Phone map zoom |
| `tacbft_devices_sideFill` | SLIDER | Flight panel size |
| `tacbft_devices_sideEdge` | LIST | Flight panel edge |
| `tacbft_devices_overlayOpacity` | SLIDER | Device opacity |
| `tacbft_devices_cycleOrder` | EDITBOX | Two flight panels: Shift + F3 / F4 apps |
| `tacbft_devices_moreOrder` | EDITBOX | Tablet: MORE pages |
| `tacbft_devices_tabletFrame` | LIST | Tablet frame |
| `tacbft_devices_frameLight` | LIST | Device frame light |
| `tacbft_devices_mfAccent` | LIST | Map first accent |
| `tacbft_devices_gridDigits` | LIST | Device grid digits |

## Functions

<details><summary>86</summary>

- `tacbft_devices_fnc_appKeyChoices`
- `tacbft_devices_fnc_appVehicle`
- `tacbft_devices_fnc_channelText`
- `tacbft_devices_fnc_close`
- `tacbft_devices_fnc_deviceClass`
- `tacbft_devices_fnc_deviceFacts`
- `tacbft_devices_fnc_keyButtons`
- `tacbft_devices_fnc_keyDefault`
- `tacbft_devices_fnc_keyDown`
- `tacbft_devices_fnc_keyLabel`
- `tacbft_devices_fnc_keyOwned`
- `tacbft_devices_fnc_keybindFree`
- `tacbft_devices_fnc_layout`
- `tacbft_devices_fnc_netAssign`
- `tacbft_devices_fnc_netButtons`
- `tacbft_devices_fnc_netChip`
- `tacbft_devices_fnc_netEntries`
- `tacbft_devices_fnc_netMute`
- `tacbft_devices_fnc_netOutline`
- `tacbft_devices_fnc_netPageStep`
- `tacbft_devices_fnc_netSelect`
- `tacbft_devices_fnc_onLoad`
- `tacbft_devices_fnc_onUnload`
- `tacbft_devices_fnc_open`
- `tacbft_devices_fnc_overlayAsk`
- `tacbft_devices_fnc_overlayButton`
- `tacbft_devices_fnc_overlayClose`
- `tacbft_devices_fnc_overlayDevice`
- `tacbft_devices_fnc_overlayDraw`
- `tacbft_devices_fnc_overlayDrawRings`
- `tacbft_devices_fnc_overlayFollow`
- `tacbft_devices_fnc_overlayGrid`
- `tacbft_devices_fnc_overlayHidden`
- `tacbft_devices_fnc_overlayLayout`
- `tacbft_devices_fnc_overlayNets`
- `tacbft_devices_fnc_overlayOpen`
- `tacbft_devices_fnc_overlayPlace`
- `tacbft_devices_fnc_overlayProviders`
- `tacbft_devices_fnc_overlayRf`
- `tacbft_devices_fnc_overlayRows`
- `tacbft_devices_fnc_overlaySetEdge`
- `tacbft_devices_fnc_overlaySetShown`
- `tacbft_devices_fnc_overlaySquad`
- `tacbft_devices_fnc_overlayStatus`
- `tacbft_devices_fnc_overlayTalker`
- `tacbft_devices_fnc_overlayTick`
- `tacbft_devices_fnc_overlayToggle`
- `tacbft_devices_fnc_radioSilent`
- `tacbft_devices_fnc_radioApp`
- `tacbft_devices_fnc_radioDraw`
- `tacbft_devices_fnc_radioKey`
- `tacbft_devices_fnc_radioRows`
- `tacbft_devices_fnc_scrollScreen`
- `tacbft_devices_fnc_settingsRows`
- `tacbft_devices_fnc_softKey`
- `tacbft_devices_fnc_tabletBar`
- `tacbft_devices_fnc_tabletChrome`
- `tacbft_devices_fnc_tabletLog`
- `tacbft_devices_fnc_tabletNets`
- `tacbft_devices_fnc_tabletNotify`
- `tacbft_devices_fnc_tabletRadioTab`
- `tacbft_devices_fnc_tabletReframe`
- `tacbft_devices_fnc_tabletRows`
- `tacbft_devices_fnc_tabletTick`
- `tacbft_devices_fnc_toggle`
- `tacbft_devices_fnc_vehicleAmmo`
- `tacbft_devices_fnc_vehicleColumn`
- `tacbft_devices_fnc_vehicleDamage`
- `tacbft_devices_fnc_vehicleFuel`
- `tacbft_devices_fnc_vehicleLines`
- `tacbft_devices_fnc_vehicleMeasure`
- `tacbft_devices_fnc_vehicleName`
- `tacbft_devices_fnc_vehicleRf`
- `tacbft_devices_fnc_vehicleSeats`
- `tacbft_devices_fnc_vehicleTile`
- `tacbft_devices_fnc_voiceTalkers`

</details>
