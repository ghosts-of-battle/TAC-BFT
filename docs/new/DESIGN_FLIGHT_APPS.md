# DESIGN_FLIGHT_APPS

Five apps for flying, built 2026-12-13. Replaces `docs/old/DESIGN_FLIGHT_APPS.md`.

## Decided (owner, 2026-12-13)

| Question | Answer |
|---|---|
| One app with tabs, or separate apps | Separate apps |
| Units | Each player's own setting: knots, feet and nautical miles, or km/h, metres and kilometres |
| Which aircraft | Helicopters and fixed wing |
| Hatchet H-60 | After these apps (DESIGN_HATCHET_BRIDGE.md) |

## The apps

| App | Addon | For | What it shows |
|---|---|---|---|
| AIR BOARD | `app_airboard` | Anyone | Every aircraft of the side, its mission, status and last report |
| TASK | `app_task` | Crew | The tasking, steering to it, time on target |
| AIRSPACE | `app_airspace` | Crew | Airspace measures against the aircraft's height |
| THREAT | `app_threat` | Crew | Missile launches, reported air defense and aircraft |

What they share is in `flight`. Each addon's README says what its buttons do.

- A crew app is in the MENU, on the tiles and in the cycle only while the player crews an aircraft. It can be put on a key at any time, in SETTINGS > KEYS.
- Passengers are not crew.
- The crew apps have a page on the phone, the side devices and the flying panels. AIR BOARD is for the 16:10 devices only.
- STATE was removed 2026-12-24 (VEHICLE STATUS covers it on the tablets). On the phone, the side devices and the flight panels its place is FLIGHT (`flight` `fnc_pageView`, F2 on two flight panels by default): status, speed, height, heading, engine, fuel, minutes left, JOKER and BINGO, weapons, damage. A walking page only, there while the player crews an aircraft.

## Reports

The aircraft sends these by itself to the AIR net, one thread per aircraft. Each can be turned off in SETTINGS > FLIGHT.

| Report | When |
|---|---|
| WHEELS UP | Off the ground for 4 s |
| WHEELS DOWN | On the ground for 4 s, with the landing site's name or the grid |
| ON STATION | Within 1500 m (helicopter) or 5000 m (plane) of a CAS or on station tasking, or inside a holding area or battle position |
| JOKER, BINGO | Fuel down to the limit |
| WINCHESTER | No weapon rounds left |
| DAMAGED | A part goes red |
| RTB | After BINGO or WINCHESTER, pointing home for 15 s more than 2 km out |

A report turned off still updates the air board.

## A CAS run

1. The one who asks sends CAS (9-LINE) to the aircraft.
2. The crew sends WILCO, then READBACK, then IN.
3. The one who asked sends CLEARED HOT. Either side can send ABORT.
4. The crew sends BDA.

READBACK, IN, CLEARED HOT and ABORT are new built-in reply cards. They are offered only in a CAS thread.

## Changed from the old plan

| Old plan | Now |
|---|---|
| Pages on the air display | Apps of their own |
| AIR BOARD for some roles only | For everyone: TAC-BFT has no roles |
| Drone tracks in THREAT | Left out: no drones in TAC-BFT |
| Hot and cold measures | Left out: a measure has no such state |

## Not checked

- Anything in game.
- Which weapons raise the game's IncomingMissile event, and on which machine.
- How steady the minutes of fuel left are in a hover.
- What the damage rows say for modded aircraft.
