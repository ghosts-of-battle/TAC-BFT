# Timer

`tacbft_app_timer`

TIMER (DESIGN_OS.md 7.4 step 11: its own addon, O29). Moved out of `tacbft_tacpad_apps` unchanged.

- Full size: ARMED ALARMS, SET AN ALARM, STOPWATCH. The alarms and the stopwatch are this addon's own, per player (user, 2026-12-07: "it should be stand alone"): `fnc_alarmAdd`, `fnc_alarmDelete`, `fnc_alarmRing` (notification, beep for 15 s), `fnc_alarmSilence`.
- The tile (`fnc_tile`): the soonest alarm counting down, else the stopwatch. Given to the band through `tacbft_tacpad_apps_tileProviders`.
- Small devices (16:7, 3:5): the tile drawn large (DESIGN_OS.md 7.3: "tile as today, plus stop / start on a key"). Shift + UP starts or stops the stopwatch; its hint says START or STOP (`fnc_pageKeys`, `tacbft_devices_pageKeys`).
- Timer state (`timerAccum`, `timerSince`, `timerTarget`, `timerToken`, `alarmCustom`, `alarmAt`, `alarms`, `alarmRingUntil`) is this addon's: `tacbft_app_timer_*`.

App id `timer`. Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_timer_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no TIMER app. Tab 2 Apps. Needs a restart. |
