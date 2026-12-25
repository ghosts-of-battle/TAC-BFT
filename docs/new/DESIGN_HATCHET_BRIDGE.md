# DESIGN_HATCHET_BRIDGE

TAC//MSG and the BFT in the cockpit of Hatchet's H-60. Built 2026-12-13 as the addon `hatchet`. Replaces `docs/old/DESIGN_HATCHET_BRIDGE.md`.

## Rules

- Hatchet is optional. Without it the addon does nothing.
- Hatchet's licence allows no derivatives. None of its files are shipped or changed. The bridge calls its functions and listens to its events.
- Hatchet has two sets of names: the new one (`hct_h60`) and the old one (`vtx_uh60`, v0.7.10). At mission start the bridge uses the one whose functions are all there. If one is missing the bridge stays off and the RPT names it.
- It works for the pilot and the copilot. The crew in the back has no cockpit screens and keeps its devices.

## Into the cockpit

| What | Where it shows |
|---|---|
| The aircraft's taskings and every message in their threads | JVMF page, as text. A server setting sends every message the crew gets |
| Each point of a tasking | JVMF page, as a position the pilot can make a waypoint |
| A tasking sent before boarding | JVMF page, on getting in |
| FLASH traffic | Advisory: FLASH and the card's name |
| TIC near the crew | Advisory: TIC and the grid |
| Live friendly tracks | Map page, as Hatchet draws them: no team colours or labels |
| Enemies a person reported | JVMF page, as a position. Server setting, off |
| NAV's route | Flight computer, with TO COCKPIT in the NAV pane |
| A track on the tablet's map | Camera, with CAMERA HERE in the radial menu. Only for the pilot who has the camera |

- A message in the cockpit does not pop up on the device too. It is in TAC//MSG either way. A player setting turns the pop-up on.
- The JVMF page has room for ten messages. When it is full the oldest one from the bridge goes.

## Out of the cockpit

| What the pilot does | What TAC//MSG gets |
|---|---|
| ACK, WILCO, CANTCO on a bridge message | ROGER, WILCO, CANTCO in that thread. Text when the thread does not take that card |
| HAVECO | Text in that thread |
| Writes a JVMF message | A line on the AIR net, in the aircraft's thread |
| XMIT of a waypoint | The same, and a landing zone mark with the waypoint's name on the pilot's DROP MARK channel |
| Lases | The laser spot on the side's maps, layer SENSORS, until the laser is off |

## On the devices

- The phone, side devices and flying panels are hidden in the cockpit. A player setting shows them.
- AIR BOARD has JVMF after the crew number of an aircraft that reads messages in its cockpit.

## Settings

The server's: CBA settings, TAC-BFT Server: 1 Parts (on) and 4 Messages, Hatchet cockpit (7 Tuning for the feed). The player's: Addon Options, TAC-BFT Player: Flight, Hatchet H-60.

| Setting | Default | Whose |
|---|---|---|
| Link the cockpit | On | Server |
| Messages in the cockpit | Taskings | Server |
| Reported enemies in the cockpit | Off | Server |
| BFT on the map page, every | 1 s | Server |
| Pop up on your device as well | Off | Player |
| Show your device in the cockpit | Off | Player |

## Changed from the old plan

- Messages go to the crew they are for, not to every H-60 in the mission.
- The JVMF mark is on AIR BOARD only, not on the message list.

## Limits

- With cTab loaded, Hatchet fills its map page from cTab and the bridge leaves it alone.
- TO COCKPIT needs ACE's MicroDAGR: Hatchet keeps its waypoints in its list.

## To test in game

Names were read from Hatchet's public source, not from an installed build. Nothing here has been seen in game.

1. Start without Hatchet: no errors, no JVMF anywhere.
2. Start with it: the RPT says "Hatchet H-60 (name) linked".
3. Send a CAS to a player-flown H-60. The text and one position per point are on the JVMF page, and no pop-up on the device.
4. Answer WILCO in the cockpit. The thread has the WILCO.
5. Get out, send a pickup, get in. It is on the JVMF page.
6. Friendly units are on the map page. Get out: they go.
7. Make a route in NAV, press TO COCKPIT. The waypoints are in the flight computer.
8. XMIT a waypoint. The landing zone is on the tablet's map.
9. Lase. The spot is on another player's map, and goes when the laser is off.
