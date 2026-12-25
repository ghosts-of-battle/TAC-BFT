# Threat

`tacbft_app_threat`

THREAT (docs/new/DESIGN_FLIGHT_APPS.md). Only there for the crew of an aircraft.

- Reported enemy air defense and aircraft, the nearest first, with bearing and distance. They come from hostile tracks, enemy symbols on the map and threat rings. Nothing is detected for the player.
- Missile launches at the aircraft, newest on top for two minutes, with the bearing they came from. A popup says each one.
- Red is a launch, or being inside a threat's ring.
- RANGE is how far out it looks. SHOW is all, air defense, aircraft or launches.
- MAP moves the map to the picked one. MARK draws a launch's bearing on your own map. SHARE says it on the AIR net.
- A live tile, and a page on the phone, the side devices and the flying panels.

Not checked in game. Not checked: which weapons raise the game's IncomingMissile event.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_threat_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no THREAT app. Tab 2 Apps. Needs a restart. |
| `aaRange` | SLIDER, 500 to 20000 | `5000` | Metres: the ring THREAT draws round enemy air defence and warns inside. A threat ring drawn with its own size keeps it. Tab 5 Layers & tools, THREAT. |
