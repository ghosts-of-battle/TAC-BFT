# Air Board

`tacbft_app_airboard`

AIR BOARD (docs/new/DESIGN_FLIGHT_APPS.md). For anyone, in an aircraft or on the ground.

- One row per aircraft of the side: call sign, type, crew, mission, status, fuel, weapons, time on station, task, last report.
- JVMF after the crew number: they read messages on the cockpit's own screen (`tacbft_hatchet`).
- Press a row to pick it. The map shows the aircraft and its task.
- CAS, LIFT, MEDEVAC, ISR, STRIKE or NONE sets the picked aircraft's mission, for everyone.
- MESSAGE and TASK write to its crew. They are off for an aircraft no player crews.
- MAP moves the map to it. SORT and SHOW change the list.
- Drones are not listed.

Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_airboard_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no AIR BOARD app. Tab 2 Apps. Needs a restart. |
