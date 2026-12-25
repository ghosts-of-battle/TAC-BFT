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

Screen size on the monitor at full fit (px):

| Device | 1920 x 1080 | 2560 x 1440 | 3840 x 2160 |
|---|---|---|---|
| Large tablet | 1499 x 937 | 1998 x 1249 | 2997 x 1873 |
| Large flight | 1251 x 782 | 1668 x 1043 | 2502 x 1564 |
| Vehicle | 1069 x 668 | 1425 x 891 | 2138 x 1336 |
| Phone | 1662 x 726 | 2216 x 968 | 3324 x 1452 |
| Side | 568 x 947 | 757 x 1262 | 1136 x 1894 |
| Flight keys right | 604 x 897 | 805 x 1196 | 1208 x 1794 |
| Flight keys left | 604 x 897 | 805 x 1196 | 1208 x 1794 |

### Scale between devices

- All frames are drawn at the same texture scale for the frame parts: same bevel, screen lip, 32 px outside corner radius.
- Keys: tablet, vehicle, phone and side keys are 46-54 px in the texture. The flight panels use bigger keys (about 160 px on the portrait bezels, 133 px on the large flight) so they can be pressed in a cockpit; the key art is the same, lettering redrawn at size.
- A 1600 px screen is the reference: Full devices show the page at 1600 x 1000, the side device at 600 x 1000 (same height), the phone at 1600 x 700 (same width).
- Picture: all devices at one scale, 1/4 of the texture size.

![all devices](images/all_devices_0830.png)
