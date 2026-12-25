# DESIGN_WATCH

A smartwatch for the system. It works like the watch in Arma, with smart screens.
Built on the pattern of the ACE3 altimeter watch.
Pictures: DESIGN_WATCH_MOCKUPS.html.

![Watch mockups](images/mockups_watch.png)

Status: built Dec 3 2026 as `addons/wrist` (TAC//WRIST), synced to jmsb, ghost and DIVINER. Nothing here has been tested in game. Built differences: a tap keeps the watch up and a hold is a look (not double-tap; vanilla timing not checked); the local clock is mission time plus a "Local time offset" setting, mission time being Zulu as TAC//MSG writes it; the art is drawn by `tools/gen_wrist_art.py`.

Naming: `D:\Git\jmsb-custom-mod\addons\watch` already exists. That is the Watch HUD and it owns the context action key. This is a different thing. Call it the wrist watch, or TAC//WRIST, in code and settings. Do not name the addon `watch`.

## 1. What it is

A watch-slot item. Press O and it comes up like the vanilla watch. It shows a screen. It only shows things. It sends nothing and acknowledges nothing.

There is no alert screen and no buzz.

This reverses an earlier decision to drop the wrist tier. That was dropped because there was no easy way to look at your wrist in game. Raising the watch as a screen overlay on the watch key is the way.

## 2. How the ACE altimeter does it

Read from `D:\Git\ACE3\addons\parachute` and `addons\common`.

| Part | What it does |
|---|---|
| Item | `ACE_Altimeter`, a child of the vanilla `ItemWatch`. Sits in the watch slot |
| Key | CBA keybind, default O, the Arma "Watch" key. Only acts when the item is in the watch slot |
| Vanilla watch | The item carries `ACE_hideItemType = "Watch"`. ACE checks the watch slot, and when it sees that tag it calls `showWatch false`, so the analogue watch does not appear on O |
| Mission setting | ACE reads the mission's `showWatch` value and respects it |
| Display | An `RscTitles` overlay: one picture and three text controls, lower left |
| Fields | Altitude above sea level, descent rate, time of day |
| Update | A per-frame handler on a 0.2 s interval while shown |
| Removal | Hides itself when the item leaves the watch slot |

We follow this pattern. We do not copy its files.

- ACE3 is GPL v2. Copying its code or its watch picture would put that addon under GPL.
- Building our own item, overlay and functions the same way copies nothing from ACE.
- ACE is a hard dependency of TAC-BFT (README, scope section), so the watch can rely on ACE being loaded.

## 3. The watch

| Part | Rule |
|---|---|
| Item | Child of the vanilla watch. Picked in the arsenal watch slot. Carries `ACE_hideItemType = "Watch"` |
| Raise | The watch key, O by default. Behaves like the vanilla watch: hold to look, double-tap to keep it up, press again to put it away |
| Vanilla watch | Hidden while ours is worn. ACE does it from the tag |
| Mission setting | If the mission turns the watch off, ours stays off too |
| Place | Where the vanilla watch sits. Movable and scalable is an option, saved per player |
| Shape | Round, like the ACE3 altimeter watch: round case, compass bezel, strap, four side buttons, round screen. See sections 3a and 3b |
| Buttons | Four: F1 to F4. They work only while the watch is being viewed |
| Hides | When the item leaves the watch slot, on death, in a full-screen device |

The hold and double-tap behaviour is from memory of the vanilla watch. Match whatever the game actually does.

## 3a. The watch art

The first version of this doc said the face was square. That was wrong. The ACE altimeter watch is round, and this follows it.

What the ACE picture is (`D:\Git\ACE3\addons\parachute\UI\watch_altimeter.paa`, 512 x 512, opened and looked at): a round sports watch with a compass bezel marked N, E, S, W and degrees, a rubber strap top and bottom, two buttons on each side, and a round screen.

Ours:

| File | What it is |
|---|---|
| images/TAC_WRIST_WATCH.png | The watch, 1024 x 1024. Round case, compass bezel, strap, four buttons. The screen is cut out (transparent) |
| images/TAC_WRIST_WATCH.svg | Editable source |
| images/TAC_WRIST_WATCH_layout.json | Screen circle (centre, radius), the largest square that fits inside it, and the four button positions, as fractions of the texture |

- It is our own drawing in the same style. Nothing is copied from the ACE picture.
- Draw order: a plain square in the theme ground colour behind the screen, then the watch art on top (its round hole turns the square into a round screen), then the screen content.
- Buttons: F1 upper left, F2 lower left, F3 upper right, F4 lower right.
- Convert to `.paa` for the game. ACE's is 512 x 512; downscale ours to match.

The built addon has square art. `addons/wrist/data/wrist_face_ca.paa`, made by `tools/gen_wrist_art.py`, is a square face with rounded corners. Replace it with the round watch, and rebuild the screen layout in `FUNC(show)` to section 3b.

## 3b. The screen

### Theme

The screen follows the tablet theme. No colour of its own.

| Token | From | Used for |
|---|---|---|
| ground | `["ground"] call tacbft_tacpad_fnc_theme` | Screen background |
| ink | `"ink"` | Text, ticks, rings |
| accent | `"accent"` | The one highlighted line or block per screen, the current page dot |
| line | `"line"` | Faint rings and dividers |

Fonts as the tablet: `EtelkaMonospacePro` for numbers, `RobotoCondensed` for labels. Whatever scheme the player picked (TAC-BFT Night by default, Day, Field Grey, Night / Red, Olive, Sand, Custom) the watch matches it.

Three colours are fixed because they carry meaning, and they come from the BFT colour settings: waypoint blue, hostile red, link green.

### The ring

A band around the outside of the screen, on every screen. It turns with your heading. The notch at the top is where you face.

| On the ring | Means | Source |
|---|---|---|
| N marker and 30-degree ticks | North, heading | Player direction |
| Blue dot | A waypoint, at its bearing. One dot per waypoint, up to four, nearest largest | Map waypoint, then the group's |
| Red dot | A detected enemy drone, at its bearing. Up to four, nearest largest | EW drone detection |
| Whole ring red | You are jammed | Link state |

- The ring is the reason to raise the watch. It answers "which way" without opening anything.
- A red dot appears whatever screen is up. It does not change the screen.
- Jammed: the ring is red, the status line reads NO LINK, squad dots freeze and fade. Waypoint dots stay. Drone dots stay only if detection does not need the link.
- No source loaded (no EW mod): no red dots, ring never red.

### Layout inside the ring

Top to bottom, the same on every screen:

| Zone | Holds |
|---|---|
| Status line | Link dot and word, active net short name, a mark while someone talks |
| Label | What the big number is, small |
| Main | One big value |
| Second line | One supporting value |
| Accent line | The one thing to act on, in the accent colour |
| Page dots | Six dots, the current one in the accent colour |

Keep everything inside the screen circle. The widest lines sit at the middle.

## 4. Keys

**Changed 2026-12-05 (user: "the buttons conflict"):** the watch no longer borrows the device keys - F1-F4 are always the net chips. It has its own keybinds: Shift+O next screen, Ctrl+O previous, Alt+O option, Ctrl+Shift+O backlight, Alt+Shift+O pin. The table below is the old plan.

| Device key | F-row layout (default) | Numpad layout | On the watch |
|---|---|---|---|
| Raise | O | O | Raise and lower |
| F1 | F1 | Numpad 5 | Option for the current screen |
| F2 | F2 | Numpad 6 | Pin: hold this screen, auto-switching off until pressed again |
| F3 | F3 | Numpad 7 | Spare |
| F4 | F4 | Numpad 8 | Backlight |
| Left | F5 | Numpad 0 | Previous screen |
| Right | F6 | Numpad . | Next screen |

| Watch state | Device keys go to |
|---|---|
| Down | The phone or tablet, as now |
| Up | The watch |

It works because the watch is an overlay, not a menu. The game keeps taking input while it shows. Movement, aiming and radio stay live.

Holding O and pressing other keys is awkward. Double-tap O to keep the watch up, then use the keys.

F2 and F3 are proposals. Only F1, F4, left and right are needed.

## 5. Screens

| Screen | Main | Also shows | Accent line | Comes up by itself when | F1 option |
|---|---|---|---|---|---|
| Time | Time | Date-time group, grid | Heading | Default | Local or Zulu |
| Squad | Radar: you in the centre, heading up, two range rings, each member a dot in team colour with the role letter | Range label | Nearest member, distance, linked count (7/8) | — | Range: 50, 100, 250 m |
| Nav | An arrow that points at the waypoint, and the distance | Waypoint name | Bearing and time to go at current speed | A waypoint is set | Next waypoint |
| HALO | Altitude | Descent rate. An arc that empties as you fall to the opening height | "OPEN n s", then "PULL" | In freefall | Above ground or sea level |
| Dive | Depth | Time under | Heading, rising or sinking rate | Underwater | Metres or feet |
| Net | Active net | Other nets with an activity dot, muted ones dimmed | Who is talking | — | — |

Rules:

- An auto-raised screen returns to the previous one when its condition ends.
- Auto-switching can be turned off per screen, or pinned with F2.
- Stale squad dots are faded, as on the map.
- HALO shows altitude above ground by default. The ACE altimeter shows sea level.
- "Time to open" uses an opening height setting. Default 1000 m above ground. This is a guess.
- The Squad screen reads the same track table as the map. It never samples on its own.
- Screens refresh every 0.2 s while the watch is up. The ring refreshes with them.

## 6. Paired or alone

| Carried | Watch shows |
|---|---|
| Watch and a phone, side device or tablet | Every screen |
| Watch only | Time, Nav, HALO, Dive. Squad and Net are left out of the cycle |
| Jammed | Link dot red. Squad screen freezes and fades on the stale timer |

## 7. States

```mermaid
stateDiagram-v2
  [*] --> Down
  Down --> Up: hold O
  Up --> Down: release O
  Down --> Kept: double-tap O
  Kept --> Down: O
  Up --> Up: left / right change screen
  Kept --> Kept: left / right change screen
  Kept --> Kept: auto screen on freefall, dive, waypoint
```

## 8. Functions

Names are proposals.

| Function | In | Does |
|---|---|---|
| wristShow | — | Draws the overlay, starts the update loop |
| wristHide | — | Removes it, stops the loop |
| wristSetScreen | screen | Switches screen. Skips screens not available |
| wristCycle | +1 or -1 | Left and right |
| wristOption | — | F1. Dispatches by screen |
| wristPin | — | F2 |
| wristAutoScreen | — | Checks freefall, underwater, waypoint |
| wristScreenData | screen | Values for the current screen, read from the track table, link state and nets |
| wristPaired | — | True when a device is carried |

Nothing runs while the watch is down.

Key ownership: use the existing `jmfsb_devices` rule for which device owns the keys (`keyOwned`, `keyDefault`). The watch takes them while it is up and gives them back when it goes down.

## 9. Settings

Client:

| Setting | Options | Default |
|---|---|---|
| Screens on | One toggle per screen | All |
| Auto-switch | One toggle per auto screen | All on |
| Opening screen | Time / last used | Time |
| Altitude on HALO | Above ground / sea level | Above ground |
| Altitude units | Feet / metres | Metres |
| Opening height | Metres | 1000 |
| Squad range | 50 / 100 / 250 m | 50 |
| Backlight at night | Auto / manual | Auto |
| Ring: waypoints | On / off | On |
| Ring: enemy drones | On / off | On |
| Position and size | Vanilla place / custom | Vanilla place |

Keybind: raise watch, default O.

The screen follows the tablet theme (section 3b). It has no colour setting of its own.

## 10. Optional interfaces

| Interface | Used for | When absent |
|---|---|---|
| Track table (TAC-BFT) | Squad screen | Screen left out |
| Net chips | Net screen | Screen left out |
| Link state | Link dot, freeze, red ring | Always green, ring never red |
| EW drone detection | Red dots on the ring | No red dots |
| Tablet theme (`tacbft_tacpad_fnc_theme`) | Screen colours | TAC-BFT Night values |
| Device keys (`jmfsb_devices`) | F1 to F4, left, right | Own keybinds for those six |
| ACE | Hides the vanilla watch for us | Required. Not optional |

## 11. Checks

1. Put the watch in the watch slot, hold O: the Time screen shows. Release: it goes. The analogue watch does not appear.
2. Double-tap O: it stays. O again: it goes.
3. With the watch up, left and right step through the screens. With it down, the same keys act on the phone.
4. F1 on the Squad screen changes the range.
5. Drop the phone: Squad and Net are skipped.
6. Jump from a helicopter with the watch kept up: the HALO screen comes up with altitude falling. After landing it returns to the previous screen.
7. Go underwater: Dive screen with depth.
8. Walk into a jammer: the whole ring goes red, status reads NO LINK, squad dots freeze, then fade.
8a. Set a map waypoint: a blue dot sits on the ring at its bearing and moves round as you turn.
8b. An enemy drone is detected: a red dot sits on the ring toward it, on every screen.
8c. Change the tablet theme: the watch screen changes with it.
9. Remove the watch from the slot while it is up: it hides, and the vanilla watch works again.
10. With ACE loaded and our watch worn, the ACE altimeter does not appear. With the ACE altimeter worn, ours does not.
11. In a mission with the watch turned off, ours does not show.

## 12. Not known

- Exactly how the vanilla watch behaves on hold and double-tap. Check in game and match it.
- Whether our keybind and ACE's collide on O in practice. ACE's only acts when `ACE_Altimeter` is worn and only one watch can be worn, so they should not. Read from code, not seen running.
- How the ring and its dots read at the smallest size and at night. Not seen in game.
- What the EW drone detection exposes: a bearing per drone, or only "drone near". The red dots need a bearing.
- Which mod this ships in. It is written here as part of TAC-BFT with optional interfaces to the suite.
