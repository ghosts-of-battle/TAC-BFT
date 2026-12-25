# Device screens and keys

Decided 2026-12-06.

## Three screen resolutions

| Class | Devices | Ratio | Screen resolution | Device keys |
|---|---|---|---|---|
| Full | large, vehicle, large flight | 16:10 | 1600 x 1000 | F1-F8, left, right |
| Phone | phone | 16:7 | 1600 x 700 | F1-F4, left, right |
| Side | side | 3:5 | 600 x 1000 | F1-F4, left, right |

- Only these three ratios and resolutions. Every frame's screen hole is cut to exactly its class resolution in the texture (2048 x 2048), square corners.
- Dropped 2026-12-06: the UAV tablet, the RDC (MPU5 Rugged Display Controller) and side 2 (keys along the bottom). The only side device is the one with its keys down the side.

- Every screen is laid out once, at its class resolution. Each frame scales it to fit its own screen hole.
- Screen holes have square (90 degree) corners. Only the screen is 16:10, not the device or frame.
- No MODE button on any device. Switching F1-F8 between app keys and radio chips is a keyboard key (not picked yet).
- Phone, side and side 2 frames already have F1-F4, left, right: no change.


## Device views

Decided 2026-12-06. Which frame shows in which situation.

![device views](images/device_views_0852.png)

To scale on a 1920 x 1080 game screen (2026-12-06). Tablet, vehicle and flight have the same screen size (decided 2026-12-06): the largest at which all three fit (1251 x 782 at 1080p, 1668 x 1043 at 1440p, 2502 x 1564 at 4K). The vehicle's cable is decoration: it does not count and may be clipped at the bottom of the screen. The flight device, the tallest, sets the size; the Tablet size setting scales all three together. Phone 0.255 of the screen height, bottom centre. Side devices and flying panels 0.44 of the screen height, in a lower corner 24 px off the bottom and the edge. Dual flight puts one panel in each lower corner.

| # | View | When | Frame (TAC-BFT `art/devices/frames/`) | Screen | Keys |
|---|---|---|---|---|---|
| 1 | Tablet | On foot, tablet open | large_frame_round.png | 1600 x 1000 | F1-F8, left, right |
| 2 | Phone | Walking only, bottom centre (not in vehicles or aircraft) | phone_frame_round.png | 1754 x 766 (target 1600 x 700) | F1-F4, left, right |
| 3 | Side device L or R | Walking; sits at the left or right edge of the monitor (setting) | side_frame_round.png | 600 x 1000 | F1-F4, left, right |
| 4 | Vehicle | Tablet view while in a ground or sea vehicle | vehicle_frame_round.png | 1600 x 1000 | F1-F8, left, right |
| 5 | Flight | Tablet view while in an aircraft | flight_large.png | 1600 x 1000 | F1-F8, left, right along the bottom |
| 6 | Flying side device L or R | In an aircraft, one panel in the lower left or lower right corner of the screen | L: air_bezel_left.png. R: air_bezel_right.png | 1174 x 1744 | F1-F4, left, right |
| 7 | Dual flight | In an aircraft, two panels, one at each side of the screen (left edge and right edge), keys facing the middle of the screen | Left: air_bezel_right.png (F1-F4). Right: air_bezel_dual_right.png (F5-F8) | 1174 x 1744 each | Left panel F1-F4, left, right. Right panel F5-F8, left, right |

- NET 1-4 labels sit under F1-F4 wherever those keys are. The dual right panel (F5-F8) has none.
- Dual flight together gives F1-F8, the same keys as the full-size devices.
- Each frame has its layout file beside it (screen and key rectangles as fractions of the texture).

![dual flight](images/dual_flight_0836.png)

## Ratios and scale

Measured from the art (2026-12-06). Device size = the whole device as drawn, mounts and cable included.

### Screen classes

| Class | Ratio | Resolution | Devices |
|---|---|---|---|
| Full | 16:10 (1.600) | 1600 x 1000 | Large tablet, large flight, vehicle |
| Phone | 16:7 (2.286) | 1600 x 700 | Phone (art still 1754 x 766, same ratio) |
| Side | 3:5 (0.600) | 600 x 1000 | Side device |
| Flight panel | about 2:3 (0.673) | 1174 x 1744 | Flight keys right, flight keys left (kept from the TAC-BFT layout; not one of the three classes) |

### Per device

Device W and H are also given as multiples of the screen width (DW, DH): the numbers the monitor fit rule uses.

| Device | File | Texture | Screen | Ratio | Device W x H | DW | DH | Keys |
|---|---|---|---|---|---|---|---|---|
| Large tablet | large_frame_round.png | 2048 x 2048 | 1600 x 1000 | 16:10 | 1827 x 1107 | 1.142 | 0.692 | F1-F8, left, right (right edge) |
| Large flight | flight_large.png | 2048 x 2048 | 1600 x 1000 | 16:10 | 1792 x 1326 | 1.12 | 0.829 | F1-F8, left, right (bottom row) |
| Vehicle | vehicle_frame_round.png | 2304 x 2048 | 1600 x 1000 | 16:10 | 2186 x 1552 | 1.366 | 0.97 | F1-F8, left, right (right edge) |
| Phone | phone_frame_round.png | 2560 x 2048 | 1754 x 766 | 16:7 (2.290) | 1945 x 865 | 1.109 | 0.493 | F1-F4, left, right (right edge) |
| Side | side_frame_round.png | 2048 x 2048 | 600 x 1000 | 3:5 | 797 x 1095 | 1.328 | 1.825 | F1-F4, left, right (right edge) |
| Flight keys right | air_bezel_right.png | 2048 x 2048 | 1174 x 1744 | 2:3 (0.673) | 1520 x 2016 | 1.295 | 1.717 | F1-F4, left, right (right edge) |
| Flight keys left | air_bezel_left.png | 2048 x 2048 | 1174 x 1744 | 2:3 (0.673) | 1520 x 2016 | 1.295 | 1.717 | F1-F4, left, right (left edge) |

### On the monitor

Fit rule (same for every device): screen width on the monitor = min(0.96 x monitor height / DH, 0.96 x monitor width / DW). The whole device then fills 96% of the monitor height or width, whichever runs out first. A size setting below 1.0 shrinks from there.

Screen size on the monitor at full size (px). Tablet, vehicle and flight share one screen size, set by the flight device (the vehicle's cable does not count):

| Device | 1920 x 1080 | 2560 x 1440 | 3840 x 2160 |
|---|---|---|---|
| Large tablet | 1251 x 782 | 1668 x 1043 | 2502 x 1564 |
| Large flight | 1251 x 782 | 1668 x 1043 | 2502 x 1564 |
| Vehicle | 1251 x 782 | 1668 x 1043 | 2502 x 1564 |
| Phone | 1662 x 726 | 2216 x 968 | 3324 x 1452 |
| Side | 568 x 947 | 757 x 1262 | 1136 x 1894 |
| Flight keys right | 604 x 897 | 805 x 1196 | 1208 x 1794 |
| Flight keys left | 604 x 897 | 805 x 1196 | 1208 x 1794 |

### Scale between devices

- All frames are drawn at the same texture scale for the frame parts: same bevel, screen lip, 32 px outside corner radius.
- Keys: tablet, vehicle, phone and side keys are 46-54 px in the texture. The flight panels use bigger keys (about 160 px on the portrait bezels, 133 px on the large flight) so they can be pressed in a cockpit; the key art is the same, lettering redrawn at size.
- A 1600 px screen is the reference: Full devices show the page at 1600 x 1000, the side device at 600 x 1000 (same height), the phone at 1600 x 700 (same width).
- Picture: all devices at one scale, 1/4 of the texture size.

![all devices](images/all_devices_0837.png)

## Large tablet on the monitor (old frame)

Superseded by Ratios and scale above (current frame: DW 1.142, DH 0.692). Kept for the history.

The whole tablet, frame included, must fit on the monitor: 2% margin each side.
The old large tablet frame was 1872 x 1163 px when its screen is 1600 wide, so:

screen width = min(0.96 x monitor height / 0.727, 0.96 x monitor width / 1.170)

On 16:9 and 16:10 monitors height is the limit: the tablet screen is 1.32 x monitor height,
0.98 of today's Tablet size 1. Default Tablet size becomes 0.98.

| Monitor | Tablet screen | Whole device |
|---|---|---|
| 1280 x 720 | 951 x 594 | 1113 x 691 |
| 1920 x 1080 | 1426 x 891 | 1668 x 1037 |
| 1920 x 1200 | 1575 x 984 | 1843 x 1145 |
| 2560 x 1440 | 1902 x 1189 | 2225 x 1383 |
| 3440 x 1440 | 1902 x 1189 | 2225 x 1383 |
| 3840 x 2160 | 2853 x 1783 | 3338 x 2074 |

![tablet fitted on monitors](images/mock_tablet_fitted_on_monitors.png)

## Large tablet frame (new)

![large tablet](images/large_frame_f8_preview.png)

File: `art/devices/large_frame_f8.png` (2048 x 2048, transparent). Made from `large_frame.png`:

- One key column on the right: F1-F8, then left, right. Keys are the render's own caps at 88% size; F1-F8 relabelled.
- Plugs on the left edge removed.
- Screen hole cut square, exactly 1600 x 1000 px (frame scaled to 92.5%). Device 1872 x 1163 px.
- Left bezel 40 px wider (before scaling); the left bumpers moved out with it.

For `frames.hpp` (fractions of 2048):

```
screen[] = {0.099609, 0.257324, 0.781250, 0.488281};
corner = 0;
keys[]: re-measure from large_frame_f8.png (keys moved with the 92.5% scale)
```

Device is centred on the texture.

## Side device frame (new)

![side](images/side_frames_600x1000_preview.png)

File: `art/devices/side_frame_600x1000.png` (2048 x 2048, transparent). Made from `side_frame.png`.
(`side2_frame_600x1000.png` is not used: side 2 is dropped from the design.)

- Screen hole cut square, exactly 600 x 1000 px (3:5).
- Side: screen was 0.62; made 3:5 by narrowing it 26 px (columns remapped across the whole frame, so no seam), then scaled to 66.5%. Device 903 x 1152 px.
- Keys unchanged: F1-F4, left, right, down the right side.
- Plugs on the left edge removed, edge repainted from its clean stretch. White specks left from the render background cleaned off the bumpers.

For `frames.hpp` (fractions of 2048):

```
side:  screen[] = {0.349121, 0.257324, 0.292969, 0.488281}; corner = 0;
keys[]: re-measure from the new files (keys moved with the scale)
```

In game, at today's Side device size: 247 x 411 at 1080p, 329 x 549 at 1440p, 494 x 823 at 4K.

![side devices on monitors](images/mock_side_devices_on_monitors.png)

## Frames (current)

![frames](images/frames_nocase_0649.png)

No rubber case and no corner bumpers (decided 2026-12-06).

- Current frames: `art/devices/large_frame_round.png`, `art/devices/side_frame_round.png`, `art/devices/phone_frame_round.png`.
- One frame spec for every device: green RGB 100,109,83, the same outer bevel on all four sides, the same lip round the screen.
- Outside corners rounded, radius 32 px on every device. Screen corners square 90 degrees.
- Faces cleaned: each band and rail is one even colour with a light grain. Key plates and keys kept.
- Screen holes unchanged: 1600 x 1000, 600 x 1000; phone still 1754 x 766.
- Phone canvas is 2560 x 2048 (phone offset 256 px right, not resized). Open: power-of-two texture needed, either 4096 x 2048 or scale the phone to its 1600 x 700 screen (then it fits 2048). User decides.
- Key labels (decided 2026-12-06): NET 1 to NET 4 printed on the key plate under F1 to F4, on every device. F5 to F8 and the arrows have no label.

  ![net labels](images/net_labels_0718.png)

- Not used: `large_frame_case.png`, `side_frame_case.png`, `phone_frame_case.png` (rubber case, dropped). The DS-13 corner blocks are dropped too.

## Vehicle frame

![vehicle](images/vehicle_0822.png)

Decided 2026-12-06. Done: `art/devices/vehicle_frame_round.png` (2304 x 2048, see texture size below).

- The vehicle device is the large tablet (same frame, 1600 x 1000 screen, F1-F8 and arrows, NET 1-4 labels) in a mount.
- Mount: one black rail flush with the tablet all the way round, 52 px wide, no gap. Its corners follow the tablet's rounded corners (outer radius 84 px). No cradle corner blocks, no corner grips, no top handle, no bottom plate. Rail shading and grain from the old cradle rail.
- Mounts on the sides: the two slotted tabs from the old bottom plate, one on each side at the middle, slots vertical.
- Connection on the left: a cable gland screwed into the underside of the rail at the bottom left, the cable going straight down into the connector.
- No plugs on the tablet.
- Screen hole at x 348, y 466 (1600 x 1000) in the 2304 x 2048 texture.
- Texture size open: with the side tabs the device is 2186 px wide, more than 2048. Needs a power-of-two texture (4096 x 2048), same question as the phone. User decides.

## Flight frame

Decided 2026-12-06: the flight devices keep the TAC-BFT shape (portrait, keys-right and keys-left versions), with F1-F4 and then the left/right arrows (prev/next page) down the key edge like every other device - no keys on the top edge, redrawn in the device frame style in dark grey RGB 60,62,65, NET 1-4 under F1-F4. Art and layout files: TAC-BFT `art/devices/frames/air_bezel_right.png`, `air_bezel_left.png`; spec in TAC-BFT `docs/DESIGN_AIR_DISPLAY.md` and `docs/DESIGN_DEVICE_FRAMES.md`.

- Large flight device (decided 2026-12-06): tablet-size screen 1600 x 1000 (Full class) in the flight bezel style, keys F1-F8, left, right in a row along the bottom, NET 1-4 under F1-F4. Art and layout: TAC-BFT `art/devices/frames/flight_large.png`, `flight_large_layout.json`.
- `art/devices/flight_frame_round.png` (16:10, keys on the right) is not used.

## All devices

Copied to TAC-BFT `art/devices/frames/` (2026-12-06) with `frames_layout.json` (screen and key rectangles as fractions) and TAC-BFT `docs/DESIGN_DEVICE_FRAMES.md`.

![all devices](images/all_devices_0837.png)

## Plugs

No device has side connectors (decided 2026-12-06). Done: large tablet, side, phone (`art/devices/phone_frame_noplugs.png`, screen not yet 1600 x 700). Vehicle: not done.

## Queued (design)


## Not done yet (Code)

- `tools/gen_devices.py` and `frames.hpp` expect six keys per frame. They need ten for full-size frames before `large_frame_f8.png` replaces `large_frame.png`.
- `DESIGN_TABLET.md` is laid out at 1364 x 1000; it moves to 1600 x 1000.
- Vehicle frame art is done at 16:10 in 2048 (`vehicle_frame_round.png`); code still points at the old 4:3 frame.
- Align every remaining frame to its class resolution (large and side done): vehicle 1540 x 1140 -> 1600 x 1000, phone 1754 x 766 -> 1600 x 700, (side and side 2 done).
- Remove uav, rdc and side2 from `tools/gen_devices.py`, `frames.hpp`, the Tablet frame setting and the GPS-slot items (`jmfsb_devices_rdc`, `jmfsb_devices_side2`); the left/right side-device placement setting stays.
- Flight: portrait bezels in TAC-BFT (see Flight frame); layout files beside the art.
