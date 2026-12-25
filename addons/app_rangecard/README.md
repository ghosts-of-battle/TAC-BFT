# Range Card

`tacbft_app_rangecard`

RANGE CARD (DESIGN_OS.md 7.0, O35). Only there when ACE's range card, scopes and advanced ballistics addons are loaded.

- The range card of your primary weapon with its bullet magazine: weapon, ammo, zero, muzzle velocity.
- One row every 50 m from 100 m: elevation, windage for a 4 m/s crosswind, lead for a 1 m/s target, all in mils.
- Worked out with ACE's own range-card solver (`ace_rangecard_fnc_calculateRangeCard`), with the same inputs ACE's range card uses, at 15 C.
- `fnc_gunData` reads the weapon the way ACE's range card does. ATragMX uses it too.

Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_rangecard_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no RANGE CARD app. Tab 2 Apps. Needs a restart. |
