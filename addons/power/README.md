# Power

`tacbft_power`

Device batteries and the charging pack (user, 2026-12-24: devices run down and
are charged from a "connect charging pack" the player carries; "add a CBA
setting to increase or decrease the battery time on devices. Or charge time").

## The battery

**One battery per device item, on the player.** Each device item he carries -
phone, side devices, RDC, flight items, tablet, and the ATAK phones and tablet
when that addon is loaded - has its own level, 0 to 1, kept on the unit as
`tacbft_power_level_<class>` (full when unset). It is set on his machine every
tick and sent to everyone only when the whole percent changes.

The device list is read from config, not typed: every item in the
`tacbft_devices` and `tacbft_atak` CfgPatches `weapons[]`. A new device item
listed there gets a battery with no change here.

**It runs down only while the screen is up:** the tablet open (any frame but
the vehicle's), the phone or side device's walking view up, or the ATAK's
walking view or full screen up (`tacbft_atak_up`). Hidden with Toggle Device,
it does not run down. The vehicle tablet and an aircraft crew's devices run on
the vehicle: no drain. Mission time, so a paused game does not drain.

One notice at 20 %. At 0 the device goes down with a notice ("Phone is flat.
Connect a charging pack."):

- The tablet closes and will not open. The tablet key then brings up the
  walking device big, if that one has charge.
- The walking view stays down. Toggle Device says why.
- The ATAK's full screen closes. Its walking view stays until the ATAK addon
  asks `tacbft_power_fnc_flat` (not wired yet).

A flat battery stops only that device's screen. Nothing else in the game is
touched.

A respawned player starts with full batteries: the levels are on the unit.

## The charging pack

`[TAC-BFT] Charging Pack` (`tacbft_power_pack`), a magazine with 3 charges
(`PACK_CHARGES`). The inventory shows the charges left.

**Connect charging pack** fills every device carried that is below full and
takes one charge. A pack at 0 charges is gone. Stopping early uses none.

- **With ACE:** ACE self-interaction > Connect charging pack (top level, shown
  only when it can charge), with ACE's progress bar for Charge time.
- **Without ACE, or as well:** the key **Connect charging pack** in Configure
  Addons > TAC-BFT, no default. With ACE it runs the same progress bar.
  Without ACE it runs a timer: a notice when it starts, and it stops on the
  key again, on death, with no pack left, or on a move of more than 3 m.

The key says why when it cannot charge: batteries off, no device, devices
full, no pack, already charging.

## Settings

Single values are CBA settings, the server's included (user, 2026-12-24); the
`tac\` config files are for larger data like MSG cards. Both are global: the
server or the mission sets them for everyone. Tab: TAC-BFT Server: 6 Batteries.

| Setting | Name | Default | Range |
|---|---|---|---|
| `tacbft_power_batteryTime` | Battery time (min) | 120 | 0 - 600. 0: batteries never run down, no BATT shown |
| `tacbft_power_chargeTime` | Charge time (s) | 30 | 5 - 300 |

## For other addons

- `[] call tacbft_power_fnc_level` - the battery of the device in use now,
  0..1; with a class, that device's. -1 when batteries are off, for a class
  with no battery, or with no device up. The devices' BATT cell and header bar
  read it.
- `[_class, _note] call tacbft_power_fnc_flat` - true when that device is
  flat; with `_note` true it says so on screen. False when batteries are off,
  so a gate on it never keeps a screen down by itself.

Call both through `OPTFUNC(power,...)` with an `isNil` guard: the mod runs
without this addon.

The devices addon asks `flat` before the tablet opens (`fnc_open`,
`fnc_fullScreen`) and before the walking view comes up (`fnc_overlayTick`,
`fnc_overlayToggle`) - the `POWER_FLAT` macro in its `script_component.hpp`.

## Not checked in game

Everything: the drain rate, the notices, ACE's progress bar (which inputs stop
it, the exceptions for vehicles and swimming), the pack in ACE Arsenal (misc
items through `ACE_isUnique`), its ground model (the default magazine's), and
whether a pack put back after a charge lands in the same container.

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_notify`
- `tacbft_devices`
- `cba_xeh`

ACE is optional.
