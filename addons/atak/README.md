# ATAK

`tacbft_atak`

A second device beside the battle management system (user, 2026-12-24: "an ATAK that at least ties into the messaging system"). Map first, its own UI, the owner's mock-up (https://claude.ai/artifact/GhdyXQbCrrNArAd5jBRjns, page ATAK). The battle management system is unchanged.

## Items

GPS slot or inventory. The frames are made by `tools/gen_devices.py` from `art/devices/frames/` into `tacbft_devices` (`CfgTacbftDevices` classes `atakS20`, `atakJugg`). The screen covers the case's opening (no gap); everything drawn over the map keeps inside the opening's `hole[]`, clear of the phones' round corners.

| Class | Item | Screen |
|---|---|---|
| `tacbft_atak_s20` | ATAK Phone (S20 KAGWERKS) | 16:7 |
| `tacbft_atak_jugg` | ATAK Phone (Juggernaut S23) | 16:7 |

## Views

- Walking: a title layer, the phone's size by default (SETTINGS: WALKING SIZE, POSITION, WALKING ZOOM), follows you.
- Full screen: the Open ATAK key (no default, bind your own) or ACE self > Open ATAK; the tablet key too when no battle management tablet is carried (with one carried, the tablet key opens the tablet). It hosts the tacpad shell's apps.
- Over the map: compass needle (points north from where you face) and CENTRE ON ME top left, the zoom pill below the middle, the phone camera's dot mid-left; app icons across the top, MENU far right; HDG and your heading left of the battery; the battery when `tacbft_power` is loaded; radio chips bottom centre with TFAR or ACRE only (`tacbft_devices_fnc_tabletNets`): SR over LR, radio 1 over radio 2, each its channel; the second only with a second radio; none without TFAR / ACRE; your readout bottom right.
- One pane at a time over the right of the screen. A pane or app closes three ways: its top icon again, the X / CLOSE at its top, or ESC (the pane first, the screen on the next ESC).
- The buttons over the map are small groups of their own, never one group over the whole opening: a group takes every click inside it, drawn or not, so the map under it (map tools, taps, drag, wheel zoom) went dead.

## Keys

The battle management system's device keys (`tacbft_devices` binds, set by the player), on the full screen:

- F1 / F2: the first radio's channel back / on (TFAR SR, ACRE radio 1). F3 / F4: the second radio's (TFAR LR, ACRE radio 2). Nothing without TFAR / ACRE or without that radio. The tablet's printed F1-F4 do the same.
- App keys 5-8 (Shift+F1-F4): the player's own key order (`tacbft_devices_fnc_keyPage`). A map tool opens its pane, MSG opens CHAT, an ATAK app opens itself, any other app opens in the shell. The same key again closes it. Otherwise apps open from their icons.
- Up / down: zoom the map in / out, a pane open or not; with CHAT open, move the pick or the traffic.
- Left / right: step through the map tool panes; with CHAT open, back to the channels / into the picked one; yes / no while a two-answer question is up.
- TIC, SELECT NET 1-8 and MUTE NET 1-8 (Ctrl / Ctrl+Shift) as on the tablet.

On the walking view: F1-F4 step the radios, up / down change WALKING ZOOM, app keys 5-8 bring the full screen up on that app. Nothing is taken under a dialog or while typing.

No key labels are drawn on the ATAK; the tablet's printed keys give their job after a 2 s hover.

Zoom: the +/- pill, the mouse wheel over the map, or up / down.

## Apps

Every app in the pane is laid out for it (user, 2026-12-24: "All apps on the ATAK need a redesign to fit on the ATAK"): the full screen turns on the shell's list host (`tacbft_tacpad_paneList`, `HOST_LIST`), and each app draws layout A, LIST - one column, full-width rows, two lines a list item, one line a label and its value, the picked row outlined, the pane scrolls, the one text size. The tablet's layouts are unchanged. A second host (the BMS handheld's enlarged view) can use the same layouts by setting the flag and a paneHandler.

- CHAT: TAC//MSG, the shell's reader laid out for the 16:7 screen (`tacbft_tacpad_fnc_readerPhone`), opened as an app across the opening right of the left buttons. A header line: NEW, CANCEL (writing) or BACK (a picker), the channel or the card, X. Three columns: CHANNELS (`tacbft_tacpad_fnc_readerChannels`: subscribe box, name, unread; ALL NETS last; a press picks the channel, or the addressee while writing), MESSAGES (`tacbft_tacpad_fnc_readerThreads`: tabs ALL / OPEN / MINE / UNREAD, the filter box, the channel's threads newest first, two lines each), and the rest: the channel's conversation with quick replies and a message line with SEND / Enter (`tacbft_tacpad_fnc_readerNetList`), the picked thread with NOTIFY / PIN TO MAP / ACK, the report, the messages, the quick-reply tiles, + TEMPLATE / + GRID / + MARKER / CALL and the message line (`tacbft_tacpad_fnc_readerThreadList`), or the composer. Keys with CHAT open: up / down the thread before / after, left / right the channel before / after.
- CONTACTS: two-line rows, MSG to one player.
- MARKS: DROP MARK, one mark a row. Opened by the radial's DROP HERE it drops on that point.
- DRAW: the draw card (line, square, circle, free, marker; control, layer, colour, name, PLACE). The radial's ADD MEASURE HERE, CONTROL and EDIT open it.
- ROUTES: the NAV route. LAYERS: one layer a row, ON / OFF. MAP TOOLS: one tool a row, GO TO GRID, then RANGE LINE.
- NAV: the target's range and bearing.
- C2 (squad view only: `tacbft_c2_viewForced`): the board as a list, a squad a row, its measures under it.
- CALL FOR FIRE, MEDEVAC, REPORTS: the message cards, one column.
- TIMER: alarms, ARM IN / CUSTOM / ALARM AT, the stopwatch, one column.
- MENU: one row an app. SETTINGS: each setting its name, then its choices.

The tool panes are the tablet's MAP FIRST ones (`tacbft_devices_mfTools`) with a list-host branch.

## The BMS handheld and panels big

With a battle management walking device up and no BMS Tablet, the tablet key and ACE TABLET open this full screen wearing that device's frame, big (`tacbft_atak_fnc_bmsOpen`, from `tacbft_devices_fnc_fullScreen`; `tacbft_atak_bms` while up):

| Carried | Frame |
|---|---|
| BMS Handheld, BMS Flight Handheld, BMS RDC | its own (landscape) |
| BMS Flight Panel | its own, stood up (portrait 3:5) |
| BMS Flight Panels (Left), BMS Flight Panels (Right) | the panel with the F keys: the left one or the right one, by the item |

On a panel's portrait screen (`tacbft_atak_bmsPortrait`) the design is the handheld's stood on its end (a design px is the screen's width over 588), so buttons and text are the handheld's size. The pane is layout A, LIST across the whole width, the lower 60% of the screen, sliding up; the map stays live above it, CENTRE ON ME and the zoom pill top left. Without the ATAK addon the walking view enlarges as before.

- Over the map: CENTRE ON ME and the zoom pill only; the readout; the radial. Marks in the BMS colours; no heading line.
- F1-F4 (keyboard or the printed keys, 2 s hover names the app): the device's app keys in the pane, again to close - the phone's keys on a handheld, the flight panels' keys on a panel (SETTINGS > KEYS). TAC//MSG is CHAT, titled MSG; C2 the squad view; a map tool its pane; any other app the shell's.
- Up / down zoom. Left / right: yes / no to a question, else the app before / after (map, MSG, MARKS, DRAW, ROUTES, LAYERS, MAP TOOLS, C2, TIMER, REPORTS). F5-F8 nothing.
- ESC: the pane, then the screen. The tablet key closes it.

## Device up

With an ATAK and a battle management device both carried, one is up: SETTINGS > DEVICE UP, or the Switch key (no default). ACE self has Open ATAK and BMS Tablet, no switch. Battle management by default. The full screens are each their own: the tablet key opens the battle management tablet, the Open ATAK key the ATAK.

## Settings

The player's own CBA settings (`TAC-BMS Player: ATAK`: Device, Walking view, Map), changed on the ATAK's SETTINGS:

| Setting | Default | What |
|---|---|---|
| `tacbft_atak_pick` | `bms` | Device up with both carried. |
| `tacbft_atak_size` | `0.255` | Walking size, share of the screen's height. |
| `tacbft_atak_position` | `centre` | Walking position along the bottom. |
| `tacbft_atak_zoom` | `0.05` | Walking map zoom. |
| `tacbft_atak_heading` | off | Heading line (the compass button). |
| `tacbft_atak_marks2525` | on | Marks in MIL-STD-2525 fills; off, the BMS colours. |

COLOUR is the battle management system's own colour page (`tacbft_tacpad_apps` SETTINGS, section `colour`, opened alone): one scheme for both devices.

Not checked in game.
