# Task

`tacbft_app_task`

TASK (docs/new/DESIGN_FLIGHT_APPS.md). Only there for the crew of an aircraft.

- The aircraft's open tasking: the card, where it stands, the bearing, distance and time to the point, and the time on target counting down.
- CAS: WILCO, READBACK, IN and ABORT; BDA after CLEARED HOT. READBACK sends lines 4 and 6 and the restrictions.
- Any other tasking: WILCO, ON TASK, CANTCO.
- STEER goes through the tasking's points and sets the map's navigation to each.
- OPEN opens the thread. NEXT goes to the next tasking when there is more than one.
- The replies READBACK, IN, CLEARED HOT and ABORT are `messaging`'s (`fnc_builtinRequests`). CLEARED HOT is sent by the one who asked for the CAS.
- A live tile, and a page on the phone, the side devices and the flying panels.

Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_task_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no TASK app. Tab 2 Apps. Needs a restart. |
