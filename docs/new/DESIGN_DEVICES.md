# DESIGN_DEVICES

The TAC device frames: which device shows when, screen sizes and ratios, how big each one is on the monitor, and the frame design rules. Decided 2026-12-06. Design history: ../DESIGN_DEVICE_SCREENS.md (copy from jmsb-custom-mod). Frame art and layout files: `art/devices/frames/` at the repo root.

![all devices](images/all_devices_0916.png)

## 1. Device views

![device views](images/device_views_0925.png)

To scale on a 1920 x 1080 game screen (2026-12-06). Tablet, vehicle and flight have the same screen size (decided 2026-12-06): the largest at which all three fit (1251 x 782 at 1080p, 1668 x 1043 at 1440p, 2502 x 1564 at 4K). The vehicle's cable is decoration: it does not count and may be clipped at the bottom of the screen. The flight device, the tallest, sets the size; the Tablet size setting scales all three together. Phone 0.255 of the screen height, bottom centre. Side devices and flying panels 0.44 of the screen height, in a lower corner 24 px off the bottom and the edge. Dual flight puts one panel in each lower corner.

| # | View | When | Frame | Screen | Keys |
|---|---|---|---|---|---|
| 1 | Tablet | On foot, tablet open | large_frame_round.png | 1600 x 1000 | F1-F8, up, down, left, right |
| 2 | Phone | Walking only, bottom centre. Not in vehicles or aircraft | phone_frame_round.png | 1754 x 766 (target 1600 x 700) | F1-F4, up, down, left, right |
| 3 | Side device L or R | Walking. Lower left or lower right corner of the screen (setting) | side_frame_round.png | 600 x 1000 | F1-F4, up, down, left, right |
| 4 | Vehicle | Tablet view in a ground or sea vehicle | vehicle_frame_tan.png | 1600 x 1000 | F1-F8, up, down, left, right |
| 5 | Flight | Tablet view in an aircraft | flight_large.png | 1600 x 1000 | F1-F8, up, down, left, right, along the bottom |
| 6 | Flight phone (replaces the flying side device, DESIGN_OS O34) | In an aircraft, aircraft crew, bottom centre | flight_phone.png | 1600 x 700 | F1-F4 left edge; up, down, left, right right edge |
| 7a | Dual flight, prime left | In an aircraft, one panel in each lower corner, keys facing the middle | Left: air_bezel_right.png (F1-F4 + arrows). Right: air_bezel_arrows_left.png (arrows only) | 1174 x 1744 each | Left F1-F4, up, down, left, right. Right up, down, left, right |
| 7b | Dual flight, prime right | In an aircraft, one panel in each lower corner, keys facing the middle | Left: air_bezel_arrows_right.png (arrows only). Right: air_bezel_left.png (F1-F4 + arrows) | 1174 x 1744 each | Left up, down, left, right. Right F1-F4, up, down, left, right |

- Dual flight comes in two versions (decided 2026-12-06): prime left (F1-F4 and arrows on the left panel, arrows only on the right) and prime right (F1-F4 and arrows on the right panel, arrows only on the left). The arrows-only panel has its arrows in the same slots as the full panel and no NET labels.
- The keys-left frame puts its keys on the outside at the left edge; the keys-right frame on the outside at the right edge. In dual flight the two panels sit at the left and right edges of the screen, keys facing the middle.

![dual flight, prime left and prime right](images/dual_prime_0921.png)

![dual panels](images/dual_prime_panels_0921.png)

## Flying phone-size device

See DESIGN_FLIGHT_PHONE.md.

## 2. Screen classes

| Class | Ratio | Resolution | Devices |
|---|---|---|---|
| Full | 16:10 | 1600 x 1000 | Tablet, vehicle, flight (large) |
| Phone | 16:7 | 1600 x 700 | Phone (art still 1754 x 766, same ratio), flying phone-size device |
| Side | 3:5 | 600 x 1000 | Side device |
| Side (flight panel) | 3:5 | 600 x 1000 | Flying side device L/R, dual flight. The art's hole is 1174 x 1744; the screen is the 3:5 rectangle centred in it (section 6) |

The 1600 px screen is the reference: Full shows the page at 1600 x 1000, Side at the same height (1000), Phone at the same width (1600).

## Frame pictures

![flight panels](images/flight_bezels_0825.png)

![large flight](images/flight_large_0832.png)

![vehicle](images/vehicle_0822.png)

![NET labels](images/net_labels_0718.png)

## 3. Files

All in `art/devices/frames/`. PNG, transparent screen hole and surround. Convert to `.paa` for the game.

| File | Device | Texture | Screen (px, x y w h) | Device W x H | Keys |
|---|---|---|---|---|---|
| large_frame_round.png | Tablet | 2048 x 2048 | 204 527 1600 1000 | 1827 x 1107 | F1-F8, up, down, left, right, right edge |
| vehicle_frame_tan.png | Vehicle | 2048 x 2048 | 282 524 1600 1000 | 1922 x 1282 | F1-F8 right edge; up, down, left, right left edge; power printed, no job |
| flight_large.png | Flight (large) | 2048 x 2048 | 224 457 1600 1000 | 1792 x 1326 | F1-F8, up, down, left, right, bottom row |
| flight_phone.png | Flight, phone size | 2048 x 2048 | 224 674 1600 700 | 1940 x 892 | F1-F4 down the left edge; up, down, left, right down the right edge |
| phone_frame_round.png | Phone | 2560 x 2048 | 395 644 1754 766 | 1945 x 865 | F1-F4, up, down, left, right, right edge |
| side_frame_round.png | Side device | 2048 x 2048 | 715 527 600 1000 | 797 x 1095 | F1-F4, up, down, left, right, right edge |
| air_bezel_left.png | Flight panel, keys left | 2048 x 2048 | 514 192 1174 1744 | 1520 x 2016 | F1-F4, up, down, left, right, left edge |
| air_bezel_right.png | Flight panel, keys right | 2048 x 2048 | 360 192 1174 1744 | 1520 x 2016 | F1-F4, up, down, left, right, right edge |
| air_bezel_arrows_left.png | Dual prime left, right panel (arrows only) | 2048 x 2048 | 514 192 1174 1744 | 1520 x 2016 | Up, down, left, right, left edge |
| air_bezel_arrows_right.png | Dual prime right, left panel (arrows only) | 2048 x 2048 | 360 192 1174 1744 | 1520 x 2016 | Up, down, left, right, right edge |
| air_bezel_dual_right.png (not used) | Old dual right panel, F5-F8 | 2048 x 2048 | 514 192 1174 1744 | 1520 x 2016 | F5-F8, up, down, left, right, left edge |

Layout: `frames_layout.json` holds every frame above: texture size, screen rectangle and each key rectangle as fractions of the texture (x, y, w, h), measured from the art. Each flight frame also has its own `*_layout.json` beside it. Use these; do not measure by hand.

Not used, kept for reference: `art/devices/frames/design/` (earlier steps) and `flight_frame_round.png` (16:10 flight frame with keys on the right).

### Vehicle tablet, tan (2026-12-24)

![vehicle tablet tan](../../art/vehicle_tablet_tan/vehicle_frame_tan_preview.png)

New vehicle tablet face, modelled on a photo of a tan military vehicle display. THE vehicle frame since 2026-12-24 (user: "make sure that goes in all vehicles"): `art/devices/frames/vehicle_frame_tan.png`, built by `tools/gen_devices.py` into `devices/data/vehicle.paa` and its night copy `vehicle_night.paa`. Every land vehicle and boat wears it; an aircraft's tablet wears the flight frame. To use a hand-made night frame instead of the generated one, replace `addons/devices/data/vehicle_night.paa` (and keep `gen_devices.py` from overwriting it).

| Item | Value |
|---|---|
| Folder | `art/vehicle_tablet_tan/` |
| Day files | `vehicle_frame_tan.png` (frame), `vehicle_frame_tan_preview.png` |
| Night files | `vehicle_frame_tan_night.png` (frame), `vehicle_frame_tan_night_preview.png` |
| Layout | `vehicle_frame_tan_layout.json`, same screen and keys for day and night |
| Texture | 2048 x 2048, transparent |
| Screen | 282 524 1600 1000, square corners |
| Body without cables | 1922 x 1282 |
| Left keys, top to bottom | Power, up, down, left, right |
| Right keys, top to bottom | F1-F8 |
| Cables | Left side, kept |
| NET labels | None |
| Name on the case | TAC//BMS (Battlefield Management), on the label plate and raised at top centre |
| Colour | Tan case, black key strips, yellow keys. Differs from the green in section 5 |

Night version (2026-12-24): hand-made from the same model, dark case, keys lit yellow from behind, P D C lights on. Same outline and screen hole as day, so the two swap without moving anything.

![vehicle tablet tan, night](../../art/vehicle_tablet_tan/vehicle_frame_tan_night_preview.png)

Not in the game yet. `vehicle_night.paa` is still the generated copy with green keys. Open: yellow or green keys at night.

### Boat and sub display (2026-12-24)

![boat display, day](../../art/boat_tablet/boat_frame_day_preview.png)

![boat display, night](../../art/boat_tablet/boat_frame_night_preview.png)

Own display for boats and submarines, made to look different from the vehicle tablet (user, 2026-12-24). Art only, not in the game yet: boats still wear the tan vehicle frame until the code is changed.

| Item | Value |
|---|---|
| Used in | Boats and submarines |
| Folder | `art/boat_tablet/` |
| Day files | `boat_frame_day.png` (frame), `boat_frame_day_preview.png` |
| Night files | `boat_frame_night.png` (frame), `boat_frame_night_preview.png` |
| Layout | `boat_frame_layout.json`, same screen and keys for day and night |
| Texture | 2048 x 2048, transparent |
| Screen | 224 524 1600 1000, square corners. Not the same spot as the vehicle frame (282 524) |
| Device W x H | 2042 x 1306 with handles, 1904 x 1306 without |
| Left keys, top to bottom | Power, up, down, left, right |
| Right keys, top to bottom | F1-F8 |
| Look | Navy grey case, cut corners, hex bolts top and bottom, rubber seal round the screen, grab handle each side, round metal-ringed keys, no cables |
| NET labels | None |
| Name on the case | TAC//BMS, on the steel plate and raised at top centre |
| Night | Red keys and lights, dark grey case. No red tint on the case (user, 2026-12-24) |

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

- Keys (decided 2026-12-06): every device has up, down, left and right arrows. Order on the key edge: the F keys first, then up, down, left, right. Full-size devices F1-F8 + 4 arrows (12 keys); phone, side device and each flight panel F1-F4 + 4 arrows (dual right panel F5-F8 + 4 arrows). Flying phone: F1-F4 down the left edge, the 4 arrows down the right edge. No keys on the top edge.
- NET labels (decided 2026-12-06): 8 nets on every device. F1-F8 devices: NET 1-8 under F1-F8. F1-F4 devices (phone, side device, flight panels, flying phone): NET 1-4 under F1-F4, NET 5 under up, NET 6 under down, NET 7 under left, NET 8 under right. Arrows-only dual panels: no NET labels.
- Colours: green RGB 100,109,83 for tablet, vehicle tablet, phone and side device; dark grey 60,62,65 for all flight devices.
- Same outer bevel and screen lip on every frame. Outside corners rounded, 32 px. Screen corners square, screen hole exact to the resolution.
- Same key art everywhere; flight keys are bigger (133-160 px) for the cockpit, lettering drawn at size.
- No rubber case, no corner bumpers, no plugs on any device.
- Vehicle: the tablet in a black rail flush with it all round, slotted mount tabs on both sides, cable gland under the bottom left with the connector below.

## 6. In the code (2026-12-06, build step 1)

`tools/gen_devices.py` turns the frames above into `addons/devices/data/*.paa` and `addons/devices/frames.hpp`. Run from the repo root after any frame or layout file changes.

| What | How it is handled |
|---|---|
| Screen not on its ratio (flight panels 1174 x 1744, phone 1754 x 766) | The screen is the largest exact-ratio rectangle centred in the hole: flight panels 1046 x 1744 (3:5), phone 1751 x 766 (16:7). The rest of the hole is painted the recess colour in the PAA. The PNGs are not changed |
| Phone (2560) and vehicle (2304) wider than 2048 | Padded to 4096 x 2048 with transparent space in the PAA, art unchanged; `aspect = 2` in frames.hpp so the code draws them 2:1 |
| Vehicle cable | Not in the body the code fits to the monitor (body height 0.758 x screen width) |
| Vehicle 30% stretch (2026-10-24) | Removed: a stretched screen is off its ratio |
| Keys | Every key by name with its screen edge (`keys[] = {{"F1", "right", x, y, w, h}, ...}`). Tablet frames: all 12 clickable; F5-F8 are app keys 5-8 |
| Which frame | Tablet: large (UAV, RDC as before). Vehicle tablet: vehicle frame, flight frame in an aircraft. Walking: phone or side (side 2 wears the side frame). Flying (aircraft crew): the flight phone, bottom centre, sized by the phone slider (DESIGN_OS O34: instead of the flying side device); with the dual setting two panels, keys facing the middle, F1-F4 on the Device keys on edge, arrows-only on the other |
| UAV tablet, RDC | Not redrawn. Same art, screen fitted to exact 16:10 in the old hole |
| Not used | `air_bezel_left.png` / `air_bezel_right.png` keys-outside view 6 (the flight phone replaced it, O34; the two frames still serve dual flight facing the middle). `air_bezel_dual_right.png`: old plan |
