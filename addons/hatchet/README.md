# Hatchet H-60

`tacbft_hatchet`

TAC//MSG and the BFT in the cockpit of Hatchet's H-60 (docs/new/DESIGN_HATCHET_BRIDGE.md). Does nothing without Hatchet. None of Hatchet's files are in it.

- `fnc_detect` finds the loaded version's names (`VERSIONS`) and checks every function the bridge calls (`FN_NEEDED`). One missing: the bridge is off and the RPT names it.
- `fnc_aircraft` is the H-60 the player is pilot or copilot of.
- `fnc_cross` takes a message that arrives for the player (`tacbft_messaging_elsewhere`), `fnc_cardLines` cuts it to the page's lines, `fnc_give` puts it in the JVMF inbox.
- `fnc_answered` files the pilot's ACK, WILCO, HAVECO or CANTCO. `fnc_composed` takes what a pilot wrote, and a waypoint transmitted.
- `fnc_tick` runs once a second in the cockpit: taskings from before boarding, the map page (`fnc_feed`), TIC advisories, reported enemies, the laser spot (`fnc_shareLaser`, `fnc_lasers`).
- `fnc_route` is NAV's TO COCKPIT. `fnc_camera` is the radial menu's CAMERA HERE.

## Settings

The server's: CBA settings, below. The player's: Addon Options, TAC-BFT Player: Flight, Hatchet H-60.

| Setting | Name |
|---|---|
| `tacbft_hatchet_on` | Hatchet H-60 |
| `tacbft_hatchet_crosses` | To the JVMF page |
| `tacbft_hatchet_enemies` | Enemies to the JVMF page |
| `tacbft_hatchet_feedEvery` | Map page update |
| `tacbft_hatchet_alsoDevice` | Pop up on your device as well |
| `tacbft_hatchet_showDevices` | Show your device in the cockpit |

Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_hatchet_<name>`. Marked "restart": read once at start, so a change waits for the next mission.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Aircraft | on | The pilot and copilot of a Hatchet H-60 get their TAC//MSG taskings on the JVMF page and the BFT on the map page. Nothing without Hatchet. Restart. |
| `crosses` | 4 Messages, Hatchet cockpit | The aircraft's taskings | What goes to the JVMF page: the aircraft's taskings, or every message. |
| `enemies` | 4 Messages, Hatchet cockpit | off | Each reported enemy goes to the JVMF page as a position (room for ten). |
| `feedEvery` | 7 Tuning, Other | `1` (1-10) | Seconds between the friendly tracks sent to the map page. |

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_hatchet_alsoDevice` | CHECKBOX | Pop up on your device as well |
| `tacbft_hatchet_showDevices` | CHECKBOX | Show your device in the cockpit |
