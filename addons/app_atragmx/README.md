# ATragMX

`tacbft_app_atragmx`

ATRAGMX (DESIGN_OS.md 7.0, O35). Only there when ACE's ATragMX and the Range Card app are loaded.

- One firing solution for your primary weapon. Type range, wind speed, the o'clock the wind comes from and the target's speed. Then press SOLVE or Enter.
- Answers: elevation, windage and lead in mils, time of flight, remaining velocity.
- Worked out with ATragMX's own solver (`ace_atragmx_fnc_calculate_solution`), fed from the weapon (`tacbft_app_rangecard_fnc_gunData`), not from ATragMX's gun profiles. Their memory layout is not documented.
- Air: 15 C, and ACE's zero pressure and humidity. Level shot. Stability factor 1.5, the figure ATragMX uses when Advanced Ballistics is off.

Not checked in game. The latitude comes from `ace_common_mapLatitude`, also not checked; it only counts when Advanced Ballistics is on.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_atragmx_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no ATRAGMX app. Tab 2 Apps. Needs a restart. |
