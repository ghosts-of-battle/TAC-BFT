# DESIGN_DEVICE_FRAMES

The device design now lives in `devices/DESIGN_DEVICES.md` (own folder with its pictures). This file is the same content.

The TAC device frames: which device shows when, screen sizes and ratios, how big each one is on the monitor, and the frame design rules. Decided 2026-12-06. Design history: DESIGN_DEVICE_SCREENS.md (copy from jmsb-custom-mod).

![all devices](images/all_devices_0837.png)

## 1. Device views

![device views](images/device_views_0852.png)

To scale on a 1920 x 1080 game screen (2026-12-06). Tablet, vehicle and flight have the same screen size (decided 2026-12-06): the largest at which all three fit (1251 x 782 at 1080p, 1668 x 1043 at 1440p, 2502 x 1564 at 4K). The vehicle's cable is decoration: it does not count and may be clipped at the bottom of the screen. The flight device, the tallest, sets the size; the Tablet size setting scales all three together. Phone 0.255 of the screen height, bottom centre. Side devices and flying panels 0.44 of the screen height, in a lower corner 24 px off the bottom and the edge. Dual flight puts one panel in each lower corner.

| # | View | When | Frame | Screen | Keys |
|---|---|---|---|---|---|
| 1 | Tablet | On foot, tablet open | large_frame_round.png | 1600 x 1000 | F1-F8, left, right |
| 2 | Phone | Walking only, bottom centre. Not in vehicles or aircraft | phone_frame_round.png | 1754 x 766 (target 1600 x 700) | F1-F4, left, right |
| 3 | Side device L or R | Walking. Lower left or lower right corner of the screen (setting) | side_frame_round.png | 600 x 1000 | F1-F4, left, right |
| 4 | Vehicle | Tablet view in a ground or sea vehicle | vehicle_frame_round.png | 1600 x 1000 | F1-F8, left, right |
| 5 | Flight | Tablet view in an aircraft | flight_large.png | 1600 x 1000 | F1-F8, left, right, along the bottom |
| 6 | Flying side device L or R | In an aircraft, one panel in the lower left or lower right corner of the screen | L: air_bezel_left.png. R: air_bezel_right.png | 1174 x 1744 | F1-F4, left, right |
| 7 | Dual flight | In an aircraft, two panels, one at each side of the screen (left edge and right edge), keys facing the middle of the screen | Left: air_bezel_right.png. Right: air_bezel_dual_right.png | 1174 x 1744 each | Left F1-F4, left, right. Right F5-F8, left, right |

- Dual flight gives F1-F8 across the two panels, the same keys as the full-size devices.
- The keys-left frame puts its keys on the outside at the left edge; the keys-right frame on the outside at the right edge. In dual flight the two panels sit at the left and right edges of the screen, keys facing the middle.

![dual flight](images/dual_flight_0836.png)

## 2. Screen classes

| Class | Ratio | Resolution | Devices |
|---|---|---|---|
| Full | 16:10 | 1600 x 1000 | Tablet, vehicle, flight (large) |
| Phone | 16:7 | 1600 x 700 | Phone (art still 1754 x 766, same ratio) |
| Side | 3:5 | 600 x 1000 | Side device |
| Flight panel | about 2:3 | 1174 x 1744 | Flying side device L/R, dual flight (kept from the old air display layout) |

The 1600 px screen is the reference: Full shows the page at 1600 x 1000, Side at the same height (1000), Phone at the same width (1600).

## 3. Files

All in `art/devices/frames/`. PNG, transparent screen hole and surround. Convert to `.paa` for the game.

| File | Device | Texture | Screen (px, x y w h) | Device W x H | Keys |
|---|---|---|---|---|---|
| large_frame_round.png | Tablet | 2048 x 2048 | 204 527 1600 1000 | 1827 x 1107 | F1-F8, left, right, right edge |
| vehicle_frame_round.png | Vehicle | 2304 x 2048 | 348 466 1600 1000 | 2186 x 1552 | F1-F8, left, right, right edge |
| flight_large.png | Flight (large) | 2048 x 2048 | 224 457 1600 1000 | 1792 x 1326 | F1-F8, left, right, bottom row |
| phone_frame_round.png | Phone | 2560 x 2048 | 395 644 1754 766 | 1945 x 865 | F1-F4, left, right, right edge |
| side_frame_round.png | Side device | 2048 x 2048 | 715 527 600 1000 | 797 x 1095 | F1-F4, left, right, right edge |
| air_bezel_left.png | Flight panel, keys left | 2048 x 2048 | 514 192 1174 1744 | 1520 x 2016 | F1-F4, left, right, left edge |
| air_bezel_right.png | Flight panel, keys right | 2048 x 2048 | 360 192 1174 1744 | 1520 x 2016 | F1-F4, left, right, right edge |
| air_bezel_dual_right.png | Dual flight, right panel | 2048 x 2048 | 514 192 1174 1744 | 1520 x 2016 | F5-F8, left, right, left edge |

Layout: `frames_layout.json` holds every frame above: texture size, screen rectangle and each key rectangle as fractions of the texture (x, y, w, h), measured from the art. Each flight frame also has its own `*_layout.json` beside it. Use these; do not measure by hand.

Not used, kept for reference: `art/devices/frames/design/` (earlier steps) and `flight_frame_round.png` (16:10 flight frame with keys on the right).

## 4. Size on the monitor

Each device's width and height as multiples of its screen width (DW, DH):

| Device | DW | DH |
|---|---|---|
| Tablet | 1.142 | 0.692 |
| Vehicle (without the cable) | 1.366 | 0.758 |
| Flight (large) | 1.120 | 0.829 |
| Phone | 1.109 | 0.493 |
| Side device | 1.328 | 1.825 |
| Flight panel (any) | 1.295 | 1.717 |

Fit rule, same for every device: screen width on the monitor = min(0.96 x monitor height / DH, 0.96 x monitor width / DW). The whole device fills 96% of the monitor height or width, whichever runs out first. A size setting below 1.0 shrinks from there. Dual flight fits the pair (two panels plus a small gap) the same way.

Screen size at full size (px). Tablet, vehicle and flight share one screen size, set by the flight device (the vehicle's cable does not count):

| Device | 1920 x 1080 | 2560 x 1440 | 3840 x 2160 |
|---|---|---|---|
| Tablet | 1251 x 782 | 1668 x 1043 | 2502 x 1564 |
| Vehicle | 1251 x 782 | 1668 x 1043 | 2502 x 1564 |
| Flight (large) | 1251 x 782 | 1668 x 1043 | 2502 x 1564 |
| Phone | 1662 x 726 | 2216 x 968 | 3324 x 1452 |
| Side device | 568 x 947 | 757 x 1262 | 1136 x 1894 |
| Flight panel | 604 x 897 | 805 x 1196 | 1208 x 1794 |
| Dual flight, each panel | 604 x 897 | 805 x 1196 | 1208 x 1794 |

## 5. Frame design rules

- Keys: full-size devices F1-F8 plus left and right arrows; phone, side device and each flight panel F1-F4 plus arrows (dual right panel F5-F8 plus arrows). Arrows come after the F keys on the same edge. No keys on the top edge.
- NET 1 to NET 4 printed under F1 to F4 on every device. F5-F8 and the arrows have no label.
- Colours: green RGB 100,109,83 for tablet, vehicle tablet, phone and side device; dark grey 60,62,65 for all flight devices.
- Same outer bevel and screen lip on every frame. Outside corners rounded, 32 px. Screen corners square, screen hole exact to the resolution.
- Same key art everywhere; flight keys are bigger (133-160 px) for the cockpit, lettering drawn at size.
- No rubber case, no corner bumpers, no plugs on any device.
- Vehicle: the tablet in a black rail flush with it all round, slotted mount tabs on both sides, cable gland under the bottom left with the connector below.

## 6. Open

- Phone screen is still 1754 x 766, not 1600 x 700.
- Phone (2560) and vehicle (2304) are wider than 2048. Power-of-two needed: 4096 x 2048, or scale the phone and drop the vehicle side tabs. User decides.
- Flight panels (1174 x 1744) are not one of the three screen classes. Closest is Side 3:5.
- Code: `addons/devices/frames.hpp` still uses the old frames and six keys per frame; views 1-7 above are not wired yet.
