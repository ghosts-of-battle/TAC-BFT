# DESIGN_OS

The device OS: modes, apps, workspaces players build, keys, hints, settings, boot screen. Started 2026-12-06. Part of the device set in DESIGN_DEVICES.md. Plan only, no code.

Name: TAC-BFT. "ghostOS" is only a simple boot-up logo (owner, 2026-12-06).

## 1. Decided

| # | Decision |
|---|---|
| O1 | Every device runs one OS with default apps |
| O2 | Players build their own workspaces, in game, on the device |
| O3 | We define what things do (actions) and the data points. Players only arrange workspaces from them. No player code |
| O4 | Workspaces are kept on the server, and in Mongo when one is attached |
| O5 | A player can make a workspace public, and export it as a code to share it across servers |
| O6 | Large devices (tablet, vehicle, flight large) have two modes, BFT and APP, with a dashboard as the bridge between them, much like the current one |
| O7 | Live tiles stay on the large devices |
| O8 | The BFT stays as it is for now |
| O9 | Walking devices (phone, side L/R): keybinds scroll through the enabled apps, so a player walking with the BFT can go straight to reading a message |
| O10 | Up and Down arrow keys on every device (frames being redrawn by the owner) |
| O11 | Hints for every button, shown in the screen. A setting turns basic hints on or off |
| O12 | Dynamic options (yes / no and the like on the arrow keys) always show. The setting can not turn them off |
| O13 | The current settings were hard to use and ugly. The new settings must do better |
| O14 | Boot screen on every device, for now. Decoration only, Linux-like boot text. Only the first time a device is opened, 3 to 6 seconds |
| O15 | Three screen ratios only: 16:10, 16:7, 3:5 (DESIGN_DEVICES.md). Every workspace is laid out for these and nothing else |
| O16 | The term is "workspace": an app's screen is a workspace (not "app view", not "app screen"). Player-built workspaces come later |
| O17 | Workspace: on the large devices (16:10) a full-screen working area; on the smaller devices (16:7, 3:5) a quick-view screen, not interactive |
| O18 | The BFT requires CBA and ACE (hard dependencies, as ../old/PORT.md P10) |
| O19 | COMMS merges into MSG. Messaging is MSG; voice is RADIO. No COMMS app. Device key 1 opens MSG |
| O20 | New apps: Artillery Tables, ATragMX, range tables, from ACE (section 7.0) |
| O21 | Tags are messaging only: they notify a group. Map markers get a control instead (phase line, boundary, RP and the like). Only a marker with a control set shows in the C2 app |
| O22 | The control is like a tag for anything drawn: markers, lines and every other drawing. The term is "control" (owner, 2026-12-06), not "C2 function" |
| O23 | Controls: ground and aviation types, picked from the control drop-down (list in section 7.2) |
| O24 | Filters as in the owner's notes (7.1): all, squad, platoon; ground, ground platoon, flight / air; current vehicle |
| O25 | The BFT stays much like it is now |
| O26 | Workspace design is on hold. It is coming, so nothing built now may block it |
| O27 | The base BFT has no calling: no CALL, no answer / hang up, no decline. TAC-VOIP depends on TAC-BFT and adds calling when it is loaded. The game's VON is never used |
| O28 | RADIO becomes three apps: a TFAR app, an ACRE app and a TAC//VOIP app. Each one is there only when its voice mod is loaded (section 7.0b) |

Answers from the open questions page, 2026-12-06:

| # | Decision |
|---|---|
| O29 | Rewrite: the current addons are rewritten in place, one at a time. Every app gets its own addon |
| O30 | Modifier scheme (section 3.3) is right as written |
| O31 | Watch: four keys (F9 / F10, Shift + F9 / F10). The fifth job also uses a key + O where that does not clash with another bind |
| O32 | "The current dashboard" is today's tablet home with the live tiles. It stays the bridge between BFT and APP mode |
| O33 | Left / Right app cycle: the player picks the apps, in settings |
| O34 | Flight phone: for aircraft crew (people in a plane or a helo), instead of the flying side device |
| O35 | ACE apps are our own workspaces built on ACE's functions, not ACE's dialogs |
| O36 | Artillery Tables and ARTY are one app with two tabs, CALCULATOR and RANGE TABLES (2026-12-13; they were two apps, linked) |
| O37 | "Range tables" means both: ACE's artillery range table and the small-arms range card |
| O38 | Layout: write our own grid layout helper (the Layout-Manager idea, our code) |
| O39 | Sides: one side gets a BFT, set by the mission |
| O40 | Small-device text: a text size setting |
| O41 | MSG lists what it lists now. On 16:10 it stays as it is now. The tabs stay; ACK is renamed UNREAD |
| O42 | Boot logo: TAC-BFT boots ghostOS with the ghost logo, then a starting TAC//BFT screen |
| O43 | Boot plays once per life (again after a respawn). Fixed length per device. Same text on every device. No key skips it |
| O44 | Settings were hard to find, hard to change, and ugly or crowded. The new settings fix all three |
| O45 | C2 filters: ground platoon, ground squad, all ground, air, everyone |

## 2. Devices and screens

| Ratio | Ground | Air |
|---|---|---|
| 16:10 | Tablet, vehicle | Flight (large) |
| 16:7 | Phone (walking only) | Flight phone (DESIGN_FLIGHT_PHONE.md) |
| 3:5 | Side device L/R | Flying side device L/R, both dual flight panels |

Tablet, vehicle and flight (large) have the same screen size.

## 3. Keys

| Device | Keys |
|---|---|
| Tablet, vehicle, flight (large) | F1-F8, Left, Right, Up, Down |
| Phone, side L/R, flying side L/R, flight phone | F1-F4, Left, Right, Up, Down |
| Two panels: BMS Panels (2), BMS Flight Panels (2) | One panel shows the map, the other the app; the F keys work both (section 3.4) |

### 3.1 Keybinds (decided 2026-12-06)

| Key | Job |
|---|---|
| F1-F4 | Device F1-F4: app keys |
| F5 / F6 | Up / Down arrows |
| F7 / F8 | Left / Right arrows |
| F9 / F10 | Watch: two of its four buttons |
| Shift + F9 / Shift + F10 | Watch: the other two of its four buttons |
| F11 | Troops in contact, always |
| Ctrl + F1-F8 | Select radio net 1-8 |
| F12 | Not used (Steam's screenshot key) |

A CBA setting moves F1-F10 to the numpad. F11 stays TIC.

Two panels: see section 3.4 (2026-12-24). The Alt + F5-F8 keys for the other panel are gone.

DESIGN_DEVICES.md still says the right dual panel has F5-F8 (section 1 row 7, section 3 `air_bezel_dual_right.png`). That is the old plan.

QUICK LOOKS (owner, 2026-12-13), phone and side devices: Left and Right each show the app the player set in SETTINGS > KEYS while held, and the map on release. Up / Down zoom the map in / out (owner, 2026-12-20; this replaced Down's quick look and Up's "back to the map"); a page shown goes back to the map first. What Up / Down did inside a page (TIMER, SQUAD, MSG) is on Shift + F5 / F6 and Alt + the mouse wheel. This replaces section 4's "Left and Right change the workspace, Up and Down scroll" on these devices.

### 3.2 What the code does today (2026-12-06, `devices/script_component.hpp` KEY_LAYOUT_TABLE)

| Action | F row | Numpad |
|---|---|---|
| Device F1-F4 | F1-F4 | Num 5-8 |
| Left / Right | F9 / F10 | Num 0 / . |
| Walking device next page (left / right device) | F5 / F6 | none |
| Answer / hang up, decline | F7, F8 | Num *, Num / |
| Troops in contact | F11 | Num - |
| Select net 1-8 | Shift + F1-F8 | Num 1-4 |
| Mute net 1-8 | Ctrl + F1-F8 | Ctrl + Num 1-4 |
| Wrist watch | O raises; Shift/Ctrl/Alt + O combinations for next, previous, option, light, pin | same |

A third layout, TFAR-like, puts the nets on numpad 1-8. ../old/README.md is older than this code and does not match it.

### 3.3 Modifier keys (2026-12-06, at the owner's request: "use your best judgment, be consistent, keep it simple")

One meaning per modifier:

| Modifier | Means | Keys |
|---|---|---|
| none | The device | F1-F4 apps, F5 / F6 up / down, F7 / F8 left / right, F9 / F10 watch, F11 TIC |
| Shift | The second job of the same key | Shift + F1-F4: device F5-F8 (large devices; their F5-F8 keybinds are the arrows). Shift + F5 / F6: page the quick replies up / down. Shift + F9 / F10: watch buttons 3 and 4. Shift + F8 / F7: on the MSG page, the picked thread's quick replies on the keys / down again (2026-12-06, step 13) |
| Ctrl | Radio | Ctrl + F1-F8: select net 1-8. Ctrl + Shift + F1-F8: mute net 1-8. Ctrl + F9 / F10: not used by TAC-BFT (no calling); left free for TAC-VOIP's call keys |
| Alt | Arrows another way | Alt + mouse wheel: scroll the workspace up / down (as F5 / F6). Alt + F5-F8 removed 2026-12-24 |

- Up / Down scroll the workspace and Left / Right change it on EVERY device, the large ones included. A dynamic choice (yes / no) takes over Left / Right while it is shown, with its words beside those keys.
- Numpad setting: F1-F9 become numpad 1-9, F10 numpad 0, with the same modifiers. F11 stays TIC.
- The TFAR-like layout is dropped: the nets are on Ctrl + F1-F8 now, and the numpad setting covers the rest.
- Raise wrist watch stays O.

Not checked: whether these combinations clash with vanilla Arma or ACE binds.

Open: the watch has five jobs today (next, previous, option, backlight, pin) and four keys.

### 3.4 Keys by state (user, 2026-12-24)

| State | F1 / F2 | F3 / F4 | F5 / F6 | F7 / F8 |
|---|---|---|---|---|
| One handheld or panel, walking or flying | Apps | Apps | Zoom in / out | Left / right; hold for a quick look |
| Two panels (BMS Panels (2) on foot, BMS Flight Panels (2) flying) | Zoom the map panel | The app before / after on the app panel | Pick up / down in a list, else scroll | Back / deeper (only here) |
| Full screen BMS Tablet, vehicle tablet | Apps | Apps | Scroll | The app before / after (user: "on large tablets, they should be next and previous app") |
| Enlarged handheld | Unchanged (not asked) | | | |
| ATAK | Radio 1 channel back / next | Radio 2 channel back / next | Zoom | Left / right along the top icons |

- Yes / no: F7 / F8 only while a two-answer question is up, in every state.
- Two panels: the panel in Addon Options > Device keys on has the F keys and shows the app; the other shows the map. The app panel starts on AROUND YOU. F3 / F4 follow the "Two devices: F3 / F4 apps" order (every page app by default).
- The map panel's printed UP / DOWN zoom its map: keybinds Map zoom in / Map zoom out, no key by default (`fnc_mapPanelZoom`). Its LEFT / RIGHT do nothing.
- Zoom on the large tablets (BMS Tablet, vehicle and flight tablets; user: "the zoom keys should be set for the smaller devices. The big devices, there should be an on-screen one, and then players can set it"): a + / - on the map's foot right (`fnc_mfZoom`), gone while an app is open, and the keybinds Map zoom in / Map zoom out (the two-panel pair, retitled; no key by default). This is the one exception to "no buttons on the BMS map other than the F keys" besides the crosshair. The handhelds and panels keep their key zoom.
- Vehicle tablet POWER key (user: "Power key closes it"): the printed key left of the screen closes the tablet, as ESC does (`fnc_keyButtons`, `KEY_POWER`). Any frame with a POWER key gets it.
- Tablet F7 / F8: `fnc_workspaces` again (the map, then the player's F3 / F4 order once set, else every tile that is an app), as before 2026-12-24.
- Two panels (`fnc_sideKey`): MSG and RADIO deeper opens the picked line's detail, back leaves it, then goes to AROUND YOU. The back / deeper hook for tablet apps (`tacpad` `fnc_appNav`, `navHooks`, `fnc_readerNav`) is kept, but no key calls it now.
- Signs: F Keys: One Device, F Keys: Two Panels, F Keys: ATAK.

## 4. Walking devices: scrolling apps

Phone and side L/R.

Today the code has F5 / F6 step the left / right walking device to its next page: MAP, then each enabled app's live tile drawn large (`devices` `overlayPageStep`). Forward only.

Decided 2026-12-06:
- Left and Right (F7 / F8) change the workspace.
- Up and Down (F5 / F6) scroll the workspace that is open.
- Alt + the mouse scroll wheel also scrolls the open workspace up and down (section 3.3).

Not checked: the scroll wheel also works the game's action menu; whether holding the key keeps the wheel from reaching it. CBA keybinds bind keys; the wheel would be read separately (for example the mission display's MouseZChanged event) while the key is held.

Proposed, not approved:
- Only enabled workspaces are in the Left / Right cycle. The player picks them in settings. The BFT is one of them.
- The basic hint shows the workspace to the left and to the right.

## 5. Hints

Hints are context based: they show what each key does on the screen and in the situation shown now, and change when that changes (decided 2026-12-06).

| Kind | What | Setting |
|---|---|---|
| Basic | What each button does on this screen | On / off |
| Dynamic | Choices the screen offers now (yes / no and the like) | Always shown |

A dynamic choice (yes / no) takes Left / Right while it is shown (section 3.3).

## 5a. Screen space (decided 2026-12-06)

Set with a slider mock-up.

Every ratio, top to bottom: status bar, notification bar, main area, VON chips at the bottom.

| Rule | Decided |
|---|---|
| Hints | On the screen next to the key they are for. If Left is YES, the word YES is on the screen beside the Left key |
| Notification bar | Stays at the top, under the status bar. Popups stay at the top. The notification system must be in TAC-BFT: it is (`addons/notify`, `tacbft_notify_fnc_notify` / `broadcast`) |
| Pointed-at bar (16:10) | At the bottom, workspace only. Much like today's cursor strip, cleaner |
| APP mode (16:10) | As today: the live tiles stay, the app opens over the map area |
| Small devices | Squad list, talking chip and call strip stay as overlays on the main area |

Final sizes (owner, 2026-12-06: "use current as reference"): today's code values, below. Nothing was saved in the mock-up's db (doc `layout/ratios` does not exist), so no slider changes to apply.

| Bar | 16:10 (today's tablet) | 16:7 (today's phone) | 3:5 (today's side) |
|---|---|---|---|
| Status | 34 (TABLET_ROW_BAR) | One line of text: 20 / 0.8 = 25, plus two 6 gutters = 37 (DESIGN_TEXT, OVERLAY_CELL_TEXT_FIT, DESIGN_GAP) | 47 (SIDE_ROW_STATUS), cells 4 + 3 |
| Notification | 30 (TABLET_ROW_NOTIFY) | None today (removed 2026-10-21) | None today (removed 2026-10-21) |
| Pointed-at (workspace only) | 26 (TABLET_ROW_CURSOR) | none | none |
| VON chips | 32 (TABLET_ROW_NETS) | 38 px cell plus two gutters (NET_CELL_PX_PHONE) | Two columns of 34 px cells, two rows plus a page-mark row (NET_CELL_PX_PORTRAIT) |
| Live tiles (APP mode) | 96 + 3 rule | none | none |
| Recess / border | 11 recess, 8 border | 1 px | 1 px |

Units: 16:10 rows are in a 1000-high canvas, 16:7 in a 440-high one, 3:5 in a 1000-high one. Small-device text is raised to at least 1.5% of the screen height, at most 1.6 times, while the map keeps 40% (OVERLAY_TEXT_MIN, OVERLAY_TEXT_SCALE_MAX, OVERLAY_MAP_MIN); the new text size setting (O40) goes on top.

Decided 2026-12-06 (owner: "make the ratios exact there are 3 ratios and only 3 ratios"): 16:10 = 1600 x 1000 (today 1364 x 1000), 16:7 = 1008 x 441 (today 1030 x 440), 3:5 = 600 x 1000 (unchanged). Row values stay as above; the 16:7 rows are in a 441-high canvas.

Notifications (owner, 2026-12-06): use the existing notification system, which is in TAC-BFT (`addons/notify`). No new notification bar on 16:7 and 3:5; they stay as today.

Starting sizes that were in the mock-up (superseded by the table above):

| Bar | 16:10 | 16:7 | 3:5 |
|---|---|---|---|
| Status | 34 | 54 | 47 |
| Notification | 30 | 21 (new on small devices) | 30 (new on small devices) |
| Pointed-at (workspace only) | 26 | none | none |
| VON chips | 32 | 51 | 120 (two columns) |

Key edges, so the hint strip sits on: tablet, vehicle, phone, side, keys-right flying panel: right; flight large: bottom; keys-left flying panel and the dual arrows-only panel: left; flight phone: F keys left, arrows right.

Code canvases since build step 1 (2026-12-06): tablet 1600 x 1000, phone 1008 x 441, side and flight panels 600 x 1000 (`devices` TABLET_DESIGN_W/H, PHONE_DESIGN_W/H, SIDE_DESIGN_W/H).

## 6. Player-built workspaces (later, on hold)

Proposed, not approved:
- A workspace is a grid of panels, laid out once per ratio (16:10, 16:7, 3:5). A screen may leave out a ratio.
- A panel is a widget and a data point. Widgets: map, number, gauge, list, text, button, timer. Data points and actions come from our catalogue only.
- A workspace is data, not code: it names panels, places and data points.
- Live tiles on the large devices are panels on the dashboard.
- Default apps use the same panels where they can. An app that can not (full map, drone camera) is a built-in widget that workspaces can use too.

Checked 2026-12-06: TAC-BFT had no Mongo link then. 2026-12-15 to 2026-12-20 the server had one (`addons/db`); since 2026-12-20 TAC-BFT has no database again and a PAC addon adds one.
Decided 2026-12-20 (user: "in config files"): with no database, workspaces are kept in config files - the mission's `tac\bft\` folder, beside `settings.hpp`. A PAC addon with a database keeps them there instead (O4).
Decided 2026-12-20 (user: "three settings so player settings cba"): who sees a public workspace is the player's own CBA setting with three choices - SQUAD, SIDE, SERVER (O5).
Not checked: whether `copyToClipboard` works for clients in multiplayer. If not, the export code is shown in a text box to copy by hand.

## 7. Apps today

From the `registerApp` calls in the current code (`tacpad_apps`, the `app_*` addons, `bft`, `c2`, `devices`). All are kept except COMMS, merged into MSG (O19); the owner's notes per app are in 7.1.

| App | Addon | What it is |
|---|---|---|
| BFT | bft | A page of SETTINGS since 2026-12-13: who the map shows, and how |
| C2 | c2 | Leader's board for running the plan, three tabs |
| COMMS | tacpad_apps | Full messaging app, the only place a message can be sent |
| MSG | tacpad | Tile that opens the docked reader beside the map. Not a registered app |
| SQUAD | app_squad | Section table, dispersion, own ACE report |
| RADIO | tacpad_apps | Voice as nets and calls. Splits into TFAR, ACRE and TAC//VOIP apps (O28) |
| DRONES | app_drones | Drone board |
| JAM | app_jamming | How much of the spectrum is jammed |
| SCANNER | app_scanner | EW sweep on one page |
| HACK | app_hack | Nodes in reach, action, hack log |
| INTEL | app_intel | Files taken off hacked terminals |
| ARTY | app_arty | Artillery calculator with ACE |
| WEATHER | app_weather | Conditions, light, verdicts for a patrol |
| TIMER | app_timer | Alarms and stopwatch |
| MEDIC | app_medic | Squad casualties and patient page; reads ACE, KAT or ACM |
| STATE, TASK, AIRSPACE, THREAT | app_state, app_task, app_airspace, app_threat | For the crew of an aircraft (DESIGN_FLIGHT_APPS.md) |
| AIR BOARD | app_airboard | Every aircraft of the side (DESIGN_FLIGHT_APPS.md) |
| LOG | tacpad_apps | Notices log |
| SETTINGS | tacpad_apps | Settings |
| MENU | tacpad_apps | Every app and the settings |
| VEHICLE STATUS | devices | Vehicle tablet only |

The tile list also names PAC, which comes from host mods, not TAC-BFT. MEDIC is `app_medic` (2026-12-08).

Not checked: whether the phone and side devices open these apps today, or only the tablet and vehicle.

COMMS today: device key 1's default (`devices` setting `keyF1`, choice 1 of SOFT_KEY_IDS) is `comms`, shown as "TAC//MSG". So the F1 key opens COMMS, not the MSG reader. COMMS shows a thread and its replies in a centred window; with no thread it only says "COMPOSE OPENS IN TAC//MSG" and hands over to the reader.

### 7.0 New apps (owner, 2026-12-06)

ACE tools as apps:

| App | ACE part | Today |
|---|---|---|
| Artillery Tables | ACE artillery tables | ARTY already calls ACE's solver `ace_artillerytables_fnc_calculateSolution` when present (`app_arty` `fnc_solve`) |
| ATragMX | ACE ATragMX (advanced ballistics) | Nothing in TAC-BFT uses it |
| Range tables | Open: ACE's artillery range table, or ACE's range card for small arms | Nothing yet |

Open: our own screens built on ACE's functions, or ACE's own dialogs opened from the device; which ratios; how Artillery Tables relates to ARTY. ACE function names other than the solver above are not checked.

### 7.0b Radio apps (owner, 2026-12-06)

RADIO becomes three apps. Each one depends on its voice mod being loaded: with the mod absent, the app is not there.

| App | Needs |
|---|---|
| TFAR | TFAR loaded |
| ACRE | ACRE loaded |
| TAC//VOIP | TAC-VOIP loaded |

Today, from the code:
- RADIO, the TAC//VOIP app, is TAC-VOIP's (`tacbft_app_voip` `fnc_appRadio`, moved out of `tacpad_apps` on 2026-12-06) and reads only the suite voice's API (`tacbft_voice`). Its header says TFAR and ACRE were removed (DEC1, 2026-10-31). Calling moved to `tacbft_app_voip` too (O27): TAC-BFT keeps hooks for it (`tacbft_tacpad_callHooks`, `tacbft_devices_radioPages`, `_tabletKeys`, `_keyRows`). `tacpad_apps` keeps RF's own-set quality (`fnc_radioRfNodes`, `fnc_radioRfQuality`).
- The net row (`common` `fnc_netSystem`) already picks one system: the suite voice first, then ACRE, then TFAR, else none.

Only one voice mod is ever loaded (owner, 2026-12-06). Two loaded is a broken setup: TAC-BFT treats it as a hard error, not a case to support. The ACRE-before-TFAR order in `fnc_netSystem` is not a feature to keep.

TFAR and ACRE (owner, 2026-12-06): the short-range radio's channels go on the F keys (Ctrl + F1-F8) and on the chips. The long-range radio is worked in the app. Read as: Ctrl + F1-F8 select short-range channel 1-8, the VON chips show short-range channels, LR has no keys or chips (not confirmed).

What each app shows (owner, 2026-12-06): keep it simple. Set the frequency, and show the current frequency. Nothing more.

Changed by the owner, 2026-12-12: which radios a unit has and their channels are the mission maker's job, but the TFAR and ACRE apps get the features of three Workshop mods:

| Workshop mod | What we took from it |
|---|---|
| Acre Radio Manager (3670432637) | Every radio on one screen: push-to-talk key, ear, channel, volume; saved setups by name; the last setup kept by itself |
| ACE TFAR Setter (1909836103) | Save and load every short-range and long-range setting, both or one at a time, from the ACE self menu too |
| Task Force Radio Standalone (3791745181) | TFAR with its own voice in place of TeamSpeak. Its script side is the same, so the TFAR app serves it; the app adds its microphone and sound mutes |

Our own code; none of theirs is copied. Built the same day - build log below, "radio board".

The TAC//VOIP app lives in TAC-VOIP, a separate mod that depends on TAC-BFT. TAC-BFT is the BFT only.

### 7.1 Owner's notes per app (2026-12-06)

From the app notes page. Wording kept close to the owner's.

| App | 16:10 | 16:7 | 3:5 | Overall |
|---|---|---|---|---|
| BFT | A desktop view under the apps for awareness, with a simple add-marker tool and no other tools. Then a dedicated BFT-only workspace with the map tools, a more in-depth marker tool, and the BFT views | Default view from the BFT views: flight devices get the flight BFT view, ground devices the ground view | As 16:7. Dual flight: an option for both devices to arrow through | Map tags are confused with message tags: two different names needed. In the workspace, define what a line is and does, and the same for waypoints |
| MSG | Clean up the existing | Summary page, then drill down, controlled with the arrow keys | As 16:7 | Keep it simple: templates or simple messages |
| COMMS | As is | A compact, view-only version | As 16:7 | Must keep the chips: MSG for messages, RADIO for radio. Owner asked what COMMS is for (see above) |
| C2 | Keep as is; make it work with the map, BFT lines and markers | Simple, view-only version | As 16:7 | Filters, all set in the workspace and carried over to the smaller devices: all, ground, ground platoon, flight |
| SQUAD | Leave as is | A quick view-only version | As 16:7 | Filters: all, squad, platoon |
| RADIO | As is | Simple read-only view | As 16:7 | Must keep the chips |
| DRONES | As is | Simple read-only view | As 16:7 | As is |
| JAM | As is | Simple read-only view | As 16:7 | |
| SCANNER | As is | Simple read-only view | As 16:7 | |
| HACK | As is | Simple read-only view | As 16:7 | |
| INTEL | As is | No view | No view | |
| ARTY | As is | No view | No view | |
| WEATHER | As is | Simple read-only view | As 16:7 | |
| TIMER | As is | Simple read-only view, with a stop / start | As 16:7 | |
| LOG | As is | Simple read-only view | As 16:7 | |
| SETTINGS | Big clean-up: easy to use and useful | No view | No view | |
| MENU | | No view | No view | Big tablet item only |
| VEHICLE STATUS | As is, but all vehicles | No view | No view | Filters: current vehicle, all ground, ground platoon, air |
| MEDIC (host) | As is, just clean up | Simple read-only view | As 16:7 | |
| PAC (host) | Only if PAC is present | No view | No view | |
| Workspace | Only here: the working area | A view of the workspace (not "no view": owner, 2026-12-06) | As 16:7 | |

### 7.2 Controls (owner, 2026-12-06)

The control drop-down for a drawing (O21-O23). The owner's list, as given, in three groups. The meaning line can serve as the hint text.

**Points**

| Control type | Short | Meaning |
|---|---|---|
| Air Control Point | ACP | Easily identifiable ground point used to control and orient aircraft along a flight route |
| Ambulance Exchange Point | AXP | Where a patient moves from one ambulance to another on the way to a treatment facility |
| Checkpoint | CP | Point used to control movement, manoeuvre and orientation |
| Communications Checkpoint | CCP | Air control point where aircraft report to the control agency |
| Contact Point | | Where two or more ground or air units make physical, radio or visual contact |
| Coordinating Point | | Point on a boundary where adjacent units coordinate fires and manoeuvre |
| Decision Point | DP | Point in space and time where the commander expects a key decision |
| Downed Aircrew Pickup Point | | Where personnel recovery forces pick up downed aircrew |
| Initial Point | IP | Well-defined point used as the start of an attack run on a target |
| Linkup Point | | Where two converging friendly forces make physical contact |
| Passage Point | PP | Where passing units move through stationary units |
| Point of Departure | PD | Where a unit crosses the line of departure |
| Pop-Up Point | PUP | Where low-flying aircraft climb fast to acquire and engage a target |
| Pull-Up Point | | Where an aircraft starts climbing from low-level ingress to release altitude |
| Rally Point | RP / RLY | Easily identifiable point where dispersed units reassemble and reorganise |
| Release Point | RP | Point on a route where march elements are released from central control |
| Start Point | SP | Where march elements come under a commander's control |
| Target Reference Point | TRP | Easily recognised point used to orient direct and indirect fires |
| Waypoint | WP | Point along a route used for navigation |

**Lines and corridors**

| Control type | Short | Meaning |
|---|---|---|
| Air Corridor | | Restricted 3D air route for friendly aircraft, to prevent friendly fire |
| Alternate Supply Route | ASR | Used when the main supply route is impassable or overcrowded |
| Axis of Advance | | General route of advance given to a force, with freedom to manoeuvre |
| Boundary | | Divides surface areas to coordinate and deconflict adjacent units |
| Coordinated Fire Line | CFL | Beyond it, surface-to-surface indirect fires may fire at any time without more coordination |
| Coordinating Altitude | | Vertical boundary between fixed-wing and rotary-wing airspace users |
| Direction of Attack | | Direction or route the main attack must follow |
| Final Protective Line | FPL | Line of interlocking grazing fire to stop an assault |
| Fire Support Coordination Line | FSCL | Ensures coordination of fire not under the establishing commander's control |
| Forward Edge of the Battle Area | FEBA | Foremost limit of the areas where ground combat units are deployed |
| Forward Line of Own Troops | FLOT | Most forward friendly positions |
| IFF Switch-Off/On Line | | Where aircraft turn IFF off or on |
| Limit of Advance | LOA | Phase line attacking elements may not go beyond |
| Line of Contact | LC | Where two opposing forces are engaged |
| Line of Departure | LD | Phase line that coordinates the departure of attacking elements |
| Low-Level Transit Route | LLTR | Temporary 3D corridor in the forward area, safe from friendly air defence |
| Main Supply Route | MSR | Route that carries the bulk of sustainment traffic |
| Minimum-Risk Route | MRR | Temporary corridor for fast, low-level aircraft with the fewest known hazards |
| No-Fire Line | NFL | Short of it, artillery or ships do not fire except on request of the establishing commander |
| Phase Line | PL | Easily identifiable line used to control movement and timing |
| Probable Line of Deployment | PLD | Phase line where a unit deploys into assault formation |
| Reconnaissance Handover Line | RHL | Phase line where reconnaissance passes from one unit to another |
| Restrictive Fire Line | RFL | Between converging friendly forces; no fires across it without coordination |
| Standard Use Army Aircraft Flight Route | SAAFR | Below the coordinating altitude, for army aviation in the forward area |
| Transit Corridor | | Two-way air corridor through air defence or restricted areas |

**Areas and volumes**

| Control type | Short | Meaning |
|---|---|---|
| Air Defense Identification Zone | ADIZ | Airspace where aircraft must be identified, located and controlled |
| Airspace Coordination Area | ACA | 3D block where friendly aircraft are reasonably safe from friendly surface fires |
| Area of Operations | AO | Area a commander defines for land and maritime forces |
| Assembly Area | AA | Where a command assembles before further action |
| Attack Position | | Last position of the assault echelon before crossing the line of departure |
| Base Defense Zone | BDZ | Air defence zone around an air base |
| Battle Position | BP | Defensive location facing a likely enemy avenue of approach |
| Brigade / Division Support Area | BSA / DSA | Where sustainment units give logistic and medical support |
| Engagement Area | EA | Where the commander means to contain and destroy an enemy force with massed fires |
| Free-Fire Area | FFA | Any weapon may fire into it without more coordination |
| High-Density Airspace Control Zone | HIDACZ | Busy airspace where a ground commander controls access |
| Landing Zone / Pickup Zone | LZ / PZ | Ground area for aircraft to land or pick up troops and equipment |
| Named Area of Interest | NAI | Where information for a set requirement can be collected |
| No-Fire Area | NFA | No fires or effects of fires allowed |
| Objective | OBJ | Goal or terrain feature an operation is directed at |
| Obstacle Belt / Zone / Restricted Area | | Measures that allow, limit or focus obstacles and minefields |
| Restricted Operations Area / Zone | ROA / ROZ | Airspace for set missions (UAS orbits, special operations) |
| Restrictive Fire Area | RFA | Fires beyond its restrictions need coordination |
| Strong Point | | Heavily fortified battle position tied to an obstacle |
| Targeted Area of Interest | TAI | Where high-value targets can be found and engaged |
| Weapon Engagement Zone | WEZ | Airspace where one air defence weapon system normally owns engagement |
| Weapons Free Zone | WFZ | Air defence zone where weapons may fire at anything not identified as friendly |

Checked against MIL-STD-2525C (17 Nov 2008, Appendix B tactical graphics; https://worldwind.arc.nasa.gov/milstd2525c/Mil-STD-2525C.pdf), 2026-12-06. FM 1-02.2 and JP 3-52 could not be fetched (blocked).

| Point | What 2525C says | Use |
|---|---|---|
| RP | Its abbreviation list has RP = release point (road). Rally point, release point and start point are three separate symbols (C2GM.GNL.PNT.ACTPNT). The rally point's drawn label is in the image, not the text; a Boise State symbology table gives RLY | Release Point = RP, Rally Point = RLY |
| LZ / PZ | Two symbols: LANDING ZONE (LZ), PICKUP ZONE (PZ) | Split |
| BSA / DSA | Two symbols under support areas: BRIGADE (BSA), DIVISION (DSA) | Split |
| ROA / ROZ | Only RESTRICTED OPERATIONS ZONE (ROZ) | ROZ |
| Obstacle belt / zone / restricted area | Three symbols: BELT, ZONE, OBSTACLE RESTRICTED AREA | Split |
| Altitude | Modifier X "displays the minimum, maximum, and/or specific altitude"; several on one graphic as Minimum Altitude X, Maximum Altitude X1 (5.5.2.5.4). Which graphics take X: not checked one by one | Air controls get min / max altitude fields |
| Ground / air split | Tactical graphics groups: Command and Control and General Maneuver (with a General and an Aviation part), Mobility / Survivability, Fire Support, Combat Service Support, Other. Aviation holds ACP, CCP, pull-up point, downed aircrew pickup point, air corridor, MRR, SAAFR, UA route, LLTR, ROZ, SHORADEZ, HIDACZ, MEZ, WFZ | Use these groups in the drop-down |
| PUP | 2525C: PULL-UP POINT (PUP). The owner's list has Pop-Up Point (PUP) and Pull-Up Point (no short name) | Open: which one is PUP |

Proposed, not decided: the drop-down offers only the group that matches what was drawn (a point gets Points, a line gets Lines, an area gets Areas).

### 7.3 Read-only views on 16:7 and 3:5 (owner, 2026-12-06: "use current as reference")

Today (`devices` `fnc_overlayPageStep`): a walking device's pages are MAP, then one page per live tile the player has (`tacpad_apps` `fnc_tileData`), the tile drawn large. A tile is: app, kicker, qualifier, value, detail line, state (rest / ok / warn / alert / stale). No role gating (TAC-BFT has no roles).

So the reference read-only view is the app's live tile drawn large. Per app, against the owner's notes (7.1):

| App | Tile today | 7.1 says | View |
|---|---|---|---|
| BFT | MAP page | Default BFT view per device (ground / flight) | Map page, as today |
| MSG | Yes | Summary, then drill down with the arrows | More than a tile: summary list, arrows to open one |
| C2 | No | Simple view, filters carried from 16:10 (O45) | New |
| SQUAD | No | Quick view, filters all / squad / platoon | New. The squad list overlay already exists on the map page |
| TFAR / ACRE / TAC//VOIP | RADIO tile | Simple read-only, keep the chips | Tile as today, per voice app |
| DRONES | Yes | Simple read-only | Tile as today |
| JAM | Yes | Simple read-only | Tile as today |
| SCANNER | No | Simple read-only | New |
| HACK | Yes | Simple read-only | Tile as today |
| INTEL | Yes | No view | Drop the page |
| ARTY | Yes | No view | Drop the page |
| WEATHER | Yes | Simple read-only | Tile as today |
| TIMER | Yes | Read-only, with stop / start | Tile as today, plus stop / start on a key |
| LOG | Yes | Simple read-only | Tile as today |
| MEDIC (host) | No (host mod) | Simple read-only | From the host mod |
| PAC (host) | Yes | No view | Drop the page |
| SETTINGS, MENU, VEHICLE STATUS, ACE apps | No | No view | None |

Not checked: which apps the phone and side devices can open today beyond these pages.

### 7.4 Build order (approved 2026-12-06)

Rules it follows: rewrite in place, one addon at a time, every app its own addon (O29); nothing blocks player-built workspaces (O26); each step leaves a working mod.

1. Screens: the three ratio canvases and the bars (5a), with the key edges.
2. Keys: the new key table, modifiers and numpad setting (section 3), Left / Right / Up / Down on every device.
3. Hints: basic and dynamic, beside their keys (section 5).
4. Grid layout helper (O38), used by every workspace from here on.
5. Settings app (section 8), since steps 2-4 add settings.
6. Boot screen (section 9).
7. Dashboard and BFT mode (O6, O32), BFT much as now (O25), with controls and the control drop-down (7.2).
8. MSG, with COMMS merged in (O19, O41).
9. Radio apps: TFAR, ACRE, TAC//VOIP (7.0b).
10. C2 app with controls and filters (O45).
11. The other apps, each split into its own addon, with its small-device view (7.3).
12. New ACE apps: Artillery Tables, ATragMX, range tables (7.0, O35-O37).
13. Message templates and quick replies (9a).
14. Later: player-built workspaces (section 6), AI hooks (9b).

### 7.5 Build log

**2026-12-24, the list-host leftovers (user: "finish").** `hemtt check` clean. Untested in game.

| What | Where |
|---|---|
| A thread opened on the ATAK or the handheld big outside compose (OPEN THREAD on a FLASH, a task's thread) is a list: the reader's one-line header - BACK, the subject, X; the messages two lines each (who and when, then the words), oldest first, newest at the foot, your own on the right; up to 3 quick replies, then the message line and SEND; a line THREAD CLOSED / NO REPLY ON THIS THREAD when it takes none. The pane scrolls and opens at its foot; a redraw of the same thread keeps its place. BACK closes it and opens CHAT in the thread's channel (the channel list when it is no channel there) | `tacpad` `fnc_readerThreadList`, `fnc_readerDraw`, `THREAD_LIST_*`; `atak` `XEH_postInit` (`tacbft_tacpad_listBack`) |
| A card's preview on a list host grows as it is typed into: each keystroke sizes it to its text again (never under its 4 lines) and moves the card's foot, the card and SEND under it by the same step - no redraw, so the box keeps the focus | `tacpad` `fnc_composePreviewFit`, `fnc_composeCard` |
| The handheld big's 2 s hover on F1-F4 reads the key's app when it shows, so a key changed in SETTINGS > KEYS with the screen up is right. Hover help may be code that gives the text when shown | `atak` `fnc_onLoad`; `tacpad` `fnc_hoverHelp` |
| REPORTS (the card picker) is a key choice: phone, side device and tablet keys (Reports (the report cards), last in the list so saved choices hold; not a quick look - it has no page). ATAK app keys and the handheld big's F1-F4 open its REPORTS; the tablet's keys and a walking device's keys open TAC//MSG on the picker; again on the tablet closes it. Key icon: the log icon | `devices` `REPORTS_APP`, `SOFT_KEY_IDS`, `APP_OPEN_AS`, `KEY_ICON_AS`, `fnc_softKey`, `fnc_overlayButton`, `fnc_appKeyChoices`; `atak` `BMS_KEY_PANES` |
| C2 LIST: DELETE outlined like the other buttons, not red - on the ATAK and on the tablet | `c2` `fnc_appList` |

Not checked in game: the preview growing (the cards' controls moved in place); the thread list opening at its foot; BACK into the channel; a walking-view key on REPORTS opening the picker as a dialog over the game.

**2026-12-24, the BMS panels big are the same clickable screen (user: "finish").** BMS Panel, BMS Panel 2, BMS Flight Panel, BMS Panels (2) and BMS Flight Panels (2) no longer enlarge as a picture: the tablet key opens the handheld's full screen (the ATAK's dialog) wearing the panel's frame, big and stood up. `hemtt check` clean, no hints. Source only, after build 0.1.0.69. Not run in game.

| What | Where |
|---|---|
| Tablet key or ACE TABLET with any walking device up and no BMS Tablet: the full screen. One panel: its own frame (side, side2, airLeft / airRight). Two panels: one screen in the frame of the panel on the edge set in Device keys on (its keys frame: F1-F4 and arrows). The old enlarge stays only without the ATAK addon | `devices` `fnc_fullScreen`; `atak` `fnc_bmsOpen` |
| Portrait 3:5: the design stood on its end, a design px the screen's width over 588 (the 16:7 design's height), so buttons and the one text size match the handheld | `atak` `fnc_unit`, `DESIGN_PORTRAIT_W` |
| Portrait layout picked: the pane (layout A, LIST) across the opening's whole width, its lower 60%, sliding up, a rule along its top; the map live above it; CENTRE ON ME and the zoom pill together top left, clear of the pane; the readout bottom right, down while a pane is open | `atak` `fnc_paneRect`, `fnc_chrome`, `fnc_slideIn`, `fnc_panel`, `PANE_PORTRAIT_K` |
| A panel's F1-F4 are the side devices' app keys (SETTINGS > KEYS, `tacbft_devices_sideF1..4`), the handheld's the phone's; arrows, radial, centre and zoom as the handheld's | `atak` `BMS_KEY_VARS`, `GVAR(bmsPortrait)`, `fnc_onUnload` |
| The ATAK's own full screen and the handheld's big screen unchanged: the portrait branches run only for a screen taller than wide | `atak` `fnc_unit`, `fnc_paneRect`, `fnc_chrome` |

**2026-12-24, the BMS handheld big is a screen you can click (user test: with only a BMS Handheld the tablet key "opens a big tablet that I can't see anything, I can't click on", "the mouse is still connected to my view"; "what you redesign for the ATAK can also be used for the BMS handheld").** The ATAK's full screen, opened wearing the handheld's frame: a dialog, so the mouse is the screen's and the view stops turning. `hemtt check` clean, no hints. Source only, after build 0.1.0.69. Not run in game.

| What | Where |
|---|---|
| Tablet key or ACE TABLET with one landscape handheld up (BMS Handheld, BMS Flight Handheld, BMS RDC) and no BMS Tablet: the full screen in that walking view's frame, big and centred, map live at the handheld's zoom. ESC closes an open pane first, then the screen; the tablet key closes it | `devices` `fnc_fullScreen`; `atak` `fnc_bmsOpen`, `GVAR(bms)` |
| Side panels (BMS Panel, two panels, flight panels) keep the old enlarge, ESC to shrink: a portrait host is its own step | `devices` `fnc_fullScreen`, `fnc_overlayLayout` |
| Over the map only CENTRE ON ME and the zoom pill (no compass, icon row, MENU, battery, radio chips); the readout bottom right; the radial on the map; marks in the battle management colours; no ATAK heading line | `atak` `fnc_chrome`, `fnc_heading`, `fnc_mapPrepare`, `fnc_screenTick`, `MARK_FILLS_SCREEN` |
| Keys, keyboard or the frame's printed keys by mouse (2 s hover: F1: TAC//MSG ...): F1-F4 the handheld's app keys (SETTINGS > KEYS) in one pane, again to close - MSG is the shared CHAT titled MSG, C2 the squad view, TIMER, a map tool its pane, any other app the shell's in LIST layout; UP / DOWN zoom; LEFT / RIGHT yes / no to a question, else the app before / after: map, MSG, MARKS, DRAW, ROUTES, LAYERS, MAP TOOLS, C2, TIMER, REPORTS; with MSG open the arrows are MSG's; F5-F8 do nothing | `atak` `fnc_bmsKey`, `fnc_fkey`, `fnc_onLoad`, `fnc_panel`, `BMS_*` |
| The pane runs from the top (no icon row) | `atak` `fnc_paneRect` |
| The handheld's battery runs while its full screen is up; the ATAK's does not | `power` `fnc_inUse` |

Not checked in game: the hover help shows the key's app as it was when the screen opened; REPORTS with no messaging addon says NOT IN THIS MISSION and LEFT / RIGHT go on from the map.

**2026-12-24, test notes from build 0.1.0.67 (user, dictated while testing).** `hemtt check` clean. Untested in game.

| What | Where |
|---|---|
| Squad list off and squad labels number only by default (names "really hard to see") | `devices` `squadList`; `bft` `memberLabel` |
| ATAK counts as a device for the BFT link (NO LINK on the ATAK) | `bft` `DEVICE_ITEMS` |
| ATAK radio chip: one chip, the net you are on, not pressable; chip and readout hidden under a pane or app | `devices` `fnc_tabletNets` (3rd arg), `atak` `fnc_chrome`, `fnc_chromeTick` |
| Open Tablet opens the BMS tablet whenever one is carried; an enlarged walking device shrinks first on the same key; enlarged is 0.6 of the screen height | `devices` `fnc_fullScreen`, `OVERLAY_FULL_FILL` |
| Flight items wear their flight frames on foot | `devices` `fnc_overlayDevices` |
| Live tiles: three lines one text line apart, one text size; eight a page across the top, six at most down the side | `tacpad_apps` `fnc_panelTiles`, `TILE_SLOTS_DEVICE`, `TILE_SLOTS_SIDE` |
| Top bar: ADMIN, SQUAD, MY STATUS run right from the LINK pill (ADMIN was over LINK) | `devices` `fnc_tabletBar` |
| Walking-view key labels as wide as their words | `devices` `fnc_hintDraw` |
| Item names: no prefix; BMS Handheld, BMS Panel (2, (2)), BMS Flight Handheld / Panel / Panels (2), BMS RDC, BMS Tablet, BMS Watch, ATAK S20 / S23 / Tablet, TW-950, Charging Pack | `devices`, `atak`, `wrist`, `power`, `radio_tfar` CfgWeapons / CfgMagazines |
| Radial by situation: on foot no CAMERA HERE; vehicle crew no MEDEVAC, MEDIC, SQUAD, TEMPLATE, CONTROL, ADD MEASURE HERE, CAMERA HERE (keeps FIRE MISSION HERE); aircrew no DROP HERE, measures, fires, MEDEVAC, MEDIC, TEMPLATE, RANGE CARD, SQUAD; passengers and cargo-seat gunners count as on foot; other mods' actions show in all | `tacpad` `fnc_radialSeat`, `RADIAL_SEAT_HIDE`, `fnc_radialItems` |
| ALL IN? to every passenger: any vehicle with more than 3 passenger seats (cargo + fire-from seats); crew ask from the radial or a support request's crew questions; on every passenger's F7 / F8; first answer settles it for all; crew get a popup (ALL IN green, ABORT red) timed by the notification Duration setting | `tacpad` `fnc_allInRadial`, `fnc_allInAsk`, `fnc_srvAllIn`, `fnc_allInShow`, `fnc_allInSeats`, `ALL_IN_*`, `fnc_askKey`, `fnc_radialSeat` (unit arg) |
| ATAK with TFAR / ACRE: one chip, the first radio's channel (was the whole channel row); ATAK F7 / F8 answer a two-answer question; radial help line sits under the box, not on the ring | `devices` `fnc_tabletNets`; `atak` `fnc_fkey`, `FKEY_ASK_YES` / `NO`; `tacpad` `fnc_helpShow` (3rd arg), `fnc_radialHover` |
| ATAK radios: TFAR / ACRE only, two chips stacked bottom centre (SR over LR, radio 1 over radio 2; the second only with a second radio; none without TFAR / ACRE); F1 / F2 step radio 1's channel, F3 / F4 radio 2's (walking and full screen); up / down always zoom; app keys 5-8 unchanged; the tablet's printed keys now read F1-F4 and do the same, with 2 s hover help | `atak` `fnc_radioStep`, `fnc_fkey`, `fnc_chrome`, `fnc_onLoad`, `TABLET_KEYS`, `TABLET_KEY_HELP`, `NET_CHIP_ROWS`; `devices` `fnc_tabletNets` (3rd arg), `TABLET_NET_STACK`; `art/devices/frames/atak_kag_tablet.png` |
| JUMP app (new addon `app_jump`): crew and group leaders in back get JUMP? YES / NO once airborne (50 m); YES opens JUMP (light OFF until pressed); RED 60 / RED 30 warn everyone aboard, GREEN sends GO, as popups; one light per aircraft (server), any aircraft; no light in the aircraft (user: "for now, it will just be a screen notification"); server switch in 2 Apps | `app_jump` `fnc_watch`, `fnc_app`, `fnc_srvLight` |
| ACE self actions: TABLET opens your own tablet in a vehicle or aircraft too; VEHICLE SYSTEM (land vehicles, boats) and AIRCRAFT SYSTEM (aircraft) open the built-in one (was "Vehicle tablet") | `devices` `XEH_postInit`, `ACTION_*` |
| Vehicle tablet: the user's tan frame (art/vehicle_tablet_tan) on every land vehicle and boat, replacing the olive one; night copy keys lit green; printed F1-F8 and arrows are mouse buttons; power printed, no job | `tools/gen_devices.py`, `art/devices/frames/vehicle_frame_tan.png`, `frames_layout.json`, `devices/frames.hpp`, `devices/data/vehicle.paa`, `vehicle_night.paa` |
| Test 2026-12-24 (new build): squad labels on the map (tracks, roll-ups) outlined with no box behind; map labels never under 0.035 text height, whatever the tablet's fill | `bft` `fnc_drawTracks`, `fnc_drawMembers`, `fnc_drawLabel`, `LABEL_SIZE_MIN` |
| Test 2026-12-24 (new build): VEHICLE SYSTEM from the front seat too - a firing-from-vehicle seat counts as crew when it is the vehicle's commander or its turret sets primaryObserver / isCopilot | `devices` `fnc_crewSeat`, `CREW_FRONT_SEAT_FLAGS` |
| Test 2026-12-24 (new build): the tablets' key-label strip narrower (84 design units, was 111; 52 with Key labels = icons only) | `devices` `MAP_FIRST_STRIP_U`, `MAP_FIRST_STRIP_ICON_U`, `fnc_tabletRows` |
| Test 2026-12-24 (new build): RANGE CARD off the radial on every device (app_rangecard registers no radial item; its point mark gone) | `app_rangecard` |
| Test 2026-12-24 (new build): large tablets (BMS, vehicle, flight) - no on-screen + / - (`fnc_mfZoom` removed); the frame's UP / DOWN always zoom the map, app open or not (the flight tablet's vehicle status is always open, so they only scrolled); their labels and tips say ZOOM IN / ZOOM OUT | `devices` `fnc_mfKey`, `fnc_softKey`, `fnc_hintWords`, `fnc_mfBuild`, `fnc_tabletTick` |
| Test 2026-12-24 (new build): BMS Tablet key labels level with their keys - the labels' strip starts under the top bar, the notification line and live tiles stop at it (started under the tiles it pinned F1's label onto F2) | `devices` `fnc_tabletRows` |
| Test 2026-12-24 (new build): live tiles side column a third narrower (200 design units), tiles as tall as before | `devices`, `tacpad_apps` `script_component.hpp` |
| Test 2026-12-24 (new build): SETTINGS > LIVE TILES listed on the tablet (it was kept for the game-map panels only) | `tacpad_apps` `script_component.hpp` |
| Test 2026-12-24 (new build): ACE self > BMS Tablet (was Tablet) opens your own BMS Tablet in an aircraft too; the tablet key and AIRCRAFT SYSTEM give the aircraft's system. ACE self > Switch to ATAK / battle management removed (keybind stays) | `devices` `fnc_open`, `script_component.hpp`; `atak` `XEH_postInit` |
| Test 2026-12-24 (new build): ACE self > BMS Tablet only with your own tablet carried (it opened the ATAK or a handheld under the tablet's name, beside Open ATAK). ACE self now: BMS Tablet (tablet carried), VEHICLE / AIRCRAFT SYSTEM (crew seat), Open ATAK (ATAK carried), Connect charging pack (when it can charge) | `devices` `XEH_postInit` |
| Test 2026-12-24 (new build): the BMS handheld's big screen shows its battery top right (icon + %, amber low, red flat), as the ATAK does; the tablet bar has BATT first on the right | `atak` `fnc_chrome`; `devices` `fnc_tabletBar` |
| Test 2026-12-24 (new build): no black dot on the ATAK - the front-camera dot drawn at the screen's left edge removed | `atak` `fnc_chrome`, `script_component.hpp` |
| Test 2026-12-24 (new build): the vehicle tablet by cTab's lists and seats (user: "look in the cTab repo"). VEHICLE SYSTEM in MRAPs, wheeled APCs, tanks, the two big trucks; AIRCRAFT SYSTEM in helicopters and planes. Ground: driver, gunner, commander, the front seat (commander/observer/co-pilot turret, or a passenger seat the vehicle marks co-driver, or any passenger seat in a vehicle with one compartment and under 5 seats). Air: pilot and co-pilot only. cTab is GPL-2: the list is data, the rules written new | `devices` `fnc_crewSeat`, `fnc_fullScreen`, `XEH_postInit`, `VEHICLE_SYSTEM_GROUND`/`_AIR` |
| 2026-12-24 (user: "add a section to config files so people can say what seats a vehicle class gets"): `CfgTacbftVehicles`, the mod's in `devices` `CfgTacbftVehicles.hpp` (cTab's list), the mission's in `tac\bft\vehicles.hpp`; class -> `seats[]` of driver, gunner, commander, copilot, turret, front, ffv, cargo; closest class wins, the mission's first at each class; `{}` removes. No boats (user: "for now, no boats") | `devices` `fnc_vehicleSystemSeats`, `fnc_crewSeat`; `mission/tac/bft/vehicles.hpp`; MISSION_FILE.md |
| 2026-12-24 (user: art/boat_tablet, "device for boats and subs"): the BOAT frame, the user's grey maritime frame and his night art (`tools/gen_devices.py` row `boat`, `art/devices/frames/boat_frame.png`); the vehicle tablet in any Ship wears it (`fnc_frameClass`); ACE self > Boat System; the mod's list adds `Ship` (driver, gunner, commander, turret). That subs (SDV) are a Ship to the engine is not checked | `devices` `fnc_frameClass`, `BOAT_FRAME`, `CfgTacbftVehicles.hpp`, `XEH_postInit`, `frames.hpp` |
| Test 2026-12-24: squad numbers and friendly icons in real time while the link is live and GPS is up (were where they last reported, every tick); stale or no GPS they stay at the last report | `bft` `fnc_drawMembers`, `fnc_drawTracks`, `KINDS_LIVE` |
| Test 2026-12-24: ACE self > BMS Handheld back, while a handheld or panel is carried: its big screen, or back | `devices` `fnc_handheldFull` (split from `fnc_fullScreen`), `XEH_postInit`, `ACTION_HANDHELD` |
| Test 2026-12-24: error in fnc_vehicleLines.sqf line 227 - the new seat lookup had been written over `fnc_vehicleSeats` (VEHICLE STATUS's and ON BOARD's crew list); restored, the lookup is `fnc_vehicleSystemSeats` | `devices` |
| Test 2026-12-24: STATE app removed (user: "The state app is useless. When I have the vehicle app"); joker and bingo stay in SETTINGS > FLIGHT, the automatic calls in `flight` | `app_state` deleted; `devices` `MF_FLIGHT_APPS`, `KEY_ICON_IDS`, `fnc_tips`; `flight` `shared.inc.hpp` |
| Test 2026-12-24: the ATAK walking view did not come up with the BMS Tablet carried - the tablet counted as a battle management walking device; now only a handheld or panel does | `atak` `fnc_bmsCarried` |
| Test 2026-12-24: ATAK MENU - CALL FOR FIRE and MEDEVAC tiles removed (user: "That was never asked for ... Those are supposed to be on the radial menu"); the radial's MSG ABOUT has them | `atak` `APPS`, `fnc_appRun` |
| Test 2026-12-24 (user: "all vehicles"): the vehicle tablet in every vehicle - the mod's CfgTacbftVehicles is LandVehicle, Helicopter, Plane, Ship; cTab's class list dropped, its seat rules kept | `devices` `CfgTacbftVehicles.hpp`; `mission/tac/bft/vehicles.hpp`; MISSION_FILE.md |
| Test 2026-12-24: squad members' numbers beside their icon, not over it (user: "they just need to be next to the player icon, not on top of it") | `bft` `fnc_drawMembers` |
| Test 2026-12-24: MSG takes the whole screen on the tablets, read or written (user: "Messaging app needs to take up the whole screen") | `devices` `fnc_mfPaneRect`; `MF_PANE_MSG_U` removed |
| Test 2026-12-24: key-strip icons no wider than their cell (user: "Icons are cut up") | `devices` `fnc_hintDraw` |
| Test 2026-12-24: radio key labels (modifier held) show the channel name only, not "PRC 152 ..." on every key | `devices` `fnc_keyNets` |
| Test 2026-12-24: key-strip icons drawn whole (the box runs to the cell bottom; a line stands taller than its image), every tablet incl. boat | `devices` `fnc_hintDraw` |
| Test 2026-12-24: LAYER drop-down wide enough for its words on every device (`LAYER_DROP_SLACK`) | `draw` `fnc_layerDrop` |
| Test 2026-12-24: VEHICLE STATUS opens WIDE, not SIDE (user: "It needs to be wider") | `tacpad` `PANE_SIDE_APPS` |
| Test 2026-12-24: battery icon by charge: full, 75, 50, 25, empty; walking BATT cell, ATAK, BMS handheld big screen | `devices` `fnc_battIcon`, `BATT_LEVELS`; `tools/gen_status_icons.py` |
| Test 2026-12-24: runway drawn as a coloured box, lightly filled, its number at each end | `bft` `fnc_drawRunway`, `RUNWAY_RGBA` |
| Test 2026-12-24: MSG template field words (REQ, ranges, AUTO, MARKER) given room so they never wrap | `tacpad` `fnc_composeCard`, `CARD_META_SLACK` |
| Test 2026-12-24: the number key, lower left of every map, walking views included ("2  NAME" in team colour) while names are off the map; ATAK starts it right of its buttons | `bft` `fnc_drawMemberKey`, `fnc_drawMembers`; `atak` `fnc_chrome` |
| Test 2026-12-24: front seat = a passenger in the driver's row, by where he sits (eyePos against the driver or the driver's get-in point); COS_M1301_base_F: driver and front only | `devices` `fnc_crewSeat`, `CREW_FRONT_ROW_M`, `CfgTacbftVehicles.hpp` |
| Test 2026-12-24: the number key is a screen panel over the map (one text size at every zoom, as big as its names), placed by the host's map rect, above the tablet's cursor line | `bft` `fnc_drawMemberKey`; `devices` `fnc_onLoad`, `fnc_overlayPlace`; `atak` `fnc_onLoad`, `fnc_walkTick` |
| Test 2026-12-24: no radio modifier counted as held when the tablet opens (ACE self menu's Ctrl) | `devices` `fnc_onLoad` |
| Test 2026-12-24: key labels centred on their real height and shrunk whole when taller than the key; MORE reads 1/3 | `devices` `fnc_hintDraw`, `MF_HINT_PAGE` |
| Test 2026-12-24: VEHICLE tile: FUEL badge, the fuel as the big number | `devices` `fnc_vehicleTile` |
| Test 2026-12-24: SETTINGS > LAYERS removed (the LAYERS app stays) | `devices` `fnc_settingsRows`, `XEH_preInit`; `tacpad_apps` `SETTINGS_SECTIONS` |
| Test 2026-12-24: SETTINGS > VEHICLE (fuel low / critical, player settings) on the vehicle tablet in a ground vehicle or boat; FLIGHT hidden there | `devices` `initSettings`, `fnc_settingsRows`; `flight` `XEH_preInit` |
| Test 2026-12-24: runway colour a player setting (Runway colour, purple) | `bft` `colourRunway` |
| Test 2026-12-24: message preview column wider (`CARD_FORM_SHARE` 0.55) | `tacpad` |
| Test 2026-12-24: no boat system in a boat without a console: Rubber_duck_base_F, Scooter_Transport_01_base_F, Quadbike_01_base_F, Kart_01_Base_F get no seats (class names not checked in game) | `devices` `CfgTacbftVehicles.hpp` |
| Test 2026-12-24 (screenshots): key icons drawn as pictures centred on their keys, words stacked under; the cell shrinks whole when too tall | `devices` `fnc_hintDraw`, `fnc_hintPlace` |
| Test 2026-12-24 (screenshots): name key a font height a line at least, with air under the last | `bft` `fnc_drawMemberKey` |
| Test 2026-12-24 (screenshots): ATAK DROP MARK direction and distance buttons in even rows, at most 4 a row | `draw` `fnc_quickList`, `QUICK_PICKS_ROW_MAX` |
| Test 2026-12-24 (screenshots): ATAK DRAW tabs 3 across over the icons (no off-screen PLACE row), word buttons never slivers (ICON SIZE S M L) | `draw` `fnc_barList`, `BAR_LIST_TAB_COLS`, `BAR_FLOW_*` |
| Test 2026-12-24 (screenshots): tablet DRAW rows never shorter than their words; the DRAW flyout scrolls | `draw` `fnc_bar`, `BAR_*_MIN_K`; `devices` `fnc_mfFlyout`, `XEH_postInit` |
| Test 2026-12-24: a press on the BFT tile shows the map (closes the open app), not SETTINGS > BFT | `tacpad_apps` `fnc_tileOpen`, `BFT_TILE_APP` |
| Test 2026-12-24: ATAK DROP MARK note CHANGE THESE IN SETTINGS > MARKS wraps to the marks column, one size, not cut | `draw` `fnc_quickList` |
| Test 2026-12-24 (flight tablet screenshot): the tablet MARK card fills the map's height: rows, labels and gaps stretch (up to 1.8x) into the room under UNDO / REDO; icon grid keeps its columns | `draw` `fnc_bar`, `BAR_STRETCH_MAX/MIN` |
| Test 2026-12-24 (BMS handheld): the squad name key on the walking map at half the walking text size (phone, handheld, side panels, flight phone) | `devices` `fnc_overlayPlace`, `MEMBER_KEY_WALK_K`; `bft` `fnc_drawMemberKey` reads `memberKeySize` |
| Test 2026-12-24: tablet MARK card: no DRAW label over LINE..MARKER; no DRAW ON LAYER (tablet and ATAK) - it draws on the map's LAYER drop-down's layer; icon cells never under 2.4 text lines; too tall for the map: gaps and shares squeezed (rows held at their words) and the icons fitted again; row floors 1.2, labels 1.05 | `draw` `fnc_bar`, `fnc_barList`, `BAR_ICON_MIN_K`, `BAR_SQUEEZE_MAX` |
| Test 2026-12-24: F1-F5 showed the radio channels at opening until a key was touched: held modifiers are cleared when the boot ends | `devices` `fnc_boot` |
| Test 2026-12-24: the box of what the mouse is on shows while the mouse moves over the map (every host with the radial), not only on a press; it and the radial's box stand on the left, above the squad's names (the radial's goes top right when the ring would cover it) | `tacpad` `fnc_pointBox`, `fnc_pointBoxAt`, `fnc_radialAttach`, `fnc_radialOpen`, `POINT_BOX_S` |
| Test 2026-12-24: the squad name key shows at most 16 names, on the map's foot | `bft` `fnc_drawMemberKey`, `MEMBER_KEY_MAX_LINES` |
| Test 2026-12-24 (TW-950): the screen's face, night face and icon cut from the model's own texture (keys, LCD, TrellisWare plate, knob), not a drawing; the keypad's 12 keys wired as on the radio (right click types the number); the night face error fixed (QQPATHTOF was not defined) | `tools/gen_tw950_art.py`, `radio_tfar` `tw950/dialog.hpp`, `main` `script_macros.hpp` |
| Test 2026-12-24: the VEHICLE tile's fuel number in colour: green over FUEL LOW, yellow to FUEL CRITICAL, red at or under it; defaults now 60% and 30% (were 25% and 10%); a tile's 8th element is the value's own colour | `devices` `fnc_vehicleTile`, `initSettings`, `VEHICLE_FUEL_*_DEFAULT`, `FUEL_RGBA_*`; `tacpad_apps` `fnc_tileLive`, `TILE_RED` |
| Test 2026-12-24 (flight tablet): the radio keys (Ctrl / Ctrl + Shift + F) are checked before the app keys and always kept, so a refused channel change never opens the app under the key; a refused change writes its reason to the RPT. Why the aircraft refused is not known yet | `devices` `fnc_keyDown`, `fnc_radioChip` |
| Test 2026-12-24 (new build): ATAK MENU is a grid of tiles (icon over name), as many across as fit | `atak` `fnc_menuDraw` |
| Test 2026-12-24 (new build): MSG card preview smaller - the form 72% of the card on the tablet (was 62%), the list hosts' preview 2 lines at least (was 4) - so the template fields stop wrapping | `tacpad` `script_component.hpp`, `fnc_composeCard` |
| Test 2026-12-24 (new build): an X in the top right of every tablet map panel (LAYERS, CONTACTS, MAP TOOLS, MARKS, NAV), on the pane's group so it stays when the list scrolls | `devices` `fnc_mfFlyout` |
| Test 2026-12-24 (new build): ATAK Tablet removed - item, frame (`atakTablet`, its textures), model, printed keys/knobs, generator rows | `atak`, `devices` `frames.hpp`, `bft` `DEVICE_ITEMS`, `tools/gen_devices.py`, `tools/build_models.py` |
| Test 2026-12-24 (new build): ATAK phones - the map fills the case's opening (`hole[]`), not the larger screen, so the case is not drawn over; walking size 20% up (0.305 of the screen's height) | `atak` `fnc_onLoad`, `fnc_walkTick`, `script_component.hpp` |
| Test 2026-12-24 (new build), tablet: BMS Tablet arsenal picture landscape (`data/tablet_icon_ca.paa`, the tablet frame with a lit screen); the battery first in the tablet bar's right-hand facts so it is never squeezed out | `devices` `CfgWeapons.hpp`, `fnc_tabletBar` |
| Test 2026-12-24 (new build), ATAK + BMS handheld big screen ("The chat app now is only the channels ... The messaging app should have chat channels, a message preview and a message column like it does on every device"; "a messaging app that can't send a message"): CHAT is TAC//MSG, the tablet's reader, laid out for the 16:7 screen. Cause of "only channels": CHAT was an ATAK panel drawing its own channel list (`tacpad` `fnc_chatDraw`), not the reader; a thread's BACK and a reader with no thread sent the player back to that list (`listBack`). Now CHAT (tool row, MENU, the MSG app key, LEFT / RIGHT on the handheld) opens the reader as an app, pressed again it closes; its pane is the opening's width right of the left buttons (`PANE_MSG`, `PANE_COMPOSE`). One header line: NEW, CANCEL while writing or BACK in a picker, the channel or the card, X. Three columns, each scrolling and keeping its place: CHANNELS as wide as its longest name (subscribe box, name, unread; ALL NETS last; while writing a press is the addressee), MESSAGES as wide as its tabs and at least 16 text heights (tabs ALL / OPEN / MINE / UNREAD with counts, the filter box, threads newest first in two lines: precedence word and subject, then who opened it once fetched, report type, unread, time), and the rest: the channel's conversation (count, messages two lines each newest at the foot, a press on another man's line writes to him, REPLY ON with up to 5 quick replies into the newest thread, a message line and SEND for a new message on the channel; ALL NETS says to pick a channel), the picked thread (precedence and subject, THREAD / NET / OPENED / replies / state, NOTIFY / PIN TO MAP / ACK, the report card, the messages, the tablet's quick-reply tiles, + TEMPLATE / + GRID / + MARKER / CALL, a message line and SEND into the thread), or the composer. Short traffic sits at the foot; a thread opens at its foot. New traffic does not redraw the reader while its message line or filter box has the focus; the typed words are kept across redraws. Enter in the line sends. Under 30 text heights left for the third column (a panel stood up) one view at a time with BACK. Keys: up / down the thread before / after, left / right the channel. After SEND on a list host the reader stays open (it closed to the map before). Removed: `tacpad` `fnc_chatDraw`, `fnc_chatSend`, `chatNet`, `chatPick`, `chatBack`, the `listBack` event and its ATAK handler, the reader's list-host one-view header and its close-on-no-thread, `atak` `BMS_TITLES`, the CHAT panel case and redraw handlers. Shared with the tablet without changing it: `fnc_readerThreadRows` (the list's rows), `fnc_readerTilePress` (a tile's press), `fnc_readerThreadAct` (NOTIFY, PIN, ACK, + TEMPLATE, + GRID, + MARKER). Not on the phone: the rail's brand block and self block, the ON NET roster (the ATAK has CONTACTS), the disabled VOICE MSG tile; NAV TO and a thread's own action button are in the plan but in no reader, tablet included. Not checked in game: all of it | `tacpad` `fnc_readerPhone`, `fnc_readerChannels`, `fnc_readerThreads`, `fnc_readerThreadRows`, `fnc_readerNetList`, `fnc_readerThreadList`, `fnc_readerPick`, `fnc_readerLineSend`, `fnc_readerTilePress`, `fnc_readerThreadAct`, `fnc_phoneButton`, `fnc_phoneLine` (new), `fnc_readerDraw`, `fnc_readerList`, `fnc_readerQuick`, `fnc_readerThreadView`, `fnc_chatKey`, `fnc_chatRows`, `fnc_composeSend`, `fnc_openReader`, `XEH_postInit`, `XEH_preInit`, `XEH_PREP`, `script_component.hpp` (`PHONE_*`), `shared.inc.hpp` (`IDC_RD_COLUMNS`); `atak` `APPS`, `fnc_appRun`, `fnc_paneRect`, `fnc_panel`, `fnc_panelDraw`, `fnc_fkey`, `fnc_bmsKey`, `fnc_keyDown`, `XEH_postInit`, README |
| Test 2026-12-24 (new build), ATAK + BMS handheld big screen, DRAW / MARKS / MAP TOOLS ("half-assed that doesn't work", "it needs to be similar to the drop marker app", "Map tools, totally useless ... grey a box out", "redesign the window to fit ... what you've been doing is just taking [things] away"). Causes: MAP TOOLS started nothing - `fnc_barTool` looked only for the tablet's map, null on the ATAK; on the ATAK map (which has BFT's tap, not the tablet's `mfTap`) the tap wheel opened on a DRAW MARKER press, on RANGE LINE and NAV points and on map-tool presses (only `barBusy` was checked, which leaves MARKER out); Enter is taken by the ATAK screen's key handler, so a box's Enter may never have reached it (not checked which runs first). Fixed: `fnc_barTool` takes the list host's map; `bft` `fnc_mapClick` leaves those presses to the tools as `mfTap` does (tablet unchanged: its map exits on tapDetails); a draw box keeps its Enter on itself (`onEnter`) and the ATAK's Enter runs it, once a frame. Layouts for the 16:7 screen, two columns, every part of the tablet's pane, same state and code: DRAW (`fnc_barList`) top row tools + name, MARK/EDIT + grid; MARKER: tabs one a row beside the picked name, altitude band, the tab's icons 7 across; under them DRAW ON LAYER, NAME OR NUMBER (Enter places), PLACE CANCEL UNDO REDO; right SIDE AND COLOUR, ICON SIZE + DESTROYED (WIDTH on task tabs), UNIT SIZE, DIRECTION 3 x 3 - nothing folded (MORE gone); shapes: CONTROL, altitude, how-to (tablet's words, wrapped) or radius, WIDTH / STYLE or FILL / STYLE, layer, text, actions; right SIDE AND COLOUR. DROP MARK (`fnc_quickList`) next-step line; left the eight marks a row each, icon + side over name, then CHANGE THESE IN SETTINGS > MARKS; right LABEL box, ON LAYER, FROM ME - DIRECTION and DISTANCE boxes, compass points, 50-250 M, DROP <SIDE> <MARK>, DROP HERE with the radial's point (tiles and the FROM ME fold gone). MAP TOOLS (`fnc_toolsPanel`) left the nine tools with icons; right what to press, GO TO GRID box + button, CLEAR TOOL DRAWINGS; RANGE LINE under it with all three steps and what it shows (were cut to one step). Panes 30 / 42 / 30 text heights wide (MARKS, DRAW, MAP TOOLS), as tall as their rows; with less room the columns stack and scroll. Tablet DRAW, DROP MARK, MAP TOOLS, RANGE LINE unchanged. Not checked in game: all of it; the grey MARKS pane after a pick has no cause found by reading beyond the focus fix (`fnc_focusIn`, two rows down) | `draw` `fnc_barList`, `fnc_quickList`, `fnc_toolsPanel`, `fnc_rbPanel`, `fnc_barTool`, `fnc_barEdit`, `fnc_bar`, `fnc_quickPanel`, `script_component.hpp` (`LIST_COLUMN_*`, `LIST_EM`, `BAR_LIST_ICON_COLS`, `TOOLS_LIST_*`, `QUICK_HEAD_TEXT`; tile/fold defines removed); `bft` `fnc_mapClick`; `atak` `fnc_keyDown`, `PANE_NARROW` |
| Test 2026-12-24 (new build), ATAK + BMS handheld big screen ("The Medevac does absolutely nothing"): CALL FOR FIRE, MEDEVAC, REPORTS (and CONTACTS > MSG, the radial's MSG ABOUT, the FLASH banner's OPEN) open the composer in the pane. Cause: the reader was drawn as it opened, before the card was set; with no thread and no card a list host's reader closes itself and goes to CHAT, so the card had no reader to go into. The reader now opens undrawn for a caller that sets what it shows (`openReader` argument 0), and the composer draws it at once when it opened it. Tablet unchanged (the composer is drawn the same frame instead of after a frame of the net view) | `tacpad` `fnc_openReader`, `fnc_composeOpen`, `fnc_readerFlash`; `app_task` `fnc_openThread`; `tacpad_apps` `fnc_panelReader` |
| Test 2026-12-24 (new build), ATAK + BMS handheld big screen ("You click on the tiles and it just goes to a blank screen"; MARKS: picking a mark "just goes to a gray screen"): after a pane or an app is drawn, the screen's focus goes into it (new `fnc_focusIn`), unless a text box in it has it. A MENU tile goes with the menu and a pick goes with the pane's redraw, and the engine gives the focus to another control and draws that on top - a pane's ground over its rows, as the MSG pane on the tablet did on 2026-12-13. Which control the engine picks is not checked in game. C2 and TIMER: their draw on the ATAK was read end to end and draws (tabs and list; the timer's sections); no other cause found | `atak` `fnc_focusIn` (new), `fnc_panel`, `XEH_postInit` (appOpened) |
| Test 2026-12-24 (new build), ATAK + BMS handheld big screen ("Drop here ... way too freaking big", "way to wide poor use of space", "The Layers app has not been redesigned", "the draw is way too wide", "The contact app is not scaled right", "a drop down on screen to pick your layer ... only the layers you have selected in the filters"): MARKS, DRAW, LAYERS, CONTACTS get a narrow pane sized to their rows in text heights (14 / 15 / 15 / 16; it was 60% of the screen for all) and only as tall as what they hold. New phone layouts on list hosts, the tablet's unchanged: MARKS = what-next line, the eight marks as 2-3 tiles across (icon over short name), FROM ME folded, a label box, layer drop-down + DROP HERE in one foot row; from DROP HERE a pick picks, DROP HERE or Enter puts it on the radial's point with the label and closes MARKS; from the MARKS app a pick arms, the next map press drops it with the label (the tap wheel no longer opens on that press). DRAW = tools as icon squares, tabs as words, icons as squares, colours as small swatches, size/style one row, MORE folds unit size + direction, PLACE CANCEL UNDO REDO one row. LAYERS = folding headers with n/m on, tick rows. A layer drop-down on the map (MAP FIRST tablets right of the crosshair; ATAK/handheld right of the top button): the layers ticked on only, falls back to the first ticked; one layer for DRAW, MARKS, DROP HERE and ADD MEASURE (the bar's channel; DROP MARK's own profile channel is now its saved copy) | `atak` `fnc_paneRect`, `fnc_panel`, `fnc_panelFit` (new), `fnc_panelDraw`, `fnc_contactsDraw`, `fnc_chrome`, `XEH_postInit`; `tacpad` `fnc_listRow`, `fnc_listHead` (new), `shared.inc.hpp`; `draw` `fnc_quickList`, `fnc_quickHere`, `fnc_barList`, `fnc_layerDrop` (new), `fnc_quickPanel`, `fnc_quickDrop`, `fnc_quickClick`, `fnc_quickState`, `fnc_barReset`, `fnc_bar`, `fnc_layerPick`, `XEH_postInit`; `bft` `fnc_layersList` (new), `fnc_layersPanel`, `fnc_mapClick`; `devices` `fnc_mfLayer` (new), `fnc_mfBuild` |
| Test 2026-12-24 (new build), flight tablet: VEHICLE STATUS not squeezed (user: "the vehicle status screen is still too squished up"). It opens in the SIDE pane and drew three fixed columns (33/37/30%) in it, rows a share of the host's height - on the flight frame's short screen shorter than their words. Now a row is the text line plus 8 px (`VEHICLE_ROW_H`, never less than before, so the ground vehicle tablet's rows do not shrink); each column measured to its words (`fnc_vehicleMeasure`), side by side while they fit, the next under them when not (one column in the side pane); bars' label and value cells measured; the strip puts the type, then the speed, on their own lines when they do not fit; the page scrolls when taller than the pane, kept where it was over the 2 s redraw. Same app on the ground vehicle tablet | `devices` `fnc_appVehicle`, `fnc_vehicleColumn`, `fnc_vehicleMeasure` (new), `script_component.hpp` |
| Test 2026-12-24 (new build), STATE (every host it opens on): SEND is SEND STATE (posts the page as one line - fuel, minutes left, weapons, hurt parts - to the AIR net, else C2.reports, or into the aircraft's open tasking thread); RTB is CALL RTB / CANCEL RTB (sets the aircraft's state RTB on the AIR BOARD and posts "RTB - FUEL n%"; again sets EN ROUTE, sends nothing; dead on the ground). Each has a hover help. `tacbft_flight_fnc_buttons` takes an optional help per button | `app_state` `fnc_app`, `script_component.hpp`; `flight` `fnc_buttons` |
| Test 2026-12-24 (new build), AIRSPACE (app, tile, side / phone page): it lists the C2 air controls of your side (DRAW shapes given ROZ, NO FLY AREA, AIR CORRIDOR, HOLDING AREA, KILL BOX, IMPACT AREA ... as CONTROL) against your height; with none drawn it had nothing to list and FILTER still cycled over nothing. Now: a plain note at the top (what it is, CLEAR / red, what to press); with nothing drawn it says how to draw one and FILTER is dead too; the tile says NONE / NO AIRSPACE DRAWN instead of CLEAR; every button has a hover help. No logic bug found in the list | `app_airspace` `fnc_app`, `fnc_tile`, `fnc_pageView`, `script_component.hpp` |
| Test 2026-12-24 (new build), radial, every host (BMS Tablet, vehicle / flight tablet, handheld and panel big screens, ATAK): ADD TO NAV always on the ring right after NAV TO (it was only there with a route already set; with none it starts one), and a page of the ring never ends between them (`RADIAL_TOGETHER`); the ATAK's own hide list (`RADIAL_HIDE`, `radialHostHide`) removed, RANGE CARD is off the radial everywhere | `draw` `fnc_radialItems`; `tacpad` `fnc_radialOpen`, `fnc_radialItems`; `atak` `fnc_onLoad`, `fnc_onUnload` |
| Test 2026-12-24 (new build), radial: no wrapped text and one text size (user, vehicle tablet: "scrunched up ... The font goes from big to too big to too small") - every line of the tapped-point box and the choices at the one body size, never set smaller to fit (fit off); the box as wide as its longest line (title, rows, every action's and choice's name; at most the map less its gaps), a row one text line high, its foot kept inside the map; the old fixed 260 / 22 px box (`RADIAL_BOX_W_PX`, `RADIAL_BOX_ROW_PX`) gone; the 2 s help line sized with the engine's extra width and margins, several lines high when it is wider than its cap. Per-state hide lists `RADIAL_STATE_HIDE` ("seat/kind", empty) for the user's picks | `tacpad` `fnc_radialOpen`, `fnc_radialHover`, `fnc_radialItems`, `fnc_radialTextW` (new), `fnc_helpShow` |
| Test 2026-12-24 (new build), radial: an item may carry choices; the mouse on it (or a press) opens them in a short list just outside the ring beside its segment; a press on one runs it. MSG ABOUT's choices by seat (`RADIAL_MSG_CARDS`): on foot and in a ground crew seat CALL FOR FIRE - GRID, CAS REQUEST (9-LINE), INSERTION (HLZ); aircrew SALUTE, BATTLE DAMAGE ASSESSMENT, AIRFRAME CHECK-IN - each the card's own title, only cards the deck has, opened in the composer with the card's location line (its anchor) on the point; then MESSAGE (plain, pinned there) and OTHER CARD (the picker, the card picked takes the point). Aircrew also lose CAS on a track (`RADIAL_SEAT_HIDE`) | `tacpad` `fnc_radialSub` (new), `fnc_readerRadialItems`, `fnc_readerRadialSend` (new), `fnc_radialHover`, `script_component.hpp` |
| Test 2026-12-24 (new build): TW-950 no longer shows as a PRC-152 (user: "you have a PRC 152 icon next to it", "Opening that radio opens a 152"). Own inventory picture (`tw950/data/tw950_icon_ca.paa`, 128 px like TFAR's) and own TFAR screen (`tf_dialog` `tacbft_radio_tfar_tw950_dialog`): our drawn face with a night copy, channel and frequency on the LCD, keys CLR, ENT, CH UP/DN, VOL -/+, ALT (additional channel), SPKR, STEREO, the knob is volume; each key calls TFAR's own function, as the PRC-152 screen does. Still TFAR's PRC-152 underneath (range, channels) | `radio_tfar` `tw950/CfgWeapons.hpp`, `tw950/dialog.hpp`, `tw950/script_component.hpp`, `tools/gen_tw950_art.py` |
| Test 2026-12-24 (new build): no own black disc on the device maps either (the outline disc behind the old white dot); the ATAK radial trim taken back to RANGE CARD only (user: "make it make sense", not trim) | `bft` `fnc_drawMembers`; `atak` `RADIAL_HIDE` |
| Test 2026-12-24: ATAK walking view - the phone case is a layer over the map (`walkTop`), so the opening's round corners cover the map and you no longer see through the device; the squad names sit in that layer, inside the opening | `atak` `screen.hpp`, `fnc_walkTick`, `fnc_walkClose`, `script_component.hpp` |
| Test 2026-12-24: no grey boxes beside the vehicle tablet's left arrow keys - a key-strip cell narrower than `HINT_CELL_MIN_K` text lines is not drawn | `devices` `fnc_hintDraw`, `script_component.hpp` |
| Test 2026-12-24: SETTINGS > PLAYERS AS DOTS (CBA `tacbft_bft_memberDots`, off by default): each other squad player is a dot in his side's colour, ringed in his fire team's colour, his label beside it | `bft` `fnc_drawMembers`, `fnc_settingsRows`, `initSettings.inc.sqf`, `script_component.hpp` |
| Test 2026-12-24: a small compass beside CENTRE ON ME on every map host (tablets top left, CENTRE ON ME and the layer drop-down moved right of it; ATAK and BMS handheld at the top of the left column, CENTRE ON ME under it, a press still toggles the heading line): N/E/S/W, an arrow turned to where you face (your vehicle's heading in one), the degrees under it | `tacpad` `fnc_compass`, `fnc_compassSize`, `fnc_compassTick` (new); `devices` `fnc_mfTop`, `fnc_mfLayer`, `fnc_mfDetails`, `fnc_onLoad`; `atak` `fnc_chrome`, `fnc_chromeTick` |
| Test 2026-12-24: MARK (tablet card and ATAK DRAW): CONTROL drop-down for icons too; it shows the control the icon carries by itself until another is picked, NONE takes it off; the picked control's altitude band under it | `draw` `fnc_bar`, `fnc_barList` |
| Test 2026-12-24: new billboard TAC-BMS - Two Flight Panels: both panels as the (Left) item has them (APPS with the F keys, MAP with the arrows), what each key does, the radio keys | `signs` `CfgVehicles.hpp`, `README.md`, `data/flight_panels.paa`; `tools/gen_signs.py` |
| Test 2026-12-24: how to use the devices in the map screen's diary - TAC-BMS subject, 12 pages (Start here, Keys, The tablet, Vehicle tablets, Handheld and flight panel, Two flight panels, ATAK, Watch, Messages, Marks and drawing, Batteries, Settings), added on every unit the player is | `devices` `fnc_diary` (new), `XEH_postInit.sqf`, `XEH_PREP.hpp`, `script_component.hpp`, `README.md` |
| Test 2026-12-24: the compass is an arrow and N/E/S/W on a plain box, no circles (user: "all you needed was an arrow north, south, east, west"), opaque on every host; also on the handheld's walking view, top left of its map, at the view's text size, hidden while an app page is up | `tacpad` `fnc_compass`, `fnc_compassSize`; `devices` `fnc_overlayPlace`, `fnc_overlayFollow`, `fnc_sidePage`; `atak` `fnc_chrome` |
| Test 2026-12-24: HDG in the walking view's top bar (your heading, your vehicle's in one), and HEADING on the flight panel's plain row | `devices` `fnc_overlayProviders`, `XEH_preInit.sqf`, `script_component.hpp` |
| Test 2026-12-24: Squad names size (player CBA `tacbft_devices_squadNamesSize`, SETTINGS > SQUAD NAMES SIZE): the handheld walking view's squad names, default 125 % of before (user: "make them 25% bigger") | `devices` `initSettings.inc.sqf`, `fnc_overlayPlace`, `fnc_overlayTick`, `fnc_settingsRows`, `script_component.hpp` |
| Test 2026-12-24: no radio channel labels left on the walking view after the handheld's big screen (a Ctrl let go over it never reached the mission display); the big screen follows Shift / Ctrl / Alt and clears them as it closes | `atak` `fnc_onLoad`, `fnc_onUnload` |
| Test 2026-12-24: BMS Tablet weighs 16, was 20 | `devices` `script_component.hpp` |
| Test 2026-12-24: no squad names box while you are in any vehicle, on every device (user: "That window is for tracking players on the map. If they're in the vehicle with me, I don't need it") | `bft` `fnc_drawMemberKey` |
| Test 2026-12-24: ACRE vehicle rack radios on the chips, right after the active radio, named VEH 117F etc. (they came last and the 3-row cut dropped them) | `common` `fnc_netRadios` |
| Test 2026-12-24: two flight panels split each radio's CHANNELS, half the page under each panel (2 + 2), every radio on both; was split by radio, so one radio put all chips on one panel, too small | `devices` `fnc_pairRadioRows`, `fnc_overlayRadioRows` |
| Test 2026-12-24: two flight panels: the F-key panel opens on TAC//MSG; Shift + F3 / F4 steps through TAC//MSG only by default; flight panel keys default F1 TAC//MSG, F2 report cards, F3 / F4 none (no squad or radio page) | `devices` `fnc_pairApp`, `fnc_appOrder`, `initSettings.inc.sqf`, `script_component.hpp` |
| Test 2026-12-24: PLAYERS AS DOTS also on the track layer: another group's player is a dot (side colour, team ring), not the infantry symbol | `bft` `fnc_drawTracks`, `fnc_drawMembers`, `script_component.hpp` |
| Test 2026-12-24: flight panel top bar two lines of two (GRID, HEADING, NEW MSG, BATTERY) at the one text size, was six squeezed cells | `devices` `fnc_overlayRows`, `fnc_overlayDraw`, `script_component.hpp` |
| Test 2026-12-24: plain words: the MSG tile NO NEW (was QUIET), NO MESSAGES (was NO TRAFFIC) on the tile, the MSG page and the tablet's notices; LOG NO NEW | `tacpad_apps` `fnc_tileData`; `devices` `fnc_tabletNotify`, `script_component.hpp` |
| Test 2026-12-24: TW-950 removed from the mod (user: "just drop that TW radio. From TFAR and ACRE"): the radio, its screen, art, model and generator gone | `radio_tfar` `tw950/` (deleted), `README.md`; `devices` `data/models/tw950*` (deleted); `common` `fnc_radioShort`; `radio_acre` `README.md`; `tools/gen_tw950_art.py` (deleted), `tools/build_models.py` |
| Test 2026-12-24, two flight panels (user: "map on one side, messages and apps on the other"; "the message reader with the arrow keys being able to expand it and read down, scroll up and down. Next one should be like flight status info. Make sure it fits on the screen"): the arrow keys (F5-F8) are the F-key panel's - up / down pick or scroll, right the message in full, left back; Shift + F1 / F2 zoom the map panel, Alt + F1-F4 are the map panel's keys (zoom out, zoom in, layer, app). Flight panel keys default F1 TAC//MSG, F2 FLIGHT, F3 REPORTS; Shift + F3 / F4 step TAC//MSG and FLIGHT. FLIGHT is a new walking page made for the 3:5 panel, only while crewing an aircraft: status, speed, height, heading, engine, fuel (JOKER / BINGO colours), endurance, JOKER / BINGO, weapons and rounds, damaged parts; one label / value a line, clipped to the panel and scrolled | `devices` `fnc_sideKey`, `fnc_hintWords`, `fnc_appKeyChoices`, `fnc_overlayButton`, `fnc_diary`, `initSettings.inc.sqf`, `XEH_postInit.sqf`, `script_component.hpp` (`FLIGHT_PAGE`, `WALK_KEY_IDS`, `SIDE_KEY_ZOOM_*`, `KEY_PANEL_ARROWS`), `README.md`; `flight` `fnc_pageEntry`, `fnc_pageView` (new), `XEH_postInit.sqf`, `shared.inc.hpp`; `signs` `f_keys_dual`, `flying_devices`, `flight_panels` (`tools/gen_signs.py`) |
| Test 2026-12-24: compass replaced by a plain north arrow, no box, no letters, no degrees, a dark copy under it so it reads on any map (user: "take the degrees off the compass, just a simple arrow, no big box. Arrow always points north. And put the degrees on the top menu bar of all devices"); the heading in every top bar: walking view HDG, tablet bar HDG 005°, ATAK and BMS handheld full screen HDG left of the battery. compassTick removed. Squad names at the one text size, setting default 100% (user: "too small") | `tacpad` `fnc_compass`, `fnc_compassSize`, `fnc_compassTick` (deleted), `script_component.hpp`; `devices` `fnc_overlayPlace`, `fnc_overlayFollow`, `fnc_onLoad`, `fnc_mfTop`, `fnc_tabletBar`, `fnc_diary`, `script_component.hpp`; `atak` `fnc_chrome`, `fnc_chromeTick`, `script_component.hpp`, `README.md` |
| Test 2026-12-24: the compass needle turns to point north from where you face (user: "a compass that always points north depending on where I turn"); a new needle (`tools/gen_compass_art.py`), no outline copy; dark by day, white at night (sunOrMoon under 0.5), both player settings Compass day / night colour (user: "add a user setting"). Each needle turns itself every frame until it is deleted | `tacpad` `fnc_compass`, `fnc_compassTick` (back), `initSettings.inc.sqf`, `script_component.hpp`, `data/compass_needle_ca.paa`, `README.md`; `devices` `fnc_overlayPlace`, `fnc_mfTop`, `fnc_diary`; `atak` `fnc_chrome`, `README.md`; `tools/gen_compass_art.py`, `art/tacpad/compass_needle.png` |
| Test 2026-12-24: the diary lists every setting (user: "all settings need to be listed and described in the diary"): a Settings page per Addon Options tab, the player's first, each setting with what it does and its default, written with docs/SETTINGS.md by tools/gen_settings_doc.py; key settings' defaults by app name (were index numbers). Diary pages updated for the compass, the heading in the top bars, squad names size, FLIGHT and the two-panel keys. Map panel key 3 / 4 descriptions say Alt + F3 / F4. DESIGN_FLIGHT_APPS: STATE gone, FLIGHT in its place | `devices` `fnc_diary`, `diary_settings.inc.sqf` (generated), `initSettings.inc.sqf`, `README.md`; `tools/gen_settings_doc.py`; `docs/SETTINGS.md`; `docs/new/DESIGN_FLIGHT_APPS.md` |
| Test 2026-12-24: server setting TAC-BMS diary (`tacbft_devices_diary`, on, restart) turns the TAC-BMS diary pages on or off (user: "add a CBA setting to enable disabled diary entry") | `devices` `initSettings.inc.sqf`, `XEH_postInit.sqf`, `fnc_diary`, `README.md`; `docs/SETTINGS.md` |
| Test 2026-12-24: PLAYERS AS DOTS removed (user: "undo the whole dot thing. Let's just leave it as the default player icons"): the setting, its SETTINGS switch, the dots on the member and track layers | `bft` `fnc_drawMembers`, `fnc_drawTracks`, `fnc_settingsRows`, `initSettings.inc.sqf`, `script_component.hpp`, `README.md`; `devices` `fnc_diary` |
| Test 2026-12-24: fuel: the WORD FUEL is coloured, the number plain (user: "I did not want the 100% be colored. I want the word fuel to be colored"; under 30 red, 30-60 yellow, over 60 green, the Fuel low / critical settings): the VEHICLE tile's FUEL badge word (8th tile element is now the qualifier's colour), VEHICLE STATUS's bar (TANK renamed FUEL, the word coloured, the number ink), FLIGHT's FUEL label (JOKER / BINGO colours) | `tacpad_apps` `fnc_tileLive`; `devices` `fnc_vehicleTile`, `fnc_vehicleLines`, `fnc_vehicleColumn`, `fnc_sideDraw`; `flight` `fnc_viewLines`, `fnc_pageView` |
| Test 2026-12-24: ACRE PRC-343 chips in channel order (user: "my chip 1 should be channel 1, chip 2 should be channel 2"): the mod's default was PLT 16, SQD 1 1, SQD 2 4, SQD 3 7, MEDIC 13, LOG 14 (a block of three a squad, made up, not a plan); now PLT 1, SQD 1 2, SQD 2 3, SQD 3 4, MEDIC 5, LOG 6 in Default and every presave (the 343's frequencies are fixed, so a channel is a net and every set-up shares the table; ACRE: a carried 343's channel data cannot be changed). TFAR and the PRC-152 / 148 / 117 were already in order (their number is a frequency) | `common` `CfgTacbftRadio.hpp`, `README.md`; `radio_acre` `README.md`; `mission/tac/bft/radio.hpp` |
| Test 2026-12-24: the mod's radio presaves checked (user: "double check the rest of the default plans"): every frequency in band and every line within its radio's channels (TFAR SR 30-512 MHz, 8; LR 30-87 MHz, 9; ACRE 152 / 148 / 117 30-512 MHz). Fixed: the squad presaves had their own company, fires, medic and log nets (COY 51-53, FIRES 61-63, MEDIC 114 / 124 / 134, LOG 115 / 125 / 135), so a squad presave could not reach them on the default; now COY 50, FIRES 60, MEDIC 104, LOG 105 everywhere, a presave changing only its squad's own nets and the chip order | `common` `CfgTacbftRadio.hpp` |
| Test 2026-12-24: eight nets a radio in the default and every presave (user: "at least eight chips"): 343 PLT, SQD 1-3, WPNS, MEDIC, LOG, VEH on channels 1-8; long range BN 40, COY 50, ARMOR 55, FIRES 60, JTAC 65, AIR 70, MEDEVAC 80, GUARD 85; TFAR SR adds WPNS 141, VEH 106 | `common` `CfgTacbftRadio.hpp` |
| Test 2026-12-24: ACRE rack radios of the seat show before they are used (user: "The lower rack does have a 117 in it, but the devices are not picking up that radio"): ACRE lists a rack radio as the player's only once used; netRadios adds the seat's accessible mounted radios (acre_api_fnc_getVehicleRacks, getMountedRackRadio, acre_sys_rack_fnc_isRackAccessible), and a chip press uses it first (acre_sys_rack_fnc_startUsingMountedRadio). Not checked in game | `common` `fnc_netRadios`, `fnc_radioSetChannel` |
| Test 2026-12-24: LINK red with only the BMS tablet carried (user: "Why do I have no link?"): the tablet item was not in DEVICE_ITEMS, so it counted as no device; added. No jamming | `bft` `script_component.hpp` |
| Test 2026-12-24: vehicle tablet grey boxes: the left-edge keys (the frame's printed arrows) had in-screen labels on a strip tablet; none now | `devices` `fnc_hintPlace`, `fnc_hintDraw` |
| Test 2026-12-24: VEHICLE STATUS no longer opens by itself (user: "somebody has to click on the vehicle"); the VEHICLE tile or its key opens it | `devices` `fnc_onLoad` |
| Test 2026-12-24: squad names at most 35 % of the map's height, the rest as "+N" (user, ATAK: "taking up the entire screen") | `bft` `fnc_drawMemberKey` |
| Test 2026-12-24: S20 frame, the two right corners (user: "You have not fixed the two right corners"): the tan lip past the bumper cut back to its rounded edge; the bottom right (a step and a smeared strip under the clip) redrawn as the top right mirrored | `art/devices/frames/atak_s20.png`, `tools/gen_devices.py` output |
| Test 2026-12-24: no net names unless the mission's radio card gives them (user: "those channels are their frequency until a name is assigned ... Acre does have names ... if it's a 343, it should just be bank ... and then the channel"): the mod's Default is numbers only (TFAR SR 100-107, LR 50-57, ACRE 152 / 117 50-57, 343 channels 1-8) and the mod's presaves are gone; an unnamed chip is the 343's B bank CH channel, another ACRE radio's preset label else frequency, TFAR's channel frequency (TFAR_fnc_getChannelFrequency). Supersedes the named eight-net rows above | `common` `CfgTacbftRadio.hpp`, `README.md`; `devices` `fnc_netChannels`; `radio_acre`, `radio_tfar` `README.md` |
| Test 2026-12-24: the side panels' label / value rows one line tall (user: "I want to get a whole 9-line medevac request on one page"): SIDE_ROW_PAIR rows lineH plus SIDE_PAIR_PAD_K of the row air | `devices` `fnc_sideDraw` |
| Test 2026-12-24: the held ATAK's squad names at the Squad names size setting, as on the handheld, and within the map share cap (user: "the names taking up way too much of the screen") | `atak` `fnc_walkTick` |
| Test 2026-12-24: the held ATAK's names at WALK_NAMES_K 0.6 of the one text size (user, S23: "the names are still huge") | `atak` `fnc_walkTick` |
| Test 2026-12-24: the held ATAK's chrome (compass, top row with heading and battery, readout) drawn on the layer over the map, as the names are (user: "no compass on the S22 or 23 ... some kind of menu bar up top"): on the map's own layer the map covered it | `atak` `fnc_walkTick` |
| Test 2026-12-24: map drag and wheel zoom with FOLLOW on (user, ATAK: "I can't move the map ... Scroll wheel should also zoom"): FOLLOW re-centred every frame, undoing a drag a few pixels at a time and the wheel's zoom; now it re-centres only when you moved FOLLOW_MOVE_M, and a left drag past MAP_DRAG_BREAK_PX lets go (new tacbft_tacpad_fnc_mapDragBreak). ATAK and tablet | `atak` `fnc_follow`, `fnc_mapPrepare`; `devices` `fnc_mfFollow`, `fnc_mfFollowSet`, `fnc_onLoad`; `tacpad` `fnc_mapDragBreak` |
| Test 2026-12-24: two flight panels: chips 1-2 on the left panel, 3-4 on the right (user: "the left side device should always be channel 1, channel 2, right side device 3, 4"); the GRID / HEADING status line at the top of the map panel, not the app panel; no big screen for flight panels (user: "This full screen of the side devices is not needed") | `devices` `fnc_overlayRadioRows`, `fnc_overlayTick`, `fnc_overlayDraw`, `fnc_overlayRows`, `fnc_handheldFull` |
| Test 2026-12-24, flight panels: the infantry side items BMS Panel, BMS Panel 2 and BMS Panels (2) removed with their frames (`side`, `side2`), art and settings (`side2Edge`, `walkDual`, `flyDual`, `keysEdge`); the flight panels are the only 3:5 devices | `devices` `CfgWeapons.hpp`, `config.cpp`, `frames.hpp`, `script_component.hpp`, `initSettings.inc.sqf`, `fnc_settingsRows`, `fnc_overlayEdge`, `fnc_overlaySetEdge`, `data/side*.paa` (deleted); `bft` `script_component.hpp`; `tools/gen_devices.py` |
| Test 2026-12-24, flight panels: BMS Flight Panels (2) is two items, BMS Flight Panels (Left) and (Right); the item puts the F-key panel on its side (`FLY_DUAL_KEYS_EDGE`), the other panel arrows only. Both reuse `side2_icon_ca.paa` | `devices` `CfgWeapons.hpp`, `config.cpp`, `script_component.hpp`, `fnc_overlayDevices`, `fnc_overlayKeysEdge`; `bft` `script_component.hpp` |
| Test 2026-12-24, two flight panels: the F-key panel always shows an app (first of its F1-F4 apps, else the first app of the Shift + F3 / F4 order), the other always the map; AROUND YOU / ON AIR / QUIET removed (`fnc_sideAround` deleted) | `devices` `fnc_pairApp` (new), `fnc_overlayTick`, `fnc_sidePage`, `fnc_overlayDraw` |
| Test 2026-12-24, two flight panels: F1-F4 open the F-key panel's apps (Flight panel key 1-4 opens, F1 TAC//MSG); Shift + F3 / F4 the app before / after | `devices` `fnc_sideKey`, `fnc_appOrder`, `script_component.hpp` (`SIDE_KEY_APP_PREV`, `_NEXT`) |
| Test 2026-12-24, two flight panels: Alt + F1-F4 the F-key panel's up, down, back, deeper; own keybinds Flight panels: app up / down / back / deeper (numpad layout: Alt + numpad 1-4) | `devices` `XEH_postInit.sqf`, `script_component.hpp` (`KEY_PANEL_ARROWS`, `KEY_LAYOUT_TABLE`), `fnc_sideKey`, `fnc_hintWords` |
| Test 2026-12-24, two flight panels: the map panel's keys (Device up / down / left / right, F5-F8): zoom out, zoom in, a layer on / off (new CBA Map panel key 3 turns, height shading by default), an app on the F-key panel (new CBA Map panel key 4 opens, none by default); SETTINGS > KEYS rows for both | `devices` `fnc_sideKey`, `fnc_mapLayerToggle` (new), `initSettings.inc.sqf`, `fnc_settingsRows`, `fnc_hintWords`, `script_component.hpp` (`MAP_KEY_LAYERS`) |
| Test 2026-12-24, two flight panels: radio rows split, first half (rounded up) under the F-key panel, the rest under the map (was 2 + 2, so the map panel never had one) | `devices` `fnc_pairRadioRows` (new), `fnc_overlayRows`, `fnc_overlayDraw` |
| Test 2026-12-24, flight panels: the map panel has no status row; the follow corrects the map's own miss so the aircraft sits in the middle; no squad name key on the flight panels' maps | `devices` `fnc_overlayFollow`, `fnc_overlayRows`, `fnc_overlayDraw`, `fnc_overlayPlace`; `bft` `fnc_drawMemberKey` |
| Test 2026-12-24, flight panels: status row in plain words (GRID, NEW MSG, BATTERY), no icons, empty cells left out | `devices` `fnc_overlayDraw`, `script_component.hpp` (`PANEL_STATUS_WORDS`) |
| Test 2026-12-24: radio chips name a TAC-BFT radio by its model (TW950), not TACBFT | `common` `fnc_radioShort` |
| Test 2026-12-24: billboards F keys: two flight panels and Flying devices show the new keys; Phone and flight panel renamed | `signs` `CfgVehicles.hpp`, `README.md`, `data/*.paa`; `tools/gen_signs.py` |
| Test 2026-12-24: tablet strip arrows carry the key that presses them, as bound (user: "dynamic text under the arrows to say what key they are"); the cell-too-small hide removed | `devices` `fnc_hintDraw` |
| Test 2026-12-24, side panels: THREAD head, the pick in full and section names get the pair rows' small padding (user: "the thread line ... a little bit narrower, and the space between replies and newest") | `devices` `fnc_sideDraw` |
| Test 2026-12-24, two flight panels: a message read in full puts its thread's quick replies on F1-F4, listed under it (QUICK REPLIES); BACK or another app gives the keys back to the apps | `devices` `fnc_sideReplies`, `fnc_sideKey`, `fnc_sidePage`, `fnc_overlayPageSet` |
| Test 2026-12-24: flight panel key 3 defaults to RADIO (F1 MSG, F2 FLIGHT, F4 none) | `devices` `initSettings.inc.sqf` |
| Test 2026-12-24: a ticked one-letter code reads as its words (9-line line 6: Possible enemy troops - approach with caution, not P; fire mission A-D; CAS control 1-3); words (GREEN, LAND, RTB) stay; fire card DC is DANGER CLOSE | `messaging` `fnc_fieldText`, `fnc_builtinFires`, `tacpad` `fnc_readerKvRows` |
| Test 2026-12-24, side panels: no NEWEST heading over a message's lines | `devices` `fnc_msgList` |
| Test 2026-12-24, phone and side panel chips: one text size; a long name is cut short, never shrunk | `devices` `fnc_overlayRadioRows` |
| Test 2026-12-24, every device's chips: the ear is its letter (L / R / B) in a square at the chip's end, at the text size (borders tried, dropped: user "just put an icon there that is just the letter"); two flight panels: the map panel's chips take the page marker's unused room | `devices` `fnc_overlayRadioRows`, `fnc_overlayDraw`, `fnc_tabletNets` |
| Test 2026-12-24, ATAK S20 / S23: the compass where it was; a grey bar right of it across the top; CENTRE ON ME and the layer drop-down centred on the bar's middle; names and POINT box at the left edge; bar words lifted toward white on a night scheme. BMS handheld full screen: no grey bar - the walking view's status bar (its cells, icon and value) across the top, compass, CENTRE ON ME and layer under it | `atak` `fnc_chrome`, `fnc_chromeTick` |
| Test 2026-12-24, every handheld full screen (ATAK S20 / S23, BMS handheld): + / - zoom buttons off by default, setting ATAK > Map > Zoom buttons turns them on; the wheel zooms (user: "I don't need the minus and plus sign"; "make it a setting ... off by default"); a drag with either mouse button lets go of follow | `atak` `fnc_chrome`, `tacpad` `fnc_mapDragBreak` |
| Test 2026-12-24: held ATAK squad names 0.52 of the text size (0.6 too big on the S20, 0.45 too small on the S23) | `atak` `script_component.hpp` |
| Test 2026-12-24: vehicle tablet's printed arrows carry their bound key beside them, bare text, no box | `devices` `fnc_hintPlace`, `fnc_hintDraw` |
| Test 2026-12-24: the unit preset no longer copies the phone's keys onto the flight panels (SQUAD on F2); they get SIDE_KEY_DEFAULTS (MSG, FLIGHT, RADIO, none), and once a profile those are put back | `devices` `fnc_presetApply`, `XEH_postInit`, `initSettings.inc.sqf` |
| Test 2026-12-24, ACRE: the RADIO page lists every radio with the vehicle's racks, by name and channel (the chips' list) | `common` `fnc_netState` |
| Test 2026-12-24: a thread's quick replies on the keys include the player's own phrases (WAIT ONE, SMOKE OUT ...), sent as words; the diary says what quick replies are | `tacpad` `fnc_askKey`, `script_component.hpp`, `devices` `fnc_diary` |
| Test 2026-12-24: every printed arrow (UP / DOWN / LEFT / RIGHT) on every device shows its bound key on one line, never wrapped: under its word where the keys leave room, else after it; modifiers shortened to C / A / up arrow only when too wide, smaller only after that | `devices` `fnc_hintDraw`, `fnc_hintPlace`, `fnc_keyLabel` |
| Test 2026-12-24, ATAK S20 / S23: grey bar from the left edge, CENTRE ON ME at its left end, compass under the bar on the map, all bar items on the bar's middle; the readout box drops name and callsign (grid, MSL + heading, speed), only as wide as its words, MSL and heading on one line unsqueezed | `atak` `fnc_chrome` |
| Test 2026-12-24: on your own support request (CASEVAC, CAS, lift ...) the quick replies are its card row, then MY GRID and your phrases where the thread takes words; before, the row exited alone (only CLOSE before a crew took it) | `tacpad` `fnc_readerQuickTiles` |
| Test 2026-12-24: quick replies per card and side in a config file: mod defaults `CfgTacbftReplies.hpp` (sender[] = the old support rows, CASEVAC receiver[] = ACCEPT (ON TASK), EN ROUTE, ON STATION), the mission's `tac\bft\replies.hpp` over it list by list; sender's list + MY GRID + own phrases, receiver's list alone; no list = the general row. README: editing a card, the built-in ids, replies.hpp | `tacpad` `CfgTacbftReplies.hpp` (new), `fnc_replyList` (new), `fnc_readerQuickTiles`; `mission/tac/bft/replies.hpp` (new), `bft.hpp`; README, MISSION_FILE.md |
| Test 2026-12-24: men drawn one by one (with numbers) are your own group only; the All tracked groups choice is gone, other groups are their group's mark; BMS handheld full-screen bar icons made (drawIcon made none for no picture); its compass row right under the bar | `bft` `fnc_draw`, `initSettings.inc.sqf`; `atak` `fnc_chrome` |
| Test 2026-12-24 (replaces the in-screen arrow key text, "I did not want hints. I wanted text on the frame"): each frame's arrows show their bound key ON THE FRAME, in the bezel band under the key where the old printed words were blanked; one line, C / A / up arrow when too wide, then smaller; green on a night frame. Nothing about the arrows' keys in any screen; the vehicle tablet's in-screen arrow labels and the strip's key line are gone | `devices` `fnc_hintPlace`, `fnc_hintDraw`, `script_component.hpp` KEY_LEGEND_* |
| Test 2026-12-24: REPLY <subject> line not on the map panel of two flight panels; walking-device popups start under the status bar (the map's top); CASEVAC on the map tap wheel's MSG choices (foot and crew) | `devices` `fnc_overlayDraw`, `fnc_overlayTick`; `tacpad` RADIAL_MSG_CARDS |
| Test 2026-12-24: no words beside the arrows in the screen of the handhelds, phones and flight panels (BACK, DEEPER, PICK UP/DOWN gone, "I only wanted the keybinds next to the arrows"); only the bound key on the frame | `devices` `fnc_hintPlace` |
| Test 2026-12-24, ATAK S20/S23: readout box = grid, MSL, speed in the narrow label face (no heading, the bar has it; mono made it half the screen); radio chip never shrunk, its own width, moved left of the readout if they would meet; BMS handheld row hugs the status bar (visible heights) | `atak` `fnc_chrome`, `fnc_chromeTick` |
| Test 2026-12-24, two flight panels: the REPLY <subject> line hidden on the MAP panel (PAIR_ROLE_EXT; the earlier fix used MAIN, the app panel, by mistake); the map panel's status line drops NEW MSG (grid, heading ...) | `devices` `fnc_overlayDraw` |
| Test 2026-12-24, flight panels: status = one line, grid, heading, battery icon + %, values only, no words (PANEL_STATUS_WORDS gone; no NEW MSG on the map) | `devices` `fnc_overlayDraw`, `fnc_overlayRows`, STATUS_LAYOUT_PORTRAIT |
| Test 2026-12-24, no hints in the screen of the phones and flight panels: with Phone and flight panel key labels off (default) nothing is drawn, not a question's answers (the quick replies), not the nets | `devices` `fnc_hintWords` |
| Test 2026-12-24, S20 / S23 top bar: heading and battery % were cut to ".." by fixed widths; their boxes are now measured from the widest text (HDG_TEXT_U, BATT_TEXT_U gone) | `atak` `fnc_chrome` |
| Test 2026-12-24, BMS handheld full screen: no readout box (its top bar has grid, heading, battery) | `atak` `fnc_chrome` |
| Test 2026-12-24, walking status bar (and the BMS handheld's full screen): SPD cell (km/h) between GPS and HDG; on the BMS full screen the battery sits at the bar's right end | `devices` `fnc_overlayProviders`, overlayOrder; `atak` `fnc_chromeTick` |
| Test 2026-12-24, ATAK phones: one font and size for the squad list, the top bar heading + battery, the readout and the radio chip (bold condensed, the one text size; WALK_NAMES_K gone; chip grows left to fit its name) | `atak` `fnc_chrome`, `fnc_chromeTick`, `fnc_walkTick`, `fnc_onLoad`; `devices` `fnc_tabletNets` |
| Test 2026-12-24, RADIO app with ACRE: the vehicle's rack radios the seat reaches are listed (VEH ...), in use or not; a press starts using one (common acreSeatRacks / acreUseRack, also behind netRadios and radioSetChannel) | `radio_acre` `fnc_read`, `fnc_act`; `common` |
| Test 2026-12-24, flight status arms: a kind per turret; the same rounds on two turrets named by seat (left / right minigun apart) | `flight` `fnc_arms` |
| Test 2026-12-24, flight panels' map line keeps the battery icon with "--" when there is no level (aircraft crew) | `devices` `fnc_overlayDraw` |
| Test 2026-12-24, quick replies: aircrew always get the receiver's list (CASEVAC: ACCEPT, EN ROUTE, ON STATION), even on a thread they sent; a quick reply re-opens the thread so it stays up with the reply in it | `tacpad` `fnc_readerQuickTiles`, `fnc_readerTilePress` |
| Test 2026-12-24, TFAR / ACRE radio rows on every walking device: no "1/2" page marker (no key turns them; game voice keeps its marker, TAC-VOIP's netNext turns it); both flight panels' chips the same width | `devices` `fnc_overlayRadioRows`, `fnc_overlayDraw` |
| Test 2026-12-24, ATAK phones: one text size, ATAK_TEXT_K (0.52) of the suite's, for squad list, top bar heading + battery, readout, radio chip; heading, battery and readout lines centred on their text (tacpad textAt) so they sit on the icons' line | `atak` `fnc_chrome`, `fnc_chromeTick`, `fnc_walkTick`, `fnc_onLoad`; `tacpad` `fnc_textAt`; `devices` `fnc_tabletNets` |
| Test 2026-12-24, compass 25% smaller on the ATAK phones, the BMS handheld full screen and every walking view (HANDHELD_COMPASS_K) | `atak` `fnc_chrome`; `devices` `fnc_overlayPlace` |
| Test 2026-12-24, msg.* test messages (#tacbft msg.flash, msg.inbound) come from a TEST:<callsign> sender, not the player, so he answers them as the receiver | `messaging` `fnc_srvSubmit`, `fnc_srvThreadFor` |
| Test 2026-12-24, flight status arms: BELT left out of a name, LEFT / RIGHT seats as L / R | `flight` `fnc_arms` |
| Test 2026-12-24, flight panel key 4 defaults to WEATHER | `devices` SIDE_KEY_DEFAULTS |
| Test 2026-12-24: numpad key layout removed; F row only; Ctrl + F1-F4 always the net / radio keys and never passed to the game | `devices` `initSettings`, `XEH_preInit`, `fnc_keyOwned` |
| Test 2026-12-24: flight panels' key 4 WEATHER by default, put back once on every profile | `devices` `SIDE_KEYS_FIXED` |
| Test 2026-12-24: RADIO app (TFAR / ACRE) lists the radios; DEEPER shows the picked one, UP / DOWN step its channel | `devices` `fnc_radioList`, `fnc_sideKey` |
| Test 2026-12-24: in a vehicle the devices charge to 100%; the battery stays shown with an app open | `power` `fnc_tick`, `fnc_level` |
| Test 2026-12-24: JUMP is an app on any key (tablets, phones, handhelds, flight panels); no JUMP? question; walking UP RED 60 / again RED 30, DOWN GREEN | `app_jump` `fnc_page`, `fnc_pageKeys`; `devices` `fnc_sideKey` |
| Test 2026-12-24: no automatic flight messages (WHEELS UP, JOKER, BINGO ...): the air board only; their settings removed | `flight` `fnc_report`, `initSettings` |
| Test 2026-12-24: phone / flight panel map zoom out to scale 1 | `devices` `ZOOM_MAX` |
| Test 2026-12-24: flight map panel's frame legends show its own keys (Alt + F1-F4) | `devices` `fnc_hintDraw` |
| Test 2026-12-24: ATAK text size from the screen's design units (S20 and S23 alike) | `atak` `fnc_chrome`, `ATAK_TEXT_U` |
| Test 2026-12-24: the map's own icons (rocks, bushes, trees, bunkers, ruins, towers) keep one size at every zoom on every device's map (coefMin = coefMax = 1) | `tacpad` `mapIcons.inc.hpp`; `devices` `dialog.hpp`, `overlay.hpp`; `atak` `screen.hpp` |
| Test 2026-12-24: no squad roll-up: every man his own mark at every zoom | `bft` `fnc_drawMembers` |
| Test 2026-12-24: flight panels' key 4 JUMP by default, put back once on every profile | `devices` `SIDE_KEY_DEFAULTS` |
| Test 2026-12-24: ATAK text 32 design px (24 was too small) | `atak` `ATAK_TEXT_U` |
| Test 2026-12-24: placed marks (MAP TOOLS marks, BFT points like OBJ) zoomed out past scale 0.1 keep the ground they cover, so they never cover more of the map (floor a quarter size) | `common` `fnc_markScale`; `draw` `fnc_drawMarker`; `bft` `fnc_shapeDraw` |
| Test 2026-12-24: BMS handheld full screen: squad list at its status bar's size (the ATAK size had doubled it) | `atak` `fnc_onLoad` |
| Test 2026-12-24: S20 / S23: top bar heading, battery and radio chip 32 design px; readout and squad list 24 (32 was too huge for them) | `atak` `ATAK_LIST_U` |
| Test 2026-12-24: walking / flight panel map zooms out to scale 4 (the map's scaleMax 4; it stopped at 1, about 2,000 m on a panel) | `devices` `ZOOM_MAX`, `overlay.hpp` |
| Test 2026-12-24: S20 and S23 screens one size (sized by the screen, the S20's share), so one text size on both | `atak` `fnc_layout`, `ATAK_SCREEN_SHARE` |
| Test 2026-12-24: every device key press (F row, Shift / Ctrl / Alt + F, watch keys) closes the game's command menu and drops any man selected, the next frame | `devices` `fnc_keyOwned`, `XEH_postInit`; `wrist` `XEH_postInit` |
| Test 2026-12-24: ACE button (your own ACE report, MY STATUS) between the compass and CENTRE ON ME on the tablet map and the BMS handheld, right of CENTRE ON ME on the ATAK phones; ATAK bar, readout and squad list text follow Text size | `devices` `fnc_mfTop`; `atak` `fnc_chrome`, `fnc_press`, `fnc_onLoad`, `fnc_walkTick` |
| Test 2026-12-24: DRAW MARKER card fits the map: taller than the map, the tablet's flyout is drawn again twice as wide - left the tabs and the icons at their size, right the colours, sizes, text and buttons; RANGE CARD / ATRAGMX: no zero (0 m) takes ZERO_FALLBACK 100 m, a NaN zero angle gives no card instead of ACE errors | `draw` `fnc_bar`; `devices` `fnc_mfFlyout`, `fnc_mfRegisterTool`, `XEH_postInit`; `app_rangecard` `fnc_gunData` |
| Test 2026-12-24: ATAK walking view: radio chips as tall as their own text, at the screen's bottom; notification cards as tall as their wrapped text; a man or vehicle gone from the game drops its track at once; no tap wheel on the game's own map; DELETE on a TIC mark in the radial takes it off the side's maps | `atak` `fnc_chrome`; `notify` `fnc_layout`, `fnc_place`, `fnc_show`, `fnc_tick`; `bft` `fnc_trackTick`, `XEH_postInit`; `messaging` `fnc_ticRadialTarget`, `fnc_ticRadialItems`, `fnc_srvTicClear` |
| Test 2026-12-25: device names BMS to NGBM (user: "rename devices", mod now TAC//NGBM): NGBM Tablet, NGBM Handheld, NGBM Flight Handheld, NGBM Flight Panel, NGBM Flight Panels (Left) / (Right), NGBM Watch; ATAK S20 / S23 unchanged. Billboards naming them redrawn. CBA tabs and mod name still TAC-BMS | `devices`, `wrist` `CfgWeapons.hpp`, `ACTION_TABLET` / `ACTION_HANDHELD`, diary; comments and READMEs; `tools/gen_signs.py`, `signs` data; `docs/SETTINGS.md` |
| Test 2026-12-25: the RDC removed (user: "get rid of the RDC"): the item, its frame (`rdc`), art and icon, the Tablet frame choice (now Auto, Large, UAV), and its place in the device lists (`DEVICE_ITEMS`, `DEVICE_ITEM_BASE`, `TABLET_DEVICES`, `WALK_BOTTOM_DEVICES`, `BOOT_SECONDS`, bft `DEVICE_ITEMS`). Handheld, flight items and ATAK untouched | `devices` `CfgWeapons.hpp`, `config.cpp`, `frames.hpp`, `script_component.hpp`, `initSettings.inc.sqf`, `fnc_open`, `fnc_tabletReframe`, `data/rdc*.paa` (deleted); `bft` `script_component.hpp`; `tools/gen_devices.py`; `art/devices/rdc.png` (deleted); comments in `power`, `wrist`, `atak` |
| Finish 2026-12-24: (taken back, see above) the ATAK radial left out RANGE CARD, CAMERA HERE, TEMPLATE, TARGET NUMBER, LOCK, SET WAYPOINT, SET PATH, TUNE RADIO, SEND AS LZ, CAS, SQUAD; a list host's reader with no thread and no card goes to CHAT on that net (no tablet net view in the pane) | `atak` `RADIAL_HIDE`; `tacpad` `fnc_readerDraw` |
| Test screenshots 2026-12-24: the MSG list's priority chip (ROUTINE) at least its word's height, the row grown to match; the radial's info box starts under a pane host's top row (the ATAK's icons and MENU) | `tacpad` `fnc_readerRow`, `fnc_readerList`, `fnc_readerThreadView`, `fnc_radialOpen` (`READER_CHIP_K`, `READER_ENTRY_K`, `RADIAL_BOX_PANE`) |
| Test notes 2026-12-24, vehicles: VEHICLE SYSTEM / AIRCRAFT SYSTEM on the man's own ACE self menu, crew seats only (driver, pilot, gunner, commander; `fnc_crewSeat`), no item needed; the vehicle tablet opens from no passenger seat; ACE TABLET in a vehicle only with a BMS Tablet carried. In a crew seat with no tablet carried, the tablet key and ACE TABLET open the vehicle's system (tan frame) instead of enlarging the handheld; ESC puts an enlarged walking device back | `devices` `fnc_fullScreen`, `XEH_postInit` (`DEVICE_KEY_ESC`) |
| Test notes 2026-12-24: no own marker in a vehicle or aircraft; no walking device in an aircraft unless one is carried; the radial's RANGE LINE FROM ME goes on the next map press or when the screen closes (RANGE LINE tool lines stay); ADD TO NAV next to NAV TO; the ATAK radial leaves out RANGE CARD FROM HERE (host hide list); MSG rail: subscribe boxes in one column at the left, a parent's tick takes its sub-nets; MEDICAL and MIST for medics only (ACE medic class / medic trait), C2 for group leaders only, MEDEVAC for all (shown by its own name to non-medics) | `bft` `fnc_drawMembers`; `devices` `fnc_overlayDevices`, `fnc_onUnload`; `draw` `fnc_rbClearTemp`, `fnc_radialItems`; `tacpad` `fnc_radialAttach`, `fnc_radialItems` (`radialHostHide`), `fnc_readerRail`; `atak` `RADIAL_HIDE`; `messaging` `fnc_netSeen`, `fnc_railNets` |
| BMS Tablet is an inventory item (arsenal Misc items), not a GPS-slot one: a handheld or panel in the GPS slot and the tablet carried at once. The BMS Tablet and ATAK Tablet pictures are the mod's own (the vanilla terminal picture path was not found) | `devices` / `atak` `CfgWeapons.hpp` |
| Flight tablet (keys along the bottom): the key labels sit above the net row, the net row at the screen's foot | `devices` `fnc_tabletRows` |
| Squad numbers on the map without the dark box; no dot of your own over you (edge ring and cone); a ground device stays itself in an aircraft (flight frames only for a flight item, or the aircraft's own when nothing is carried) | `bft` `fnc_drawLabel` (7th arg), `fnc_drawMembers`; `devices` `fnc_overlayDevices` |
| Hover help: rest the mouse 2 s on a radial action, a frame key, a key icon or an ATAK icon and a help line shows by the mouse | `tacpad` `fnc_hoverHelp`, `fnc_helpShow`, `fnc_helpHide`, `RADIAL_HELP`, `fnc_radialHover`; `devices` `fnc_keyButtons`, `fnc_hintDraw`; `atak` `fnc_chrome` |
| Keys by state: two panels (BMS Panels (2), BMS Flight Panels (2)) = one map, one app; F1 / F2 zoom the map, F3 / F4 the app before / after, F5 / F6 scroll or pick, F7 back, F8 deeper. Full screen tablet and vehicle tablet: F7 / F8 the app before / after (`fnc_workspaces`, restored; back / deeper there was reversed the same day). Map panel UP / DOWN zoom (keybinds, no default). Yes / no on F7 / F8 only while a two-answer question is up. Alt + F5-F8 keybinds removed. Signs: F keys: one device, F keys: two panels, F keys: ATAK | `tacpad` `fnc_appNav`, `fnc_readerNav`, `navHooks`, `NAV_BACK` / `NAV_DEEPER`; `devices` `fnc_sideKey`, `fnc_mapPanelZoom`, `fnc_workspaces`, `fnc_overlayButton`, `fnc_overlayPair`, `fnc_sidePage`, `fnc_softKey`, `fnc_hintWords`, `fnc_appOrder`; `signs`; `tools/gen_signs.py` |

**2026-12-24, ATAK: closing, map tools, CHAT, F keys, zoom, Open ATAK (user test of 0.1.0.67: "I can't do anything with any of the windows as they open. I can't even close them"; "None of the map tools are working"; CHAT "needs to be a redesign"; "the same F keys"; "a zoom in, zoom out"; "a person needs to be able to carry two things").** The cause of the dead map: the ATAK's buttons over the map were one controls group the size of the whole opening, and a group takes every click inside it, drawn or not, so map tools, taps, drag and the wheel never reached the map. `fnc_chrome` now makes small groups, one per button cluster (left buttons, zoom pill, camera dot, top row, readout, radio chip). A shell app is drawn again after the buttons are rebuilt so it stays on top. Closing: an app's icon pressed again closes it (`GVAR(appOpen)`); panes keep their X, shell apps their CLOSE; ESC closes the pane or app first, then the screen. CHAT is a new ATAK pane (`fnc_chatDraw`, `fnc_chatSend`): NET line with CHANGE for the channel list (unread counts), the net's traffic newest at the bottom (read marks the threads read), up to 3 quick replies from the tablet's quick replies setting, a message line sent as free text by SEND or Enter; redrawn on new traffic unless the player is typing; the MSG data and send. Device keys (`fnc_fkey`, `fnc_walkKey`, `fnc_keyDown`): the BMS binds, app keys by the player's key order, up/down scroll or zoom, left/right step the map tool panes, TIC and the net keys as on the tablet; on the walking view up/down = WALKING ZOOM, an app key brings the full screen up on it. No key labels on the ATAK. Zoom: pill, wheel, up/down. New: Open ATAK key (no default) and ACE self > Open ATAK; the tablet key opens the BMS tablet when one is carried. `hemtt check` clean. Source only, not in a build. Not checked in game: all of it.

**2026-12-24, every ATAK app laid out for the ATAK, CHAT channels first, DRAW (user test: "you did not resize them for the ATAK like I asked ... They came over full size. They're unusable"; "The messaging app in the ATAK still does not have the channels"; "the draw app should actually open the draw app"; "How can it be a control measure if I have no tools to draw anything?"; "The drop here should at least open up the drop menu thing"; "what you redesign for the ATAK can also be used for the BMS handheld").** A host flag, not the ATAK by name: `tacpad` `HOST_LIST` (`tacbft_tacpad_paneList`, set by the ATAK full screen, cleared on close) with the list geometry `LIST_ROW_ONE`, `LIST_ROW_TWO`, `LIST_PAD_X`, `LIST_GAP_Y` in `tacpad/shared.inc.hpp`; with it on every app lays itself out as layout A, LIST (one column, full-width rows, two lines a list item, one line a label and value, the picked row outlined, the body scrolls, the one text size). A second host (the BMS handheld's enlarged view) turns it on the same way, with a paneHandler for where the pane goes. CHAT is now the shell's (`tacpad` `fnc_chatDraw`, `fnc_chatRows`, `fnc_chatKey`, `fnc_chatSend`; the ATAK's own `fnc_chatDraw` / `fnc_chatSend` removed): it opens on the channel list - the subscribe box in one column at the left, the name (a sub-net indented), its unread count, the newest subject under it; a parent's tick ticks its sub-nets; press a channel to go in (its traffic newest at the foot, up to 3 quick replies, a message line and SEND), "< CHANNELS" goes back; on the ATAK left = back, right = in, up / down = move the pick or older / newer traffic. The tool panes (`draw` `fnc_quickPanel`, `fnc_navPanel`, `fnc_rbPanel`, `fnc_toolsPanel`, `fnc_panelButton`, `fnc_bar`, `fnc_barCells`; `bft` `fnc_layersPanel`): rows the list's height instead of a share of the pane's width, one column, how-to lines left out but the one for now, rows outlined not filled. New ATAK app DRAW (the tablet's draw card in the pane); the radial's ADD MEASURE HERE / CONTROL / EDIT open it (`barWanted`; `draw` `fnc_barActive` sees a list host's pane); DROP HERE on a list host opens DROP MARK on that point (`draw` `quickAt`, `dropWanted`). The ATAK's MENU is a list, SETTINGS one setting a name line over its choices, CONTACTS list rows. TAC//C2 and TIMER (`c2` `fnc_app`, new `fnc_appBoardList`, `fnc_appDraw`, `fnc_appList`, `fnc_boardMenu`; `app_timer` `fnc_app`, new `fnc_appTick`) and the CALL FOR FIRE / MEDEVAC / REPORTS cards (`tacpad` `fnc_readerDraw`, `fnc_composePane`, `fnc_composeCard`, `fnc_composeCardHead`, `fnc_composePicker`, `fnc_composeTiles`, `fnc_composeToPicker`, `fnc_composeSend`) have a `HOST_LIST` branch; the tablet layouts are unchanged. A shell app's header reads X, not CLOSE, on a list host. The thing over MENU (the radial's info box) is fixed in the radial code, not here. Not wired yet: the handheld's own MSG page. `hemtt check` clean, no hints. Source only, not in a build. Not checked in game: all of it.

**2026-12-24, VEHICLE STATUS without overlapping text, and after the boot (user screenshots: "OVERLAPPING TEXT" in the panel; the panel over "TAC//BMS STARTING").** Every line at the one text size, never set smaller to fit (the shrink made the tiny ENGINE / ROTOR / % rows); a line too long for its cell is cut with a "." (a wrapped line showed its second half over the next row: "LEFT DOOR GUNNER" over "M134 MINIGUN", the stray S of COUNTERMEASURES over SMOKE). A head's right label takes what the title leaves (DAMAGE and "25 PARTS HIT" overlapped: both cells were 60% of the column); a row's value is measured first and the label has the rest; bars narrower, values wider; rounds read "2000 RDS", "x3" only past one mag. The vehicle tablet opens VEHICLE STATUS when the boot ends. `devices` `fnc_vehicleColumn`, `fnc_vehicleLines`, `fnc_appVehicle`, `fnc_onLoad`. `hemtt check` clean in these files. Source only, untested in game.

**2026-12-24, pictures to disk, export all markers (user: "I would like pictures to be able to save to disk"; "instead of PlanOps, I would like a way to export all markers", to both, admins only).** `hemtt check` clean. Source only, not in a build, untested in game.

| What | Where |
|---|---|
| Take Picture key (no default): with a phone or ATAK carried, hides the walking views, saves a screenshot `tacbft_<date>_<time>.png`, notice says the name. Player setting Save pictures (on). Not sent in game (not possible without a DLL). Where the engine writes the file: not checked | `devices` `fnc_picture`, `pictureKey`, `savePictures`, `GVAR(pictureTaking)` in `overlayHiders`; `atak` walking view follows the same hider |
| Admin panel MISSION > MARKERS: COPY puts every map marker on the clipboard as createMarker lines; SAVE keeps them in the admin's profile, one set per map; LOAD puts that set back, skipping names already on the map | `app_adminpanel` `fnc_markers`, `fnc_pageMission` |

**2026-12-24, single values to CBA, config files for data only (user: "the config file should be for ... larger items like messaging templates, things of that nature"; "all single mission values need to go to CBA"; "don't overload CBA ... break up CBA into logical pages and tabs"; "Think usability").** `hemtt check` clean, no hints. Source only, not built. Not run in game.

| What | Where |
|---|---|
| 80 single values (24 part / app switches, 56 settings) become global CBA settings, same variable names (`tacbft_<addon>_<name>`), so no reader changed. CHECKBOX / LIST / SLIDER / EDITBOX from the old declarations; part switches, nets, layer names, helipads and the kind of unit marked restart | every addon's `initSettings.inc.sqf` (14 new: the 13 apps but ARTY, both radio addons) |
| Six numbered server tabs in set-up order, headings inside, 12-17 settings each: 1 Parts, 2 Apps, 3 Map tracks, 4 Messages, 5 Layers & tools, 7 Tuning; the batteries' tab is 6. Short names, tooltips say what changes in game | `main` `script_macros.hpp` `CAT_PARTS`, `CAT_APPS`, `CAT_SRV_*`, `CAT_POWER` |
| C2's postInit ran its switch at the top: now inside `runAfterSettingsInit`, like the other parts | `c2` `XEH_postInit` |
| Gone: `fnc_cfgLoad`, `fnc_cfgValue`, `CFG_TACBFT`, the 27 `CfgTacbft.hpp`, the mission's `settings.hpp`. A `CfgTacbft` an old mission still has is not read and logs nothing | `common`, every addon, `mission/` |
| Stay config files: radio (`CfgTacbftRadio`), cards (`CfgTacbftCards`), and the two themes, now `CfgTacbftThemes` (class `Theme1` / `Theme2`, each field the mission's over the mod's; a mission adds `tac\bft\themes.hpp`) | `common`, `messaging`, `tacpad_apps` `CfgTacbftThemes.hpp`, `fnc_missionSchemes` |
| Template: `bft.hpp` includes radio and cards only, `description.ext` adds `cba_settings_hasSettingsFile = 1;`, `cba_settings.sqf` has a few examples. Docs: SETTINGS_CONFIG.md rewritten, SETTINGS_CBA.md superseded, MISSION_FILE.md, root README, READMEs' "Server settings" | `mission/`, `docs/new/`, READMEs |

Not checked in game: the server's values reaching a client before the parts start (every part waits for `CBA_settingsInitialized`), CBA's order of the tabs in its list, the restart notes.

**2026-12-24, live tiles top or side, tap wheel on a single tap, NAV ETA (user: "I like the top and the side, so let's add a setting for them to be top or side ... in the settings of the BMS"; "Go to type, put that into our navigation system").** `hemtt check` clean. Source only, not in a build, untested in game.

| What | Where |
|---|---|
| Live tiles at: Top (the row under the notification line) or Side (a column down the map's left edge, one tile under another, page arrows under them). Player CBA setting beside Show live tiles, and a LIVE TILES AT row in SETTINGS > LIVE TILES; a change reopens the tablet | `tacpad_apps` `tilePlace`, `fnc_appSettings`, `fnc_panelTiles` (`TILE_COL_RATIO`); `devices` `fnc_tabletRows` (`TABLET_COL_TILES`) |
| A single tap on the BMS map or MAP FIRST, on a mark or bare map, opens the tap wheel; the old press menu stays only when tacpad's wheel is missing | `bft` `fnc_mapClick`; `devices` `fnc_mfTap` |
| NAV shows ETA at own ground speed, straight line, on the map label and the NAV page; none when standing still | `draw` `fnc_navEta`, `fnc_navDraw`; `devices` `fnc_navPageView` |

**2026-12-24, batteries and the charging pack (user: devices run down and are charged from a "connect charging pack" the player carries; "add a CBA setting to increase or decrease the battery time on devices. Or charge time").** `hemtt check` clean in the touched files, no hints. Source only, not built. Not run in game.

| What | Where |
|---|---|
| New addon. One battery per device item on the player (`tacbft_power_level_<class>`), the items read from the devices' and ATAK's CfgPatches `weapons[]`. Runs down only while the screen is up; none on the vehicle tablet or in an aircraft's crew. A notice at 20 % and at flat; flat, the screen goes down | `power` `fnc_classes`, `fnc_inUse`, `fnc_level`, `fnc_setLevel`, `fnc_tick`, `fnc_flat`, `fnc_switchOff` |
| [TAC-BFT] Charging Pack, a magazine of 3 charges. Connect charging pack: ACE self-interaction (progress bar) or a key, no default (without ACE a timer that stops on the key again, death or a 3 m move). Fills every carried device below full for one charge; stopped early, none used | `power` `CfgMagazines`, `fnc_charge`, `fnc_chargeTick`, `fnc_chargeEnd`, `fnc_takeCharge`, `XEH_postInit` |
| CBA, server-forced: Battery time (min) 120, 0 = never runs down; Charge time (s) 30. Tab TAC-BFT Server: Batteries | `power` `initSettings.inc.sqf`; `main` `CAT_POWER` |
| A flat tablet does not open (the tablet key brings up the walking device big instead); a flat walking device stays down; each says why. BATT cell and header BATT read `tacbft_power_fnc_level` (they read RF and voice addons this mod does not have) | `devices` `POWER_FLAT`, `fnc_open`, `fnc_fullScreen`, `fnc_overlayTick`, `fnc_overlayToggle`, `fnc_overlayProviders`, `fnc_deviceFacts` |

Not checked in game: ACE's progress bar and its exceptions, the pack in ACE Arsenal, a pack put back after a charge landing in the same container. A flat ATAK keeps its walking view down and does not open full screen, saying why (`atak` `fnc_flat`, asked by `fnc_walkTick` and `fnc_toggle`). Respawn gives full batteries.

**2026-12-24, side layout A, two side panels as one, net transmit risk (user, 2026-12-23: "the side devices need a completely different layout for apps, you can not take the phone layout and make it fit", picked A (LIST); "if there are dual side devices make the right one an extension of the left ... radio chips 1 2 on the left 3 4 on the right"; 2026-12-24: chip colours green clear, yellow risky, red dangerous, set by a future Spectrum Warfare mod).** `hemtt check` clean in the touched files, no hints. Source only, not built. Not run in game.

| What | Where |
|---|---|
| 3:5 panels' app pages in layout A: one-line header, full-width rows (items two lines, pairs one), pick outlined and kept in sight, foot with the Shift keys, key labels in their own column on the key edge, chips kept; the side MAP screen unchanged | `devices` `fnc_sidePage`, `fnc_sideDraw`, `fnc_sideList`, `fnc_overlayPage`, `fnc_hintDraw` (`SIDE_*`) |
| Views asked for a list (6th argument, `pageAskList`): MSG, RADIO, the flight apps; tables, lines and tiles converted | `devices` `fnc_msgList`, `fnc_radioList`, `fnc_overlayMsg`, `fnc_radioPageView`; `flight` `fnc_viewLines` |
| Two side panels as one: left shows the page, right the pick in full / the rest / AROUND YOU on the map (the left map then without squad list and talking box); right arrows scroll and pick; F and Shift keys work the left page; radios 1-2 left, 3-4 right | `devices` `fnc_overlayPair`, `fnc_overlayRole`, `fnc_overlayPageSlot`, `fnc_sideKey`, `fnc_sideAround`, `fnc_overlayRows`, `fnc_overlayDraw`, `fnc_overlayRadioRows`, `fnc_overlayButton`, `fnc_hintWords` (`PAIR_*`) |
| Transmit-risk bar on every net / channel chip, tablet and walking, default green; public `tacbft_devices_fnc_setNetRisk` / `fnc_netRisk`, event `tacbft_devices_netRiskChanged` | `devices` `fnc_setNetRisk`, `fnc_netRisk`, `fnc_netRiskBar`, `fnc_tabletRiskBar`, `fnc_tabletNets`, `fnc_radioRowsDraw` (`NET_RISK_*`) |

Not checked in game: the structured-text line layout and the "..." cut; the key column's width; the draw order of created controls; radio 4 (`common` caps at 3 radios, `RADIO_ROWS_MAX`, so the right panel shows radio 3 only). Pair left/right is by screen side; the left map dropping its overlays in a pair is open for the user. A red risk bar can't be seen on a red TX chip.

**2026-12-24, device ground models (user: "you have the mesh models to make a model of it so they can get dropped on the ground").** `atak_s20`, `atak_jugg`, `atak_kag_tablet` and `tw950` are MLOD P3Ds in `addons/devices/data/models/` (`\z\tacbft\addons\devices\data\models\`), made from the 3DMA packs by `tools/build_models.py` (Blender 4.2 + A3OB 2.5.1 through `tools/build_models_blender.py`); the raw packs never enter the repo. Each has Resolution 1 (6000 tris at most; only the Juggernaut was cut down, from 12122), Resolution 2 at 35 %, ShadowVolume 0, a Geometry box with vertex mass and `autocenter = 0` (0.35 / 0.40 / 1.0 / 0.5 kg) and Fire Geometry. Textures are 2048 px PAAs (`_co`, `_nohq` DirectX, `_smdi`, `_as`) with a 7-stage Super RVMAT per material; the MPU5 and TW-950 normals were green-flipped from OpenGL. Phones and tablet lie on their folded mount plate, back up (the packs are modelled folded, the plate over the glass); the TW-950 lies keypad up with the shortest whip. `hemtt build` binarized all four with no texture or material warnings. Not run in game: the look on the ground, where they come to rest, the normal-map direction in engine. The tablet's 1 kg is heavy for 12.7 × 9.9 cm; one number in `tools/build_models.py`.

**2026-12-24, radio compat: TW-950 and reach bars (user: "an ACRE version and a TFAR version"; "a small three-step bar per contact; red when beyond the radio's reach").** `radio_tfar` gets the TrellisWare TW-950 (`tacbft_radio_tfar_tw950`) in a sub-addon `tw950/` that loads only with TFAR (`skipWhenMissingDependencies`): TFAR's AN/PRC-152 with its own name and model (`devices\data\models\tw950.p3d`; the PRC-152's picture for now) and TFAR's 1000 numbered copies. ACRE gets none: in ACRE a new class is a new radio type, and its presets, antennas, speaker, racks and gestures are tied to the PRC-152's class name, so a re-skin breaks them (`radio_acre` README, "The TW-950 (not built)"). MSG's ON NET shows each man's reach by radio as three bars beside his role: ink for reach, all red only when out of reach, grey while not known. The voice addon gives it through the RADIO spec's new "reach" key (`tacbft_tacpad_fnc_reachBars`): TFAR by its own distance and terrain rule, ACRE by its own signal calculation (`acre_sys_signal_fnc_getSignal`). Asked every 3 s, only for men on screen, not while he talks. Not counted: TFAR antennas, water, vehicle isolation; ACRE squelch. The MAP FIRST contacts drawer (`devices` `fnc_mfContacts`) has no bars yet. Not run in game.

**2026-12-24, C2 view selector (user: "in the C2 app, I want a view selector ... platoon view, squad view"; "a squad leader can change their view"; "in squad view, you only see your squad. You don't see everyone else"; on the ATAK "only ... a squad view").** `hemtt check` clean, no hints. Source only, after build 0.1.0.63. Not run in game.

| What | Where |
|---|---|
| PLATOON / SQUAD row under the C2 tabs on BOARD and LIST, kept in the profile. SQUAD: only your squad's board row and measures, no filter row. PLATOON: your platoon's squads with a platoon source, else the whole side | `c2` `fnc_viewNow`, `fnc_app`, `fnc_appBoard`, `fnc_appList` (`VIEW_*`) |
| `tacbft_c2_viewForced` locks a view and hides the row (the ATAK's C2: squad) | `c2` `fnc_viewNow` |
| Key "C2 view: platoon / squad", unbound until the player sets it, flips the view and redraws C2 | `c2` `fnc_viewToggle`, `XEH_postInit` |

Not checked in game: the row's fit under the tabs on the WIDE pane. TAC-BFT has no platoon source of its own (`tacbft_players_fnc_platoonOf` is TAC-UNIT's), so PLATOON shows the whole side until one is loaded.

**2026-12-24, devices in the inventory, the tablet item, full screen (user: "devices that are in the regular inventory"; "if you don't have a tablet, you don't get the tablet view. You just get an exploded phone view"; batteries dropped the same day: "Devices don't need batteries").** `hemtt check` clean, no hints. Source only, after build 0.1.0.63. Not run in game.

| What | Where |
|---|---|
| A device works from the GPS slot or anywhere carried (uniform, vest, backpack); the slot wins | `devices` `fnc_overlayItem`, `fnc_carries` |
| [TAC-BFT] Tablet item. The tablet key and ACE Tablet: in an aircraft's crew the vehicle tablet (as before); a carried tablet, the tablet; else the walking device enlarged to the screen, again to shrink; nothing carried, "No device carried." Players without the item no longer get the tablet | `devices` `CfgWeapons` (`tablet`), `fnc_fullScreen`, `fnc_overlayLayout` (`OVERLAY_FULL_FILL`), `XEH_postInit` |

Not checked in game: the tablet's vanilla UAV terminal picture; the enlarged walking view's placement at full size.

**2026-12-24, height shading (user: "did we add a height shading application?" - no; "That's something definitely we want for the pilots"; "A layer"; "Default off, but able to turn on"; picture: READ THE GROUND, the height shading panel).** `hemtt check` clean, no hints. Source only, after build 0.1.0.63. Not run in game.

| What | Where |
|---|---|
| HEIGHT SHADING row in LAYERS > MAP DATA, off by default on every device, kept per device on the profile like the other rows | `bft` `LAYER_HEIGHT`, `LAYERS_OFF`, `fnc_layerShow` |
| The ground in square cells on a world grid (up to 64 across the screen, 25 m to 1600 m a cell), 8 bands from the lowest to the highest ground in view, green - yellow - tan at 35 %, under every mark; read once per cell, redrawn as one triangle list a band | `bft` `fnc_drawHeight` (`HEIGHT_*`), called first in `fnc_drawTracks` |

Not checked in game: the cost of a view change at 64 cells across (up to about 2600 ground reads); `select -1` picking the largest cell (HEMTT's suggestion); the colours over the map at night. MAP DATA now has six rows and LAYERS eleven: the "10 layers" note of 2026-12-13 may need a look.

**2026-12-24, ATAK-style device frames (user: "Here's the mesh for the rugged S20 ... make a screen texture for that"; then the Juggernaut case: "Let's add both of them as options"; then the MPU5 pack's tablet: "three devices for ATAC, and then our battle management system").** Art only, not in the mod yet: no device class, no PAA (`tools/gen_devices.py` needs numpy and Pillow, not on this machine). Both are 3DMA models (licence allows Arma use); the models stay in the user's Downloads, only the renders are in `art/`.

| Frame | Model | Screen hole (px of 2560 x 2048) |
|---|---|---|
| `art/devices/frames/atak_s20.png` | Galaxy S20, KAGWERKS case: phone, side clamp, arm; wrist plate and wire left out (the plate covers the glass from the front) | 237, 495, 1847 x 830 |
| `art/devices/frames/atak_jugg.png` | Juggernaut ArmorMount, S23 phone: case, connector, arm; PALS plate and cable left out | 251, 515, 1758 x 810 |
| `art/devices/frames/atak_kag_tablet.png` | KAGWERKS tablet from the MPU5 pack: tablet and its cable; mount plate, radio, PTT, pouch and patch left out. Eight printed keys (4 a side) and two knobs | 474, 411, 1632 x 907 (about 1.8:1: a 16:10 screen inside it) |

Rendered by `tools/render_device_frame.html` (headless Chrome, WebGL), the two phones at one scale (12140 px per metre). Queries, `dir` being the asset folder:

- S20: `obj=Mesh/Case_KAGWERKS_GalaxyS20.obj&tex=Textures/PBR_Case_KAGWERKS_GalaxyS20_tx&mats=MI_Case_KAGWERKS_GalaxyS20_Tan=Case_KAGWERKS_GalaxyS20&glass=_Phone&skip=Wire,Mount&hole=0.0060,0.0066&box=-0.09644,-0.09985,0.11444,0.06885`
- Juggernaut: `obj=Mesh/Case_Juggernaut_ArmorMount.obj&tex=Textures/PBR_Juggernaut_PALS_tx&mats=MI_Mount_Jugg=Case_Jug,MI_Phone_S23=Phone_S23&glass=Phone_Case&skip=Cable,Mount_Back&hole=0.0099,0.0103&box=-0.09919,-0.05475,0.11169,0.11395`
- KAGWERKS tablet (`Radio_MPU5_v01`, no AO map): `obj=Mesh/MPU5.obj&tex=Textures&mats=MPU5_sdr=MPU5&glass=Tablet_Mesh&skip=MPU5_PTT,MPU5_Mesh,Pouch,Tablet_Base,Patch&hole=-0.0047,-0.0043&box=0.06204,-0.05425,0.20316,0.05865` (its own scale, 18140 px per metre)

The ATAK screen draws the front camera's punch-hole dot itself and keeps content clear of it (user: "render that little dot when we do the UIs").

**2026-12-24, MSG net subscriptions (user: "I need people to subscribe to channels ... put a checkbox field next to each channel where a player can come in and check what they receive messages from").** `hemtt check` clean, no hints. Source only, after build 0.1.0.63. Not run in game.

| What | Where |
|---|---|
| A box beside each named net in the MSG rail; ticked, a new message on that net is pushed to you and notifies. Unticked, it still shows in the index and badges, no notification. Your squad and messages to you always notify, no box | `tacpad` `fnc_readerRail` (`READER_SUB_BOX_K`, `READER_SUB_TICK_K`) |
| Kept on the player's profile, sent to the server on join and on every change; the server counts subscribers as the net's members | `messaging` `fnc_subscribe`, `fnc_srvSubs`, `fnc_srvMembers`, `XEH_postInit` |
| SETTINGS > ALERTS: NETS YOU SUBSCRIBE TO, same switch as the box | `tacpad_apps` `fnc_appSettings`, `fnc_toggleNet` |
| The old per-net ALERT / MUTED level is the subscription now; `setNetLevel` 0 subscribes, 1 does not. A thread you follow or mute still beats it | `messaging` `fnc_netLevel`, `fnc_setNetLevel` |

Not checked in game: the box's size and hit beside the net name. Old ALERT / MUTED choices on a profile are not carried over: every player starts subscribed to nothing.

**2026-12-24, notifications on the carried device (user: "if they have a phone or ATAC, that's where the notifications should pop up and fade out over a timeout that's set in settings. By default, make it 8 seconds").** `hemtt check` clean, no hints. Source only, after build 0.1.0.63. Not run in game.

| What | Where |
|---|---|
| While the walking view is up, popups stand inside the first device's screen, top down, and fade after Duration (existing setting, default 8 s, 2-30); a row past the screen's bottom waits; the stack moves when the device comes, goes or moves | `notify` `fnc_layout`, `fnc_place`, `fnc_show`, `fnc_tick`, `fnc_notify`; `devices` `fnc_overlayTick` (`notifyRect`) |
| No device up, or the tablet open: the Corner, as before | `notify` `fnc_layout` |

Not checked in game: whether the notification layer draws over the device's layer when the device comes up after it (both are cutRsc layers). The ATAK-style device is not built yet; it gets this by being a walking device.

**2026-12-24, BFT look, MY GRID and key icons (user: "what can we do to make that look cleaner, crisper, better?", map stays stock; "a button to add my grid", "the first quick reply should be my grid"; "a set of icons" for the F keys, "words, words and icon, icon. With icon being the default").** `hemtt check` clean, no hints. Source only, after build 0.1.0.63. Not run in game.

| What | Where |
|---|---|
| One icon size, one text size; labels outlined on a faint dark strip | `bft` `fnc_drawLabel`, `fnc_drawTracks`, `fnc_drawOverlays`, `fnc_drawRunway`, `fnc_shapeDraw` |
| Zoomed out, other squads' men roll up into one mark, `1-1 x6` | `bft` `fnc_drawMembers` (`MEMBER_ROLL_SCALE`) |
| Own mark: soft facing cone, no arrow | `bft` `fnc_drawMembers` (`SELF_CONE_*`) |
| Talking rings green (radio darker, direct lighter), not red | `bft` `RING_RADIO`, `RING_DIRECT` |
| MY GRID first quick reply, tablet and device keys | `tacpad` `fnc_myGrid`, `fnc_readerQuickTiles`, `fnc_readerQuick`, `fnc_askKey` (`QUICK_GRID`) |
| MY GRID button in compose, beside + TEMPLATE on a plain message | `tacpad` `fnc_composePane` |
| Live tiles back across the top of the tablet, under the notification line: Show live tiles (default on, reopens the tablet), SETTINGS > LIVE TILES picks and orders them, a press opens the app; map tools, SETTINGS, ADMIN stay on the F keys | `devices` `fnc_tabletRows` (`TABLET_ROW_TILES`), `fnc_tabletChrome`, `fnc_tabletTick`; `tacpad_apps` `fnc_panelTiles`, `show_tiles` |
| Key icons: 38 (apps, map tools, zoom, scroll, prev / next app, move call, newer / older); setting Key label style ICON (default), WORDS AND ICON, WORDS; an answer, a net or an app with no icon stays words; an app from another mod may name an `icon` | `devices` `fnc_keyIcon`, `fnc_hintWords`, `fnc_hintDraw`, `keyLabels`, `data/keys`; `art/key_icons` |

Not checked in game: the label strip's width (a letter-count estimate); the cone's look; structured text `<img color>` tinting the key icons and their size beside the words.

**2026-12-24, ideas from another ATAK mod (user picked 1-7 of nine; not 8, the device battery; 9, PlanOps import, waits on a sample export) and the marker's tasking items (user: "when you click on a marker ... call for fire, medevac, something to open a template").** Ideas only: that mod has no reuse licence. `hemtt check` clean, no hints. Source only, after build 0.1.0.63. Not run in game.

| What | Where |
|---|---|
| ROAD ROUTE map tool: each leg follows the roads (calculatePath, a car), its length along the road, the total; no road = straight, NO ROAD. New icon | `maptools` `fnc_roadAdd`, `fnc_drawRoad`; `draw` MAP_TOOLS; `tacpad_apps` `fnc_panelTools`; `art/bar_icons/road.svg` |
| LOS height strip under the line: ground, sight line, where blocked, lowest-highest ground | `maptools` `fnc_profile`, `fnc_drawProfile` |
| Ground areas warn the man: ENTERING and LEAVING an objective or assembly area (LOA and boundary already warned) | `c2` `fnc_tick` |
| INTERCEPT on a moving NAV unit: line to the meeting point, range, bearing, m:ss; tablet map and walking NAV page | `draw` `fnc_intercept`, `fnc_interceptText`, `fnc_navDraw`; `devices` `fnc_navPageView` |
| POINT HERE on the press menu: a pulsing pointer with your name for your squad, 10 s | `draw` `fnc_srvPoint`, `fnc_pointShow`, `fnc_pointDraw` |
| UNDO / REDO a whole mark or drawing (placed, changed, deleted; layer or MY MAP): bar buttons, Ctrl+Z / Ctrl+Y, 20 a player | `draw` `fnc_undo`, `fnc_srvHistory`, `fnc_srvUndo`, `fnc_undoPush`, `fnc_undoDone`, `fnc_mineRestore` |
| READ GRID second line, setting Second grid: lat / long or MGRS from the terrain's geo point | `maptools` `fnc_geoText`, `gridSecond` |
| On a marker: CALL FOR FIRE, MEDEVAC (9-line CASEVAC) on its grid; TEMPLATE opens the picker and the card picked takes its grid | `draw` `fnc_radialItems`; `tacpad` `fnc_composeOpen` (arg 5), `fnc_composePicker` |

Not checked in game: calculatePath's answer on every terrain; that a terrain's geo point is its south-west corner; BIS_fnc_posDegToUTM south of the equator.

**2026-12-23, review fixes (two code reviews).** Source only, after build 0.1.0.63. Not run in game.

| What | Where |
|---|---|
| A drawing and its C2 control must name each other: the measure keeps the item id (`item`), the item the measure id. An old drawing whose id names a new measure after a restart without the database draws as a plain drawing, does not edit or delete that measure, and becomes a control again at its next change | `draw` `fnc_measureOf`, `fnc_srvC2`, `fnc_drawItem`; `c2` `fnc_srvMeasureSave`, `fnc_markerList` |
| A control C2 refuses (an air control with no floor or ceiling) refuses the whole save or move: the old item stays, linked as it was | `draw` `fnc_srvC2` (`C2_REFUSED`), `fnc_srvItemSave`, `fnc_srvItemMove` |
| Deleting a drawing deletes its control by the drawing's rules (anyone on the side when unlocked, an admin on any side): no control is left behind, also on an admin's clear | `c2` `fnc_srvMeasureDelete` |
| A Zeus from the panel's ZEUS button does not make anyone an admin and goes when he stops being one (revoke at once, `#logout` within 5 s) | `common` `fnc_adminCheck`, `fnc_adminFlags` |
| The code box, LOCAL, SERVER and REMOTE, is for the host, `#login` and the listed admins only; LOCAL goes through the server too | `common` `fnc_adminCheck` (strict), `fnc_senderIsAdmin`; `app_adminpanel` `fnc_srvCode`, `fnc_codeRun`, `fnc_cltCode` |
| Answers from the player's machine (Healed, Woke, Rearmed) come back through the server; HEAL ALL sends none (its one note is the server's) | `app_adminpanel` `fnc_srvAnswer`, `fnc_cltLocal`, `fnc_srvAct` |
| GO TO, BRING, a map send and UNSTUCK keep the height: a deck, a floor, the sea's surface, not the sea floor. To a man in the air: a free seat in his aircraft, else the ground below | `app_adminpanel` `fnc_safePos`, `fnc_srvAct`, `fnc_cltLocal` ("seat"), `fnc_tabActions`, `fnc_tabFind`, `fnc_mapClick` |
| UNSTUCK rights the vehicle where it is local (the driver's machine) | `app_adminpanel` `fnc_srvAct`, `fnc_cltLocal` ("upright") |
| A thread closed for being idle sends its readers a fresh index; an open thread's header follows it | `messaging` `fnc_srvSweep`, `fnc_cltIndex` |
| The BFT tile and SETTINGS > BFT are offered in postInit, whatever the load order | `bft` `XEH_preInit`, `XEH_postInit` |

Open from this step:
- After a restart without the database, old drawings show but are not controls (no crossings reported) until someone changes them.
- UNSTUCK moves a vehicle on the ground to a free place within 10 m; one more than 1 m up (wedged on a wall) keeps its place and is only righted.
- Not checked: the deck probe on a real carrier, `getPos` height over a deck, `moveInAny` on a remote aircraft, the answer path in single player.
- From the first review, not done: headless clients refused by `notify` `fnc_srvBroadcast`, the frame-by-frame compare in `c2` `fnc_draw`, a number sent as text in `messaging` `fnc_validate`, the code not in the server log, CfgRemoteExec lists for C2, draw, medic, notify, vector, common and the admin panel, no side check on message nets.

**2026-12-20, radio set-up and chip rows (user: "basic channel set up with extra info, with some presaves a player can apply"; "default which is what folks get at start, the presaves they can apply in game via the tablet"; "the save plans are a complete channel layout"; "an init line a mission maker can use to set the saved preset"; "a second chip row if there is a second radio"; "no per group acre or tfar config"; F3 looked at: its ACRE preset names, its TFAR side frequencies).** Source only, after build 0.1.0.53. Not run in game.

| What | Where |
|---|---|
| `radio\tfar.hpp` (`CfgTacbftTfar`) and `radio\acre.hpp` (`CfgTacbftAcre`) in place of `radio.hpp` (`CfgTacbftRadio`, deleted): the default every player gets at start (channels: number, name, frequency, tx / rx, power; channel, additional, ear, volume per radio) and Presaves, each a complete channel layout. No groups, no radios given. The template: 6 SR and 4 LR channels, presaves SQUAD 1-3, each a completely new channel set-up | `common` `fnc_radioPlan`, `fnc_radioPlanEntry`; `mission/tac/bft/radio/` |
| The player applies DEFAULT or a presave on the RADIO app (PRESAVE row); a mission maker gives one in the player's init field, `[this, "squad1"] call tacbft_common_fnc_radioPresaveSet` (or a group's), kept through a respawn; the player's pick comes first | `common` `fnc_radioLayout`, `fnc_radioLayoutPick`, `fnc_radioPresaveSet`, `fnc_radioPlanRun`; `tacpad` `fnc_radioBoard`, `fnc_radioPress` |
| ACRE: the default is ACRE's own preset on every machine at mission start (copyPreset, setPresetChannelField, setPreset) | `radio_acre` `fnc_presets` |
| TFAR: the player's layout is TFAR's default for new radios (`TFAR_freq_sr` / `TFAR_freq_lr` on the unit, read first by TFAR's `getDefaultRadioSettings`) | `radio_tfar` `fnc_defaults` |
| A chip row per radio carried, up to 3, the radio's short name first (4 characters: 152, 343, 7800, VEH). Chips are the layout's channels by name. Tablet 9 a row, phone and side 3 with pages | `common` `fnc_netRadios`, `fnc_radioShort`, `fnc_radioSetChannel`; `devices` `fnc_netChannels`, `fnc_radioChip`, `fnc_radioRowsDraw`, `fnc_overlayRadioRows` |
| Mission files: `draw.hpp` is `layers.hpp` (map layers), `colours.hpp` is `theme.hpp` (themes); class names stay | `mission/tac/bft/` |
| Mission files kept simple (user, 2026-12-20: "kiss", "make a config file", "why are you setting ears"): `description.ext` one line, `tac\bft\config.hpp` lists the files; `layers.hpp` names only, who is on a layer is built in; radio set-ups channels only (name, frequency, start channel), no ear or volume. Layers two ways: a leader's mark reaches everyone on the layer, anyone else's his squad and the leaders on it | `mission/`, `draw` `fnc_channels`, `fnc_canRead`, `fnc_leads`; `common` `fnc_radioPlan`; `radio_tfar` and `radio_acre` `fnc_planSet` |
| Map layers without roles (user, 2026-12-20: "there is no role set up in bft", "its a subscribe thing"): SQUAD the squad, every other layer the side, followed by turning it on in LAYERS; a leader is his group's leader; the rules `leader`, `hq`, `role:`, `skill:`, `var:` are gone | `draw` `fnc_ruleMatch`, `fnc_leads`, `CHANNELS_DEFAULT`; `mission/tac/bft/layers.hpp` |
| Anyone of the side may change a mark, its layer too, unless it is LOCKED (user, 2026-12-20: "can every one"); the owner and admins always | `draw` `fnc_canEdit` |
| No role flags (user, 2026-12-20: "there is no"): `isLeader` is the group's leader from the game everywhere, `isPilot` and `isJFO` are not read ("there is no is jfo"): the admin panel's JFO skill and the `firesGate` setting are gone, anyone may call CALL FOR FIRE and CAS | `app_squad` `fnc_app`, `app_adminpanel` `SKILLS`, `fnc_cltLocal`, `fnc_skillsOf`, `bft` `fnc_menuActions`, `firesGate`, `c2` `fnc_canEdit`, `fnc_canDrawAir`, `messaging` `fnc_srvThreadFor`, `fnc_tagMatch`, `tacpad` `fnc_composePicker`, `fnc_readerQuickTiles` |
| Radio set-up keeps the channel a radio is on (user, 2026-12-20: "don't do that"): no `channel`, no `additional`; it sets only names and frequencies | `radio_tfar` and `radio_acre` `fnc_planSet`, `common` `fnc_radioPlan`; `mission/tac/bft/radio/` |
| Every setting to CBA (user, 2026-12-20: "moving all the settings to cba"; `docs/new/SETTINGS_CBA.md`): the 83 mission values, 6 layer names, MSG nets (`namedBoxes`), radio default + 4 presaves as text lines, 2 themes, 5 card slots (class name + code read with `parseSimpleArray`). Values read after `CBA_settingsInitialized`. `settings.hpp`, `tac\bft` and `fnc_cfgLoad` gone; a mission needs only `cba_settings_hasSettingsFile = 1;` for a settings file | every addon's `initSettings.inc.sqf`; `common` `fnc_radioPlan`, `fnc_radioLine`; `draw` `fnc_channels`; `messaging` `fnc_loadTemplates`, `fnc_netNames`; `tacpad_apps` `fnc_missionSchemes`; `mission/` |
| RPT 0.1.0.55 (user, 2026-12-20: "look at the rpt and fix issues"): 110 errors from TFAR `fnc_radiosList` - the device chips passed `[_unit]` where TFAR takes the unit; `fnc_lrRadiosList` the same | `common` `fnc_netRadios` |
| MSG editor removed, ADMINS kept (user, 2026-12-20: "keep admin"): SETTINGS > ADMIN MSG TEMPLATES and MISSION FILE, the Zeus TAC//BFT button, the server's changed-card store (`srvCard`, `cltCard`, `cardsLoad`, `cardText`), the `app` card source, BFT admins (`bftAdmins`, `canSetUp`, `senderCanSetUp`, `setupSource`). Cards: built-in, the 5 CBA slots, a PAC | `app_admin`, `app_adminpanel`, `messaging`, `common`, `tacpad_apps` |
| No roles anywhere (user, 2026-12-20: "there are no roles in bft"): `c2` `canDrawAir` (air measures = `canEdit`), PILOTS / JFO tags, role words in `tagMatch`, `messaging` `roleNets` and box roles, `tacpad_apps` `roleTiles` and `tileUngated`. Kept: the MY ROLE first-boot preset (keys and apps), ACE traits, `isISR`, a PAC's skills shown | `c2`, `messaging`, `tacpad_apps`, `app_arty`, `app_medic`, `devices` |
| Back to mission config files (user, 2026-12-20: "ok lets move back to having config files", "Both, old rule"; a CBA text box is one line): CBA keeps only the player tabs and the admins. `common` `fnc_cfgLoad` / `fnc_cfgValue` restored from release 0.1.0.53; 27 `CfgTacbft.hpp` (101 values); radio from `CfgTacbftRadio` (Default + any number of Presaves, mod ships SQUAD 1-3); cards from `CfgTacbftCards` (class per card, no slot limit); template `mission/` (description.ext one include, tac/bft/bft.hpp, settings.hpp generated from the defaults, radio.hpp, cards.hpp). Design SETTINGS_CONFIG.md | `common`, every addon with mission values, `mission/`, docs |
| Admin panel SKILLS moved to TAC-UNIT (user, 2026-12-20: "yes move skills to unit"): `fnc_tabSkills`, `fnc_skillsOf`, the SKILLS define and the skills verb gone from `app_adminpanel`. In its place a slot for other mods' tabs, `CfgTacbftAdminTabs` (label, function), three tabs a row; TAC-UNIT's roster adds QUALS. RTO dropped (nothing read it) | `app_adminpanel` |
| Drone contacts, the jammed link and intel marks out of TAC-BFT (user, 2026-12-20: "they never should of been in bft"): `bft` `droneScan`, `droneMark`, `droneType`, `setLinkState`, the drone settings and keybind, drone rows in the map draw; `messaging` `linkState` and `linkProvider` (no send gate, no LINK DEGRADED / NONET in the composer and reader); `common` `renderIntelCircle`, `renderIntelIcons`, `isISR` and `isrVariable`, `setDatalink`, the Eden drone faction list and class picker (`edenDroneFaction*`, `edenClassPick*`, `listClasses`, `main` `CfgEdenDrone.hpp`). Kept: the BFT link dot - white, green, red (no device) | `bft`, `messaging`, `common`, `main`, `tacpad`, `tacpad_apps`, `mission/` |
| Clean-up (user, 2026-12-20: "clean it up"): other mods' work and dead code out of TAC-BFT. SPECTRUM: drone flying in `devices` (`uav*`, its tick, vars and defines; the tablet key no longer releases a drone), the threat board (`contact*`, `boardDebug`). TAC//ALIVE: `aliveLoaded`, `groundFor`, `taorGate`, `settlements`, `hostileCommander`, `sideFaction`, `enemySide`, `playerSides`, `sideOfFaction`, the civilian presence FSM fix, `messaging` `srvForward` and `aliveReports` / `aliveLocality` / `sitrepMarkerType`, `bft` `friendlies` and Show virtual friendlies. FIRES: `fireBarrage`, `onBarrage`. AI: `lambsOff`. VOIP / PAC: the secret store (`secret*`). Dead: parachutes, 20 unused helpers, `modal` and RscModal, the HUD move dialog, `c2` `boardOptions` / `srvSaveToOrder`, `app_adminpanel` `combo`, the Eden module categories, the empty attribute category, the Eden menu's JMSB wiki link. Kept: `artyGroups` (ARTY tile), the alert bus (TIMER, Hatchet), the RF soft reads (TAC-VOIP's mesh) | `common`, `devices`, `bft`, `messaging`, `c2`, `app_adminpanel`, `main`, `mission/` |
| Removed: the chip settings `radioChip1`-`8` and SETTINGS > RADIO; the ACE self menu's Radio Setups (setups only on the RADIO app); `netSetChannel`, `netChannelSet`, `netChannelPage`, `radioPlanStart`, ACRE `secondRadio` / `secondChannel` | `devices`, `common`, `tacpad`, `radio_acre` |

**2026-12-15, MongoDB (user: "the bft needs a mongo option"; it keeps admin card changes, TAC-Web set-ups and live mission state).** Not run in game. The extension tested outside Arma against MongoDB 7 (`addons/db` README, Tested).

| What | Where |
|---|---|
| Server-only extension, Rust, from ghost's `ghostd_pacdb`: MongoDB only, tagged requests, a TAC-Web reader. Connection string from `TACBFT_MONGO` or `tacbft_db.json` on the server's machine, never a setting | `extensions/tacbft_db`, `tacbft_db_x64.dll` / `.so` in the mod |
| New addon: get, put, the callback; a TAC-Web set-up read and given to every machine (settings TAC-Web set-up, TAC-Web database) | `db` |
| Admin card changes: database first, profile as before and as fallback; a change refused until the set is in | `messaging` `fnc_cardsLoad`, `fnc_srvCard` |
| Drawings: database first, profile as before and as fallback; nothing placed until they are in | `draw` `fnc_srvLoad`, `fnc_srvLoadRows`, `fnc_srvSave`, `fnc_srvItemSave` |
| C2 measures and boards kept (new; only with a database) | `c2` `fnc_srvStateLoad`, `fnc_srvStateSave`, `fnc_srvMeasureSave` |
| A TAC-Web set-up in the mission file's place: nets, radio plan, drawing channels, colour sets, cards | `messaging` `fnc_netNames`, `common` `fnc_radioPlan`, `draw` `fnc_channels`, `fnc_channelLayers`, `tacpad_apps` `fnc_missionSchemes` |

O4's "in Mongo when one is attached" for workspaces is still to come: workspaces are not built.

**2026-12-13, nine screenshot notes.** Not run in game.

| What | Where |
|---|---|
| Colour sets from the mission file, with button colours; space round them in COLOUR | `tacpad_apps` `fnc_missionSchemes`, `fnc_appSettings`; MISSION_FILE.md |
| MSG: the window ground is made again on every redraw (NET ALL left a blank pane) | `tacpad` `fnc_readerGround`, `fnc_readerDraw` |
| MSG: ON NET under the traffic, scrolled | `tacpad` `fnc_readerRoster` |
| DRAW: DRAW ON LAYER over the colours; only layers he may draw on, reads and has on | `draw` `fnc_bar` |
| NAV: 4 pixels, Ghost orange; settings Active leg and Remaining legs | `draw` `fnc_navDraw`, `fnc_navColours` |
| C2 board: titles on two lines; fitted text keeps 5 percent spare; a change drawn when the server answers; the host publishes a copy | `c2` `fnc_appBoard`, `fnc_boardWait`, `fnc_srvBoardPublish`; `tacpad` `fnc_retext` |
| RADIO: with a plan or a PAC only admins set a frequency or load a setup | `common` `fnc_canSetRadio` |
| MY STATUS: centred, off MENU and the keys, as tall as it needs, a note shown on MEMBER | `app_squad` `fnc_status`, `fnc_member`; pane `small` |
| SETTINGS > ADMIN in the widest pane | `tacpad_apps` `SETTINGS_STRETCHED` |

**2026-12-13, the Hatchet H-60 bridge.** New addon `hatchet`: taskings on the JVMF page, the pilot's answers back, the BFT on the map page, advisories, route, camera and laser spot. DESIGN_HATCHET_BRIDGE.md. Hooks other addons can use too: `tacbft_messaging_elsewhere`, `tacbft_devices_overlayHiders`, `tacbft_draw_navSends`, `tacbft_draw_fnc_dropPoint`. Not run in game.

**2026-12-13, the flight apps (owner: separate apps, units user defined, helicopters and fixed wing, Hatchet after).** New addons `flight`, `app_state`, `app_airboard`, `app_task`, `app_airspace`, `app_threat`. What they do: DESIGN_FLIGHT_APPS.md. AIR is a default net, and CAS has four new reply cards. Not run in game.

**2026-12-08, MEDIC app for ACE, KAT or ACM (user: "need the medic app for ace, kat, and acm. it will only be one of the 3") in TAC-BFT.** New addon `app_medic`, ported from ghost `medic`. `hemtt check` clean, no hints (802 SQF); `hemtt build` done, 23 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| `fnc_system` picks ACM, KAT or ACE alone once at preInit; every read branches on it | `app_medic` |
| KAT reads added: SpO2 off the blood gas, breath rate, blood type, local blood volume, airway, chest, cardiac arrest rhythm, pulse oximeter / AED X as source, temperature. Names read off KAM `dev-Tomcat` | `fnc_spo2`, `fnc_respRate`, `fnc_bloodType`, `fnc_bloodVolume`, `fnc_readAirway`, `fnc_readChest`, `fnc_readRhythm`, `fnc_readVitals`, `fnc_readStatus` |
| ACE alone: airway, chest, rhythm and RR say NOT IN ACE MEDICAL; a breathing hand check records nothing | same |
| Host watch HUD / ECOTI calls go through `OPTFUNC` (no such addon in TAC-BFT) | `XEH_postInit`, `fnc_aitrOn` |
| SQUAD member page reads `tacbft_app_medic_*` (was `tacbft_medic_*`) | `app_squad` `fnc_member`, `tacpad_apps` README |

**2026-12-07, jamming, hacking, drones and all EW removed; apps from other mods (user: "remove jamming and hacking, and anthing ew make sure the bft mod is able to accept apps form other mods", "remove also drones", TIMER: "it should be stand alone") in TAC-BFT.** `hemtt check` clean, no hints (765 SQF); `hemtt build` done, 22 PBOs. TAC-VOIP: no references to anything removed. Not run in game. Not synced.

| What | Where |
|---|---|
| Addons deleted: `app_drones`, `app_jamming`, `app_hack`, `app_scanner` (the EW scanner, read the hacking scanner), `app_intel` (files a hack recovered). Their originals are still in the hosts' `tacpad_apps` | `addons/` |
| BFT: no EW GPS (spoofed / denied positions), no GPS-denied blackout, no jamming cut on drone contacts. The red link and the data-denied picture stay, fed by the hook below | `bft` `fnc_drawMembers`, `fnc_trackTick`, `fnc_getGroupPosition`, `fnc_draw`, `fnc_linkUpdate`, `fnc_droneScan` |
| Messaging link state: the jamming read and the `ewLink` setting removed. `tacbft_messaging_linkProvider` (code returning [state, factor]) lets another mod degrade or deny the link; without one the link is ONLINE | `messaging` `fnc_linkState`, `initSettings` |
| Devices: JAM and DRONES status cells and icons, the walking map's drone marks and EW jammer layer, the GPS pill, NO FIX / SUSPECT on the grid removed. `overlayGrid` returns the grid text (callers updated). Receive-only R now reads voice's radio silence (`tacbft_voice_blocked`, `fnc_radioSilent`) instead of EW's EMCON | `devices` |
| Compose / reader / TIC / CAS: "where I am" is the player's position, not EW's GPS | `tacpad` `fnc_autoCas`, `fnc_composeCard`, `fnc_composePane`, `fnc_composeToSupport`, `fnc_readerQuick`, `fnc_sitrepAfterTic`; `tacpad_apps` `fnc_ticSend` |
| Wrist: no EW drone dots on the ring ("Ring: enemy drones" setting removed), no EW GPS | `wrist` `fnc_ringData`, `fnc_renderRing`, `fnc_screenData`, `fnc_here` deleted |
| TIMER alarms are its own, per player: arm, ring (notification and a beep for 15 s), silence, delete. They were the hacking addon's server roster | `app_timer` `fnc_alarmAdd`, `fnc_alarmDelete`, `fnc_alarmRing`, `fnc_alarmSilence` |
| APPS FROM OTHER MODS: `CfgTacbftApps` (config; any mod adds a class: displayName, menu, key). MENU, the device app keys (Addon Options and SETTINGS > KEYS) and the key hints read it (`tacbft_tacpad_fnc_appConfig`, `tacbft_devices_fnc_appKeyChoices`). RANGE CARD and ATRAGMX now declare themselves there | `tacpad` `CfgTacbftApps.hpp`; `docs/new/APPS_FROM_OTHER_MODS.md` |
| App key defaults: key 4 SETTINGS as before; keys 7 and 8 (were DRONES, INTEL) now None | `devices` `initSettings` |
| Kept: BFT drone contacts (a BFT map layer, not the app) and the UAV flying backend (`uav*`, used by host CAS and dtvd) | |
| At sync: these files replace the hosts' copies, which read the hosts' EW. Host EW then reaches TAC-BFT only through the hooks (`linkProvider`, `tacbft_voice_blocked`, `setLinkState`, `overlayProviders`) | |

**2026-12-12, radio board for TFAR and ACRE in TAC-BFT.** `hemtt check` clean, no hints (892 SQF). Not run in game. Not synced.

| What | Where |
|---|---|
| One board for both voice mods, in place of the frequency board: power, frequency and SET, channel - / + (and typed), volume - / +, ear L / BOTH / R, ACTIVE, SPEAKER | `tacpad` `fnc_radioBoard`, `radioPress`, `radioInput`, `radioRefresh`; `freqBoard` deleted |
| It is read every second and drawn again when something changed elsewhere | `tacpad` `fnc_radioRefresh` |
| Saved setups, 12 by name, in the player's profile, matched by radio type (ACRE) or by order, active first (TFAR). LAST is written when the board closes after a change | `tacpad` `fnc_radioSetups`, `radioSetupSet`, `radioSetupLoad` |
| ACE self menu, Radio Setups: load a setup; TFAR also SR or LR alone (removed 2026-12-20: setups only on the RADIO app) | `tacpad` `fnc_radioSetupActions` (deleted) |
| ACRE: KEY 1-3, a taken key swaps. PRC-77, SEM 52 SL and SEM 70 are tuned by frequency, not stepped | `radio_acre` |
| TFAR: every radio carried, the second channel, POWER. The encryption code is not saved | `radio_tfar` |
| Task Force Radio Standalone: MUTE MIC and MUTE SOUND. Every TFAR call used was compared with its source | `radio_tfar` `fnc_read`, `fnc_act` |
| Who is talking, with TFAR or ACRE: the map marks in the RADIO pane, the squad list's TX / VOX, the talking box, the BFT's rings | `common` `fnc_netTalkers`; `devices` `voiceTalkers`, `overlayTalker`; `bft` `draw` |
| Neither mod says which of your radios a man is heard on, so his line reads "radio" | |
| Not checked: in game, all of it; whether the board fits the side pane well | |

**2026-12-07, ACRE frequency band checked per radio in TAC-BFT.** `hemtt check` clean, no hints (809 SQF); `hemtt build` done, 27 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| SET refuses a frequency outside the radio's band, read from ACRE's own config (`acre_arsenalStats_frequencyMin` / `Max` on the base class, read in ACRE2's source): PRC-152 / 117F / 148 30-512 MHz, PRC-77 30-80. Message "Not a frequency: X. This radio takes A to B MHz." | `radio_acre` `fnc_setFrequency`, `script_component.hpp` |
| ACRE's config gives the SEM 52 SL and SEM 70 a 46 kHz floor (46e3), so for them only the 65.975 MHz top is a real check. Step size (5 / 6.25 kHz) not checked | |

**2026-12-06, the ghost Vector designator brought in (user: "the ghost version of the ace vector needs brought in to tac-bft") in TAC-BFT.** `hemtt check` clean, no hints (809 SQF); `hemtt build` done, 27 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| New addon `vector`, from `ghost_equipment`'s Vector parts: the two designators (NVG/TI, NVG), their ground items, 3 in `ACE_Box_Misc`, the optics with the laser icon, ACE Arsenal Extended model | `vector` `CfgWeapons`, `CfgVehicles`, `RscInGameUI`, `XtdGear` |
| Ctrl+Shift+M target marker (global, server-checked 3D name) and Ctrl+Shift+T personal waypoint, unchanged behaviour; ghost notify/common calls go to `tacbft_notify` / `tacbft_common` | `vector` `fnc_vectorTarget`, `fnc_placeTargetMarker`, `fnc_placeWaypoint`, `fnc_srvMarker3D`, `fnc_show3DMarker` |
| Picks, not checked with the user: display names "[TAC] ..."; settings under TAC-BFT - Tablet & Map > Vector; keys under TAC-BFT. The marker stays an engine marker, not a BFT draw item | |
| Left out: rebreather, wetsuit, fortify, arsenal (not Vector). Ghost keeps its own copy until the sync; both loaded at once gives two sets of Vector items and the same default keys | |

**2026-12-06, walking boot screen over the map (user: "the phone boot up was hidden behind the map") in TAC-BFT.** `hemtt check` clean, no hints (801 SQF); `hemtt build` done, 26 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| The walking view's map control drew over the boot screen. The map is now hidden until the boot ends, then the next tick shows it. Every walking device (phone, side panels, flight phone) | `devices` `fnc_overlayDraw` (overlayMap shown only after GVAR(bootUntil)) |
| Not checked: in game; whether the tablet's boot has the same problem (the user reported the phone) | |

**2026-12-06, the marker's CONTROL moved to the top of the bar (user: "i do not see on the bft marker tool to set the control measures") in TAC-BFT.** `hemtt check` clean, no hints (801 SQF); `hemtt build` done, 26 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| The CONTROL drop-down was last on the MARKER panel, under DESTROYED, only on icon tabs, and the icon grid's height did not leave room for it: it fell past the bar's foot | `draw` `fnc_bar` |
| Now it is right under the tabs, on every marker tab; the icon grid takes what is left | `draw` `fnc_bar` |
| Not checked: in game | |

**2026-12-06, tablet key hints on hover (user: "can the hints for the buttons only show on mouse over the buttons") in TAC-BFT.** `hemtt check` clean, no hints (801 SQF); `hemtt build` done, 26 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| On the tablet a key's hint label shows only while the mouse is on that key's frame button; none otherwise | `devices` `fnc_keyButtons` (MouseEnter / MouseExit), `fnc_hintDraw` |
| Walking devices have no cursor: their hints show as before | |
| Not checked: in game; whether MouseEnter / MouseExit fire on the see-through key buttons | |

**2026-12-06, TFAR calls fixed against TFAR's source in TAC-BFT.** `hemtt check` clean, no hints (801 SQF); `hemtt build` done, 26 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| Bug: the long-range channel key (Ctrl + F1-F8 on LR) called `TFAR_fnc_setLrChannel` with object and id as two arguments. TFAR takes the radio as one [object, id] array, so the call did nothing | `common` `fnc_netSetChannel` |
| Bug: the TFAR app's long-range SET had the same fault with `TFAR_fnc_setLrFrequency` | `radio_tfar` `fnc_setFrequency` |
| SET now does what TFAR's own screens do: comma as decimal point; short range 30-512 MHz, long range 30-87 MHz, else a notice; rounded to one decimal and written as TFAR writes it ("43.5", "50"), so it matches frequencies set on TFAR's screens. Before, "43.50" would not have matched "43.5" | `radio_tfar` `fnc_setFrequency`, SR_/LR_FREQ_*, FREQ_ROUND |
| Checked, no change: activeSwRadio, activeLrRadio, getSw/LrChannel (0-based), getSw/LrFrequency, getSw/LrStereo (0 both, 1 left, 2 right), setSwChannel, setSwFrequency, the OnTangent event ([unit, radio, 0 SW / 1 LR, additional, down]; objNull = every unit) | `common` `fnc_netState`, `XEH_postInit`, `radio_tfar` `fnc_app` |
| Not checked: in game | |

**2026-12-06, ACRE app fixed against ACRE2's source in TAC-BFT.** `hemtt check` clean, no hints (801 SQF); `hemtt build` done, 26 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| Bug: SET called `acre_api_fnc_setupRadios` with the MHz. For every radio but the PRC-77 and SEM 70 a single number there selects a channel, so typing 43.5 picked a channel. Now each radio is set the way ACRE's own screens do it: PRC-152 / PRC-117F the `channels` state, PRC-148 / SEM 52 SL `setChannelData`, PRC-77 / SEM 70 `setupRadios` with [MHz, kHz] | `radio_acre` `fnc_setFrequency`, BASES_* |
| Bug: the frequency shown was the preset's, not the radio's. Now the radio's own current channel data (`getCurrentChannelData`, field `frequencyTX`, filled by every radio) | `radio_acre` `fnc_app` |
| PRC-343 and BF-888S have fixed channels (their `setChannelData` does nothing): no box, FIXED CHANNELS | `radio_acre` `fnc_app`, `tacpad` `fnc_freqBoard` (code {} = no box) |
| ACRE marks `acre_sys_data_fnc_dataEvent` Public: No; only the tuned sets use the public API | |
| Checked, no change: the other ACRE calls (`setRadioChannel` / `getRadioChannel` 1-based, `getCurrentRadio`, `setCurrentRadio`, `isBroadcasting`, `getRadioSpatial` LEFT / RIGHT / CENTER) match ACRE's API | `common` `fnc_netSetChannel`, `fnc_netState`, `fnc_netSetActive` |
| Not checked: in game; band and step checks (ACRE's PRC-148 menu takes 30-512 MHz in 5 or 6.25 kHz steps; this takes any number above 0) | |

**2026-12-06, step 11 (the other apps, each its own addon, with small views) built in TAC-BFT.** `hemtt check` clean, no hints (801 SQF); `hemtt build` done, 26 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| Nine apps out of `tacpad_apps`, one addon each (O29), 37 files moved. Same app ids, tiles and keys | `app_weather`, `app_timer`, `app_arty`, `app_scanner`, `app_drones`, `app_jamming`, `app_hack`, `app_intel`, `app_squad` |
| Function names: the app is `fnc_app`, the rest drop their prefix (`artyGun` is `tacbft_app_arty_fnc_gun`, `appDronesData` is `tacbft_app_drones_fnc_data`, `timerState` is `tacbft_app_timer_fnc_state`) | each addon's `XEH_PREP.hpp` |
| Kept in `tacpad_apps`: SETTINGS, LOG, MENU, the panels (the squad rail too), the page kit, the tile system, the setting helpers, C2 cells, TIC, RF quality, the RADIO / MSG / PAC / LOG tiles. 39 functions | `tacpad_apps` |
| Tiles: each moved app gives its own through the provider hook, moved out of `fnc_tileData` word for word. `TILE_CHOICES` keeps the order and names. INTEL was built after the role gate, so it is ungated, as before | `fnc_tile` in each, `tacpad_apps` `fnc_tileData` |
| Small views (7.3). DRONES, JAM, HACK, WEATHER: the tile drawn large, as before. TIMER: the tile, and UP starts / stops the stopwatch (hint START / STOP). SQUAD and SCANNER: new pages with their own view (they have no tile). SQUAD's filter SQUAD / PLATOON / ALL on UP / DOWN. ARTY and INTEL: no page; their tiles stay on the band | `app_timer` `fnc_pageKeys`, `app_squad` and `app_scanner` `fnc_page`, `fnc_pageView` |
| Walking pages take three new hooks: pages without a tile, tiles without a page, a page's own UP / DOWN keys and their hints | `devices` GVAR(pageProviders), GVAR(pageNone), GVAR(pageKeys), `fnc_pageTiles`, `fnc_overlayButton`, `fnc_hintWords` |
| Defines the app addons share with `tacpad_apps` (tile colours, key/value list, board numbers) are in one include; app-only defines moved with their apps; the weather glyphs moved to `app_weather` | `tacpad_apps` `shared.inc.hpp` |
| Settings keep their names: ARTY's three are `tacbft_tacpad_apps_artyMrsi`, `_artyMrsiGap`, `_artyGunRange`, defined in `app_arty`. Kept names on units and controls: `pageData`, `squadSelected`, `ace`, `radio`. App-only state moved to the new addons (timer, alarm, ARTY target and fix, INTEL folder, HACK log, squad draft and folds, the boards' UI state) | |
| Callers: `devices` (the drone marks read `tacbft_app_drones_fnc_data`), `tacpad` `fnc_registerApp` example | |
| Changed: SQUAD and SCANNER pages are new on the walking devices, so their app keys now open a page (before: nothing). ARTY and INTEL lose their walking page. The squad table's 90 % WIA line is a define | |
| Sync: the sync tool does not delete, and needs `--add-addons` for the nine new addons. ghost, jmsb and DIVINER delete the 37 old `tacpad_apps` files, their PREP lines and `tacpad_apps/data/weather` by hand | |
| Not checked: anything in game; the SQUAD and SCANNER line count on the phone at large text sizes; PLATOON without `tacbft_players` (shows his own squad) | |

**2026-12-06, step 13 (templates and quick replies) built in TAC-BFT.** `hemtt check` clean, no hints (760 SQF); `hemtt build` done, 17 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| Templates read at a glance (9a): the message renderer has a compact form, one line per filled item, `LINE - info`, no gaps | `messaging` `fnc_render` (argument 3) |
| Walking MSG page: the pick's newest message in that form, at most 4 lines, once its thread is fetched. The page never fetches on its own (a fetch marks the thread read) | `devices` `fnc_overlayMsg`, MSG_PAGE_BODY_LINES |
| Quick replies on the walking devices: Shift + F8 on the MSG page puts the picked thread's replies on F1-F4, Shift + F7 takes them down. The strip reads REPLY and the subject; Shift + F5 / F6 page; two replies go on Left / Right like any yes / no; one press sends, then the strip comes down. The foot of the page says SHIFT + RIGHT: REPLY | `devices` `fnc_msgReply`, `fnc_msgThreads`, keybinds `replyOpen` / `replyClose`, settings row |
| Which replies (open in 9a): the same tiles the tablet shows under that thread (`readerQuickTiles`: the asset's question, the support row, the card's replyableWith, only what the server would take), the ones a key can do (file, compose, task). So the two never differ, and nothing new was chosen | `tacpad` `fnc_askThread`, `fnc_askItems`, `fnc_askKey`, ASK_MODE_THREAD |
| Shift + F8 / F7 (were unused, 3.3) for reply on / off; F1-F4 are the replies while the strip is up, as for an asset's question | |
| A thread an asset's question already holds keeps that question and its answers: no second strip. A FLASH question on another thread still comes first | `fnc_askThread`, `fnc_askList` |
| Not checked: a thread fetched from the walking page also marks it read (`messaging` `fnc_cltThread`); `readerQuickTiles` with a thread the tablet never opened | |

**2026-12-06, step 12 (ACE apps) built in TAC-BFT.** `hemtt check` clean, no hints (774 SQF); `hemtt build` done, 17 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| ARTILLERY TABLES (in `app_arty` since 2026-12-13, its RANGE TABLES tab). The range table of the gun ARTY uses: charges across the top, one row every 250 m with low / high angle elevation (mils) and time of flight. ARTY's solver (ACE's). Kept per gun type and magazines. There only with ACE's artillery tables | `app_arty` `fnc_appTables`, `fnc_table` |
| ARTY and ARTILLERY TABLES are one app with two tabs (2026-12-13) | `app_arty` `fnc_app`, `fnc_appCalc`, `fnc_appTables`, `fnc_table` |
| RANGE CARD, its own addon. The primary weapon's card: one row every 50 m from 100 m, elevation, windage for 4 m/s, lead for 1 m/s, in mils. ACE's own range-card solver, fed the way ACE's range card feeds it (read from ACE's source), at 15 C | `app_rangecard` `fnc_app`, `fnc_card`, `fnc_gunData` |
| ATRAGMX, its own addon. One solution at a typed range, wind, wind o'clock and target speed: elevation, windage, lead (mils), time of flight, remaining velocity. ATragMX's own solver, fed from the weapon, not from ATragMX's gun profiles (their memory layout is not documented). 15 C, level shot, stability factor 1.5 | `app_atragmx` `fnc_app`, `fnc_solve` |
| The three are in the MENU after PAC, when loaded | `tacpad_apps` MENU_APPS_NO_TILE |
| Not checked: anything in game; the first-open time of a long-range gun's table; the latitude ATragMX reads (`ace_common_mapLatitude`, only counts with Advanced Ballistics on) | |

**2026-12-06, step 9 (radio apps) built in TAC-BFT and TAC-VOIP.** TAC-BFT: `hemtt check` clean, no hints; `hemtt build` done. TAC-VOIP: `hemtt check` clean (163 SQF), `hemtt build` done, 4 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| One RADIO app per voice system (O28), each its own addon, on the RADIO key, tile and hints. The frequency board: each radio's name, channel and frequency, a box to type a new frequency, SET or Enter | `tacpad` `fnc_freqBoard` |
| TFAR: active short-range and long-range radio. There only with TFAR | `radio_tfar` |
| ACRE: the radios carried, the active one first. There only with ACRE | `radio_acre` |
| TAC//VOIP: the board moved to TAC-VOIP (O27), as `app_voip` (PBO `tacbft_app_voip`). 19 files moved. The app id `radio` and the title are unchanged; it registers only when TAC-VOIP's voice is loaded | TAC-VOIP `addons/app_voip` |
| Two voice systems loaded at once: an RPT error and a notice | `common` `XEH_postInit` |
| The calling helpers and the devices' calling UI moved to TAC-VOIP the same day (below, "calling moved") | `tacpad_apps`, `devices` |
| Sync: the sync tool does not delete. ghost, jmsb and DIVINER keep the 19 old tacpad_apps radio files until they are removed there | |
| TFAR and ACRE: fixed later the same day against their source (entries above) | |

**2026-12-06, step 9 (calling moved, O27) built in TAC-BFT and TAC-VOIP.** TAC-BFT: `hemtt check` and `hemtt build` done, 17 PBOs; the one help hint it left, in `tacpad` `fnc_askThread.sqf`, is fixed: check clean, no hints (760 SQF). TAC-VOIP: `hemtt check` clean (190 SQF), `hemtt build` done, 4 PBOs. Not run in game. Not synced.

| What | Where |
|---|---|
| TAC-BFT holds no calling. 17 files moved to TAC-VOIP's `app_voip`: from `tacpad_apps` `radioDial`, `radioGroup`, `radioCanAdd`, `radioQuick`, `radioRole`, `callFeed`, `callFeedUnit`, `callCamFlip`; from `devices` `callCorner`, `tabletCall`, `callWindow`, `voiceAction`, `voiceAnswer`, `voiceAnswerKey`, `voiceDeclineKey`, `voiceCamKey`, `voiceLine` | TAC-VOIP `addons/app_voip` |
| The places TAC-BFT keeps for calling ask a hook TAC-VOIP fills at postInit; with nothing registered there is no calling UI (no CALL button, no call strip, no window, no RING cell, no ring keys) | `tacpad` `GVAR(callHooks)` (ids in `XEH_preInit`) |
| The small RADIO app is NETS plus the tabs addons add; CALLS and MANAGE are TAC-VOIP's | `devices` `GVAR(radioPages)` |
| Other addons' keys on the tablet, and their rows on SETTINGS > DEVICE KEYS | `devices` `GVAR(tabletKeys)`, `GVAR(keyRows)` |
| Answer / decline / call camera: TAC-VOIP's keybinds under the old ids (`tacbft_devices_answerKey`, `_declineKey`, `_callCamKey`, category TAC-BFT), so binds survive; no default; its `XEH_preInit` clears the old F7 / F8 defaults as `devices` did | TAC-VOIP `app_voip` |
| Call picture settings moved and renamed (`tacbft_app_voip_callFaceDist`, `_callViewAhead`); saved values reset | TAC-VOIP `app_voip` |
| Kept in TAC-BFT: `radioRfNodes`, `radioRfQuality` (RF, not calling); `tacpad` `readerCallUnits` (the thread's people in game; the reader's CALL needs the "dial" hook); `NET_KIND_RING` and the call strip's control (places); `fnc_hintWords` still reads `tacbft_devices_callCtrls`, which TAC-VOIP's window sets | |
| Sync: the sync tool does not delete. ghost, jmsb and DIVINER keep the 17 old files and their PREP lines until removed there | |

**2026-12-06, step 10 (C2 with controls and filters) built in TAC-BFT.** `hemtt check` clean, no hints; `hemtt build` done. Not run in game. Not synced.

| What | Where |
|---|---|
| Filters (O45): GROUND PLATOON, GROUND SQUAD, ALL GROUND, AIR, EVERYONE, a row on the LIST tab. Air = the type is on the airspace layer. Platoon = owned by the player's platoon or a squad in it. Kept in the profile | `c2` `fnc_filterMatch`, `fnc_appList`, FILTERS |
| Small-device C2 page (7.3): C2 and the filter, the measures that pass nearest first with distance and bearing, the count. Carried filter from 16:10 | `c2` `fnc_pageView` |
| Walking pages take an app's own small view where it registers one (app id -> lines); MSG's thread list moved onto it. Step 11 uses the same hook | `devices` GVAR(pageViews), `fnc_overlayPage` |
| MAP AND DRAW: the control is picked from a drop-down (was a grid of chips that the 70 types would overflow); the hover is its meaning. Map, BFT lines and markers reach C2 through controls (step 7) | `c2` `fnc_appDraw` |
| The board is not filtered: it is the plan's columns. Reading of "keep as is" | |

**2026-12-06, step 8 (MSG, COMMS merged in) built in TAC-BFT.** `hemtt check` clean, no hints; `hemtt build` done. Not run in game. Not synced.

| What | Where |
|---|---|
| No COMMS app (O19). Its screen only showed a thread and handed NEW to the reader. The reader already sends, answers and composes. Removed with its registration | `tacpad_apps` `fnc_appComms` (deleted), `XEH_postInit` |
| Device key 1 (and any app key set to it) is TAC//MSG: it opens the reader, or closes it when it is up. Its hint says MSG, then CLOSE. The setting's value is now `msg`; a profile that saved `comms` falls back to the default (CBA; not checked) | `devices` SOFT_KEY_IDS, MSG_APP, APP_OPEN_AS, `fnc_softKey`, `fnc_hintWords` |
| Reader on 16:10 unchanged (O41). The ACK tab is now UNREAD (same filter: threads with unread messages) | `tacpad` `fnc_readerList` |
| Walking MSG page (16:7 and 3:5, 7.1): MSG and the tile's qualifier, then the threads newest first (precedence, subject, unread count; picked one marked), then the pick drilled down (subject, status, precedence, replies, claimed by, age, place). Up / Down move the pick (hints NEWER / OLDER). Read only | `devices` `fnc_overlayMsg`, `fnc_overlayPage`, `fnc_overlayButton`, GVAR(msgPick) |
| Not checked: line count fit on the phone's page at large text sizes | |

**2026-12-06, step 7 (dashboard, BFT mode, controls) built in TAC-BFT.** `hemtt check` clean, no hints; `hemtt build` done. Not run in game. Not synced.

| What | Where |
|---|---|
| Dashboard and BFT mode: kept as they are (O25, O32). Tablet, vehicle and the flight frame already switch between full (the dashboard with the live tiles, apps over the map) and BFT only (the map with the bar) per device class. Nothing changed | `bft` `fnc_mode`, `devices` `fnc_tabletBft` |
| The bar's TAG row is now a CONTROL drop-down (O22): NONE, then every control type the tool can carry. The current BFT view's types come first, then the rest. The hover is the control's meaning (7.2) | `draw` `fnc_bar`, `fnc_controls` |
| Owner's 7.2 list, all three groups, as measure types. 18 existing types got their meaning and the owner's names (LIMIT OF ADVANCE, AXIS OF ADVANCE, NAMED AREA OF INTEREST, RESTRICTED OPERATIONS ZONE; Rally Point short RLY). The other 52 are new. Release Point RP, LZ and PZ split, BSA and DSA split, obstacle belt / zone / restricted area split, ROZ only (2525C rows above). Pop-Up Point keeps PUP; Pull-Up Point has no short (still open) | `bft` `CfgMeasures.hpp`, `CfgMeasuresControls.hpp` |
| Points go on a marker (O21); lines on LINE / FREE; air corridors and direction / axis of advance on LINE; areas on SQUARE / CIRCLE. Air controls (2525C Aviation) are on the airspace layer with an optional altitude band | CfgMeasures draw[] / shapes[] |
| A marker with a control is a C2 point measure. C2 draws it with the marker's own icon, in the control's colour. A marker without one is not in C2. Its INFO modifiers are not drawn while C2 draws it | `draw` `fnc_srvC2`, `c2` `fnc_measureCheck`, `fnc_layerRows`, `bft` `fnc_drawPrepare`, `fnc_shapeDraw` (SROW_ICON) |
| Records keep the control under the key `tag`, so saved missions load | |
| New types' colours (ground blue, fires purple, sustainment and obstacles green, no-fire red, air cyan, air defence magenta), views, point icons. No trigger, not reportable, not a board column | `CfgMeasuresControls.hpp` |
| Not checked: whether a combo row's hover (lbSetTooltip) shows in the open drop-down | |
| The C2 app's own drawing list now offers the new types too. Its filters are step 10 | `c2` `fnc_appDraw` |

**2026-12-06, step 6 (boot screen) built in TAC-BFT.** `hemtt check` clean, no hints; `hemtt build` done. Not run in game. Not synced.

| What | Where |
|---|---|
| Over the device's screen: ghostOS with the ghost logo (`devices/data/ghost_logo.paa`, the ghost mod's 1024 logo) and Linux-like boot lines, then TAC//BFT, STARTING and a filling bar, then gone. Decoration only (O14, O42) | `devices` `fnc_boot`, BOOT_* |
| Once per life per device: the tablet's frame when it opens, each walking device when it first shows; again after a respawn (CBA `unit` player event; not checked in game) | `fnc_boot`, `fnc_onLoad`, `fnc_overlayPlace`, `XEH_postInit`, GVAR(booted) (O43) |
| Fixed length per device, same text everywhere: tablet, UAV, RDC, vehicle and flight frames 6 s; phone and flight phone 3 s; side and flight panels 4 s. Boot OS 65 %, starting screen 35 % | BOOT_SECONDS, BOOT_OS_SHARE |
| No key skips it: device keys and frame buttons do nothing until it ends | `fnc_softKey`, `fnc_overlayButton`, GVAR(bootUntil) |
| Not checked: whether a mouse click on the tablet's panels passes through the boot cover during the boot | |

**2026-12-06, step 5 (settings app) built in TAC-BFT.** `hemtt check` clean, no hints; `hemtt build` done. Not run in game. Not synced.

| What (O44: hard to find, hard to change, ugly or crowded) | Where |
|---|---|
| Seven sections in one order, each with a line saying what it holds: DEVICE, KEYS, DISPLAY, COLOUR, MAP & PANELS, LIVE TILES, MESSAGES & ALERTS. The old UI SIZE and TEXT SIZE pages are rows in DISPLAY; the reader and map tools rows are in MAP & PANELS | `tacpad_apps` `fnc_appSettings`, SETTINGS_SECTIONS |
| Every row the same shape: name left, value and control right. Switch: press the row. List: < >. Number: - +. Long list: drop-down. Forced by the server: LOCKED | `fnc_appSettings` |
| Rows scroll (Up / Down scroll them); a change keeps the scroll position | `fnc_appSettings`, GVAR(settingsScroll) |
| Frame laid out with the grid helper | `tacbft_tacpad_fnc_grid` |
| New: apps in the Left / Right cycle (O33). 2026-12-13: the player's own ordered list, and MORE's pages key by key, NONE allowed, in KEYS | `devices` `cycleOrder`, `moreOrder`, `fnc_appOrder`, `fnc_orderPick` |
| New: small device text size (O40), on top of the size the device picks; in DEVICE. Removed 2026-12-13: one text size everywhere (`tacpad` `fnc_fontH`) | `devices` `smallText`, `fnc_overlayRows` |
| Settings already added in steps 2-3 (basic hints, device keys on, F5-F8 apps) are in KEYS | `fnc_settingsRows` |

**2026-12-06, step 4 (grid layout helper) built in TAC-BFT.** `hemtt check` clean, no hints. Not run in game. Not synced.

| What | Where |
|---|---|
| `tacbft_tacpad_fnc_grid` [rect, spec] → cell name → rect. Spec is data: `design` [w, h] units, `cols` / `rows` tracks ([GRID_FR, share], [GRID_UNITS, n] or a plain share), `gap`, `pad`, `cells` [[name, col, row, colSpan, rowSpan]]. Fixed tracks take their units, shares split the rest; cells outside the grid warn and are skipped | `tacpad` `fnc_grid`, `fnc_gridTracks`, GRID_FR / GRID_UNITS |
| Same shape a player-built workspace will be stored in (section 6). Every workspace from step 5 on uses it | |

**2026-12-06, step 3 (hints) built in TAC-BFT.** `hemtt check` clean, no hints; `hemtt build` done. Not run in game. Not synced.

| What | Where |
|---|---|
| A label inside the screen beside every printed key, on the key's edge (right, left, or under it on the flight frame), one line high | `fnc_hintPlace`, HINT_* |
| Dynamic, always shown (walking, the device with the keys): a question's answers beside F1-F4; a yes / no beside Left / Right; Shift paging beside Up / Down when the answers run over a page. Bold text colour | `fnc_hintWords` |
| Basic, setting **Basic key hints** (on by default): tablet app keys name their app (CLOSE on the open one), Up / Down SCROLL, Left / Right the workspace each goes to (MOVE CALL while the call window is up). Walking: app keys the page (MAP on the shown one), Left / Right the page each goes to; Up / Down do nothing walking yet, so no hint. None while the RADIO app is open (it labels its keys) | `fnc_hintWords`, `initSettings` `hintsBasic`, SETTINGS > DEVICE KEYS |
| The quick-answer strip keeps the question and SENT; its answer list moved to the keys | `fnc_overlayAsk` |
| Tablet hints are laid after the panels and again when an app opens, so they stay on top | `fnc_onLoad`, `fnc_tabletTick` |
| The tablet's workspace list is one function, used by Left / Right and the hints | `fnc_workspaces` |
| HEMTT updated itself to 1.24.0 during this step. `.hemtt/lints.toml` `[sqf] enabled = true` then turned SQF checking off without an error (a deliberate syntax error passed). Removed; checks compile all 760 SQF files again | `.hemtt/lints.toml` |

**2026-12-06, step 1 (screens) built in TAC-BFT.** `hemtt check` clean, no hints; `hemtt build` done (`.hemttout/build`). Not run in game. Not synced to jmsb, ghost or DIVINER. Frame details: DESIGN_DEVICES.md section 6.

| What | Where |
|---|---|
| New frames in the game: tablet, vehicle, flight, phone, side, flight panels (left, right, arrows-only left and right). Generator writes the PAAs and frames.hpp | `tools/gen_devices.py`, `devices/data`, `devices/frames.hpp` |
| Exact canvases: 16:10 1600 x 1000, 16:7 1008 x 441, 3:5 600 x 1000. Bar values unchanged | `devices` TABLET_DESIGN_W, PHONE_DESIGN_W/H |
| Tablet panels (squad rail, talk chip, APS, right column) keep their design px widths on the wider screen | `devices` TABLET_RAIL ... TABLET_READER |
| Tablet, UAV, vehicle and flight frames share one screen size; the largest frame sets it | `fnc_layout`, SCREEN_MATCH |
| Textures drawn at their own shape (2:1 for phone and vehicle) | `fnc_frameAspect`, `fnc_layout`, `fnc_overlayLayout` |
| Vehicle tablet in an aircraft wears the flight frame | `fnc_frameClass`, `fnc_onLoad` |
| Flying view: the flight phone bottom centre (O34); with the dual setting two panels, frames by edge and Device keys on | `fnc_overlayDevices`, FLIGHT_PHONE_FRAME, FLY_FRAMES_* |
| Keys read by name with their edge (for the hint strips, step 3). Tablet frames: all 12 keys clickable | `fnc_keyButtons`, KEY_NAME_INDEX |
| Device F5-F8 (large devices): app keys 5-8, Shift + F1-F4 (numpad layout Shift + num 1-4); settings Device key 5-8 opens. Default apps: Weather, Timer, Drones, Intel | `XEH_postInit`, `initSettings`, `fnc_softKey`, `fnc_keyDown`, `fnc_settingsRows` |

**2026-12-06, step 2 (keys) built in TAC-BFT.** `hemtt check` clean, no hints; `hemtt build` done (`.hemttout/build`). Not run in game. Not synced to jmsb, ghost or DIVINER.

| What | Where |
|---|---|
| Key table: F1-F4 app keys, F5 / F6 up / down, F7 / F8 left / right, Shift + F5 / F6 quick replies, Alt + F5-F8 other device, F9 / F10 / Shift watch, F11 TIC, Ctrl + F1-F8 nets, Ctrl + Shift mute; numpad layout F1-F9 → num 1-9, F10 → num 0, F11 stays. TFAR-like layout gone | `devices` `script_component.hpp` KEY_LAYOUT_TABLE, `XEH_preInit` |
| Old saved binds that were an earlier default move to today's at mission start | `devices` `XEH_preInit` |
| Walking view: app key → that app's page (again for MAP); left / right → previous / next page; up / down → nothing yet (no page scrolls) | `fnc_overlayButton`, `fnc_overlayPageStep` |
| Two devices: setting **Device keys on** (right by default); Alt + arrows work the other | `fnc_overlayKeysEdge`, `initSettings` `keysEdge` |
| Quick replies: yes / no on left / right; Shift + up / down page | `tacpad` `fnc_askKey`, `devices` `fnc_replyPage` |
| Tablet: app keys open their app; up / down scroll; left / right step home → each live tile's app (MSG and LOG skipped: they open the reader) | `fnc_softKey`, `fnc_keyDown` |
| Alt + mouse wheel = up / down | `fnc_altTrack`, `fnc_wheelScroll` |
| Watch keys F9 / F10 / Shift; pin stays Shift + Alt + O | `wrist` |
| Answer / decline: no default key; ring popup leaves out unbound keys | `devices` `XEH_postInit` |
| Removed: the arrows' settings `buttonLeft` / `buttonRight`, the F5 / F6 page keys | `devices` |

Open from this step:
- The key table's `tacbft_watch_action` entry named an addon that does not exist in TAC-BFT (the watch is `wrist`); removed.
- The tablet frame's printed LEFT / RIGHT, clicked, now change the workspace (same as the keys).
- Calling code moved to TAC-VOIP (O27, step 9 "calling moved").
- Not checked: Alt + wheel against the action menu; Alt held as free look.

**2026-12-25, comment clean-up (user: "make sure there's nothing stupid in the middle of the code").** Comments and READMEs only, 22 files; no code changed. Source only, not built.

- Taken out: swearing and "ugly" in quoted chat, notes on who picked what, the mock-up's web link, local folder paths.
- Kept: every credit and every note of where code or art came from.

**2026-12-25, TCA code and icons replaced.** `hemtt check` clean, no hints (1280 SQF). Not built, not run in game.

- Group marks written new: `start`, `groupTick`, `groupMarks`, `groupSpot`, `groupAffil`, `memberTick` in place of `init`, `loop`, `draw`, `remove`, `getGroupPosition`, `getGroupMarkerShape`. A mark now moves; it is no longer deleted and made again each pass.
- Leader's menu written new: `leaderMenu`, `leaderChoices`. One tracker entry that says what a press does.
- Tracking nets removed (`network...` functions, `bft.net`, `bft.obs`, `encryptCodes`, `decryptCodes`): a group shows to its own side. Other sides show as unknown (`fuzzOtherSides`) removed with them, nothing used it. The other group variables and settings keep their names.
- The middle of the men is now a plain average of the men within 500 m of the leader. The names to pick default to Alpha to Foxtrot.
- 32 icons drawn new by `tools/gen_menu_icons.py`; `addons/bft/ui` is gone.
- Comments that quoted or cited chat: taken out of the addons and tools; the reasons stay.
- The mod is TAC-BMS in the README, the mission template and the settings tab names.

## 8. Settings

The current settings app is to be replaced (O13). What was wrong (O44): a setting was hard to find, a value was hard to change, and the screen was ugly or crowded. New settings in TAC-BFT so far: basic hints on / off (O11), the apps in the Left / Right cycle (O33), small-device text size (O40), the numpad layout (section 3.3).

## 9. Boot screen

| | |
|---|---|
| Look | Linux-like boot text. ghostOS with the ghost logo, then a starting TAC//BFT screen (O42) |
| Devices | All, for now |
| When | Once per life: the first time a device is opened, and again after a respawn (O43) |
| Length | 3 to 6 seconds, fixed per device (O43) |
| Text | Same on every device |
| Skip | No key skips it |
| Job | Decoration only |
| Setup | After the boot on a 16:10 device, until answered: YOUR ROLE (LEADER, INFANTRY, MEDIC, ENGINEER). The answer sets a preset and is saved; never asked again. SETTINGS > SETUP > RESET DEVICE asks again. The player picks: no roles in TAC-BFT (user, 2026-12-12). The unit (SPECIAL FORCES, MECH / ARMOR, INFANTRY) is the CBA setting `tacbft_devices_unit` (user, 2026-12-13) |
| Presets | The phone's and side devices' keys 1-4, their Left arrow's quick look, layers, quick drop (`devices` `PRESET_UNITS`, `PRESET_ROLES`, `fnc_presetApply`). Changeable after |

## 9a. Message templates

Built 2026-12-12: cards come from the PAC, SETTINGS > ADMIN, the mission file or the mod, in that order (`MISSION_FILE.md`).

Decided 2026-12-06:
- Keep them simple: one line per item, `LINE - info`.
- Pilots must read them at a glance: little or no scrolling.
- Little hands-off-the-controls time to read or answer.
- The hints offer quick replies: a reply on a key, shown in the screen, sent with one press. Which replies: open.
- More quick replies than keys: Shift + Up / Down (Shift + F5 / F6) pages through them.

## 9b. AI help for quick replies and templates (later, one of the last features)

Notes from 2026-12-06. Not decided beyond "later".

- Use: quick replies that fit the thread; typed text turned into a `LINE - info` template; a short summary of a busy net.
- TAC-BFT only offers hook points (for example "suggest quick replies for this thread", "fill this template from this text"). No hook filled: the built-in quick replies, as now. Same pattern as `OPTFUNC`.
- A separate addon fills the hooks. TAC-BFT itself has no DLL and no web calls.
- One AI service for all players. Players never talk to it: device → game server → service → back to that player.
- The game server calls it, through a server extension. The key never reaches a client.
- Proposed: the server extension calls a small web service of ours (for example on the Lightsail box with the PAC sites), and that service calls the AI provider. Keeps the key off the game server, the provider can change without a new DLL, the service queues, caches, caps calls per player and stops at a spending limit.
- Not an MCP server. MCP is for an AI calling into tools; here the game calls the AI. MCP only if an AI agent should later read or act in the game.
- Speed: a short answer from a fast model is around one to a few seconds (not measured). So: ask when a message arrives, not when it is opened; built-in replies show at once and AI suggestions replace them when they come; the extension never blocks (results through the `ExtensionCallback` event); FLASH and TIC use built-in replies only.
- Shared answers: everyone on a net sees the same message, so its suggestions are worked out once and reused.

Open: one service per game server, or one for all servers. BattlEye: client DLLs need whitelisting; whether a server-only extension does is not checked. Privacy: message text goes to an outside service, so off by default, the server admin turns it on. Cost.

## 9c. Wish list (not planned)

- PlanOps import (user, 2026-12-24: "hold off on that, put that on the wish list"). In its place: export all markers (user, 2026-12-24).
- Sending pictures in game: not possible without a DLL, which TAC-BFT does not have; pictures are saved to the player's disk only (user, 2026-12-24: "I don't think we can send screenshots").
- Jump lights: a compat for aircraft that have jump lights built in, driven by the JUMP app's RED / GREEN (user, 2026-12-24).

## 10. Open

| # | Question |
|---|---|
| Q1 | Answered: the name is TAC-BFT; the boot shows ghostOS, then TAC//BFT (O42) |
| Q2 | Answered: workspaces are kept in the server namespace; sharing is by export code (O4, O5) |
| Q3 | Answered: the server namespace |
| Q4 | Answered: the server namespace, with an export function |
| Q5 | Answered: the modifier scheme is right (O30); watch fifth job on key + O (O31) |
| Q6 | Answered: dynamic choices take Left / Right while shown (section 3.3) |
| Q7 | Answered: Up / Down scroll the workspace and Left / Right change it, on every device (section 4) |
| Q8 | Answered: the player picks the apps in settings (O33) |
| Q9 | Answered: the tablet home with the live tiles (O32) |
| Q15 | Answered: the control types list is in section 7.2. Its own open points are listed there |
| Q16 | Answered: set frequency, show current frequency; the TAC//VOIP app is in TAC-VOIP (7.0b) |
| Q17 | Answered 2026-12-06: use the existing notification system (`addons/notify`, in TAC-BFT). No new bar on 16:7 and 3:5; popups as today |
| Q18 | Answered 2026-12-06: the ratios are exact, three and only three. Canvases: 16:10 = 1600 x 1000, 16:7 = 1008 x 441, 3:5 = 600 x 1000 |
| Q19 | Answered 2026-12-06: build order 7.4 approved |
| Q10 | Apps: every app on the list got notes (section 7.1); none marked for removal except COMMS, merged into MSG (O19) |
| Q13 | Answered 2026-12-06: "tags" stay in messaging, as a way to notify a group. On the map, a marker gets a control, which defines what it is: phase line, boundary, RP and the like. Map markers have no tags |
| Q14 | Answered 2026-12-06: the workspace is worked on the large devices and is a view on the smaller ones (O17 stands; the 7.1 "no view" note is replaced) |
| Q11 | Answered: once per life, on first use (O43) |
| Q12 | Answered (O44) |
