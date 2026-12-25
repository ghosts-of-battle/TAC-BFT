# Map Tools

`tacbft_maptools`

The map tools. On the tablet they are a pane of their own, MAP TOOLS
(`tacbft_draw_fnc_toolsPanel`); on the native map, the MAP TOOLS strip
(`tacbft_tacpad_apps_fnc_panelTools`). Needs no other mod.

| Tool | What it does |
|---|---|
| **CENTRE** | Puts the map back on you. The running tool keeps running. |
| **RULER** | Press and drag, or press twice: distance and bearing. |
| **PROTRACTOR** | Press to place the rose; the next press locks the arm. |
| **GRID** | The ten-digit grid under the cursor, and your own. With the Second grid setting, a third line: lat / long or MGRS. |
| **VIEWSHED** | Press: what can be seen from that point. |
| **ROUTE** | Press points in order: each leg's distance and bearing, then the total. |
| **ROAD ROUTE** | Press points in order: each leg follows the roads (the game's path finder, a car), with its length along the road, then the total. A leg with no road stays straight, "NO ROAD". |
| **RINGS** | Press: range rings about that point. |
| **LOS** | Press where you look from, then where you look to. A height strip under the line: the ground, the sight line, where it is blocked. |
| **GO TO GRID** | Type a grid: the map goes there (`fnc_goTo`). |
| **CLEAR** | Takes off everything the tools drew. |

- Everything is this player's own; nothing is sent.
- The state is held in world positions, so a ruler laid on the tablet is also on the vanilla map. `fnc_attach` hangs the tools on a map control, once each.
- A tool stops when its map closes or its pane does. What it drew stays until CLEAR.
- A press while an app is picking on the map is the app's (`fnc_hasInput`). Shift, Ctrl and Alt presses are the game's.
- `fnc_gridToPos` reads a typed 6, 8 or 10 figure grid; messaging uses it for a grid typed into a report.

## Settings

The server's: CBA settings, below. The player's: Addon Options, TAC-BMS Player: Draw, tools & ARTY, Map tools.

| Setting | Name |
|---|---|
| `tacbft_maptools_angleUnit` | Bearing units |
| `tacbft_maptools_gridSecond` | Second grid |
| `tacbft_maptools_ringStep` | Range ring spacing |
| `tacbft_maptools_ringCount` | Range rings |

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_maptools_<name>`. Marked "restart": read once at start, so a change waits for the next mission.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Map and messages | on | Off: no MAP TOOLS (ruler, protractor, rings, viewshed, route). Restart. |
| `viewshedRadius` | 5 Layers & tools, Map tools | `1000` (200-3000) | Metres VIEWSHED looks out from the point. |
| `viewshedCell` | 7 Tuning, Other | `50` (20-200) | Metres across one cell. Smaller is finer and slower. |

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_maptools_angleUnit` | LIST | Bearing units |
| `tacbft_maptools_gridSecond` | LIST | Second grid |
| `tacbft_maptools_ringStep` | SLIDER | Range ring spacing |
| `tacbft_maptools_ringCount` | SLIDER | Range rings |
