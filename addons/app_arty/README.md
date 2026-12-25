# Arty

`tacbft_app_arty`

ARTY, the artillery team's app: two tabs (`fnc_app`; 2026-12-13, ARTILLERY TABLES was an app of its own).

- **CALCULATOR** (`fnc_appCalc`): the gun (`fnc_gun`: the one he crews, or the nearest in range), the target, ACE's solution (`fnc_solve`), MRSI.
- **RANGE TABLES** (`fnc_appTables`, `fnc_table`): the same gun's table. The charges along the top; one row every 250 m with range, low and high angle elevation (mils) and time of flight. Level ground, standard air. Kept per gun type and magazines. Only with ACE's artillery tables; without them there is no tab row.
- The tab stays picked. FIRE MISSION HERE on the radial opens CALCULATOR.
- The tile (`fnc_tile`): only on an artillery team; the gun, and the counter-battery radar's last fix (`tacbft_reaction`'s `cbFix` event). Given to the band through `tacbft_tacpad_apps_tileProviders`, ungated.
- Small devices: no page (DESIGN_OS.md 7.1 / 7.3: "no view"). The tile stays on the band; `tacbft_devices_pageNone` skips it.
- Settings keep their names, `tacbft_tacpad_apps_artyMrsi`, `_artyMrsiGap`, `_artyGunRange`, so saved values carry over. Defined here now.

App id `arty`. Not checked in game, nor how long the first table of a long-range gun takes.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_arty_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no ARTY app. Tab 2 Apps. Needs a restart. |

## Player settings

CBA settings, the player's own, in Addon Options (TAC-BMS Player).

| Setting | Type | Name |
|---|---|---|
| `tacbft_tacpad_apps_artyMrsi` | CHECKBOX | ARTY: MRSI solutions |
| `tacbft_tacpad_apps_artyMrsiGap` | SLIDER | ARTY: MRSI reload gap (s) |
| `tacbft_tacpad_apps_artyGunRange` | SLIDER | ARTY: gun search range (m) |
