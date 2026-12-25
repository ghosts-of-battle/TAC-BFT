# Test pass, 2026-12-24

One run on the release build before it goes out. None of this has run in game.
Tick each line. Note what broke next to it.

Setup: the test mission, one player, CBA + ACE. A second player for the MSG and C2 lines.

## Devices

- [ ] Phone in the GPS slot: the walking view comes up.
- [ ] Phone in the vest only: the walking view still comes up.
- [ ] No device carried, tablet key: "No device carried."
- [ ] [TAC-BFT] Tablet carried, tablet key: the tablet opens.
- [ ] No tablet, phone carried, tablet key: the phone fills the screen. Again: it shrinks.
- [ ] In an aircraft's crew, tablet key: the vehicle tablet.

## Batteries and charging pack

Setup: Addon Options > TAC-BFT Server: 6 Batteries, Battery time 1 min, Charge time 10 s. Bind Connect charging pack in Configure Addons > TAC-BFT. Carry a phone and a [TAC-BFT] Tablet.

- [ ] Phone view up: the BATT cell counts down. Amber at 20 %, red at 5 %.
- [ ] At 20 %: one "battery low" notice.
- [ ] At 0: "Phone is flat. Connect a charging pack." The phone view goes.
- [ ] Toggle Device with the phone flat: the notice again, the view stays down.
- [ ] Hide the phone with Toggle Device: the BATT % does not drop while hidden.
- [ ] Tablet open: the header bar's BATT counts down. At 0 the tablet closes with the notice.
- [ ] Tablet flat, phone charged, tablet key: the notice, then the phone comes up big.
- [ ] Vehicle tablet: no BATT shown, nothing runs down.
- [ ] Give yourself a [TAC-BFT] Charging Pack: the inventory shows 3.
- [ ] ACE self-interaction > Connect charging pack: a 10 s bar. At the end: "Charged: Phone, Tablet. Charges left: 2." Both read 100 %.
- [ ] Start again, stop the bar early (ESC): "Charging stopped. No charge used." Still 2.
- [ ] Use all 3 charges: the pack is gone. The key then says "No charging pack."
- [ ] Devices full, the key: "Devices full." The ACE action is not shown.
- [ ] Without ACE: the key starts it with a notice; walk 5 m: it stops, no charge used. The key again also stops it.
- [ ] Battery time 0: no BATT anywhere, nothing runs down, the key says "Batteries are off."
- [ ] Dedicated server: the server's Battery time wins on every client.
- [ ] Die and respawn: batteries full.
- [ ] ATAK carried and up: its battery runs down (BATT shows once the ATAK draws it); at 0 its full screen closes.

## Notifications

- [ ] A notification pops up inside the carried device's screen.
- [ ] It fades after the setting's time (default 8 s).
- [ ] With the view down, it shows upper right.
- [ ] Several at once: they queue, none run off the device screen.

## MSG nets

- [ ] Tick a named net's box in the MSG reader: it fills.
- [ ] Player 2 sends to that net: you get the notification.
- [ ] Untick it: the next message to that net does not notify you.
- [ ] Rejoin: your ticks are kept.

## BFT height shading

- [ ] LAYERS > MAP DATA > HEIGHT SHADING: off by default.
- [ ] On: green low ground to tan high ground, map still readable.
- [ ] Zoom in and out: the shading redraws, no stutter.

## C2 view

- [ ] C2 BOARD: a PLATOON / SQUAD row under the tabs.
- [ ] SQUAD: only your squad's row on the board.
- [ ] SQUAD on LIST: only your squad's measures, no filter row.
- [ ] PLATOON: the squads come back.
- [ ] Bind "C2 view: platoon / squad" in TAC-BFT keys: it flips the view with C2 open.
- [ ] Rejoin: the view is kept.
- [ ] The row fits under the tabs on the wide pane.

## Ground models

- [ ] Drop each ATAK device: a model shows on the ground, the right size, not floating or sunk.
- [ ] The textures look right in daylight (no inside-out bumps).

## Radios (TFAR / ACRE loaded)

- [ ] MSG ON NET: three bars beside each man. Walk away: they drop. Out of reach: all red.
- [ ] ACRE: the same bars with ACRE radios.

## Side devices (3:5)

- [ ] MSG, RADIO, SQUAD, C2, NAV on a side device: a header line and full-width rows; the pick outlined.
- [ ] Two side devices: the right one shows the left's pick in full; radios 1-2 under the left, 3-4 under the right.
- [ ] Right panel arrows scroll and move the pick.

## Net chips

- [ ] Every net chip has a green bar along its bottom (tablet and walking devices).
- [ ] `["PLT", 2] call tacbft_devices_fnc_setNetRisk` in the debug console: that chip's bar turns red.

## Live tiles top or side

- [ ] SETTINGS > LIVE TILES > LIVE TILES AT: SIDE. The tablet reopens with the tiles in a column down the map's left edge.
- [ ] More tiles than fit: arrows under the column turn the page.
- [ ] A tile press opens its app. Back to TOP: the row is back under the notification line.

## Tap wheel and NAV ETA

- [ ] One tap on a mark or bare map (BMS map and MAP FIRST): the tap wheel opens.
- [ ] NAV TO a point and walk: the NAV label and NAV page show ETA; standing still, no ETA.

## Settings in CBA

Setup: a dedicated server (or a hosted one) and a second player, both on the same build. The test mission with no `settings.hpp`.

- [ ] Addon Options: the server tabs list as TAC-BFT Server: 1 Parts, 2 Apps, 3 Map tracks, 4 Messages, 5 Layers & tools, 6 Batteries, 7 Tuning, then Admins. Note the order CBA shows them in.
- [ ] Each server tab has its headings (Parts: Unit, Map and messages, Devices and radios, Aircraft). No tab past one screen of scrolling.
- [ ] RPT on start: no `CfgTacbft` or `mission settings` line, no script error from a setting being nil.
- [ ] Server: 3 Map tracks > Men drawn one by one = All tracked groups. The second player sees every tracked group's men, without touching his own Addon Options.
- [ ] Server: 4 Messages > TIC map mark off. A TIC from the second player: no mark on anyone's map. On again: the next TIC marks.
- [ ] Server: 1 Parts > Map tools off: CBA says it needs a restart. Restart the mission: no MAP TOOLS strip for either player. On again, restart: it is back.
- [ ] Server: 2 Apps > ARTY app off, restart: no ARTY app, key or tile for either player.
- [ ] Server: 1 Parts > C2 board and measures off, restart: no C2 app or tile, no C2 lines; RPT says "c2: off".
- [ ] Server: 5 Layers & tools > Intel layer empty, restart: no INTEL layer in LAYERS or DRAW.
- [ ] Server: 1 Parts > Kind of unit = Mech / armor, restart: a player's first keys and layers are the mech ones.
- [ ] Server: 4 Messages > Message cards = Mission's own: the test mission's `cards.hpp` cards show in MSG.
- [ ] The mission's `cba_settings.sqf` with `force tacbft_hatchet_on = false;` on: Addon Options shows it locked.
- [ ] A `tac\bft\themes.hpp` with a Theme1 name: SETTINGS > THEME shows it under THIS MISSION'S; Theme2 keeps COAST.

## Pictures

- [ ] Bind Take Picture. With a phone carried, press it: the phone hides, comes back, notice "Saved: tacbft_....png". Find the file on disk (note where).
- [ ] Save pictures off: the key says so. No phone or ATAK: the key says so.

## Export markers (admin)

- [ ] Admin panel > MISSION > MARKERS > COPY, paste into a text editor: one createMarker line per marker.
- [ ] Paste it into the debug console of a fresh mission on the same map: the markers come back.
- [ ] SAVE, restart the mission, LOAD: the markers come back; LOAD again adds none.

## Vehicle status

- [ ] Get in a helicopter, open the tablet: the boot screen shows alone; VEHICLE STATUS opens after it.
- [ ] VEHICLE STATUS: all text one size; no line over another; long names end in "." inside their column.
- [ ] Damage a vehicle: DAMAGE head and its "N PARTS HIT" side by side, not on top of each other.
- [ ] Flight tablet, VEHICLE STATUS: rows not squeezed, each row taller than its text; DAMAGE + FUEL, then AMMUNITION + COUNTERMEASURES, then APS / VOICE NETS / CREW under each other; no word cut; the page scrolls with the wheel and stays where it was over the 2 s refresh.
- [ ] Ground vehicle tablet, VEHICLE STATUS: same, nothing over anything; rows no smaller than before.
- [ ] Strip at the top: a long callsign + type goes to two lines; the speed moves under them when it does not fit beside.
- [ ] STATE in an aircraft (flight tablet, NGBM Tablet, handheld big): the buttons say SEND STATE and CALL RTB. Rest the mouse 2 s on each: a help line says what it does.
- [ ] SEND STATE: an AIR net message "<callsign> <state> - FUEL n%, n MIN, WEAPONS ..." arrives; a "Sent:" note shows.
- [ ] CALL RTB in the air: the button turns CANCEL RTB (filled), the AIR BOARD shows RTB, an "RTB - FUEL n%" message goes out. CANCEL RTB: EN ROUTE again, nothing sent. On the ground the button is grey.
- [ ] AIRSPACE with nothing drawn: a note at the top says what it is; the list says NOTHING DRAWN and how to draw one; FILTER, NEXT, MAP, REQUEST grey. The tile says NONE / NO AIRSPACE DRAWN.
- [ ] Draw a square on the map with CONTROL = ROZ (floor 0, ceiling 500 m) over the aircraft: AIRSPACE lists it red with INSIDE and the way out; FILTER cycles ALL / KEEP OUT / CONFLICTS; a row picks it; MAP moves the map to its edge; REQUEST opens a C2 message. Rest the mouse 2 s on each button: its help.

## ATAK fixes

- [ ] Full screen ATAK: open MAP TOOLS, use a tool on the map: it draws. Tap, drag and wheel zoom the map.
- [ ] Each top icon: opens its pane or app; the same icon again closes it; the X / CLOSE closes it; ESC closes it, a second ESC closes the screen.
- [ ] +/- pill zooms. F5/F6 (up/down) zoom with nothing open; with a pane open they scroll it.
- [ ] F1-F4 and Shift+F1-F4 open the apps in your own key order; the same key closes. F7/F8 step through the map tool panes.
- [ ] Ctrl+F1-F8 select a net, Ctrl+Shift mute it; the chip shows it. F11 = TIC.
- [ ] Walking view: up/down change the zoom; an app key brings the full screen up on that app. In a dialog or chat the keys do nothing.
- [ ] CHAT: NET line, CHANGE lists the nets with unread counts; pick one. Traffic newest at the bottom, YOU on the right. Type, Enter or SEND: it goes out and shows. A quick reply answers the newest thread. New traffic shows without reopening; typing is not lost.
- [ ] Carry an ATAK and a NGBM tablet: the tablet key opens the tablet; Open ATAK (bind it) and ACE self > Open ATAK open the ATAK. Switch key still swaps the walking view; the two walking views never show together.
- [ ] Change the colours on SETTINGS with an app open: the app stays on top of the buttons.

## Test notes from 0.1.0.67

- [ ] ATAK carried: no NO LINK. One radio chip with your net; a pane or app hides the chip and the readout.
- [ ] Carry an ATAK and a NGBM Tablet: Open Tablet opens the tablet; Open ATAK opens the ATAK.
- [ ] Enlarge the handheld (no tablet carried): 0.6 of the screen high; the same key shrinks it.
- [ ] Carry a NGBM Flight Handheld on foot: the flight frame shows.
- [ ] Live tiles: no overlapping lines; 8 across the top, 6 down the side.
- [ ] Top bar on the vehicle tablet: ADMIN does not cover LINK.
- [ ] Handheld key labels: each bar only as wide as its words.
- [ ] Radial on foot, as a vehicle driver/gunner and as a pilot: each gets its own actions; a passenger gets the on-foot ones; vehicle crew still get FIRE MISSION HERE.
- [ ] ALL IN? (needs 2+ players): crew of a helo, APC or truck with 4+ passenger seats opens the radial: ALL IN? is there; a jeep's crew does not get it. Each passenger gets ALL IN / ABORT on F7 / F8; the first answer takes it down for all; the crew's device pops ALL IN (green) or ABORT (red) with who answered, for the notification Duration.
- [ ] ATAK with TFAR: one chip with the radio and its channel. A two-answer question: F7 / F8 answer it on the ATAK.
- [ ] ATAK with TFAR, SR + LR carried: two chips, SR over LR. Only an SR: one chip. No TFAR / ACRE: no chips. F1 / F2 step the SR channel, F3 / F4 the LR; F5 / F6 zoom with a pane open too.
- [ ] ATAK Tablet: the printed keys read F1-F4 and step the radios like the keyboard; a 2 s hover says what each does.
- [ ] JUMP: as a pilot and as a group leader in back of a Ghost Hawk, take off past 50 m: JUMP? on F7 / F8. NO: gone. YES: JUMP opens, light OFF. RED 60: page RED, everyone aboard gets the warning. GREEN: page GREEN, everyone gets GO. Land: page OFF; next take-off asks again.
- [ ] ACE self menu in a truck: VEHICLE SYSTEM and TABLET; in a helicopter: AIRCRAFT SYSTEM and TABLET. TABLET opens your own NGBM Tablet in both.
- [ ] Vehicle tablet in a car, an APC, a tank and a boat: the tan frame, screen in its hole, F1-F8 and the arrows click; at night the keys glow green. In a helicopter: the flight frame.
- [ ] ATAK radial: only NAV TO, ADD TO NAV, RANGE LINE FROM ME, POINT HERE, DROP HERE, the draw items, MESSAGE, CALL FOR FIRE, MEDEVAC, DETAILS. Opening MSG any way on the ATAK or a big handheld lands in CHAT, never the tablet's net view.
- [ ] MSG list: the ROUTINE / PRIORITY / FLASH chip frame clears its word. ATAK: the radial's info box sits under the icon row, MENU stays clear.
- [ ] In a car or APC as driver, gunner or commander: ACE self menu shows VEHICLE SYSTEM (no item needed); in a helicopter's crew, AIRCRAFT SYSTEM. As a passenger: neither. TABLET shows in a vehicle only with a NGBM Tablet carried. In a crew seat with no tablet, the tablet key opens the vehicle system. On foot, the tablet key with only a BMS Panel opens it big (see the panel big lines below).
- [ ] On foot with only a NGBM Handheld: the tablet key (and ACE TABLET) opens it big in its own frame, a mouse cursor, the view does not turn. The map follows you; drag it, CENTRE ON ME brings it back; + / - zoom. No icon row, no MENU, no radio chips; the readout bottom right. ESC closes it; open again, the tablet key closes it.
- [ ] Same with a NGBM Flight Handheld (flight phone frame) and a NGBM RDC (RDC frame).
- [ ] On foot with only a BMS Panel: the tablet key opens it big, standing up, in its own frame, a mouse cursor, the view does not turn. CENTRE ON ME and + / - together top left; the readout bottom right. Same with BMS Panel 2 and a NGBM Flight Panel (flight panel frame, keys on its edge).
- [ ] Panel big: F1-F4 (keyboard and clicked on the frame) open the apps set for the side devices' keys in SETTINGS > KEYS, in a pane across the whole width over the lower part, sliding up; the map stays live above it and takes drags, the wheel zoom and the radial. Rows full width, the picked row outlined, the same text size as the handheld big. UP / DOWN zoom, LEFT / RIGHT step the apps; ESC the pane, then the screen.
- [ ] BMS Panels (2) and NGBM Flight Panels (2): the tablet key opens one big screen in the frame of the panel set in Device keys on; set it to the other edge and open again: the other panel's frame. Close it: both walking panels come back as before.
- [ ] Handheld big: F1-F4 on the keyboard and clicked on the frame open the keys' apps in one pane on the right, again to close; 2 s hover on a frame key shows F1: and its app. Set a key to TAC//MSG: MSG opens on its channels (the shared CHAT); arrows move in it. A map tool key opens its pane. UP / DOWN zoom. LEFT / RIGHT step map, MSG, MARKS, DRAW, ROUTES, LAYERS, MAP TOOLS, C2 (squad view), TIMER, REPORTS; with a yes / no up they answer it. ESC with a pane open closes the pane only.
- [ ] Handheld big: hold on the map: the radial; DROP HERE opens MARKS, ADD MEASURE HERE opens DRAW. Marks in the BMS colours. Notifications pop up inside its screen.
- [ ] ATAK full screen after the handheld big: icon row, MENU, compass, radio chips and battery all back; F1-F4 step the radios as before.
- [ ] Handheld big after a panel big: the pane back on the right at 60% of the width, sliding in from the right; zoom pill under the middle; F1-F4 the phone's keys.
- [ ] In a helicopter: no marker of your own, only the aircraft's. With no device carried, no walking view.
- [ ] Radial RANGE LINE FROM ME: the line goes on your next map press and when the screen closes. ADD TO NAV sits next to NAV TO. ATAK radial: no RANGE CARD.
- [ ] MSG rail: subscribe boxes in one column at the left; ticking MEDICAL ticks MIST and MEDEVAC. Not a medic: no MEDICAL / MIST, MEDEVAC shows. Not a group leader: no C2.
- [ ] Arsenal: NGBM Tablet under Misc items, with a handheld in the GPS slot; no missing-picture error. The tablet key opens the tablet.
- [ ] Flight tablet: the key labels sit above the radio chips and read clearly; the chips are not cut by the frame.
- [ ] Handheld map: squad numbers with no dark box; no white dot over you. Get in a helicopter with a NGBM Handheld: it stays the handheld frame.
- [ ] Rest the mouse 2 s on a radial action, a frame key and an ATAK icon: a help line shows; moving off hides it.
- [ ] Two BMS Panels (2) on foot, then two NGBM Flight Panels (2) flying: one panel shows the map, the one set in Device keys shows the app (AROUND YOU first). F1 / F2 zoom the map; F3 / F4 step the apps; F5 / F6 pick in a list, scroll a page; F8 opens the picked line; F7 goes back, then to AROUND YOU. In MSG: F8 opens the message, F7 back to the list.
- [ ] Two panels: Addon Options > Device keys on, change it: the map and the app swap panels.
- [ ] One handheld or panel, walking and flying: F1-F4 apps, F5 / F6 zoom, hold F7 / F8 for the quick look, as before.
- [ ] Full screen NGBM Tablet and vehicle tablet: F5 / F6 scroll. F7 / F8 step to the app before / after: the map, then every app (or your order from SETTINGS > KEYS); the key labels read PREV APP / NEXT APP.
- [ ] Two panels: bind Map zoom in / Map zoom out; they zoom the map panel, and its UP / DOWN show ZOOM labels. Unbound: no labels.
- [ ] NGBM Tablet, vehicle tablet and flight tablet: a + over a - at the map's foot right, clear of the live tiles (top and side), the net chips, the key labels and the readout. + zooms in, - out. Open an app: they go; close it: they are back. 2 s hover: ZOOM IN (UNBOUND) / ZOOM OUT (UNBOUND).
- [ ] Bind Map zoom in / Map zoom out, open the NGBM Tablet: the keys zoom the map; with an app open they do nothing. The hover help shows the keys.
- [ ] Handheld and side panels: zoom on F5 / F6 as before; no + / - on them.
- [ ] Vehicle tablet: click the POWER key left of the screen: the tablet closes. 2 s hover: POWER: close. No label beside it.
- [ ] A two-answer question up on the tablet, a handheld and two panels: F7 yes, F8 no; with no question F7 / F8 do their usual job.
- [ ] Alt + F5-F8 do nothing; no Alt keybinds in CBA keybinds for TAC-BFT.
- [ ] Eden > TAC-BFT > Billboards: F Keys: One Device, F Keys: Two Panels, F Keys: ATAK place and read right.
- [ ] ATAK CHAT: opens on CHANNELS - each channel a two-line row (name and unread count, newest subject under it), subscribe boxes in one column at the left, sub-channels indented. Tick FIRES: its sub-channels tick too. Press a channel: its traffic, newest at the bottom, quick replies, the line and SEND; "< CHANNELS" goes back. Keys: up / down move the outline, right goes in, left comes back, up / down in a channel show older / newer.
- [ ] ATAK MARKS, ROUTES, LAYERS, MAP TOOLS, DRAW: one column of rows at the one text size, no two-column tiles, LAYERS' ON / OFF small; the pane scrolls when long. The picked row is outlined.
- [ ] ATAK DRAW: LINE / SQUARE / CIRCLE / FREE / MARKER draw on the map; a marker's icons one a row with their names; PLACE puts it on its layer.
- [ ] ATAK radial: ADD MEASURE HERE, CONTROL and EDIT open DRAW with the item loaded. DROP HERE opens MARKS on that point: "AT <grid>", pick a mark, DROP ... HERE drops it there.
- [ ] ATAK MENU: one row an app, icon and name. SETTINGS: each setting its name, then its choices across the pane. CONTACTS: two-line rows with MSG.
- [ ] ATAK C2 (squad view), TIMER, CALL FOR FIRE, MEDEVAC, REPORTS: header with the name and X; one column; nothing cut off at the pane's right; long ones scroll. On the NGBM tablet the same apps look as before.

## List-host leftovers (2026-12-24)

- [ ] ATAK, then the handheld big: OPEN THREAD on a FLASH banner. The header reads BACK, the subject, X. Messages two lines each (who and time, then the words), newest at the bottom, yours on the right; the pane opens at the bottom and scrolls. Quick replies and the line with SEND under them; type and SEND: it goes into the thread. A closed thread: THREAD CLOSED, no line.
- [ ] Same thread: BACK closes it and CHAT opens in the thread's channel. X closes it to the map.
- [ ] ATAK REPORTS, pick a card, type a long text in a field: the MESSAGE PREVIEW grows as you type, nothing cut; SUBJ and SEND move down; the field keeps the cursor.
- [ ] Handheld big up: SETTINGS > KEYS, change phone key 1; rest the mouse 2 s on F1 on the frame: the new app's name.
- [ ] SETTINGS > KEYS: Reports (the report cards) is in the phone, side and tablet key lists, not in the quick looks. On a handheld big and on the ATAK (app key) it opens REPORTS, again closes it; on the NGBM Tablet it opens TAC//MSG on the cards, again closes it; on a walking phone it opens the cards.
- [ ] C2 LIST on the ATAK and on the NGBM Tablet: DELETE is outlined, not red.
- [ ] NGBM Tablet: arsenal picture is landscape; BATT shows first in the top bar's right side.
- [ ] MSG card on the tablet: the form is wider, the preview narrower; template fields do not wrap. On a handheld/ATAK the preview starts at 2 lines.
- [ ] Tablet map panels (LAYERS, CONTACTS, MAP TOOLS, MARKS, NAV): an X top right closes the panel, also after scrolling.
- [ ] No ATAK Tablet in the arsenal.
- [ ] No RANGE CARD item on the radial, on any device.
- [ ] BMS / vehicle / flight tablet: no + / - on the map; the frame's UP / DOWN zoom the map with or without an app open.
- [ ] NGBM Tablet with live tiles on top: each key label on the right sits level with its key (F1 does not cover F2).
- [ ] Live tiles at SIDE: the column is narrower.
- [ ] Tablet SETTINGS lists LIVE TILES: show, top/side, positions, each tile on/off.
- [ ] In an aircraft with a NGBM Tablet: ACE self > NGBM Tablet opens the NGBM Tablet; AIRCRAFT SYSTEM opens the flight tablet; no Switch entries.
- [ ] ATAK MENU: tiles, not a list.
- [ ] Ground vehicle, front passenger seat: ACE self shows VEHICLE SYSTEM; a rear seat does not.
- [ ] Vehicle tablet: a squad's label has no dark box and is readable.
- [ ] Tablets: the key-label strip on the key edge is narrower; labels still readable.
- [ ] ATAK S20/S23: the map stays inside the case's opening, the case's corners not covered; the walking view is 20% bigger.

## Radial (2026-12-24): every host - NGBM Tablet, vehicle tablet, flight tablet, handheld big, panel big, ATAK

- [ ] With no route set, hold on the map: ADD TO NAV is on the ring, the segment right after NAV TO (clockwise). Press it: nav starts to that point. Again on another point: it is added to the end. Same on a track.
- [ ] Ring with more than 8 actions (a track on the tablet): NAV TO and ADD TO NAV are on the same page.
- [ ] Every host, vehicle tablet included: the box's text is all one size, the same as the rest of the screen - no line smaller or bigger than another, nothing squeezed; the box no wider than its longest line needs.
- [ ] Hover every segment: the name row in the box never wraps or is cut; the box is as wide as its longest line and stays inside the map. Rest 2 s: the help line shows whole, no word under the line.
- [ ] On foot: mouse on MSG ABOUT opens a list beside it: CALL FOR FIRE - GRID, CAS REQUEST (9-LINE), INSERTION (HLZ), MESSAGE, OTHER CARD. A row lights and is named in the box under the mouse. Another segment closes the list; going off the ring to the list keeps it.
- [ ] Press CALL FOR FIRE - GRID: the composer opens on that card, its target grid the pressed point. Same for CAS (line 6) and INSERTION (the LZ line). MESSAGE: a plain message pinned on the point. OTHER CARD: the picker; the card picked takes the point.
- [ ] A press on MSG ABOUT itself opens the same list, it does not send anything.
- [ ] In a ground vehicle crew seat: the same three cards. In a pilot / aircrew seat: SALUTE, BATTLE DAMAGE ASSESSMENT, AIRFRAME CHECK-IN, then MESSAGE and OTHER CARD; no CALL FOR FIRE, CAS, FIRE MISSION HERE, DROP HERE, MEDEVAC, MEDIC, SQUAD, TEMPLATE on the ring.
- [ ] ACE self menu: on foot with only an ATAK, no NGBM Tablet entry, only Open ATAK; with a tablet, NGBM Tablet opens it (on foot, vehicle, aircraft); crew seat adds VEHICLE / AIRCRAFT SYSTEM.
- [ ] Battery: NGBM Tablet bar shows BATT nn% first on the right; NGBM handheld big screen shows it top right; walking handheld status row shows BATT; ATAK top row shows it. Vehicle/flight tablet: none (vehicle powered).
- [ ] ATAK S20 and S23: no black dot at the left edge of the screen.
- [ ] ATAK (S20, S23) and NGBM handheld big screen: MARKS, DRAW, LAYERS, CONTACTS panels are narrow (about a fifth of the screen) and only as tall as their rows; the map shows around them. MARKS: eight tiles 2 across, label box, layer + DROP HERE in one row. Radial DROP HERE: pick a tile, type a label, DROP HERE (or Enter) puts it on the radial's point with the label and MARKS closes. MARKS app: pick a tile (ARMED line), press the map: the mark lands there with the label, no wheel opens. DRAW: tool icons, words, swatches compact; PLACE CANCEL UNDO REDO one row. LAYERS: tick rows under folding headers. A LAYER drop-down top left of the map (tablet: right of the crosshair) lists only ticked-on layers; a pick changes the layer DRAW and MARKS put things on.

## ATAK apps from the MENU (2026-12-24): ATAK S20 / S23 and the NGBM handheld big screen

- [ ] MENU > MEDEVAC: the 9-line card opens in the pane (the card's name and X in the header), not CHAT. Fill it, SEND: it is sent and the pane closes to the map.
- [ ] MENU > CALL FOR FIRE: the CALL FOR FIRE - GRID card opens in the pane.
- [ ] MENU > REPORTS: the card picker (REPORTS) opens; pick a card, it opens; BACK goes back to the picker; X closes.
- [ ] CONTACTS > MSG on a man: a new message to him opens in the pane. Radial > MSG ABOUT > a card: that card opens in the pane with the point.
- [ ] MENU > C2: TAC//C2 opens in the pane (tabs, then the list or the draw steps). MENU > TIMER: TIMER opens (ARMED ALARMS, SET AN ALARM, STOPWATCH). Neither is a blank pane.
- [ ] MENU > CHAT, CONTACTS, MARKS from the MENU tiles: each opens with its rows showing.
- [ ] MARKS: pick a mark - the pane redraws with the mark picked (ARMED), not a grey pane. Press the map: the mark lands there.
- [ ] Each app's icon / tile pressed again closes it.
- [ ] NGBM Tablet: MSG > NEW, a template card, the FLASH banner's OPEN, a task's thread: each opens as before.
- [ ] Vehicle tablet seats: Hunter/Ifrit/Strider front passenger gets VEHICLE SYSTEM, back seats do not; HEMTT/Tempest cab yes, bed no; helicopter pilot + co-pilot get AIRCRAFT SYSTEM, door gunner and passengers do not (a passenger's tablet key opens his own device); Offroad, quad, boat: none.
- [ ] tac\bft\vehicles.hpp: add `class C_Offroad_01_F {seats[] = {"driver", "front"};};` - Offroad driver and front passenger get VEHICLE SYSTEM, back seats do not; `class B_MRAP_01_F {seats[] = {};};` - the Hunter has none.
- [ ] Boat: driver of an armed boat and of an SDV gets ACE self > Boat System; it opens in the grey maritime frame (night frame with Device frame light); passengers get none.

## DRAW, MARKS, MAP TOOLS on the ATAK (2026-12-24): ATAK S20 / S23, then the same on the NGBM handheld big screen

DRAW (the ATAK's DRAW icon):
- [ ] The pane opens on the right in two columns, the map left of it; one text size; no row cut off.
- [ ] Top row: LINE SQUARE CIRCLE FREE MARKER icons, the picked tool's name beside them; MARK at the right, and the grid of the first press once you press the map.
- [ ] MARKER: the tabs UNITS AIR SUPPORT POINTS ATTACK DEFEND OBSTACLES WATER PLACES one a row; each tab shows its icons beside them; the picked icon's name over them (PICK AN ICON when none).
- [ ] UNITS: pick FRIEND / HOSTILE / NEUTRAL / UNKNOWN - the unit icons change shape.
- [ ] SIDE AND COLOUR: the four sides and the nine colour squares; the picked one outlined thick.
- [ ] ICON SIZE S M L and DESTROYED; UNIT SIZE SINGULAR to PLATOON; DIRECTION NW N NE / W STATIONARY E / SW S SE - each pick shows on the map preview.
- [ ] ATTACK: an axis arrow - press 2 to 6 points, right press ends; a task graphic - press start, then end. WIDTH S M L there.
- [ ] AIR or POINTS icon carrying an air control: FLOOR M and CEILING M boxes; type in them.
- [ ] Press the map with a marker picked: the icon goes there, no wheel opens. PLACE: it is on the map.
- [ ] LINE: CONTROL drop-down opens and picks; press points, right press ends; WIDTH / STYLE S M L SOLID DASHED; PLACE.
- [ ] SQUARE and CIRCLE: two presses; CIRCLE shows RADIUS n M; FILL / STYLE 0% 25% 50% SOLID DASHED; PLACE.
- [ ] FREE: hold and drag, release ends; PLACE.
- [ ] DRAW ON LAYER: the drop-down lists your layers; the pick is the layer it goes on.
- [ ] NAME OR NUMBER: type a name, Enter places it (or PLACE); the name shows on the map.
- [ ] CANCEL clears the drawing; UNDO takes the last one back, REDO puts it again; Ctrl+Z / Ctrl+Y the same.
- [ ] Radial on your drawing > EDIT: DRAW opens with it loaded (EDIT at the top right); change it, PLACE. Radial > DELETE: it goes. Mouse over it + Delete key: it goes.
- [ ] Radial on a point > ADD MEASURE HERE, and on a line > CONTROL: DRAW opens with it loaded.

MARKS (the ATAK's MARKS icon):
- [ ] The pane opens in two columns: left the eight marks (icon, side over name), CHANGE THESE IN SETTINGS > MARKS; right LABEL, ON LAYER, FROM ME. All eight show without scrolling.
- [ ] Pick a mark: the top line says PRESS THE MAP: <mark>, the mark outlined thick, no grey pane. Press it again: disarmed.
- [ ] Armed, type a label, press the map: the mark lands there with the label; no wheel opens.
- [ ] Type a label, Enter: the mark picked last is armed; press the map: it lands with the label.
- [ ] ON LAYER: the pick is the layer the mark goes on (and the map's LAYER drop-down shows it).
- [ ] FROM ME: type DIRECTION degrees and DISTANCE metres, or press N..NW and 50 M..250 M (again clears); DROP <SIDE> <MARK>: it lands that far that way from you (empty = at your feet), with the label.
- [ ] Radial on a point > DROP HERE: MARKS opens with AT <grid>: PICK, THEN DROP HERE; pick a mark, type a label, DROP HERE (or Enter): it lands on that point with the label and MARKS closes.
- [ ] Change SETTINGS > MARKS mark 1: MARKS shows the new mark.

MAP TOOLS (the ATAK's MAP TOOLS icon):
- [ ] The pane opens in two columns: left the nine tools with icons, right what to press, GO TO GRID box and button, CLEAR TOOL DRAWINGS; RANGE LINE under it with its three steps.
- [ ] RULER: press two points - the line with its distance and bearing on the ATAK map; no wheel opens.
- [ ] PROTRACTOR: press the centre, then a bearing.
- [ ] RANGE RINGS: press the centre - rings drawn.
- [ ] ROUTE: press each point in turn - legs with distances.
- [ ] ROAD ROUTE: press each point - the legs follow the roads.
- [ ] LINE OF SIGHT: press start, then target - the line and the height strip.
- [ ] VIEWSHED: press where to look from - the seen ground drawn.
- [ ] READ GRID: move the mouse - the grid reads out.
- [ ] CENTRE ON ME: the map centres on you.
- [ ] The running tool outlined thick; pressed again it stops; another tool stops the first.
- [ ] GO TO GRID: type 6, 8 or 10 figures, press GO TO GRID - the map moves there; a bad grid says so.
- [ ] CLEAR TOOL DRAWINGS: the tools' drawings go.
- [ ] RANGE LINE: NEW LINE, press start then end (map or a unit) - the line with range and bearing; CLEAR ALL; X on a line takes it down.
- [ ] Close the pane (X or ESC): a running tool stops, its drawings stay.

The tablets:
- [ ] NGBM Tablet, vehicle and flight tablet: DRAW, DROP MARK, MAP TOOLS and RANGE LINE look and work as before.
- [ ] ATAK and NGBM handheld big screen, CHAT: three columns (CHANNELS, MESSAGES, the conversation or thread) across the screen, nothing over the case or the left buttons, no text cut or wrapped; pick a channel - its threads and its conversation show; type in the line and press SEND (and Enter) - the message shows on the channel; open a thread - its report, messages, quick replies, + TEMPLATE / + GRID / + MARKER, the line and SEND work; NEW opens the composer beside the lists, CANCEL leaves it; up / down step the threads, left / right the channels; X and CHAT again close it. The tablet's TAC//MSG looks and works as before.

Test 2026-12-24, round 3:
- [ ] NGBM Tablet, vehicle, flight and boat tablets: the key icons beside F1-F8 and the arrows are whole, not cut in half.
- [ ] Hold the radio modifier: the keys read the channel names, not PRC 152 on each.
- [ ] LAYER drop-down on the tablets, the NGBM handheld and the ATAK: its words on one line, the open list too.
- [ ] VEHICLE STATUS (ground vehicle and helicopter): opens wide, its columns side by side, nothing squeezed.
- [ ] MSG on the tablets takes the whole screen, reading and writing; a template's REQ / 0-9 / AUTO / MARKER read whole.
- [ ] Battery icon on the ATAK, the handheld big screen and the walking BATT cell matches the percentage (99% = full).
- [ ] Runways (RUNWAYS layer on): a coloured box over the strip, its number at each end.
- [ ] With NUMBER ONLY labels: a key lower left of the map, 2 NAME, 3 NAME ..., on the tablets, the handheld big screen and the ATAK (right of its buttons); AI members too; the walking views too (handheld and ATAK).
- [ ] M1301 ISV: driver and front right seat get Vehicle System (with and without a driver in); the middle and rear seats do not. A ground vehicle's front passenger gets it, the rear passengers do not.
- [ ] Open the tablet from the ACE self menu: F1-F4 show their icons at once, not net names.
- [ ] Name key: same text size zoomed in and out, the whole box on screen, on every tablet, the handheld and the ATAK, walking and full.
- [ ] Key icons centred on their F keys; F8 MORE shows 1/3, nothing cut.
- [ ] VEHICLE tile: FUEL badge, the fuel % as the big number.
- [ ] SETTINGS has no LAYERS page; the LAYERS app still turns layers on and off.
- [ ] Vehicle tablet in a car or boat: SETTINGS shows VEHICLE (fuel low / critical), not FLIGHT; in a helicopter: FLIGHT, not VEHICLE.
- [ ] CBA BFT colours: Runway colour changes the runway box.
- [ ] MSG NEW with a template: the preview column is wider.
- [ ] Quad bike and kart: no Vehicle System. Rubber assault boat, rescue boat and water scooter: no Boat System in any seat; a RHIB or patrol boat's driver still has it.
- [ ] Key icons sit on the middle of their F keys on the BMS, vehicle, flight and boat tablets; F8 MORE with 1/3 under it, whole.
- [ ] Name key shows every name, none cut, on the tablets.
- [ ] ATAK MARKS: N NE E SE / S SW W NW in two even rows, readable; distances in even rows.
- [ ] ATAK DRAW (MARKER): tabs three across, ICON SIZE shows S M L, PLACE CANCEL UNDO REDO on screen.
- [ ] Vehicle and flight tablet DRAW (F3): labels above their buttons, rows not packed; scrolls when longer than the map.
- [ ] Press the BFT tile with an app open: the app closes, the map shows.
- [ ] ATAK DROP MARK: the note under the eight marks reads in full (wraps), nothing cut.
- [ ] Tablet MARK (BMS, vehicle, flight, boat, handheld big screen): rows taller, labels clear of their buttons, no empty space under UNDO / REDO.
- [ ] NGBM handheld walking: the squad name key is half the size it was, still readable.
- [ ] Tablet MARK: no DRAW label, no DRAW ON LAYER; icons big enough to read; the card fits the map without scrolling.
- [ ] Draw something with the map's LAYER drop-down on a layer: it lands on that layer.
- [ ] Open the NGBM tablet from the ACE self menu: F1-F5 show the app icons after the boot, not radio channels.
- [ ] Move the mouse over the map (tablets, handheld, ATAK): the what-is-here box follows, on the left above the squad names; a press still opens the radial with its box there.
- [ ] Squad of more than 16: the name key shows 16.
- [ ] Flight tablet in a helicopter: Ctrl + F2 changes the radio channel, Ctrl + Shift + F mutes; neither opens an app. If the channel does not change, send the RPT lines starting "radio chip".
- [ ] ATAK walking view: the round corners cover the map; nothing shows through the case; the squad names are inside the opening.
- [ ] Vehicle tablet: no small grey boxes beside the left arrow keys.
- [ ] Compass beside CENTRE ON ME on the tablet, vehicle/flight/boat tablets, NGBM handheld and both ATAK phones: the arrow turns as you turn, degrees under it, N at the top; the layer drop-down and the details drawer do not overlap it.
- [ ] Map screen (M): a TAC-BMS diary subject with 12 pages, Start here at the top; after a respawn it is still there, once.
- [ ] Eden > Billboards > TAC-BMS - Two Flight Panels: the board shows both panels and their keys.
- [ ] Compass needle: turn on the spot - it keeps pointing north (facing east it points left). Dark by day, white at night; Addon Options > Compass day / night colour change it. On the handheld's walking map, the tablet map and the ATAK top left; gone on the walking map while an app page shows.
- [ ] Heading in degrees in the top bar of the handheld, the tablet (HDG 005°), the ATAK and the NGBM handheld full screen.
- [ ] Handheld top bar: HDG with your heading.
- [ ] Squad names on the handheld at the same size as the top bar text; SETTINGS > SQUAD NAMES SIZE changes them at once.
- [ ] Open the handheld big with Ctrl in the key, close it: no channel names ("P") left on the walking view.
- [ ] NGBM Tablet weight 16.
- [ ] In any vehicle: no squad names box on any device.
- [ ] ACRE in an aircraft with racks: the rack radios show as VEH ... chips.
- [ ] Two flight panels: each radio's channels split 2 + 2 across the panels; the F-key panel opens on messages; no squad or radio page by default.
- [ ] Flight panel top bar: two lines, readable.
- [ ] MSG tile and pages say NO NEW / NO MESSAGES, never QUIET / NO TRAFFIC.
- [ ] No TW-950 in the arsenal with TFAR or ACRE.
- [ ] Two flight panels in an aircraft: F2 shows FLIGHT (status, speed, height, heading, engine, fuel, endurance, JOKER / BINGO, weapons, damage), every line inside the panel; F5 / F6 scroll it. On foot F2 does nothing.
- [ ] Two flight panels: F3 opens the report cards; Shift + F3 / F4 switch between messages and FLIGHT.
- [ ] Two flight panels: holding Shift shows MAP ZOOM IN / OUT on F1 / F2.
- [ ] Map > TAC-BMS diary: the how-to pages, then a Settings page per Addon Options tab; every setting with what it does and its default; text like "SETTINGS > KEYS" shows the > sign.
- [ ] TAC-BMS diary off (Addon Options > TAC-BMS Server: 1 Parts): no TAC-BMS subject in the diary after a restart.
- [ ] Fuel: the word FUEL green over 60 %, yellow 30-60 %, red under 30 %; the number plain - on the VEHICLE tile and VEHICLE STATUS. FLIGHT: the word FUEL coloured by JOKER / BINGO.
- [ ] No radio.hpp in the mission: PRC-343 chips B1 CH1 to B1 CH8, Ctrl + F1 = channel 1, Ctrl + F2 = channel 2 on the radio itself; PRC-152 / 117 chips its preset's channel names, else frequencies; TFAR chips frequencies. With radio.hpp names: those names.
- [ ] Radio chips: 8 a radio on the tablet, vehicle and flight devices (ACRE and TFAR), no mission radio.hpp.
- [ ] ACRE vehicle with a 117 in a rack your seat reaches: a VEH 117 chip row; Ctrl + F key on it uses the radio and sets the channel.
- [ ] Only the NGBM tablet carried: LINK green, tracks live.
- [ ] Vehicle tablet: no grey boxes at the map's left edge; VEHICLE STATUS closed on open, the VEHICLE tile opens it.
- [ ] ATAK with a big squad: names box no taller than about a third of the map, "+N" for the rest.
- [ ] S20: both right corners rounded like the left, no lip, no step under the clip.
- [ ] Flight side panel, a CASEVAC thread: LINE 1 to LINE 9 on one page.
- [ ] Held ATAK: the names box small, "+N" past a third of the map; Squad names size changes it.
- [ ] Held S20 / S23: compass, top row (heading, battery) and readout shown; names small.
- [ ] ATAK full screen and tablet: left drag moves the map (FOLLOW off), wheel zooms; CENTRE ON ME follows again.
- [ ] Two flight panels: chips 1-2 left, 3-4 right; GRID / HEADING over the map panel, compass under it; tablet key with only panels does nothing.
- [ ] Tablet: under each printed arrow's label the bound key (F5-F8 by default); rebind one, it changes.
- [ ] Two flight panels, a 9-line read in full: THREAD head and section names tighter; all nine lines fit.
- [ ] Two flight panels: MSG, RIGHT into a message: QUICK REPLIES listed under it with their keys; F1 sends the first. LEFT back to the list: F1-F4 open apps again.
- [ ] Flight panel keys default: F1 MSG, F2 FLIGHT, F3 RADIO, F4 none (fresh profile or reset the setting).
- [ ] 9-line line 6 ticked P: the message reads Possible enemy troops - approach with caution, on the side panel and the tablet reader.
- [ ] Call for fire, Adjust fire ticked: reads Adjust fire, not A; LZ GREEN still reads GREEN.
- [ ] Side panel, message in full: no NEWEST heading; lines right under the pick.
- [ ] Side panel / phone chips: the lit chip's name the same size as the others, no B beside it.
- [ ] Chips on tablet, ATAK, phone, side panels: L / R / B letter at the chip's end, same size as the name; flight panels: names not cut.
- [ ] ATAK S20 and S23, full screen and held: compass where it was, not under the bar; grey bar right of it; CENTRE ON ME and LAYER level with the bar's icons; names and POINT box at the left edge. Night colour scheme: bar text brighter.
- [ ] NGBM handheld full screen: the walking view's status bar across the top; compass, CENTRE ON ME, LAYER in a line under it.
- [ ] ATAK and NGBM handheld full screen: no + / - buttons by default; turn on Zoom buttons (ATAK > Map): they show under the bar; wheel zooms and stays; right-drag or left-drag pans and stays.
- [ ] Held S20: squad names smaller.
- [ ] Vehicle tablet: the bound key (F5-F8) beside each printed arrow, no grey box.
- [ ] Two flight panels: F2 opens FLIGHT, not SQUAD, without touching settings (once-only fix); F3 RADIO.
- [ ] ACRE in a vehicle with racks: RADIO page lists the 343 and each VEH 117.
- [ ] Your own CASEVAC, read in full on the flight panels: quick replies show WAIT ONE, SMOKE OUT ... besides CLOSE; F-key sends the words.
- [ ] Arrows on every device: bound key printed ON THE FRAME under each arrow, whole, one line, nothing in the screen; rebind to CTRL+F1: still one line; night frame: green.
- [ ] ATAK S20 / S23: compass under the bar, CENTRE ON ME at the bar's left end, bar items level; readout box narrow, MSL not squeezed.
- [ ] CASEVAC read by the crew: ACCEPT, EN ROUTE, ON STATION only; ACCEPT takes it (ON TASK). A mission replies.hpp casevac receiver[] replaces them.
- [ ] NGBM handheld full screen: top bar shows the walking bar's icons (NET, MESH, GPS, HDG, MSG, BATT); compass, CENTRE ON ME, layer right under it.
- [ ] Two flight panels reading a CASEVAC: no REPLY CASEVAC on the map panel. Popups clear the status bar. Map tap wheel MSG: 9-LINE CASEVAC listed.
- [ ] NGBM handheld full screen: compass, CENTRE ON ME, layer just under the status bar, no empty band; ATAK: compass just under the grey bar.
- [ ] Flight panels and phones, key labels off: open a CASEVAC, no quick replies or other words beside the keys in the screen; only the arrow keys' binds on the frame. Map panel line: grid, heading, battery icon + %, one line, no words.
- [ ] S20 and S23 walking: top bar heading (HDG 048°) and battery % read in full, no "..".
- [ ] NGBM handheld full screen: no where-am-I box bottom right.
- [ ] NGBM handheld full screen top bar: grid, SPD km/h, heading, battery at the far right.
- [ ] S20 / S23 walking and full screen: squad list, top bar heading + battery, where-am-I box, radio chip all the same font and size; chip name not shrunk.
- [ ] ACRE, aircraft tablet RADIO app: the vehicle's rack radios listed as VEH ...; set a channel on one.
- [ ] Flight status in a helicopter with two door miniguns: two rows, each its own rounds.
- [ ] Dual flight panels: map line grid, heading, battery icon ("--" with no battery level).
- [ ] Pilot seat, CASEVAC thread: quick replies ACCEPT / EN ROUTE / ON STATION (no MY GRID, EXECUTE, GO AROUND, ESCORT); after a quick reply the thread stays open with the reply in it.
- [ ] Phone, side panel, dual flight panels with TFAR/ACRE: no 1/2 marker; left and right radio chips the same size, readable.
- [ ] S20 / S23: all text the squad list's size; heading and battery % level with the icons; compass smaller.
- [ ] Flight status: door guns read 7.62MM MINIGUN L / R with their rounds visible. Flight panel F4 = WEATHER on a fresh profile.
- [ ] Ctrl + F1-F4 set radio 1's channels, Ctrl + Shift + F1-F4 radio 2's, on the tablets and the flight panels; nothing reaches the game.
- [ ] Flight panels, RADIO with three radios: pick one, F8 DEEPER, F5 / F6 change its channel.
- [ ] In a vehicle the battery reads 100%; with an app open it still shows.
- [ ] JUMP on a key: pilot (flight panels UP RED 60, again RED 30, DOWN GREEN) and a group leader in back (phone, Shift + UP / DOWN). No JUMP? popup.
- [ ] Take off and land: no WHEELS UP / DOWN or other automatic flight message.
- [ ] Flight map panel: Alt + F1 zooms out past a few km; its frame legends read Alt + F1-F4.
- [ ] S20 and S23: bar heading, battery, readout, radio chip and squad list one size, readable on both.
- [ ] Flight map panel, phone, tablet: zoom all the way out: map icons stay their size, the map stays readable.
- [ ] Zoomed out, in a vehicle: no group mark over your squad; each man his own mark.
- [ ] Flight panels: F4 opens JUMP.
- [ ] Place OBJ and a few marks, zoom out to the whole island: they cover no more ground than up close; the map shows.
- [ ] NGBM handheld full screen: squad list the same size as the heading in the status bar.
- [ ] Alt + F1-F4, Ctrl + F1-F4, F1-F10 as squad leader with men: no command menu, nobody selected.
- [ ] ACE: on the tablet, NGBM handheld, S20 and S23 an ACE button beside CENTRE ON ME opens MY STATUS. Text size in settings up 10%: the ATAK bar, readout and squad list grow with it.
- [ ] DRAW > MARKER on the infantry tablet, every tab (PLACES, POINTS most icons): no scroll bar, all on one screen, icons their usual size (two columns when needed). RANGE CARD and ATRAGMX open: no ACE errors in the RPT.
- [ ] S20 / S23 walking with TFAR or ACRE: the radio chips small, at the screen's bottom. A long MSG on the flight panels: its card shows all of it. Delete AI from your squad: their marks go. Game map click: no radial. Press a TIC mark on a device map: DELETE takes it off every map of your side.
- [ ] Arsenal and ACE self menu: the devices read NGBM Tablet, NGBM Handheld, NGBM Flight Handheld, NGBM Flight Panel, NGBM Flight Panels (Left) / (Right), NGBM Watch; the F keys billboards say the same.
- [ ] No RDC: not in the arsenal; Addon Options, Tablet frame offers Auto, Large tablet and UAV tablet only. The handheld, the flight items and both ATAK phones still show their walking view and report on BFT.
- [ ] MARK on the tablet and the ATAK: an icon shows CONTROL with its own control picked (LZ icon > LZ); pick another or NONE and place: the mark carries what was picked.
- [ ] Arsenal: no BMS Panel, BMS Panel 2 or BMS Panels (2); NGBM Flight Panels (Left) and (Right) are there with the two-panel picture.
- [ ] NGBM Flight Panels (Left) in a UH-80: the F-key panel lower left, the map panel lower right. (Right): the other way round.
- [ ] Two flight panels: the F-key panel shows an app from the start (TAC//MSG by default), never the map; no AROUND YOU, ON AIR or QUIET anywhere.
- [ ] Two flight panels: F1-F4 open the apps set in Flight panel key 1-4 opens; Shift + F3 / F4 step the app before / after.
- [ ] Two flight panels: F5 / F6 move the message pick, F8 opens the message in full, F5 / F6 scroll it, F7 goes back.
- [ ] Two flight panels: Shift + F1 zooms the map panel in, Shift + F2 out; Alt + F3 turns height shading on / off, Alt + F4 opens the app set in Map panel key 4 opens (none by default). Alt + F4 does not close the game.
- [ ] Two flight panels: the aircraft sits in the middle of the map panel while flying; no squad name key on the map; no status row on the map panel.
- [ ] Two flight panels, two or three radios: a row per radio under both panels, two chips each side.
- [ ] Flight panel status row: plain words (GRID, NEW MSG, BATTERY), no icons, no "--" cells.
- [ ] Billboards F keys: two flight panels and Flying devices show the keys above.
