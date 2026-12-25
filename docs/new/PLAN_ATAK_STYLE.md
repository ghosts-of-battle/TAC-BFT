# Plan: ATAK-style map screen

Status: approved 2026-12-12 (owner: "yes start building", A1-A8 as proposed). Build log at the end.

Mock-ups (13 boards, 2026-12-08; owner: "i really really like that"): https://claude.ai/artifact/2MtRHosuhDWqYfUdtxLxut

## What we take from ATAK

The way the screen works, not its look. No ATAK icons, art, names or colours. Our own icons; APP-6 marks as today.

- The map fills the screen. Everything else floats over it.
- Own position in the middle, with a heading pointer. Follow, north-up and track-up modes.
- A readout at the bottom: own grid, altitude, heading, speed. Cursor grid, range and bearing from you.
- A column of tool buttons on the right edge. An overflow menu holds every tool. The player picks which tools are on the column.
- A radial menu on any point of the map and on any item: details, range and bearing, nav to, edit, delete, share.
- Quick drop: hostile, friendly, neutral, unknown in one press.
- A range and bearing line between two points or two units. It follows units that move.
- Nav to: a bearing arrow and distance on your own mark.
- Drawers that slide in from the side: details, layers, contacts, chat.
- One emergency button.

## Screen zones (16:10, 1600 x 1000)

```
+--------------------------------------------------------------------+
| STATUS BAR                                                    34   |
| NOTIFICATION BAR                                              30   |
+---------------------------------------------------------+----------+
| [N][FOLLOW|NORTH|TRACK] [VIEW v]   [< BFT  MSG  SQUAD >] | TOOL  | H |
| [pinned tile]                       stops strip         | COL   | I |
| [pinned tile]                                           | 56 px | N |
| [pinned tile]                                           | btns  | T |
|                          MAP  1544 x 904                |       |   |
|                    (side pane opens on the right,       |       | 5 |
|                     wide pane leaves a strip left)      |       | 6 |
| POINTED-AT READOUT                                26    |       |   |
+---------------------------------------------------------+----------+
| VON CHIPS                                                     32   |
+--------------------------------------------------------------------+
```

| Zone | Size (px, 1600 x 1000 canvas) | Code value today |
|---|---|---|
| Status bar | 34 high | TABLET_ROW_BAR |
| Notification bar | 30 high | TABLET_ROW_NOTIFY |
| Map | 1544 x 904 | - |
| Pointed-at readout | 26 high, across the map's bottom | TABLET_ROW_CURSOR |
| VON chips | 32 high, always shown | TABLET_ROW_NETS |
| Hint strip | 56 wide, on the key edge (DESIGN_OS 5a) | - |
| Tool column | 56 x 56 buttons, 8 apart, 12 in from the map's right edge | - |
| Compass, mode, view chip | top left of the map, 16 in | - |
| Pinned tiles | stacked under them, top left | - |
| Stops strip | top centre of the map | - |

## What TAC-BFT has already

| ATAK-style piece | Already in TAC-BFT | Work |
|---|---|---|
| Full-screen map | tacpad shell on the game map; BFT mode on 16:10 | New layout: docks become a tool column and drawers |
| Own mark with heading | `bft` `fnc_drawMembers` (pointer turns with heading) | Follow, north-up and track-up modes; compass button |
| Bottom readout | Pointed-at bar (section 5a), status bar | Add own grid, alt, heading, speed, cursor range and bearing |
| Tool column | `draw` bar, docked right, always open | Fold it into icons with flyouts; overflow menu; player's pick kept in the profile |
| Radial menu | None | New control in `tacpad` |
| Quick drop | `draw` MARKER tabs, channels | Four affiliation buttons; drop at cursor or at you |
| Range and bearing | None in TAC-BFT (the hosts' `maptools` has one) | New tool in `draw` |
| Nav to | `wrist` waypoints, `vector` place waypoint | Start it from the radial menu; arrow on own mark, wrist and phone |
| Details drawer | MSG reader panel style | One drawer for any selected unit, mark, measure or message |
| Layers drawer | `bft` `registerLayer`, layer providers | List of every layer with on and off, other mods' layers included |
| Contacts | Squad rail, `app_squad` | Drawer: press to centre the map; radial for message, and call when TAC-VOIP is loaded |
| Chat | MSG | Opens as a drawer |
| Emergency | TIC (`tacpad_apps` `fnc_ticSend`) | Fixed button on the tool column |
| Video feeds | Drones removed 2026-12-07 | Out |

## Rules it must keep

- Three ratios only (O15). The full map screen is on 16:10 (tablet, vehicle, flight large).
- 16:7 and 3:5 stay quick views, not interactive (O17). They get readouts only: nav arrow, range and bearing to the selected item, nearest hostile marks.
- O25 says the BFT stays much like it is now. This plan changes that, so it needs the owner's yes.
- Workspaces are on hold (O26). Every new piece is a panel that a workspace can use later.
- Hints on the screen beside their keys (5a). Keys as in 3.1.
- Red only for bad. Hostile marks use the APP-6 colour; status text has no accent.
- Own mark, nav lines and the selection use the accent. Its default is the ink colour (white), never an APP-6 colour, so "you" is never read as a mark. Amber stays a colour setting; it is close to APP-6 unknown yellow.
- Other mods add tools, layers and radial items through hooks, like apps (`APPS_FROM_OTHER_MODS.md`).

## Views

Owner, 2026-12-08: "views do not forget them c2, ground, and air", "and a combined air ground for the jfires".

A view picks which layers draw and how (today `bft` VIEW_LAYERS). The chip at the map's top left names it; a press opens the bar.

| View | For | Draws |
|---|---|---|
| C2 | Leaders | Every friendly unit rolled up to its group, control measures bold, the C2 board's status on each squad, boundaries and phase lines with their state |
| GROUND | Everyone on foot or in a vehicle | Friendly units near, own squad's members, marks, ground measures, nav route |
| AIR | Pilots, aircrew | Airspace (ROZ, corridors, CP, IP, LZ), aircraft with altitude, threat rings, friendly ground faded |
| JFIRES | JTAC, JFO, fires | Air and ground together: friendly ground units, the fire support lines, targets with numbers, gun-target lines and impact rings, aircraft on station with altitude and stack, CP / IP, ROZ, no fire areas |

Today's code has seven views: COMMANDER, GROUND, AIRSPACE, TAC, STRIKE, ISR, VEHICLE (`bft` script_component VIEWS).

## Every app in MAP FIRST

Owner, 2026-12-08: "also consider all the other apps that are in the system".

The map never closes. An app opens in one of three ways:

| Way | What it is | Map |
|---|---|---|
| TOOL | Works on the map itself, from the tool column | Full |
| SIDE PANE | A pane on the right, about a third of the width. A row picked in the pane is ringed on the map, with range and bearing from you | Stays live beside it, and shows the app's own layer |
| WIDE PANE | A pane about two thirds wide (944), for apps with nothing on the map or too much to fit a side pane (MSG) | A strip on the left (520), still live, with the app's layer if it has one |

| App | Addon | Opens as | On the map while open | Radial items it adds |
|---|---|---|---|---|
| DROP, R&B, NAV, DRAW, LAYERS | `draw`, new | TOOL | - | NAV TO, R&B FROM ME, DROP HERE |
| MSG | `tacpad` reader | WIDE PANE (board 13; owner 2026-12-09) | The picked thread's grid ringed, with range and bearing from you; its sender marked | MSG ABOUT (mark, unit, point) |
| SQUAD | `app_squad` | WIDE PANE | The picked man ringed; the squad's spread | SQUAD: member page |
| MEDIC | `app_medic` | SIDE PANE | Casualties marked by state; the picked patient ringed | MEDIC: patient page (on a man) |
| RADIO (TFAR / ACRE / TAC//VOIP) | `radio_tfar`, `radio_acre`, TAC-VOIP | SIDE PANE | Who is talking, on their mark | CALL (TAC-VOIP only) |
| C2 | `c2` | SIDE PANE | The measures; the picked one drawn bold | ADD MEASURE HERE, CONTROL (on a drawing) |
| ARTY | `app_arty` | SIDE PANE (RANGE TABLES tab: WIDE) | Gun, target, gun-target line, impact ring | FIRE MISSION HERE |
| BFT page | `bft` | A page of SETTINGS since 2026-12-13 | - | - |
| VEHICLE (vehicle tablet only) | `devices` | SIDE PANE | The vehicle and its crew | - |
| LOG | `tacpad_apps` | SIDE PANE | A notice with a grid, when picked | - |
| WEATHER | `app_weather` | WIDE PANE | - | - |
| TIMER | `app_timer` | WIDE PANE | - | - |
| ATRAGMX | `app_atragmx` | WIDE PANE | - | - |
| RANGE CARD | `app_rangecard` | WIDE PANE | - | RANGE CARD FROM HERE (on a point) |
| SETTINGS | `tacpad_apps` | WIDE PANE | - | - |
| PAC (host mods) | host `pac` | WIDE PANE | - | - |
| Apps from other mods | `CfgTacbftApps` | as their config says | their layer, if they register one | their items, through the hook |

- MORE is the launcher: every app as its live tile (O7), in two groups, TAC-BFT and FROM OTHER MODS. A tile at alert shows its state there and on the MORE button.
- The player pins up to three tiles as small chips, stacked at the map's top left under the compass. Pressing a chip opens its app. Live tiles stay on the large devices (O7); the tile peek was removed 2026-12-04.
- LEFT / RIGHT GO FROM THE BFT TO THE APPS (owner, 2026-12-08: "left right arrow to go from bft to apps"). The BFT is the first stop; the device RIGHT arrow steps to the next app in the player's cycle (O33), the LEFT arrow steps back, and LEFT from the first app is the BFT again. The cycle wraps. A strip at the map's top centre shows the stops, BFT first, the current one lit. With more stops than fit, it shows the current stop and up to three on each side, with a count of the hidden ones at each end (proposed).
- Device keys: tablet, vehicle and flight large have F1-F8 plus Up, Down, Left, Right. Phone and side have F1-F4 plus the same four arrows. The F keys jump straight to apps (which ones: A8). Up / Down move in the open pane; with no pane open they zoom the map in and out. The key hints follow the open pane. Ctrl + F keys stay radio (DESIGN_OS 3.3). (PC binds stay as in DESIGN_OS 3.1.)
- One pane at a time: stepping to an app replaces the pane.
- MSG is a WIDE PANE, not a side pane (owner, 2026-12-09: a side pane was too small; today's reader fills the map area in three columns, `tacpad` READER_RAIL_W / READER_LIST_W). The pane is 944 wide, the map strip left of it 520 and live. The reader as it is today (O41): the nets rail becomes a NET drop-down in the pane header (owner, 2026-12-20: replaced - the nets are a column kept open left of the pane, over the map, and the thread list is wider); the thread list (340) and the picked thread (the rest) stay side by side. Tabs ALL, OPEN, MINE, UNREAD. Threads newest first: precedence, subject, sender, unread count, age. The picked thread in its `LINE - info` form (9a), then the replies. Quick replies under it, one press sends. Buttons: REPLY, NAV TO, PIN TO MAP, and the thread's own action (FIRE MISSION on a contact report, for example). NEW in the pane header. F1 reads CLOSE while MSG is open (as today). Up / Down move the pick. Precedence is plain text, no colour (red only for bad).
- `CfgTacbftApps` gains `pane` ("side" or "wide", default "wide") so other mods' apps open the right way. A radial hook (`tacbft_tacpad_radialProviders`) lets any app add items.
- Phone, side, flight phone, flying side L/R and the dual flight panels: unchanged. Their app pages still scroll (O9); the nav readout is one more page. The flight phone gets the phone's readouts.
- Vehicle tablet in MAP FIRST: opens on GROUND with the VEHICLE side pane open (proposed, A7).

## Build order

Each step ends with `hemtt check` (no hints) and `hemtt build`.

1. Setting: CLASSIC or MAP FIRST layout, CLASSIC the default. Every later step is built behind it, so CLASSIC keeps working while MAP FIRST is tested.
2. Radial menu control in `tacpad`. Items: label, icon, code, enabled. Opens on the map and on draw items, BFT members and measures. Hook for other mods' items.
3. Own mark: follow, north-up, track-up; compass button.
4. Bottom readout: own grid, altitude, heading, speed; cursor grid, range and bearing from you.
5. Tool column: the draw bar folds into icons with flyouts; overflow menu; the player picks the column.
6. Quick drop: four affiliations, a type, drop at cursor or at you, shared on a draw channel.
7. Range and bearing: point to point, unit to unit, live. Radial item "range and bearing from me".
8. Nav to: from the radial menu; arrow and distance on own mark; wrist and phone show the same.
9. Details drawer for any selected thing, with its actions.
10. Layers drawer.
11. Contacts drawer.
12. Views: C2, GROUND, AIR, JFIRES; the view chip and bar on the map (A7).
13. App panes: SIDE and WIDE, one at a time; every app above opens in its way; `CfgTacbftApps` `pane`.
14. LEFT / RIGHT cycle: BFT first, then the player's apps (O33); the stops strip.
15. Apps on the map: each pane app's layer and ringed pick (MSG, SQUAD, MEDIC, RADIO, C2, ARTY, BFT, VEHICLE, LOG).
16. MORE launcher with live tiles; three pinned tile chips.
17. Radial items from apps, through the radial hook.
18. Small devices: readouts only (phone, side, flight phone, flying panels).

## Decisions for the owner

All eight approved as proposed, 2026-12-12.

| # | Question | Decided |
|---|---|---|
| A1 | Replace today's BFT layout, or add it as a second layout? | MAP FIRST is the only tablet design. CLASSIC, its setting, BFT ONLY and the F7 / F8 app keys were removed 2026-12-12 (user: "the old design is not part of the new design"). Every 16:10 tablet, the RDC included |
| A2 | Which devices get the full screen? | 16:10 only |
| A3 | What opens the radial menu? | Hold left click, until a test shows right-click on the game map is free with ACE and the host mods; then right-click as well |
| A4 | Range and bearing: TAC-BFT's own, or the hosts' `maptools`? | Own, so TAC-BFT works on its own |
| A5 | Video feeds? | Out (drones removed) |
| A6 | Quick-drop marks: kept private or shared? | On the draw channels, like other marks |
| A7 | Do C2, GROUND, AIR and JFIRES replace today's seven views, or are they MAP FIRST's set? | MAP FIRST's set: COMMANDER becomes C2, AIRSPACE becomes AIR, STRIKE becomes JFIRES with the ground layers added. TAC, ISR and the VEHICLE view stay in CLASSIC. In MAP FIRST the vehicle tablet opens on GROUND with the VEHICLE side pane open |
| A8 | Are F7 and F8 fixed to VIEW and MORE on the 16:10 devices, or the player's pick like F1-F6? | Fixed: VIEW and MORE must always be one press away. F1-F6 are the player's apps |

Not checked: whether a right-click on the game map is free in every host mod; whether the map control lets a radial menu draw over it without stealing the click (tacpad's README says buttons over the map take the click, which is what the menu needs).

## Build log

2026-12-12. Steps 1-18 built. Each ended with `hemtt check` (no hints) and `hemtt build`. Nothing is tested in game. No sync to ghost, jmsb or DIVINER until it is tested.

| Step | Built | Where |
|---|---|---|
| 1 | Layout setting, CLASSIC the default. Removed 2026-12-12: MAP FIRST is the only tablet design | `devices` `mapFirst`, `mfBuild` |
| 2 | Radial menu, hook `registerRadial [id, code, "target"/"items", order]` | `tacpad` radial functions |
| 3 | Own mark: follow, NORTH UP; compass button | `devices` `mfFollow`, `mfTop` |
| 4 | Bottom readout | `devices` |
| 5 | Tool column, flyouts, tools hook `mfRegisterTool` | `devices` `mfTools`, `mfFlyout`, `mfToolPress` |
| 6 | Quick drop, shared on the draw channels (A6) | `draw` `quick*` |
| 7 | Range and bearing lines, radial item | `draw` `rb*` |
| 8 | NAV TO: line and arrow on own mark; the wrist reads it | `draw` `nav*`, `wrist` `fnc_waypoints` |
| 9 | Details drawer for the selection | `devices` `mfDetails`, `mfSelectDraw`, `mfTap` |
| 10 | Layers drawer | `bft` `layersPanel`; `setLayer` raises `layersChanged` |
| 11 | Contacts drawer; CALL on a unit when a dial hook is there | `devices` `mfContacts`, `mfContactShow` |
| 12 | Views C2, GROUND, AIR, JFIRES; the VIEW chip | `bft` `MF_VIEWS`, `viewName`, `viewAlso`; `devices` `mfTop` |
| 13 | SIDE and WIDE panes; `CfgTacbftApps` `pane` | `tacpad` `appPane`, `appPaneRect`; `devices` `mfPaneRect` |
| 14 | F7 VIEW, F8 MORE (A8); stops strip; zoom keys | `devices` `mfKey`, `mfStops` |
| 15 | Apps on the map: pane layers and picks | `tacpad` `registerPaneLayer`; each app's `paneLayer`; `devices` `mfPaneDraw` |
| 16 | MORE turns the keys to the next page (2026-12-13; it was a launcher window) | `devices` `keyPage` |
| 17 | Radial items from apps: SQUAD, MEDIC, FIRE MISSION HERE, RANGE CARD FROM HERE, MSG ABOUT, ADD MEASURE HERE, CONTROL | each app's `radialItems`; `draw` `barOpenWith` |
| 18 | Small devices: a NAV page after the apps - arrow to the NAV TO target, its range and bearing, the last MAP FIRST selection, the nearest three hostile marks | `devices` `navPage*`, `overlayPage` (`pageArrows`) |

Open or picked by the builder, for the owner to confirm:

- TRACK UP is off: the map rotation command is not checked (`ctrlMapDir`, https://feedback.bistudio.com/T165080).
- JFIRES' layer row, ARTY's 50 m impact ring, the pane and tile sizes: the builder's picks.
- RANGE CARD FROM HERE is read as the range from you to the point; the card frames its nearest row.
- CONTROL loads the drawing into the bar: the bar's CONTROL list cannot be opened from code (not checked).
- The vehicle tablet opens on GROUND through the view translation; its stored view is kept.
- The NAV page's hostile marks are draw marks with the HOSTILE colour (quick drop's, or the bar's with that colour); other marks are not read.

## Changed after the owner's screenshots (2026-12-12)

Where this differs from the plan above, this stands.

| Was | Now |
|---|---|
| Tool column on the right | Gone. The tools are on the tablet's F keys |
| FOLLOW / NORTH UP / TRACK UP, SELF | Only a crosshair button, top left: centres on you and follows |
| Stops strip, VIEW chip and views | Gone. Layers replace the views |
| F7 VIEW, F8 MORE fixed | F1-F8 are all the player's pick |
| Pins under the compass | A row of chips bottom left |
| Weather tile | In the notification row |
| Scroll bars over text | Every scrolling app keeps room for the bar (`tacpad` `fnc_scrollW`) |

After the second set (2026-12-13):

| Was | Now |
|---|---|
| Chips bottom left, PIN in MORE | Gone. Only N is on the map besides the keys' labels |
| A drawer and an app open together | One at a time: opening either closes the other |
| Text at many sizes: 12 to 23 px at 1080p | One size, 15 px, every device (`tacpad` `fnc_fontH`). TEXT SIZE in SETTINGS moves all of it. A label wider than its box is set smaller; a sentence ends in `..` |
| KEY LABEL SIZE, SMALL DEVICE TEXT, STATUS ROW TEXT settings | Gone |
| Key label strip 168 wide, bold | 126, not bold |
| Left / Right labels `< APP` / `APP >` | PREV APP / NEXT APP, the app's name under it |
| DROP, R&B | DROP MARK, RANGE LINE |
| Wide pane 1000 | 1110 |
| TAC//C2 in a side pane | The BOARD tab is in the wide pane |
| Phone and side arrows step the pages | LEFT, RIGHT, DOWN: hold to see the app set in SETTINGS > KEYS, let go for the BFT. UP: the BFT |
| Up / Down inside a phone or side page | Shift + F5 / F6, or Alt + the wheel |
| SETTINGS > PAGES (page order) | Gone: nothing steps the pages |

After the third set (2026-12-13):

| Was | Now |
|---|---|
| LEFT / RIGHT list on or off per app; MORE's pages fixed | Both are the player's own order, with NONE |
| CONTROL on a marker | Gone: the marker is its control. CONTROL is on lines and shapes |
| "CCP CCP7", "LZ LZ7" | "NOMA LZ7": squad short name, control, number. Typed text replaces it |
| DROP MARK at my position | Direction in degrees and distance, 50 to 250 or typed |
| NAV to one point | A route: add points, drag them, bend the line |
| C2 columns only for `isLeader` | A group's leader or a BFT admin too |
| MY ACE REPORT on SQUAD | MY STATUS in the tablet's bar. SQUAD is full width |
| MY UNIT in SETTINGS | Mission setting `devices` `unit` (CBA until 2026-12-20). The role stays in SETTINGS |
| Message form beside the list | The form stretches left while you write |

## The family of mods (2026-12-12)

| Mod | Has |
|---|---|
| TAC-BFT | Map, tracks, devices, layers, settings, messages, ACRE and TFAR with a mission-wide set-up. Needs CBA and ACE |
| TAC-VOIP | Our own voice |
| TAC-EW | Jamming, direction finding, hacking, drones |
| TAC-PAC | Roles, database. Its cards, nets and admins go over the mission's |
| TAC-Web | The page that makes the mission file. MongoDB optional |

The others register with TAC-BFT's functions. They do not call each other. One mission file (`MISSION_FILE.md`), one block per mod.

## Test in game (mission file only)

No database, no PAC, no web server. Load CBA, ACE, TAC-BFT and one of ACRE or TFAR.

Set up:

1. Copy `docs/new/test/tacbft_config.hpp` into the mission folder. It holds message templates only: new ones, and changed built-in ones.
2. In `description.ext`: `#include "tacbft_config.hpp"`.

Reports and radios:

1. MSG offers the built-in reports and LACE REPORT, the one from the file.
2. Send LACE REPORT; a second player gets it and answers.
3. Without the file: LACE REPORT is gone, the rest is the same.
4. RADIO app: channel, ear and volume change the radio. Save a set-up, load it.
5. Hold a radio modifier: the key labels change to the nets. Let go: they change back. TFAR: SR and LR. ACRE: radio 1 and radio 2.
6. SETTINGS > ADMIN: only an admin sees it. Change a report and save: the second player has the change.

The tablet:

7. The map fills the screen. N is top left, the weather is in the notification row. No tool column, no chips.
8. Tablet keys 1-8 out of the box: MSG, DROP MARK, DRAW, RANGE LINE, NAV, CONTACTS, LAYERS, MORE. On the keyboard 1-4 are F1-F4 and 5-8 are Shift + F1-F4. Change one in the settings: the key and its label change. Open MSG, then DRAW: MSG closes.
9. N centres on you and follows. Moving the map lets go.
10. Hold left click on the map: the action menu opens. Each item runs.
11. DROP a hostile on channel C2 (you lead your group). A player in the other group sees it. On SQUAD only your own group does.
12. Click a man or a mark: his details. X closes them.
13. LAYERS: UNITS, AIR, SEA, FIRES, GROUND, CHANNELS. Each switch changes the map at once. Airspace is under AIR, ships under SEA.
14. Every app: all text one size, no word broken over two lines, no line cut in half, no scroll bar over text. Try a larger Text size in the settings (Tacpad).
15. Hints: a card shows the first time a screen opens. GOT IT closes it. They can be switched off in the settings.

Phone and side device:

16. F1-F4 open what the settings say. Hold F7 (left): NAV shows, the arrow points at the NAV target as you turn; let go: the map. Hold F8 (right): TAC//C2. Hold F6 (down): WEATHER. F5 (up): the map from any page.
17. SETTINGS > KEYS: change the app on an arrow. The label and the app change.
18. MSG page: Shift + F5 / F6 moves the pick, Shift + F8 puts the replies on F1-F4.

If something is wrong: a screenshot, and the newest RPT.
