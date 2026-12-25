# DESIGN_FLIGHT_PHONE

The flying phone-size device. Decided 2026-12-06. Part of the device set in DESIGN_DEVICES.md.

![flying phone-size device](images/flight_phone_0916.png)

## Frame

| | |
|---|---|
| File | `art/devices/frames/flight_phone.png` |
| Layout | `art/devices/frames/flight_phone_layout.json` (also in `frames_layout.json`) |
| Texture | 2048 x 2048 |
| Screen | 1600 x 700 at x 224, y 674 (phone class, 16:7) |
| Device | 1940 x 892 |
| Look | Flight bezel style: dark grey RGB 60,62,65, rounded outside corners (32 px), same bevel, screen lip and key art as the other flight devices |

## Keys

| Left edge (nets) | Right edge (arrows) |
|---|---|
| F1 | Up |
| F2 | Down |
| F3 | Left |
| F4 | Right |

- F1-F4 only, all on the left with NET 1 to NET 4 under them; the arrows all on the right, with up and down as well as left and right (decided 2026-12-06).
- NET 5 under up, NET 6 under down, NET 7 under left, NET 8 under right (decided 2026-12-06).
- Keys about 112 px, lettering drawn at size.

## Open

- Used (DESIGN_OS O34): aircraft crew get it in an aircraft instead of the flying side device, bottom centre, sized by the phone slider. With the dual flying setting the two flight panels show instead. Built 2026-12-06 (`devices` `fnc_overlayDevices`).
