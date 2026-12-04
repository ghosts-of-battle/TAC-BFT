# DESIGN_AIR_DISPLAY

One display design for every aircraft and every seat.
Pictures: DESIGN_AIR_DISPLAY_MOCKUPS.html.

![Aircraft display mockups](images/mockups_air_display.png)

## 1. The display

| Part | Rule |
|---|---|
| Shape | Portrait screen in a frame |
| Keys on the frame | F1, F2, F3, F4 on one long edge. Previous page and next page on the top edge |
| Key labels | F-numbers are on the frame. Function labels are drawn on the screen beside each key, because they change per page |
| Bottom of the screen | Radio / VOIP net chips, always |
| Same on | Every aircraft, vanilla or modded. Pilot, copilot, gunner and cabin crew |
| How you get it | By seat, automatically. No inventory item |

## 2. Frame art

| File | Keys |
|---|---|
| images/TAC_AIR_DISPLAY_BEZEL.png | Right edge |
| images/TAC_AIR_DISPLAY_BEZEL_LEFT.png | Left edge |
| ...svg | Editable source of each |
| ..._layout.json | Screen cutout and key rectangles as fractions of the texture |

- 2048 x 2048, transparent screen cutout and transparent side margins.
- The device is portrait, centred in the square texture.
- Use the layout file to place the page inside the cutout and a click area over each key. Do not measure the image by hand.
- Vector placeholder. Convert to `.paa` for the game. Replacement art must keep the same proportions or ship its own layout file.

Frame choice: keys-left frame when the panel sits in the left half of the screen, keys-right in the right half. A setting forces one.

## 3. Two modes

| | Flight mode | Full screen |
|---|---|---|
| What you see | A floating panel over the outside view | One screen, one page at a time |
| Move and size | Drag and resize. Saved per player. Same mechanism as the phone | Fixed |
| Extra | Optional second floating panel | Flight strip on top, scratchpad line below |
| Input | Numpad only | Numpad, plus every frame key is clickable |
| Typing | None | Scratchpad: type a grid or text, then press the key that uses it |
| Switch | Device key used for phone-to-tablet today | Same key |

The flight strip shows heading, altitude, speed and climb rate. Full screen hides the outside view, so a pilot who opens it in flight can still hold the aircraft level.

## 4. Second floating panel

| Rule | Behaviour |
|---|---|
| Turn on | Setting, or F3 on the SET page |
| Each panel | Its own position, size and page, saved per player |
| Different data | The second panel cannot show the page the first is on. Picking it swaps them |
| Typical pair | FLT on one, MAP on the other |
| Net chips | On the first panel only |
| Active panel | Highlighted border. One unbound keybind flips which is active |
| Keys | Act on the active panel |
| Alerts | Shown on both |
| Full screen | Opens the active panel's page. Closing returns both panels where they were |
| Default places | First lower right, second lower left |

## 5. Keys

The existing numpad map is reused unchanged.

| Numpad | Does |
|---|---|
| 1-4 | Net chips |
| 5-8 | F1-F4 |
| 9 | Context action |
| 0 and . | Previous and next page |

## 6. Pages and soft keys

| Page | Content | F1 | F2 | F3 | F4 |
|---|---|---|---|---|---|
| MAP | Track-up map, range rings, any view | View | Range | Hook | Mark |
| MSG | Current tasking, replies, inbox | ACK | WILCO | UNABLE | Waypoint |
| STAT | Air assets, time on station, LZ status | Sort | Filter | Message asset | — |
| LOAD | LZ card, passengers, litters, doors | Clear left | Clear right | All aboard | — |
| NAV | Waypoints, runways, helipads | Next point | Direct to | Transmit | — |
| FLT | Flight instruments | Units | Altitude source | Warning set | — |
| SET | Display settings | Size | Dim | Second panel | Instruments |

Notes:

- MAP F1 cycles the quick-view set. F3 hooks the track nearest the map centre and opens its action menu.
- LOAD keys send one-line messages to the pilot.
- Opening page by seat: pilot and copilot MAP, gunner MAP, cabin crew LOAD.
- MSG, STAT and LOAD need a messaging app. Without one they are left out of the page cycle.

## 7. Flight instruments

Instrument mode is a setting and SET page F4.

| Mode | What you get |
|---|---|
| Off | Page only |
| Strip | A band across the top of the panel: heading, speed, altitude, climb rate. The page sits below. Default |
| Split | Top third is a small horizon with speed and altitude tapes. The page takes the rest |
| Full | The FLT page |

Each instrument has its own toggle:

| Instrument | Notes |
|---|---|
| Artificial horizon | Pitch and bank |
| Heading tape | With a bug for the next waypoint |
| Airspeed | Tape or number |
| Altitude | Sea level or above ground, switchable |
| Climb rate | |
| Radar-altitude warning | Flashes below a set height |
| Fuel | Bar and percent |
| Wind | Direction and speed |
| Waypoint bearing and distance | From the NAV page |
| Rotor RPM and torque | Only when the advanced flight model is on |

| Setting | Options | Default |
|---|---|---|
| Instrument mode | Off / Strip / Split / Full | Strip |
| Speed units | Knots / km/h | Knots |
| Altitude units | Feet / metres | Feet |
| Low-altitude warning | Height, 0 = off | 0 |
| Flight strip in full screen | Always / follow instrument mode | Always |

## 8. Other rules

| Case | Rule |
|---|---|
| Hatchet aircraft | Display off by default. The cockpit has its own. One setting turns it on |
| Third-person view | Floating panels stay |
| Night | Dim level per player, SET page F2 |
| BFT only | The display has no tile row. It is always map, tracks and keys |
| Leaving the aircraft | Panels close. Positions and pages are kept for next time |

## 9. Not verified

- How the phone's move-and-resize is built. This assumes it can be reused.
- Whether a smooth horizon redrawn every frame is affordable with two panels open. Measure it.
- Rotor RPM and torque are believed to be readable only under the advanced flight model.
- How the frame reads at the smallest floating size. Key detail may need thickening.
- Readability with head tracking or VR.

## 10. Later, not in this build

On the vanilla AH-99 Blackfoot and WY-55 Hellcat the models have display anchors that a config patch can draw lines, symbols and text onto. BFT symbols on the real cockpit screen are possible there. No vanilla aircraft exposes a screen as a swappable texture, so a map image on a real cockpit screen is not possible. See RESEARCH.md section 5.
