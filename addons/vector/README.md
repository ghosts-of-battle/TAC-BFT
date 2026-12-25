# Vector

`tacbft_vector`

The ACE Vector designator from `ghost_equipment`, brought into TAC-BFT (user, 2026-12-06).

- Weapons: `tacbft_vector_Vector_Designator` (NVG/TI) and `tacbft_vector_Vector_Designator_NVG` (NVG). ACE's Vector with a laser (Laserbatteries) and night / thermal vision. Ground items for both; `ACE_Box_Misc` carries 3.
- Optics: `tacbft_vector_RscOptics_vector`, ACE's Vector optics plus the laser-on icon.
- ACE Arsenal Extended: both as one model with a vision switch (NVG/TI, NVG).
- Ctrl+Shift+M: target marker on the point aimed at. Global map marker named "player (range m)"; the server checks the sender holds a Vector and the point is in reach (5 km + 50 m), then every client shows the name in-world for the 3D duration.
- Ctrl+Shift+T: personal waypoint, local only. One at a time; aim within 15 m of it again, or at nothing, to clear it. Text gives range and bearing.
- The shared marker (on/off, type, colour, 3D duration, lifetime): server CBA settings, below. The personal waypoint (on/off, type, colour): Addon Options, TAC-BFT Player: Draw, tools & ARTY, Vector.
- Keys under TAC-BFT.

Leaves out ghost_equipment's rebreather, wetsuit, fortify and arsenal parts.

Requires `ace_vector`, `tacbft_common`, `tacbft_notify`. Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_vector_<name>`. Marked "restart": read once at start, so a change waits for the next mission.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Map and messages | on | Off: the Vector Designator puts nothing on the map, shared or personal. Restart. |
| `markerEnabled` | 5 Layers & tools, Vector marks | on | A map mark on the point aimed at, for everyone. |
| `markerType` | 5 Layers & tools, Vector marks | Dot (`hd_dot`) | The mark's shape: `hd_dot`, `hd_objective`, `hd_destroy`, `hd_warning`, `hd_unknown`, `mil_dot`, `mil_objective`, `mil_destroy`, `mil_warning` or `mil_triangle`. |
| `markerColor` | 5 Layers & tools, Vector marks | Default | The mark's colour: `Default`, `ColorBlack`, `ColorGrey`, `ColorRed`, `ColorGreen`, `ColorBlue`, `ColorOrange`, `ColorYellow` or `ColorWhite`. |
| `marker3DDuration` | 5 Layers & tools, Vector marks | `120` (0-600) | Seconds the mark's name shows in the world. 0: never. |
| `markerDuration` | 5 Layers & tools, Vector marks | `0` (0-1800) | Seconds before the mark is deleted. 0: it stays. |

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_vector_waypointEnabled` | CHECKBOX | Enable Vector Personal Waypoint |
| `tacbft_vector_waypointType` | EDITBOX | Vector Waypoint Type |
| `tacbft_vector_waypointColor` | EDITBOX | Vector Waypoint Colour |
