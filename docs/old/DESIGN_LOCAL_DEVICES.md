# DESIGN_LOCAL_DEVICES

2026-12-06. Plan only, no code. Modelled on cTab's local devices (github.com/Riouken/cTab): the TAD in aircraft and the FBCB2 in ground vehicles.

A local device is the vehicle's own screen. It belongs to the vehicle, not the player: no item, and it is gone when you leave the seat. The vehicle tablet already works this way ("the vehicle tablet is the vehicle's", `ghost_devices`); this doc gives it and the air display cTab's rules.

![Local device](images/local_device.svg)

## 1. What cTab does

| cTab | How |
|---|---|
| Which vehicles | Two class lists in a server config: FBCB2 (MRAP, APC, tank, trucks), TAD (helicopter, plane) |
| Which seats | Front section only. Ground: driver, gunner, commander, cargo seats marked co-driver. Air: pilot and copilot/gunner, not door gunners or passengers |
| Small | A corner overlay, not interactive. Zoom and left/right swap on keys |
| Large | Interactive dialog. The TAD is a square MFD with 20 option buttons round the edge and rockers. We do not copy this: our large view is two flight devices (section 3) |
| Alternate | A key opens the player's own device instead (a pilot carrying a tablet) |

## 2. Ours

| Rule | Ours |
|---|---|
| Which vehicles | All, except static weapons and parachutes (today's `VEHICLE_TABLET_EXCLUDED`). A mission or CBA setting can give two class lists, as cTab: ground local device classes, air local device classes |
| Which seats | Ground: driver, commander, gunner, and cargo seats the vehicle flags as co-driver (cTab's rule). Air: pilot, copilot, gunner. Cabin crew and door gunners get the air display with the LOAD, MSG, THREAT and MAP pages only (our rule, unlike cTab) |
| Not | Passengers in the back, static weapons, parachutes |
| Leaving the seat | Closes. Pages, zoom and position are kept for next time |
| Alternate | The existing device key that switches device opens the player's own phone or tablet while seated |

## 3. Two sizes

There is no new device and no new frame. The local device is the flight device (`DESIGN_AIR_DISPLAY.md`) used one or two at a time.

| | Small | Dual screen |
|---|---|---|
| What | One flight device as a floating panel | Two flight devices, one at the left edge and one at the right edge of the screen (changed 2026-12-06) |
| Frames | Keys-left or keys-right, as the air display rule | Left device has its keys on the right, right device has its keys on the left: keys face the middle |
| Pages | One page | A different page on each (e.g. MAP left, TASK right). The two can't show the same page; picking it swaps them |
| Keys | Device F1-F4, left/right page | Left device F1-F4, right device F5-F8 (frame `air_bezel_dual_right.png`), each with left/right page: F1-F8 across the pair (changed 2026-12-06; was one set of F1-F4 on the active device) |
| Net chips | On the panel | On the left device only |
| Flight strip | Instrument strip as set | Across the top, over both devices |
| Scratchpad | None | One line under both devices |
| Air | The air display's flight mode panel | The air display's full screen |
| Ground | New: a small BFT overlay for driver and commander (section 4) | The vehicle tablet as now |

F1-F4 stay the only device keys ("4 is a good stop"). In dual screen there is still only one F1-F4: it belongs to whichever device is active.

## 3a. Key plans for dual screen (not decided)

Today the F row is full: F1-F4 soft keys, F5-F6 arrows, F7-F8 call yes/no, F9 action, F10 TIC, F11 voice activation, Shift + F1-F8 select net, Ctrl + F1-F8 mute net (`KEYS_BY_VIEW.md`). So a second device's keys need another block. Alt is out: Alt + F4 quits the game.

| Plan | Left device | Right device | Cost |
|---|---|---|---|
| 1. One set (now) | F1-F4, F5-F6 | Mouse only, until made active | A flip key; never both by keyboard at once |
| 2. Other block | The player's device keys (F row or numpad) | The other block: numpad 5-8 and 0 / . for F-row players; F1-F4 and F5-F6 for numpad players | Numpad must be free in aircraft; TFAR-like layout already uses numpad 1-8 for nets, so it takes plan 3 instead |
| 3. Ctrl + Shift | F1-F4, F5-F6 | Ctrl + Shift + F1-F4, Ctrl + Shift + F5-F6 | Three-key press; works with every layout |
| 4. Eight soft keys | F1-F4 | F5-F8 | Arrows and call keys move in dual screen only (arrows to Ctrl + Shift + F5-F6, calls answered from the right device's keys). Breaks "F7 answers" muscle memory |

Every plan keeps the mouse on every key. Every plan keeps the four keys per device; plans 2-4 give the second device its own four.

Not verified: which numpad and Ctrl + Shift + F keys the base game, ACE and the aircraft mods already use in aircraft. Check before picking.

## 4. Ground small overlay

New for ground vehicles, like cTab's FBCB2 with the TAD's small mode: a corner map, track up, own vehicle centred, BFT tracks and reported enemy, range on zoom keys. Driver and commander only. Off by default, a setting turns it on, a key toggles it.

## 5. Open questions

- Floating panels today pick keys-left in the left half of the screen (keys toward the edge). Dual screen puts keys toward the middle. Should floating panels follow the dual screen rule too?
- Vehicle power: should the local device go dark when the engine is off and the battery is flat, or when avionics are destroyed? Needs checking what hit points vehicles have.
- Should two crew in the same vehicle share marks placed from the local device as the vehicle's callsign?

## 6. Not verified

- Reading co-driver cargo seats: cTab uses the vehicle config's `cargoIsCoDriver` and guesses for vehicles with one cargo compartment. Same problem here.
- How small the ground overlay can go and stay readable.
