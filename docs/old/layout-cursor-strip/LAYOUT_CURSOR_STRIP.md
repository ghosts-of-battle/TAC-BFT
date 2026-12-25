# TAC//APP layout: cursor strip, BFT view, C2 draw

Dec 4, 2026

## Summary

The bottom-left info box is removed. Own-position data lives in the header and cursor data lives in a one-line strip under the map.

- Voice chips stay on the bottom edge, unchanged.
- The tools panel gains a C2 draw section under map tools.
- BFT view gets Tools and C2 draw buttons at top right, each opening a drop-down.
- The empty left column in BFT view goes to the map.

All dimensions are pixels measured from a 2576 × 1449 screenshot, where the tablet screen is about 1914 × 1203. They are accurate to a few pixels and should be read as proportions.

They are screenshot pixels, not real-world sizes and not Arma 3 UI units. The percentages give each size as a share of the screen (1914 wide, 1203 high) and are the figures to convert into Arma units.

## Full view

The cursor strip takes 44 of map height and the corner box no longer covers the map. The live tiles keep their current size; the strip's height comes out of the map only. Blue marks what is new.

![Full view, to scale](full-view.svg)

| Element | Width | Height |
| --- | --- | --- |
| Screen | 1914 (100%) | 1203 (100%) |
| Header | 1914 (100%) | 38 (3.2%) |
| Voice status row | 1914 (100%) | 37 (3.1%) |
| Live tiles row (unchanged) | 1914 (100%) | 110 (9.1%) |
| Map | 1334 (69.7%) | 934 (77.6%) |
| Cursor strip | 1334 (69.7%) | 44 (3.7%) |
| Tools panel | 580 (30.3%) | 978 (81.3%) |
| Voice chips row | 1914 (100%) | 40 (3.3%) |

## BFT view

BFT view is header, map, cursor strip and voice chips, with three buttons at the top right of the map. Tools and C2 draw each open a drop-down under the buttons.

![BFT view, to scale](bft-view.svg)

| Element | Width | Height |
| --- | --- | --- |
| Header | 1914 (100%) | 38 (3.2%) |
| Map | 1914 (100%) | 1081 (89.9%) |
| Show all, Tools, C2 draw buttons | 154 each (8.0%) | 36 each (3.0%) |
| Tools drop-down (map tools) | 580 (30.3%) | 168 (14.0%) |
| C2 draw drop-down | 580 (30.3%) | 102 (8.5%) |
| Cursor strip, 4 cells | 1914 (100%) | 44 (3.7%) |
| Voice chips row, 4 chips | 1914 (100%) | 40 (3.3%) |

## Tools panel and C2 draw

C2 draw adds 102 to the tools panel, taken from the message reader (732 down to 630). The eight C2 draw buttons are a proposed starting set, not a confirmed list.

![Tools panel, to scale](tools-panel.svg)

| Section | Height | Contents |
| --- | --- | --- |
| Menu buttons | 44 (3.7%) | Tools, Settings, Admin, Hide all |
| Troops in contact | 64 (5.3%) | One full-width button |
| Map tools | 138 (11.5%) | Header 30, then 3 rows of 36 |
| C2 draw | 102 (8.5%) | Header 30, then 2 rows of 36 |
| Message reader | 630 (52.4%) | Rest of the panel |

The panel is 580 wide (30.3%) and each button is 145 wide (7.6%).

## All displays and devices

Every device keeps the same row order: header, map, cursor strip, voice chips. Only the UAV tablet was measured, so this drawing is schematic and the other devices need a screenshot each to be dimensioned.

![Device classes, schematic](devices.svg)

| Device | Cursor readout | Tools and C2 draw | Voice chips |
| --- | --- | --- | --- |
| Large, UAV and vehicle tablets, RDC | Strip, 4 cells | Panel in full view, drop-downs in BFT view | 4 across |
| Aircraft full screen | Strip, 4 cells | Same as tablets | 4 across |
| Phone | Strip, 2 cells: grid, then bearing and range | Tools drop-down, C2 measures shown but not drawn | 4 across |
| Aircraft flying screen | Same as phone | Same as phone | 4 across |
| Side, side 2 | 2 lines: grid, then bearing and range | Same as phone | 4 across |
| Watch | None | None | None |

- The strip shows only while a device is open with a cursor. The walking view has no cursor, so it has no strip.
- Elevation is dropped from the strip on small devices to keep the text readable.
- C2 drawing on full-size devices only is a proposal, not a decision.

## Cursor strip

The strip is 44 high and sits between the map and the voice chips. It has four equal cells.

| Cell | Shows | Example |
| --- | --- | --- |
| Cursor | Grid under the cursor, same precision as own grid | 0181 1210 |
| Elev | Ground elevation under the cursor, metres | 20 M |
| Brg | Bearing from own position, degrees and mils | 095° / 1689 |
| Rng | Range from own position, metres | 1130 M |

Example values are placeholders.

Header changes that go with it:

- Full date-time group replaces the bare clock time.
- Heading is added next to own grid.
- GPS state is a coloured pill: green for a fix, amber for degraded, red for none.

## Real-world reference and open questions

This section is from general knowledge, not checked against a source.

- ATAK keeps a small self-readout in the bottom-right corner: callsign, grid, altitude, heading, speed and GPS error. It turns to a red warning when the fix is lost.
- ATAK has no cursor box. Tapping a point shows its grid, elevation, and bearing and range from own position.
- FBCB2 and JBC-P use fixed status bars, not a floating box. Their exact field order is not known here.

Open questions:

- [ ] Which C2 control measures should be drawable: lines only, or also areas and points?
- [ ] Do the Tools and C2 draw drop-downs in BFT view stay open while drawing, or close after one pick?
- [ ] What are the real control coordinates, so the pixel figures can be converted?
