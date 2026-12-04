# DESIGN_WATCH

A smartwatch for the system. Built on the pattern of the ACE3 altimeter watch.
Pictures: DESIGN_WATCH_MOCKUPS.html.

![Watch mockups](images/mockups_watch.png)

Status: design for build. Dec 3 2026. Nothing here has been tested in game.

Naming: the JMSB mod already has a "Watch HUD" spec that means something else. Call this one the wrist watch, or TAC//WRIST, in code and settings.

## 1. What it is

A watch-slot item. Raise it with a key and it shows the smallest useful slice of the system. No map tiles, no apps.

This reverses an earlier decision to drop the wrist tier. That was dropped because there was no easy way to look at your wrist in game. A key that raises the watch as a screen overlay is the way.

## 2. How the ACE altimeter does it

Read from `D:\Git\ACE3\addons\parachute`.

| Part | What it does |
|---|---|
| Item | `ACE_Altimeter`, a child of the vanilla `ItemWatch`. Sits in the watch slot |
| Key | CBA keybind, default O. Toggles the display. Only acts when the item is in the watch slot |
| Display | An `RscTitles` overlay: one picture and three text controls, lower left |
| Fields | Altitude above sea level, descent rate, time of day |
| Update | A per-frame handler on a 0.2 s interval while shown |
| Removal | Hides itself when the item leaves the watch slot |
| Functions | `showAltimeter`, `hideAltimeter` |

We follow this pattern. We do not copy its files.

- ACE3 is GPL v2. Copying its code or its watch picture would put that addon under GPL.
- Building our own item, overlay and functions the same way needs nothing from ACE. ACE stays optional.

## 3. The watch

| Part | Rule |
|---|---|
| Item | Child of the vanilla watch. Picked in the arsenal watch slot |
| Raise | One keybind, default the vanilla watch key. Tap shows it for the glance time. Hold keeps it up until released |
| Place and size | Lower left by default. Movable and scalable, saved per player, same mechanism as the phone |
| Face shape | Square with rounded corners |
| Buttons | Four, one at each corner: F1 to F4 |
| Hides | When the item leaves the watch slot, on death, in a full-screen device |

## 4. Keys

The existing numpad map, active while the watch is up.

| Key | Numpad | Does |
|---|---|---|
| F1 | 5 | Previous face |
| F2 | 6 | Next face |
| F3 | 7 | Act: acknowledge the alert, or mark own position |
| F4 | 8 | Backlight. Hold to lower the watch |

When a phone or tablet is also on screen, the F-keys go to the watch only while the raise key is held.

## 5. Faces

| Face | Shows | Comes up by itself when |
|---|---|---|
| Time | Time, date-time group, grid, heading, link dot | Default |
| Squad | Squad members as dots by direction and distance. Stale ones faded. Range label | — |
| Alert | The newest FLASH or TIC: sender, bearing, distance | One arrives |
| Nav | Bearing and distance to the current waypoint | A waypoint is set |
| HALO | Altitude, descent rate, time to open | In freefall |
| Dive | Depth, time under | Underwater |
| Net | Active net, who is talking | — |

Rules:

- An auto-raised face returns to the previous face when its condition ends.
- Auto-switching can be turned off per face.
- HALO shows altitude above ground by default, with a setting for sea level. The ACE altimeter shows sea level.
- "Time to open" uses an opening height setting. Default 1000 m above ground. This is a guess.
- The Squad face reads the same track table as the map. It never samples on its own.

## 6. Buzz

A small pulse at the screen edge nearest the watch when something arrives, with the watch down.

| Arrives | Buzz |
|---|---|
| FLASH or TIC | Yes, repeating until the watch is raised or the alert is acknowledged elsewhere |
| IMMEDIATE | Once |
| ROUTINE | No |

Raising the watch on a buzz opens the Alert face.

## 7. Paired or alone

| Carried | Watch shows |
|---|---|
| Watch and a phone, side device or tablet | Every face |
| Watch only | Time, Nav, HALO, Dive. Squad, Alert and Net are left out of the cycle |
| Jammed | Link dot red. Squad face freezes and fades on the stale timer. No new alerts |

## 8. States

```mermaid
stateDiagram-v2
  [*] --> Down
  Down --> Up: raise key
  Up --> Down: glance time ends / key released / F4 held
  Down --> Buzzing: FLASH, TIC or IMMEDIATE
  Buzzing --> Up: raise key (opens Alert)
  Buzzing --> Down: acknowledged elsewhere
  Up --> Up: F1 / F2 change face
  Up --> Up: auto face on freefall, dive, alert
```

## 9. Functions

Names are proposals.

| Function | In | Does |
|---|---|---|
| wristShow | — | Draws the overlay, starts the update loop |
| wristHide | — | Removes it, stops the loop |
| wristSetFace | face | Switches face. Skips faces not available |
| wristCycle | +1 or -1 | F1 and F2 |
| wristAct | — | F3. Dispatches by face |
| wristBuzz | precedence, on or off | Screen-edge pulse |
| wristAutoFace | — | Checks freefall, underwater, alert, waypoint |
| wristFaceData | face | Values for the current face, read from the track table, link state, notifications and nets |
| wristPaired | — | True when a device is carried |

Update rate: 0.2 s while shown, as ACE does. Nothing runs while the watch is down except the buzz listener.

## 10. Settings

Client:

| Setting | Options | Default |
|---|---|---|
| Glance time | Seconds | 4 |
| Faces on | One toggle per face | All |
| Auto-switch | One toggle per auto face | All on |
| Buzz | On / Off | On |
| Opening face | Time / last used | Time |
| Altitude on HALO | Above ground / sea level | Above ground |
| Altitude units | Feet / metres | Metres |
| Opening height | Metres | 1000 |
| Squad range | 50 / 100 / 250 m | 50 |
| Backlight at night | Auto / manual | Auto |

Keybind: raise watch.

Colours follow the BFT colour settings.

## 11. Optional interfaces

| Interface | Used for | When absent |
|---|---|---|
| Track table (TAC-BFT) | Squad face | Face left out |
| Notifications | Alert face, buzz | Face left out, no buzz |
| Net chips | Net face | Face left out |
| Link state | Link dot, freeze | Always green |
| ACE | Nothing required | — |

## 12. Checks

1. Put the watch in the watch slot, press the key: the Time face shows for 4 s then goes.
2. Hold the key: it stays until released.
3. F1 and F2 step through the faces.
4. Drop the phone: Squad, Alert and Net are skipped.
5. Receive a FLASH with the watch down: the edge pulses. Raise the watch: Alert face. F3: the alert is acknowledged and the pulse stops.
6. Jump from a helicopter: the HALO face comes up with altitude falling. After the chute opens and you land, it returns to the previous face.
7. Go underwater: Dive face with depth.
8. Walk into a jammer: link dot red, squad dots freeze, then fade.
9. Remove the watch from the slot while it is up: it hides.
10. With ACE loaded and our watch worn, the ACE altimeter does not appear.

## 13. Not known

- Whether the vanilla analogue watch also appears on the same key for a child of `ItemWatch`, and how ACE avoids that. Test first.
- Whether our keybind and ACE's collide on O. ACE's only acts when `ACE_Altimeter` is worn, so they should not.
- No watch art exists yet. The mockups are drawn boxes. Art needs the same treatment as the display bezel: an image plus a layout file for the face and the four buttons.
- Which mod this ships in. It is written here as part of TAC-BFT with optional interfaces to the suite. Alert, Net and buzz are suite features.
