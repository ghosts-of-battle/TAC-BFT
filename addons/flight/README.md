# Flight

`tacbft_flight`

What the four flight apps share (docs/new/DESIGN_FLIGHT_APPS.md). No screen of its own: AIR BOARD, TASK, AIRSPACE and THREAT are `app_airboard`, `app_task`, `app_airspace` and `app_threat`. STATE was removed 2026-12-24 (VEHICLE STATUS covers it); joker and bingo are set in SETTINGS > FLIGHT.

- `fnc_aircraft` is the aircraft the player crews, helicopter or plane. Passengers have none.
- `fnc_say` says heights, speeds and ranges in the player's units: knots, feet and nautical miles, or km/h, metres and kilometres.
- `fnc_tick` watches the aircraft once a second: WHEELS UP / DOWN, ON STATION, JOKER, BINGO, WINCHESTER, DAMAGED, RTB go on the air board only. No automatic messages.
- A report the crew presses goes to the AIR net, all of one aircraft's in one thread. Where the mission has no AIR net they go to C2.reports.
- What it keeps is on the aircraft and shared, so the crew and the air board read the same.
- `fnc_burn` is the minutes of fuel left at the rate of the last five minutes. It needs a minute of flying first.
- `fnc_tasks` lists the open taskings for the aircraft: CAS, on station, pickup, insertion, extraction, paradrop, jump, casevac, resupply.
- `fnc_pageView` is FLIGHT, the aircraft's status page on the phone, the side devices and the flight panels (F2 on two flight panels by default): status, speed, height, heading, engine, fuel, endurance, JOKER / BINGO, weapons, damaged parts. One label and value a line, made for the 3:5 panel. There only while the player crews an aircraft (`fnc_pageEntry`).

## Settings

SETTINGS > FLIGHT, and Addon Options, TAC-BMS Player: Flight. On or off: the mission's setting below.

| Setting | Name |
|---|---|
| `tacbft_flight_units` | Flight units |
| `tacbft_flight_joker` | Joker fuel |
| `tacbft_flight_bingo` | Bingo fuel |

Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BMS Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_flight_<name>`. Marked "restart": read once at start, so a change waits for the next mission.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Aircraft | on | Flight reports. Off: no flight reports and no aircraft watch. Restart. |

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_flight_units` | LIST | Flight units |
| `tacbft_flight_joker` | SLIDER | Joker fuel |
| `tacbft_flight_bingo` | SLIDER | Bingo fuel |
