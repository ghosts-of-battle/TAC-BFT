# Wrist

`tacbft_wrist`

TAC//WRIST: a smart watch in the watch slot (docs/DESIGN_WATCH.md). Built on
the pattern of the ACE3 altimeter watch: an `ItemWatch` child tagged
`ACE_hideItemType = "Watch"` so ACE hides the analogue watch, an `RscTitles`
layer, a CBA keybind on O, and a 0.2 s refresh while it is up. Nothing is
copied from ACE (GPL).

Not named `watch`: jmsb's `watch` addon is the Watch HUD.

## The watch

- The art is the round watch, docs/images/TAC_WRIST_WATCH.png (section 3a),
  downscaled to 512 x 512 as `data/wrist_face_ca.paa`. Its screen is cut out.
- Draw order: a square in the theme ground behind the screen, the watch art,
  then the screen.
- The screen follows the tablet theme (`tacbft_tacpad_fnc_theme`: ground, ink,
  accent, line; TAC-BFT Night without it) and the tablet fonts
  (EtelkaMonospacePro numbers, RobotoCondensed labels). Waypoint blue and
  hostile red are the BFT Friendly and Hostile colours; link green is the BFT
  link dot's green.
- Everything on the screen is placed in DESIGN_WATCH_MOCKUPS.html's units (the
  screen's bounding square is -100..100), as the mockup draws it.
- `tools/gen_wrist_art.py` builds the face and the screen marks (ring, ticks,
  range rings, HALO track, dot, notch, Nav arrow, your arrow) from the PNG and
  the mockup's numbers. The inventory icon is not rebuilt by it.

## The ring

On every screen, turning with your heading (section 3b): the band, the
30-degree ticks and the N marker, the notch at the top where you face, a blue
dot per waypoint (up to four, map waypoint then the group's), the nearest
largest. The whole band is red while the BFT link is red, with a device
carried. "Ring: waypoints" turns the dots off.

## Using it

- Put **[TAC-BFT] Wrist Watch** in the watch slot.
- **O** (rebindable, "Raise wrist watch"): tap to keep it up, hold to look,
  press again to put it away. It acts only while this watch is worn, so the
  ACE altimeter and the vanilla watch keep their own O.
- The watch has its own keys: **Shift+O** next screen, **Ctrl+O** previous,
  **Alt+O** option, **Ctrl+Shift+O** backlight, **Alt+Shift+O** pin (rebind in
  Configure Addons).
  They act only while it is up. The device
  keys F1-F4 and left / right are never the watch's: they stay the net chips
  and the net page (user, 2026-12-05: "the buttons conflict").
- It hides when the item leaves the slot, on death, while a full-screen device
  is open, and when the mission turns the watch off (`showWatch`).

## Screens

Six page dots at the foot, the current one in the accent.

| Screen | Status line | Label | Main | Second | Accent | Also | F1 | Comes up by itself |
|---|---|---|---|---|---|---|---|---|
| Time | yes | - | Time | DTG, grid | HDG | - | Local / Zulu | - |
| Squad | - | - | Radar | - | Nearest, distance, linked count (on a ground box) | Range label | Range 50 / 100 / 250 m | - |
| Nav | yes | - | Distance | Waypoint name | BRG, time to go | Arrow to the waypoint | Next waypoint | A map waypoint is set |
| HALO | - | ALT | Altitude | Descent rate | OPEN n s, then PULL (accent box) | Arc to the opening height | Above ground / sea level | Freefall or canopy |
| Dive | - | DEPTH | Depth | Time under | HDG, rising or sinking | - | Metres / feet | Underwater |
| Net | - | ACTIVE NET | Active net | - | Who is talking (accent box) | Other nets, activity dot, muted dimmed | - | - |

The status line (link dot and word, active net short name, a mark while
someone talks) is on Time and Nav, as the mockup draws it.

An auto screen hands back to the screen before it when its condition ends.
Squad and Net need a phone, side device, RDC or Android (or a vehicle): without
one they leave the cycle. The watch never samples positions itself.

Mission time is Zulu, as TAC//MSG writes it; the local clock adds the "Local
time offset" setting.

## Not checked in game

- Nothing here has been run in game.
- The tap / hold timing against the vanilla watch (`WRIST_TAP_S`, 0.3 s).
- `ctrlSetAngle` on the ticks and the Nav arrow: the direction it turns and
  how it treats the screen's aspect.
- Text placement from the mockup's baselines (`TEXT_ASCENT`) and font sizes.
- How the ring, its dots and the small text read at the default size and at night.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_wrist_<name>`. Marked "restart": read once at start, so a change waits for the next mission.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Devices and radios | on | Off: no TAC//WRIST watch. Restart. |

## CBA settings

The player's own, in Addon Options.

| Setting | Type | Name |
|---|---|---|
| `tacbft_wrist_screen_<screen>` | CHECKBOX | Screen: <screen> |
| `tacbft_wrist_auto_<screen>` | CHECKBOX | Auto: <screen> |
| `tacbft_wrist_openScreen` | LIST | Opening screen |
| `tacbft_wrist_haloAltitude` | LIST | Altitude on HALO |
| `tacbft_wrist_units` | LIST | Height units |
| `tacbft_wrist_openHeight` | SLIDER | Opening height |
| `tacbft_wrist_squadRange` | LIST | Squad range |
| `tacbft_wrist_backlight` | LIST | Backlight |
| `tacbft_wrist_ringWaypoints` | CHECKBOX | Ring: waypoints |
| `tacbft_wrist_localOffset` | SLIDER | Local time offset |
| `tacbft_wrist_posX` | SLIDER | Position across |
| `tacbft_wrist_posY` | SLIDER | Position down |
| `tacbft_wrist_size` | SLIDER | Size |
