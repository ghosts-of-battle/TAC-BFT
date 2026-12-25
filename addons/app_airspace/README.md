# Airspace

`tacbft_app_airspace`

AIRSPACE (docs/new/DESIGN_FLIGHT_APPS.md). Only there for the crew of an aircraft.

- The side's airspace and impact measures, the nearest first: name, height band, distance or INSIDE.
- A conflict is being inside one that keeps aircraft out, inside its band. It is red, with the way out: climb above, descend below, or leave by the nearest side.
- A measure with no band set counts at all heights.
- FILTER shows all, keep out or conflicts. NEXT picks the next row. MAP moves the map to it.
- REQUEST opens a message on the C2 net asking to enter the picked one.
- The warning on entering a measure is `bft`'s, as before.
- A live tile, and a page on the phone, the side devices and the flying panels.

Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_airspace_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no AIRSPACE app. Tab 2 Apps. Needs a restart. |
