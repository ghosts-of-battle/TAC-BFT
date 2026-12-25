# Jump

`tacbft_app_jump`

JUMP, the jumpmaster's light (user, 2026-12-24). For the crew of an aircraft and the group leaders riding in back. A leader is his group's leader; there are no roles.

- **An app on the keys:** pick JUMP for any app key (SETTINGS > KEYS): the tablets, the phones, the handhelds and the flight panels. No JUMP? question. On a phone or handheld, Shift + UP is RED 60 (again RED 30), Shift + DOWN GREEN; on a flight panel UP and DOWN.
- **The page:** the light now (OFF, RED, GREEN), RED 60, RED 30 and GREEN. Crew and leaders press the same light; one light per aircraft, held by the server.
- **RED 60 / RED 30:** the light goes red and everyone aboard gets RED LIGHT - 60 SECONDS (or 30), a warning.
- **GREEN:** the light goes green and everyone aboard gets GREEN LIGHT - GO.
- **No light in the aircraft:** the light is the page and the popups only (user, 2026-12-24). It goes OFF when the aircraft lands, has no player aboard or is gone. Any aircraft works.

Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_jump_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no JUMP app. Tab 2 Apps. Needs a restart. |
