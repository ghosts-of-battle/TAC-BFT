# DESIGN_FLIGHT_APPS

2026-12-06. Plan only, no code. Goes with `DESIGN_AIR_DISPLAY.md` (the display these pages run on) and `DESIGN_LOCAL_DEVICES.md` (the aircraft's own screen).

Four new pages on the air display for crews, and one tablet app for the people who run the air. Real-world basis in `RESEARCH.md`: KRADOS (air tasking), TAIS (airspace), FAAD C2 (air defence).

![Flight app pages](images/flight_apps_pages.svg)

## 1. What is new

| App | Where | For | Real-world idea |
|---|---|---|---|
| TASK | Air display page | Pilot, copilot, gunner | CAS check-in and 9-line card |
| STATE | Air display page | Pilot, copilot | Fuel, weapons, damage, joker and bingo |
| AIRSPACE | Air display page | Pilot, copilot | TAIS: measures against my altitude |
| THREAT | Air display page | Every seat | FAAD C2: air defence, drones, launches |
| AIR BOARD | Tablet app, full-class devices | C2, JFO (`isJFO`), air leads | KRADOS / air tasking order board |
| Auto reports | Messaging | Sent by the aircraft | Standard air brevity calls |

The existing pages stay: MAP, MSG, STAT, LOAD, NAV, FLT, SET. STAT is the crew's read-only view of the AIR BOARD.

Page order: MAP, TASK, MSG, STAT, STATE, LOAD, NAV, AIRSPACE, THREAT, FLT, SET. Pages a seat has no use for are skipped in its cycle (cabin crew: MAP, MSG, LOAD, THREAT, SET).

## 2. TASK

The current tasking as a card, with steering. It is the MSG thread's latest tasking template, laid out for flying.

| Part | Content |
|---|---|
| Card | The template's lines: CAS 9-line, 5-line, strike, or a lift MOVE. Lines 4 (elevation) and 6 (location) bold |
| Restrictions | Run-in headings, final attack heading, other limits |
| Status | TASKED > IN > CLEARED HOT / ABORT > BDA. Set by the thread, not by the crew |
| Steering | Bearing, distance and time to the IP or the target |
| TOT | Time on target, counting down |

| Key | Does |
|---|---|
| F1 READBACK | Sends the readback: lines 4 and 6 and the restrictions, as a reply in the thread |
| F2 STEER | Steering to IP or target |
| F3 IN | Sends "IN" with heading as a reply |
| F4 ABORT / BDA | ABORT before CLEARED HOT; after the attack, opens the BDA template |

No tasking: the page says NO TASKING and F1-F4 are blank. Lift taskings show the LZ card from LOAD instead of the 9 lines.

## 3. STATE

The aircraft's own state. Also what the aircraft sends to the AIR BOARD.

| Part | Content | Source |
|---|---|---|
| Fuel | Bar, percent, joker and bingo marks | `fuel` |
| Endurance | Minutes left at the rate it has been burning | Measured, like `ghost_devices_fnc_vehicleFuel` but per minute, not per metre |
| Weapons | Each weapon and rounds left, low in amber | `ghost_devices_fnc_vehicleAmmo` |
| Damage | Engine, rotors, hydraulics, avionics, fuel tank: green, amber, red | `ghost_devices_fnc_vehicleDamage` |
| On station | Time on station and time left | From the tasking's time on station |

| Key | Does |
|---|---|
| F1 JOKER | Set joker fuel (percent). Scratchpad in full screen, steps of 5 in flight mode |
| F2 BINGO | Set bingo fuel |
| F3 SEND | Sends a one-line state report to the AIR channel |
| F4 WEAPONS | Weapons list full page |

## 4. AIRSPACE

Airspace measures near the aircraft, sorted by distance, each against its altitude band.

| Part | Content |
|---|---|
| Rows | Name, band (ft), state (HOT, COLD, OPEN, ON), distance or INSIDE |
| Conflict | A row turns red when the aircraft is inside it, inside its band, and it is hot |
| Warning box | What to do: climb above, descend below, or leave by the nearest side |

Measures come from the BFT bar: lines and shapes tagged corridor, ROZ, no fly area, holding area, kill box, impact area, no fire area (`DESIGN_BFT_UI.md` section 14). Altitude bands and hot/cold are set on the measure when edited.

| Key | Does |
|---|---|
| F1 FILTER | All / active / conflicts |
| F2 NEXT | Next row |
| F3 MAP | Shows the row's measure on the MAP page |
| F4 REQUEST | Sends an airspace request (enter, cross, hold) to C2 through messaging |

Warnings also flash on both floating panels: entering a hot ROZ or no fly area inside its band, or a kill box or impact area that is active.

## 5. THREAT

What can hurt the aircraft.

| Part | Content | Source |
|---|---|---|
| Air defence | Reported enemy air defence with its range ring | BFT reported enemy, marked as air defence |
| Drones | Enemy drone tracks | BFT drone contacts (`DESIGN_VIEWS.md`) |
| Launch | Missile launch warning with bearing and time | Not verified: the game's incoming-missile event on the aircraft |
| Rings | Range rings round own aircraft, track up | |

| Key | Does |
|---|---|
| F1 RANGE | 2, 5, 10, 20 km |
| F2 FILTER | All / air defence / drones / launches |
| F3 MARK | Puts the launch bearing line on the map |
| F4 SHARE | Sends the launch line or a seen threat to the AIR and FIRES channels as a reported enemy |

## 6. AIR BOARD

![Air board](images/flight_apps_air_board.svg)

Tablet app on full-class devices (large tablet, vehicle tablet, UAV tablet, RDC). One row per aircraft on our side.

| Column | From |
|---|---|
| Callsign, type | The aircraft (group callsign, display name) |
| Crew | Players or AI |
| Mission | Set by C2: CAS, lift, medevac, ISR, strike |
| Status | ON GROUND, EN ROUTE, ON STATION, RTB. From auto reports and the aircraft's task |
| Fuel, weapons | The aircraft's STATE |
| TOS left | Time on station left |
| Task | Current tasking thread |
| Last | Last auto report and time |

| Button | Does |
|---|---|
| MESSAGE | Opens a thread to the aircraft |
| TASK | Opens a tasking template addressed to it (9-line, 5-line, MOVE) |
| SET MISSION | Sets its mission |
| HOOK ON MAP | Shows it and its task on the map strip |
| SORT, FILTER | By status, mission, fuel |

Who sees it: `isJFO`, C2 roles and air leads. Hatchet aircraft are listed too and are messaged through the Hatchet bridge (`DESIGN_HATCHET_BRIDGE.md`). AI aircraft fill only what the game knows.

## 7. Auto reports

Sent by the aircraft to the AIR channel, one line each, through messaging. They also update the AIR BOARD row. Each can be turned off in settings.

| Report | When |
|---|---|
| WHEELS UP | Leaves the ground |
| ON STATION | Enters its tasked area or holding area |
| JOKER | Fuel reaches joker |
| BINGO | Fuel reaches bingo |
| WINCHESTER | No weapons left |
| DAMAGED | A system goes red |
| WHEELS DOWN | Lands, with the LZ name if it is on one |
| RTB | Turns for home after BINGO or WINCHESTER, or on the crew's word |

## 8. Not verified

- The incoming-missile event fires for the aircraft being shot at, and with what data. Check before THREAT relies on it.
- Fuel burn per minute is steady enough for an endurance figure in helicopters at hover.
- What `vehicleDamage` reports for aircraft hit points on vanilla and modded aircraft.
- AI aircraft time on station: where it comes from if no tasking set it.

## 9. Order of work

1. STATE (reuses vehicle fuel, ammo, damage) and the auto reports.
2. AIR BOARD on the tablet, fed by STATE and the reports.
3. TASK, on top of the messaging templates.
4. AIRSPACE, after the BFT bar's measures with altitude bands exist.
5. THREAT.
