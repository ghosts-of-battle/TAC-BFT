# Tacpad Apps

`tacbft_tacpad_apps`

The four panels that sit on the map screen, each with its own switch.

| panel | what it is | source |
|---|---|---|
| **LIVE TILES** | the top band — kicker, one big live value, one detail line; clicking a tile opens that app | weather and timer from their app addons, radio from the radio addon, and any tile another mod provides |
| **SQUAD** | the left rail — one row per man with a health swatch | ACE medical where present, engine damage where not |
| **TAC//MSG READER** | the docked reader — threads newest first, precedence first in the eye | `tacbft_messaging`'s index |
| **MAP TOOLS** | the bottom strip | a front end for `tacbft_maptools` |

**The band is aligned to its neighbours**: it starts where the squad rail's right
edge is and ends where the reader column's left edge is, so the three read as one
layout rather than three panels that happen to be near each other. Six tiles have
to fit that 0.562 of the safe zone, which is why `TILE_W` is 0.086 rather than
the design's 0.092 — at 0.092 the sixth tile ran through the reader's edge and
the band dropped it.

`tacbft_tacpad_apps_tileRows` stacks the same tiles in **two rows** for a screen
where the rail and the reader have taken the width the band wanted; one row is
the design's and the default. The panel keeps whatever width it was dragged to,
so a two-row band is usually worth dragging narrower.

The band's default width is cut for six tiles (WEATHER, RADIO, **TIMER** and
the rest). A tile that does not fit is not drawn at all, so a band
dragged narrower says `+N` at its right edge rather than quietly losing one.

**TIMER** is the archived cTab device's alarm page rebuilt, with a stopwatch
under it. The roster is armed alarms, soonest first — each a *running* clock and
not a rounded minute, numbered and named by whoever set them, red inside thirty
seconds and amber inside two — with a `DEL #N` per row whose number is the
number on the roster. It says RINGING while one is.

**Arming** (user, 2026-11-01: the IN / AT rework of
docs/DESIGN_TABLET_REVIEW.md 3.7 is reverted to the old timer, drawn cleaner).
Three sections under headings: ARMED ALARMS, SET AN ALARM, STOPWATCH.

- `ARM IN 1 / 2 / 3 / 5 / 10 MIN` arm on the press.
- `CUSTOM` steps `-10 -1 +1 +10 +60` minutes; `ARM IN 15:00` arms it.
- `ALARM AT` steps `-1H -10 -1 +1 +10 +1H`; `ARM AT 04:30 - IN 16:28` arms it
  and says what that time costs in mission time on an accelerated mission.
- Filled keys arm. Outlined keys only change a value.

One label column and one control column down the page; values at the tile
detail size or larger, never letter-tracked.

**The alarms are TIMER's own, per player** (`tacbft_app_timer`; user,
2026-12-07: "it should be stand alone"). They were the hacking addon's roster.

The stopwatch beneath is this addon's own and is a different tool — an alarm is a
mark you set for later, a stopwatch is a thing you time. It is three numbers in
`missionNamespace` read through `tacbft_app_timer_fnc_state`, so it is right whether or not
anything has been ticking, and it rings onto `tacbft_common`'s alert bus locally.

The tile follows the same rule: an armed alarm counts the nearest one down,
because that is a thing that will happen to you; the stopwatch has the tile the
rest of the time.

**Live screens tick in place** (code review R8). TIMER and the tile band are built
once; their tick writes new words and colours into the
controls already there (`tacbft_tacpad_fnc_liveApply`) — `tacbft_app_timer_fnc_live` and
`fnc_tileLive` give the values, in draw order, and the
*shape* that decides which controls exist. Only a new shape (an alarm armed or
deleted, the ring, a stepped delay, a reading row or alert coming or going, a
tile turning live or stale, a qualifier of another length, the page, the place,
the scheme, the type size) builds the screen again — for an app still only
while the pointer is off it (`tacbft_tacpad_fnc_appIdle`). The countdowns keep
running while the pointer rests on TIMER, and no refresh deletes a button
under a press.

A fifth panel, **SETTINGS**, is the gear directly under the reader — one cell,
the whole strip wide, that opens a settings screen covering scheme, text size,
opacity, which panels are shown and a reset for panel positions.
It writes the same CBA settings Addon Options writes - through CBA's own
setter (`CBA_settings_fnc_set`, client source, stored), so there is one set of
values rather than two that can disagree. A setting the server or mission
forces is drawn read-only, LOCKED (`fnc_settingLocked`), and `fnc_setSetting`
refuses it. `fnc_settingStep` and `fnc_settingCycle` are the minus / plus and
previous / next presses for a slider and a list.

Its pages are SETUP, KEYS, LAYERS, BFT, MARKS, PHONE, SCREEN, COLOUR,
ALERTS, FLIGHT (`tacbft_flight`'s) and, for admins, ADMIN (`SETTINGS_SECTIONS`), each with one short line. MAP PANELS and LIVE
TILES are listed only in native display mode, where those panels exist.

**SCREEN** carries three settings other addons own, each through the same
setter: DISPLAY MODE (`tacbft_tacpad_displayMode`, native / tablet - changing it
takes the suite down and rebuilds it on the other host, so the screen closes),
HUD READOUTS and HUD IN TABLET MODE (`tacbft_hud_enabled`, `tacbft_hud_showInTablet`)
and NOTIFICATIONS CORNER (`tacbft_notify_corner`). A row whose addon is not
loaded is not offered. No new setting was added for any of them.

Another addon adds sections to the rail through
`tacbft_tacpad_apps_settingsSections` (`[key, label, rows code, drawing code in
place of rows (optional), condition code (optional)]`, pushed in its
preInit). `tacbft_devices` adds SETUP, KEYS, LAYERS, MARKS and PHONE
(its README), since the phone and side devices have no ACE menu. The rail order and each
section's line are `SETTINGS_SECTIONS`; the frame is laid out with
`tacbft_tacpad_fnc_grid` and the rows scroll (Up / Down).

The scheme section's **THIS MISSION'S** row is the mission's, not the mod's:
two themes in its `tac\bft\themes.hpp`, class `CfgTacbftThemes` (user,
2026-12-20: "limit it to two themes"). Each is a name (empty: no such theme)
and five colours: ground, ink, accent, button, button text. They ship as EMBER
and COAST. Everyone in that mission gets the same cards, drawn exactly like the
shipped six (`tacbft_tacpad_apps_fnc_missionSchemes`). TAC//PAC's schemes, then
a TAC-Web set-up a storage addon put in `tacbft_db_web`, stand in their place.

**A mission preset *is* the custom scheme.** Pressing one writes the three custom
tokens and switches the scheme to `custom`, so nothing downstream learns a
seventh scheme name that would mean nothing in the next mission — which is also
why the card says ACTIVE on the tokens matching rather than on a name. Without
it the only way to a unit palette was twenty people reassembling the same three
colours by hand off the swatch strips.

A sixth, **PANELS**, is HIDE ALL and the SHOW ALL that undoes it. It is its own
panel because of what it survives: it was a second cell inside the settings
strip, and the strip had to be pinned against the master switch for it — so
hiding the suite left a gear on the map with nothing left to configure. Split,
HIDE ALL takes the gear with everything else and leaves exactly one control
behind, drawn in the accent so it can be found without hunting.

A seventh, **CONTACT**, is the TROOPS IN CONTACT button under the rail — the one
control in the suite that is loud on purpose. One press files the deck's own TIC
report on the command net, which is what marks the map for your side, alerts
every player on it and opens the thread: the engine already does all three off
the template's broadcast flag, so a TIC fired from the button is identical to one
filled in by hand. The marker and the alert carry the same label, `TIC <callsign>
<time>`, because a mark and the shout that sent you to it have to be the same
contact. It holds for 30 seconds after a press — a man under fire presses a big
red button more than once, and one contact is one report. The **Troops In
Contact** keybind (`tacbft_tacpad_apps_ticKey`) is F11 by default, in both key
layouts (2026-12-06); the tablet dialog passes it through
(`tacbft_devices_fnc_keyDown`).

Every list in the suite is drawn by `fnc_row`, so the roster, the traffic list
and the tool strip cannot drift apart in padding, type size or divider weight —
which is exactly what happens when three panels each draw their own. A row's
value sits right-aligned at the far edge unless the caller sets a value column
(the optional seventh argument, a fraction of the row's width), in which case it
is left-aligned from there.

**Every key/value list is `fnc_kvRow`** (public; review 2026-11-01,
docs/DESIGN_TABLET_REVIEW.md 2.4, decisions R1 and R2) — WEATHER and the
other boards. One call
draws the whole list:

```sqf
private _h = [_parent, [_x, _y, _w], [[label, value, hot], ...], columns, rowH] call tacbft_tacpad_apps_fnc_kvRow;
```

- The label column is its own longest label, **measured** (`ctrlTextWidth`),
  plus a 10 px gap, at most 0.6 of a column; every label is right-aligned
  against it and the value starts right after, so no value is further than the
  gap from its label's end. The old fixed value column (`WX_VALUE_AT`) put the
  value 600 px from a short label on a wide page.
- `columns` 0 lets the width decide — one column per 0.3 of the host, up to 3 —
  instead of stretching a list across a wide app. Columns fill down, then
  across, so the caller orders the pairs the way they are read.
- `hot` is `true` for the accent, or an RGBA taken from the theme.
- Labels and values are drawn at the tile band's detail size (`KV_TEXT`), never
  smaller (R1); a row is `KV_ROW_H` at the least. Returns the height drawn.

## Map tools are tacbft_maptools'

On the tablet the tools are a pane of their own, MAP TOOLS
(`tacbft_draw_fnc_toolsPanel`). This strip is the native map's.

The strip is a front end. CENTRE, RULER, PROTRACTOR, ROUTE, GRID,
VIEWSHED and CLEAR are `tacbft_maptools`' (see its README); the strip starts and
stops them, hangs them on the host's map (`tacbft_maptools_fnc_attach`) so they
work on the vanilla map and the tablet's screen alike, and lights the running
one. CANCEL on its title bar stops whatever is running. There is no other mod
behind it any more - PLP Map Tools Remastered is gone - and a build without
`tacbft_maptools` has no strip and no MAP TOOLS settings section, rather than a
strip of dead buttons.

**C2 DRAW** (2026-12-04, `docs/layout-cursor-strip`): where the host's C2 addon
is loaded and the man may make measures (`fnc_c2Can`), a section under the
tools - PHASE LINE, BOUNDARY, AXIS, AREA, POINT, UNDO, DONE, DELETE
(`fnc_c2Cells`). Each press goes to `<prefix>_c2_fnc_drawAction`; the panel
grows by the section and the tablet's reader gives up the height.

**The full grid, always.** The review's R5 folded the strip to one row of
short marks until a tool was opened; the user saw it and reversed it
(2026-11-01: "like the old buttons better"). The GO TO GRID box is outlined
like its neighbours and reads GRID REF until something is typed.

**The squad rail on the tablet** is at least a full squad tall (8 rows, legend
and REFRESH; user, 2026-11-01) and grows a row per man, never past its fixed
place; nothing is drawn past its foot, so it never scrolls. On the vanilla map
it keeps its placed height.

## Hue is the data, once

Squad health is the one place in the system allowed to break the near-mono rule:
green up, amber wounded, grey unconscious, black killed. A player scanning the
rail is looking for the row that is not green, and colour answers that in a
glance where a number does not. Everything else is ink on ground with the accent
reserved for selection, FLASH traffic and alert states.

A live tile on **alert** is the inverted accent block - the accent fills the
tile and its words are the ground (review 2026-11-01, R4); amber warn and
green ok keep their fixed swatches. A tile's kicker keeps room for six glyphs
(WEATHER whole); a qualifier badge squeezed by it sets its word smaller rather
than wrapping.

**No SUPPORT tile, and no PAC tile on the tablet** (user, 2026-11-01).
Support is called from TAC//MSG, by a message to the asset; there is no
support app (see "TAC//SUPPORT — REMOVED" below). On the tablet PAC is a
button on the device bar between MENU and ESC CLOSES (tacbft_devices); the
map's band (Display mode Native) keeps the PAC tile, as that host has no bar.
The MENU lists PAC.

## Reading beside the map, sending in the app

Clicking a thread in the reader opens it **in the rail**, not over the map.
Reading a report and looking at the ground it is about are the same act — a
MEDEVAC grid means nothing without the map under it — so the thread and the map
sit side by side and `< BACK TO LIST` returns.

The rail's net chips are names, so never letter-tracked: each is as wide as its
word, at the body size, with a pad of air round it (user, 2026-11-01: "kind of
squished"). Traffic entries (`fnc_readerRow`) keep the panel's row rhythm
(`ROW_H_SCREEN`) with a pad above and below; times and reply counts are values,
untracked, at the body size. A quiet net reads "No traffic on <net>" as the
full reader does.

Nothing in the rail can send. `REPLY` and `NEW` open the full TAC//MSG reader
with its right pane in compose — see the tacpad README. That split is
deliberate: composing needs room the rail has not got, and a WILCO fired off a
panel you were only scanning ends up on somebody else's task.

The quick replies under an open thread are **the unit's own**, set in
`tacbft_tacpad_quickReplies` as a comma-separated list, five to a row. An entry
naming a reply template — `roger`, `wilco`, `inprogress`, `cantco`, `close` —
sends that template, so the thread's state still moves; anything else is sent as
those words, as free text. Either way the button is only drawn when the engine
would accept it in the thread being read, so the row can never offer something
the server would refuse.

That list used to be whichever reply templates happened to need no fields —
a list nobody chose. The design draws six phrases a unit actually says, and
which six is a unit decision.

Beside + TEMPLATE are the design's other two: **+ GRID**, which drops your own
grid into the reply box, and **+ MARKER**, a quick reply that is a dropdown of
the map markers, nearest first, and sends the marker's name and grid in one
press.

The squad app's **FILE CASEVAC FOR** *name* opens the CASEVAC card with the
pick-up site already set to that man's position: the one location in the suite
filled in for you, because the button names the man it is filling it in for.

**Each roster row starts with the man's BFT mark** (`tacbft_app_squad_fnc_icon`): the map's
member outline and body in his fire team's colour with his number in it -
`tacbft_bft_fnc_memberNumber`, asked softly; without `tacbft_bft` a team-coloured
square and his place in the group. **LINK** is his reach on DATA
(`tacbft_app_squad_fnc_link`, off `tacbft_voice_fnc_linkQuality` - the number the RADIO
app's CONTACTS reads REACH / NO ROUTE off): a swatch in the quality bands and a
figure, NONE for no route, `-` for an AI, yourself, or no RF.

**Selecting a man opens his MEMBER page** down the right rail, in STRENGTH's
place (`tacbft_app_squad_fnc_member`); BACK clears the selection. STATE as his row
words it; WOUNDS and BLOOD off the MEDIC app's reads
(`tacbft_app_medic_fnc_patientState`, `readBody`, `readStatus` - open wounds per
part, tourniquets, blood volume as a share of 6 L), NO ACE MEDICAL without it; AMMO
(`tacbft_app_squad_fnc_ammoState`); RADIO (his published active net); LINK; DIST with bearing.
**SHOW ON MAP** is `tacbft_app_medic_fnc_showOnMap` (it also marks the MEDIC app to
keep its patient page, as its own SHOW ON MAP does); **CALL** rings him through
the "dial" call hook (TAC-VOIP) and moved here from the table foot - one CALL
on the screen; without TAC-VOIP there is no CALL button. A button whose addon
is missing, or a CALL to an AI, a dead man or yourself, is drawn dead.

**WEATHER > FORECAST** is the engine's forecast and nothing more:
`overcastForecast`, `fogForecast` and `nextWeatherChange` - "BY 14:20", cloud
and fog now > then, and the NOW verdict rules (`WX_AIR_*`, `WX_THERMAL_*`)
applied to them as ROTARY / CAS and THERMAL / DRONES. Arma has no rain or wind
forecast, so the verdicts take those as they are now and the page says NOT
FORECAST. A change further out than 8 h reads PAST 8 H; none pending reads
NONE SCHEDULED. No hourly table is drawn.

A man's own **A/C/E letters are published the moment he presses them**, not when
anything is sent: the roster table draws that column off the same variable, so
pressing AMBER and watching your own row stay green was the screen disagreeing
with itself. **There is no SEND TEAM ACE REPORT any more** — the platoon view
reads every squad's letters at once, live, so the filed roll-up (and the `ace`
template behind it) was a second, staler copy of a state the screens already
carry. The letters are the report.

**The TIC key reports where he stands.**

## TAC//SUPPORT — REMOVED

The TAC//SUPPORT app is gone (user, 2026-11-01, docs/DESIGN_SUPPORT_MESSAGING.md
step 9: "no support interface. The support system stays. The JTAC requests
support by sending a message to the asset"). CAS, artillery, transport,
CASEVAC, airdrop, logistics and QRF are all called by a message to the
asset's box in TAC//MSG (`B:SUPPORT:<assetId>`, the TO picker's SUPPORT
group); the asset answers in the thread. See the support README, "Threads",
and each provider's README.

Removed with it: the app and every helper it had (the map-first board, the
type screens - CAS, ARTY, TRANSPORT, LOGISTICS - and their map layer), its
request dialog on the vanilla map, the app id
`support` (its MENU row, the device soft key and walking-view button), the
board's FLOT markers (`tacbft_flot*`) and the **Danger close distance**
setting (`tacbft_tacpad_apps_dangerClose`) - a request card's own
`dangerClose` option is the threshold now (`tacbft_support_fnc_dangerClose`).

Kept here: the support core's delivery receipt (`tacbft_support_fnc_onAck`),
a SUPPORT line on the notify rail. The support core and every provider stay
(`tacbft_support` README).

## RADIO: the TAC//VOIP app is TAC-VOIP's

The RADIO board - the TAC//VOIP app - is TAC-VOIP's `tacbft_app_voip`
(DESIGN_OS.md 7.0b, O27 / O28: TAC-BFT is the BFT only). It registers app
"radio" when the voice is loaded; the RADIO tile and the MENU row open it by
that id. It also publishes the player's active voice net on the unit he
controls (`tacbft_app_voip_fnc_radioPublish`), as `tacbft_tacpad_apps_radio`:
the squad table's and the member page's RADIO.

Kept here: `fnc_radioRfNodes` / `fnc_radioRfQuality`, RF's quality on the
player's own sets - the squad LINK and the devices' UAV gate read it.

Calling is TAC-VOIP's (DESIGN_OS.md O27: the base BFT has no calling). The
ringing, group adds, quick add, MANAGE role and the call's picture with its
Call picture settings moved to `tacbft_app_voip` on 2026-12-06. The squad
member page's CALL rings through the "dial" call hook
(`tacbft_tacpad_callHooks`) and is not drawn without it.

## Not built yet

- **SQUAD**: MEDIC TO HIM - nothing in the mod sends a medic to a man (the
  CASEVAC card is an air lift; a message cannot be opened pre-tagged MEDICS),
  so the button is left out. The roster's flags column (TX / VOX / buddy):
  talking is live and this table does not tick, and there is no buddy system;
  wounded and no-link are the STATUS and LINK columns. The MEMBER page has no
  blood bar - BLOOD is a figure.

- **RADIO**: the board is TAC-VOIP's now (`tacbft_app_voip`); its not-built
  list is in that addon's README.

- **Glove mode (1c)** and the **admin template builder (1d panel 04)**. The
  picker and the fill-out card are built - in the reader's right pane, not as a
  window - but a template is still something a mission declares in
  `templates.inc.sqf` rather than something a unit builds in game.
- **Net tabs** on the reader — it currently shows every box the player can see,
  which is what `ALL` selects anyway.
- **Tile apps.** COMMS is gone: messaging is TAC//MSG, the reader (O19). `squad` raises an
  event rather than drawing a screen. Weather and radio have tile
  states but no screens in the handoff either.
- **Radio tile** reads game voice (`tacbft_voice_fnc_netState`): the active
  net, its kind, and who is talking on it, `warn` when it reaches nobody. With no
  `tacbft_voice` it is drawn stale ("NO VOICE").

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## The apps are their own addons

DESIGN_OS.md 7.4 step 11 (O29). Same app ids, same tiles, same keys.

| App | Addon |
|---|---|
| WEATHER | `tacbft_app_weather` |
| TIMER | `tacbft_app_timer` |
| ARTY | `tacbft_app_arty` |
| SQUAD | `tacbft_app_squad` |
| MEDIC | `tacbft_app_medic` |

- Each gives its tile through `tacbft_tacpad_apps_tileProviders`. `fnc_tileData` builds RADIO, LOG, MSG and PAC itself. `TILE_CHOICES` is still the order and the names.
- Kept here: SETTINGS, LOG, MENU, the panels (the squad rail is `fnc_panelSquad`), the page kit, the tile system, RF quality.
- `shared.inc.hpp`: the defines this addon shares with the app addons (tile colours, the key/value list, the board numbers). They include it.
- The ARTY settings keep their names (`tacbft_tacpad_apps_artyMrsi`, `_artyMrsiGap`, `_artyGunRange`) and are defined in `tacbft_app_arty`.
- The prose above still describes those apps; their code is in their addons.
- DRONES, JAM, HACK, SCANNER and INTEL were removed (user, 2026-12-07: "remove jamming and hacking, and anthing ew", "remove also drones"). Apps from other mods: `docs/new/APPS_FROM_OTHER_MODS.md`.

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_tacpad`
- `tacbft_support`
- `cba_xeh` _(external)_

## Ships

39 functions. The apps that were here are their own addons now (below).

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_tacpad_apps_show_tiles` | CHECKBOX | Show live tiles |
| `tacbft_tacpad_apps_tileRows` | LIST | Live tile rows |
| `tacbft_tacpad_apps_show_squad` | CHECKBOX | Show squad list |
| `tacbft_tacpad_apps_show_reader` | CHECKBOX | Show message reader |
| `tacbft_tacpad_apps_show_tic` | CHECKBOX | Show troops in contact button |
| `tacbft_tacpad_apps_show_tools` | CHECKBOX | Show map tools |
| `tacbft_tacpad_apps_show_settings` | CHECKBOX | Show settings gear |
| `tacbft_tacpad_apps_tileLayout` | EDITBOX | Live tile layout |

## The mission's themes

The two themes are data, so they stay a config file: class `CfgTacbftThemes` (`CfgTacbftThemes.hpp`), classes `Theme1` and `Theme2`. A mission sets its own in a `tac\bft\themes.hpp` included from its `tac\bft\bft.hpp`; each field it gives is used over the mod's, a field it leaves out keeps the mod's. Read once, the first time SETTINGS > THEME is drawn.

```
class CfgTacbftThemes {
    class Theme1 {
        name = "DESERT";                     // "" = no such theme
        ground[] = {0.20, 0.17, 0.12};       // background, {r, g, b} from 0 to 1, or "#RRGGBB"
        ink[] = {0.95, 0.92, 0.85};          // text and lines
        accent[] = {0.85, 0.55, 0.20};       // selection, alerts
        button[] = {0.28, 0.24, 0.18};
        buttonText[] = {0.95, 0.92, 0.85};
    };
};
```

| Field | Theme1 | Theme2 | What |
|---|---|---|---|
| `name` | `EMBER` | `COAST` | The name on SETTINGS > THEME, under THIS MISSION'S. Empty: no such theme. |
| `ground`, `ink`, `accent`, `button`, `buttonText` | EMBER's | COAST's | The ground (background), the text and lines, the accent (selection, alerts), the buttons, the buttons' text. |

## Functions

<details><summary>38</summary>

- `tacbft_tacpad_apps_fnc_appLog`
- `tacbft_tacpad_apps_fnc_appMenu`
- `tacbft_tacpad_apps_fnc_appPageBar`
- `tacbft_tacpad_apps_fnc_appPageButton`
- `tacbft_tacpad_apps_fnc_appPagePanel`
- `tacbft_tacpad_apps_fnc_appPageTabs`
- `tacbft_tacpad_apps_fnc_appSettings`
- `tacbft_tacpad_apps_fnc_c2Can`
- `tacbft_tacpad_apps_fnc_c2Cells`
- `tacbft_tacpad_apps_fnc_kvRow`
- `tacbft_tacpad_apps_fnc_missionSchemes`
- `tacbft_tacpad_apps_fnc_openLog`
- `tacbft_tacpad_apps_fnc_panelHide`
- `tacbft_tacpad_apps_fnc_panelReader`
- `tacbft_tacpad_apps_fnc_panelSettings`
- `tacbft_tacpad_apps_fnc_panelSquad`
- `tacbft_tacpad_apps_fnc_panelTic`
- `tacbft_tacpad_apps_fnc_panelTiles`
- `tacbft_tacpad_apps_fnc_panelTools`
- `tacbft_tacpad_apps_fnc_panelToolsBtn`
- `tacbft_tacpad_apps_fnc_radioRfNodes`
- `tacbft_tacpad_apps_fnc_radioRfQuality`
- `tacbft_tacpad_apps_fnc_readerRow`
- `tacbft_tacpad_apps_fnc_row`
- `tacbft_tacpad_apps_fnc_setSetting`
- `tacbft_tacpad_apps_fnc_settingCycle`
- `tacbft_tacpad_apps_fnc_settingLocked`
- `tacbft_tacpad_apps_fnc_settingStep`
- `tacbft_tacpad_apps_fnc_ticSend`
- `tacbft_tacpad_apps_fnc_tileChoices`
- `tacbft_tacpad_apps_fnc_tileData`
- `tacbft_tacpad_apps_fnc_tileLayout`
- `tacbft_tacpad_apps_fnc_tileLayoutSet`
- `tacbft_tacpad_apps_fnc_tileLive`
- `tacbft_tacpad_apps_fnc_tileOrder`
- `tacbft_tacpad_apps_fnc_tilePageStep`
- `tacbft_tacpad_apps_fnc_toggleNet`
- `tacbft_tacpad_apps_fnc_toolsRefresh`

</details>
