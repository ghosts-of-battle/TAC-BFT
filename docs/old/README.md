# TAC-BFT design docs

Status: final design for first build. Dec 3 2026.
Audience: Claude Code, building the mod in this repo.

## What TAC-BFT is

A standalone Arma 3 mod: a blue force tracker that looks and behaves like the real ones. Tracks update in ticks, go stale, and freeze when jammed. The map has named views. Aircraft get one display design. Hatchet H-60 crews are tied in.

It is split out from DIVINER and the JMSB suite. It must run without them.

## Read in this order

| # | File | What it holds |
|---|---|---|
| 1 | README.md | Scope, build phases, decisions, open questions |
| 2 | DESIGN_BFT_UI.md | Screen layout, BFT-only mode, tracks, icon menus, target numbers, settings pages |
| 3 | DESIGN_VIEWS.md | The seven map views, runways and helipads, drone contacts |
| 4 | DESIGN_AIR_DISPLAY.md | The aircraft display: floating panels, full screen, flight instruments, F1-F4 |
| 5 | DESIGN_HATCHET_BRIDGE.md | Hatchet H-60 JVMF and BFT integration |
| 6 | DESIGN_BFT_FUNCTIONS.md | Data model, state machines, functions, events, CBA settings, checks |
| 7 | RESEARCH.md | What real systems do, with links |
| 8 | DESIGN_WATCH.md | The wrist watch: round, works like the Arma watch, themed screens, and an outer ring for waypoints, enemy drones and jamming |
| 9 | DESIGN_C2_APP.md | The C2 app redesign: status board, measures, reports and orders |
| 10 | TODO_BFT_DRAW_BAR.md | The BFT bar (marker card docked right): DRAW row, tags, AXIS, ATTACK, DEFEND, OBSTACLE, marker info, storage per mission. Build steps |
| 11 | ICONS_TO_MAKE.md | Every new texture the BFT bar needs (140) |
| 12 | DESIGN_FLIGHT_APPS.md | Flight apps: TASK, STATE, AIRSPACE, THREAT pages on the air display, the AIR BOARD tablet app, auto reports |
| 13 | DESIGN_LOCAL_DEVICES.md | Local devices (cTab TAD / FBCB2 style): the vehicle's own screen, seats, small panel and dual screen (two flight devices, keys facing the middle) |
| 14 | DESIGN_DEVICE_FRAMES.md | The device views (tablet, phone, side L/R, vehicle, flight, flying side L/R, dual flight), screen classes and ratios, frame files and layout, size on the monitor, frame design rules |
| 15 | DESIGN_DEVICE_SCREENS.md | The device design history and decisions (copy from jmsb-custom-mod): screen classes, ratios and scale, every frame change |
| 16 | devices/DESIGN_DEVICES.md | The device design in its own folder (docs/devices/, pictures in docs/devices/images/): device views to scale, screen classes, frame files, size on the monitor, frame rules |

Pictures:

| File | Shows |
|---|---|
| DESIGN_BFT_MOCKUPS.html | Phone, side device, tablets, jammed, break-through, peek, view bar, settings |
| DESIGN_BFT_VIEWS_MOCKUPS.html | The seven views over the same ground |
| DESIGN_AIR_DISPLAY_MOCKUPS.html | Aircraft display in flight and full screen |
| DESIGN_WATCH_MOCKUPS.html | The ring, the six screens, three themes, the watch raised on screen |
| images/TAC_WRIST_WATCH.png, .svg, _layout.json | Round watch art with the screen cut out, and where the screen and buttons are |
| images/mockups_*.png | The three pages above as flat images |
| images/TAC_AIR_DISPLAY_BEZEL*.png | Display frame art, keys right and keys left |
| images/TAC_AIR_DISPLAY_BEZEL*_layout.json | Screen cutout and key positions for each frame |

Mockups show layout and states. Colours, fonts and map art are placeholders.

## Scope and the split from DIVINER

This is an assumption. Confirm it before building interfaces.

| TAC-BFT owns | It uses, when present |
|---|---|
| Track table and sampler | Notification system (DIVINER) |
| Map layer, symbols, track states | Role flags `isJFO`, `isISR` (DIVINER) |
| Views and view switching | Messaging app and templates (suite) |
| BFT-only mode | Live tile row (suite) |
| Icon action menus | Radio / VOIP net chips (suite) |
| Target numbers | EW zones link state |
| Drone contacts | Support engine (AI assets) |
| Runway and helipad markers | Hatchet H-60 |
| Aircraft display | ACE (MicroDAGR waypoints, map tools) |
| Hatchet BFT feed | |

Every item in the right column is optional except ACE. Each optional item has a fallback in DESIGN_BFT_FUNCTIONS.md section 11. Hard dependencies: CBA and ACE (owner, Dec 3 2026; see PORT.md P10).

## Build phases

Each phase is playable on its own.

| Phase | Contents |
|---|---|
| 1 | Track table, sampler, track states with fade, colour settings, readout strip, BFT-only mode, net chips kept, icon action menus, target numbers |
| 2 | Views (Ground, TAC, Vehicle, Commander), view bar, runway and helipad markers, drone contacts |
| 3 | Aircraft display: floating panel, full screen, second panel, flight instruments |
| 4 | Hatchet bridge, aircraft in the address list, Airspace, STRIKE and ISR views |

Measure map draw cost in phase 1. See the draw budget in DESIGN_BFT_FUNCTIONS.md section 10.

## Decisions

Stated by the owner:

| # | Decision |
|---|---|
| S1 | Realistic on-screen look and behaviour, not hardware |
| S2 | A BFT-only mode that shows only the BFT. Small devices keep the voice/net chips |
| S3 | A setting for the default view |
| S4 | Colours are CBA settings |
| S5 | A stale track is a faded version of its own colour, not gray |
| S6 | Friendly icon actions: message, tune radio, set waypoint, set path |
| S7 | Enemy icon actions: marker, call for fire, CAS, target number |
| S8 | Target number: squad abbreviation, dash, 1-9. Fades out after 5 min or a set time |
| S9 | Views: Commander, Ground, Airspace, Vehicle, plus hybrids |
| S10 | Bottom row is the radio/VOIP net chips |
| S11 | Friendly drones add enemy units to the map |
| S12 | Airspace view auto-detects runways. Runways and helipads are marked |
| S13 | Views are easy to switch. No live tiles in BFT only, with a quick way to bring them back |
| S14 | Hatchet: suite messages into JVMF, suite BFT works with Hatchet |
| S15 | Messaging lists every aircraft automatically. Hatchet ones are marked as JVMF targets. Only player-controlled aircraft can be messaged |
| S16 | One aircraft display design for all aircraft and seats |
| S17 | Aircraft display: a floating panel in flight, scalable and movable like the phone, plus a full-screen view |
| S18 | Full screen is a single screen. Option for two small floating screens with different data |
| S19 | Floating screen has options to show flight instruments |
| S20 | Four F-keys, F1-F4. A mirrored frame exists |

Defaults picked by the designer. Overrule any:

| # | Decision | Default |
|---|---|---|
| D1 | What breaks through BFT only | FLASH and TIC. IMMEDIATE does not |
| D2 | View and mode after respawn | Kept |
| D3 | Dead unit's track | Keeps reporting from the body while it has a device |
| D4 | Human-reported enemy markers | Never auto-delete |
| D5 | Drone contacts | Automatic. Expire 10 min after last seen. Operator mark makes one permanent |
| D6 | Stale fade | One step at the stale timer, not gradual |
| D7 | Link dots, team colours | Not settings. Dots are fixed. Team colours come from the squad assignment |
| D8 | Squad abbreviation | First three letters of the group name, upper case. Override per group if the host mod supplies one |
| D9 | Call for fire and CAS actions | Gated by `isJFO` when DIVINER is loaded. Open to all otherwise. Server setting |
| D10 | View role gates | On by default. Server setting turns them off |
| D11 | AI aircraft | Listed, greyed, not messageable. Exception: assets registered with the support engine stay messageable through it |
| D12 | Hatchet crew | Get a message once, in the cockpit JVMF, not also on the suite device |
| D13 | Aircraft display in Hatchet aircraft | Off. One setting turns it on |
| D14 | Invisible helipads | Marked. Setting turns them off |
| D15 | Vehicle device | Opens in Vehicle view |
| D16 | Alerts with two floating panels | Shown on both |
| D17 | Frame choice | Keys-left frame on the left half of the screen, keys-right on the right half. Setting forces one |
| D18 | New keybinds | All unbound, except raise watch on O. The existing device keys are reused. See Keys |

## Keys

The device keys have three layouts, set by `tacbft_devices_keyLayout`. The F row is the default.

| Action | F keys (default) | Numpad | TFAR-like |
|---|---|---|---|
| Device F1-F4 | F1-F4 | Numpad 5-8 | F1-F4 |
| Device left, right | F5, F6 | Numpad 0 and . | F5, F6 |
| Answer / hang up | F7 | Numpad * | F7 |
| Decline | F8 | Numpad / | F8 |
| Action (context) | F9 | Numpad 9 | F9 |
| Troops in contact | F10 | Numpad - | F10 |
| Voice activation | F11 | Numpad + | F11 |
| Select net | Shift + F1-F8 | Numpad 1-4 | Numpad 1-8 |
| Mute net | Ctrl + F1-F8 | Ctrl + numpad 1-4 | Ctrl + numpad 1-8 |
| Raise wrist watch | O | O | O |
| Open tablet | no default | no default | no default |

F12 is not bound. It is left for Steam's screenshot key.

The game's own unit-select keys on the F row are not a concern: the unit has no AI on player teams.

Walking view (phone and side devices):

| Key | Walking view job (default) |
|---|---|
| F1 | Map zoom in |
| F2 | Ear for the active net. During a call: quick add |
| F3 | Mute the active net |
| F4 | Map zoom out |
| Left, right | Net page left / right |
| Answer, decline | Answer / hang up, decline |
| Action | Context action on what you look at |

Changed 2026-12-04: F1 and F4 were accept a call and decline, which the answer and decline keys (F7, F8) already do. They are now map zoom in and out. Not built yet: the code defaults still say accept and decline.

Each device button's job is a setting (`tacbft_devices_buttonF1` .. `buttonRight`).

While the wrist watch is up, F1-F4, left and right go to the watch. While the RADIO app is open they are its soft keys.

Where a doc says "F1 to F4", "left" or "right", it means these device keys in whichever layout the player picked.

## Open questions

| # | Question |
|---|---|
| Q1 | PRIORITY precedence. Real systems count Flash, Immediate, Priority, Routine. The suite has three. Add a fourth, or show three counts |
| Q2 | Is the scope table above the right split |
| Q3 | Does "convoy" mean vehicles in the same engine group |
| Q4 | Should phone and tablet keys adopt any numbering beyond F1-F4 |
| Q5 | Hatchet extras (cockpit advisories, pilot waypoints as LZs, laser spot to map): build or leave |

## Proposed, not approved

Do not build these without a yes.

- Views follow the seat: Vehicle view on mounting, ISR on taking a drone.
- A source letter on each enemy marker: person, drone, aircraft.
- A battle-damage prompt in the thread when a strike on a numbered target ends.
- Zoom-based detail: roll up when zoomed out.
- TIC and panic as a flashing beacon on the sender's track.
- A dev-only test tile: fake tracks, force a jam, fire a FLASH, age a marker.
- A timestamped log of tracks and messages for after-action replay.
- New apps: Airspace, Air board, Air defense, Target list, Sustain layer, Sensor footprint. See RESEARCH.md.
- Drawing BFT symbols on real cockpit displays of the vanilla Blackfoot and Hellcat.

## What has not been verified

- No file here has been tested in game.
- Hatchet facts come from its public GitHub main branch, not the installed Stable build.
- This repo starts empty. Function, event and setting names are proposals.
- A working BFT exists in `D:\Git\jmsb-custom-mod\addons`. Port from it.
- Tick rates, timers and ranges are guesses. All are settings.
- The bezel art is a vector placeholder. It needs converting to `.paa`.
