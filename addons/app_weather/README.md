# Weather

`tacbft_app_weather`

WEATHER (DESIGN_OS.md 7.4 step 11: its own addon, O29). Moved out of `tacbft_tacpad_apps` unchanged.

- Full size: conditions and light in two columns, the verdicts for a patrol, the forecast to 8 hours.
- The header is the WEATHER tile's own word, glyph and DAY / NIGHT (it asks `tacbft_tacpad_apps_fnc_tileData`), so the two cannot disagree.
- The tile (`fnc_tile`): cloud cover, DAY / NIGHT, wind, visibility, a glyph. Given to the band through `tacbft_tacpad_apps_tileProviders`.
- Small devices (16:7, 3:5): the tile drawn large is the whole view (DESIGN_OS.md 7.3: "tile as today"). No page view of its own.
- The weather glyphs (`data\weather`, see its NOTICE.md) moved here with the tile.

App id `weather`. Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_weather_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no WEATHER app. Tab 2 Apps. Needs a restart. |
