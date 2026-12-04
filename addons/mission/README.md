# Mission

`tacbft_mission`

The two-argument INFO/WARNING/ERROR/LOG the Roomba scripts were written against, plus the notification colours and the logistics shorthand. Included AFTER tacbft's macros so the #undef in there lands on the right definitions.

**Staging zone satellite uplink** (user, 2026-10-20): every staging zone added with `addStagingZone` (object, marker or position) gets a radio base station at its centre (`stagingUplink` -> `tacbft_pac_fnc_baseStation`, RF profile `base`) for the players' side; `removeStagingZone` takes it down. Zones are added on the clients, so a client reports a zone's POSITION to the server by `remoteExec` (`tacbft_mission_fnc_stagingUplink`), which makes one station per site. Review R1: it was a CBA event, so any client could put up or take down any station. The server now takes a position only from an admin, a Zeus, or when it matches a staging marker (`zone_staging*`, `respawn_west*`) it sees itself. Object zones and removals are the server's own calls, because `addStagingZone` and `removeStagingZone` run on the server too (object inits, and remoteExecs to every machine). It relays the players' nets round the zone and links by satellite to every patrol base and SAT-capable vehicle under open sky. Setting "Staging zone satellite uplink" (default on). See docs/DESIGN_RF.md "Base stations".

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_diag`
- `cba_xeh` _(external)_
- `cba_settings` _(external)_

Carries `skipWhenMissingDependencies` - the PBO is skipped rather than breaking the load order when something above is absent.

## Ships

11 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_mission_stagingSatUplink` | CHECKBOX | Staging zone satellite uplink |

## Functions

<details><summary>11</summary>

- `tacbft_mission_fnc_addBaseCrate`
- `tacbft_mission_fnc_addEscapeWreck`
- `tacbft_mission_fnc_addGetOutHelo`
- `tacbft_mission_fnc_addHaloJump`
- `tacbft_mission_fnc_addLineJump`
- `tacbft_mission_fnc_addStagingZone`
- `tacbft_mission_fnc_doStarterCrate`
- `tacbft_mission_fnc_makeAgent`
- `tacbft_mission_fnc_removeStagingZone`
- `tacbft_mission_fnc_setVehicleLable`
- `tacbft_mission_fnc_stagingUplink`

</details>
