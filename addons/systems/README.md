# Systems

`tacbft_systems`

The two-argument INFO/WARNING/ERROR/LOG the Roomba scripts were written against, plus the notification colours and the logistics shorthand. Included AFTER tacbft's macros so the #undef in there lands on the right definitions.

Heal All goes to the server by `remoteExec` (`srvHealAll`), which heals and
tells the players round the object only for a living caller at it; the
server metrics answer only an admin, on his own machine (review R1: both
used the notify post CBA event, which any client could aim at anyone).

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_diag`
- `tacbft_notify`
- `cba_xeh` _(external)_

Carries `skipWhenMissingDependencies` - the PBO is skipped rather than breaking the load order when something above is absent.

## Ships

22 functions.

## Functions

<details><summary>22</summary>

- `tacbft_systems_fnc_addHeal`
- `tacbft_systems_fnc_addHealall`
- `tacbft_systems_fnc_addObjectToCurator`
- `tacbft_systems_fnc_checkStagingZone`
- `tacbft_systems_fnc_createActionCategory`
- `tacbft_systems_fnc_createVehicleLable`
- `tacbft_systems_fnc_deleteDroppedObjects`
- `tacbft_systems_fnc_doGetOutHeloSide`
- `tacbft_systems_fnc_dynamicMarkers`
- `tacbft_systems_fnc_getAttendance`
- `tacbft_systems_fnc_getIcon`
- `tacbft_systems_fnc_getServerMetrics`
- `tacbft_systems_fnc_getVehicleLable`
- `tacbft_systems_fnc_isInStagingZone`
- `tacbft_systems_fnc_isValidFaction`
- `tacbft_systems_fnc_para_backpack`
- `tacbft_systems_fnc_para_equipment`
- `tacbft_systems_fnc_para_haloJump`
- `tacbft_systems_fnc_para_lineJump`
- `tacbft_systems_fnc_renameObject`
- `tacbft_systems_fnc_setUnitInjury`
- `tacbft_systems_fnc_srvHealAll`

</details>
