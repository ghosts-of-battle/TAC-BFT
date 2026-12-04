# Logistics

`tacbft_logistics`

The two-argument INFO/WARNING/ERROR/LOG the Roomba scripts were written against, plus the notification colours and the logistics shorthand. Included AFTER tacbft's macros so the #undef in there lands on the right definitions.

A supply crate (`doSupplyCrate`) can be dragged and carried by everyone,
players who join later too: ACE's setters are local, so the server sends
`crateDraggable` to every machine by `remoteExecCall`, JIP-tied to the crate so
it goes when the crate does (review L3). The receiver takes it only from the
server, and a client's `doSupplyCrate` (the Zeus crate modules) passes only
for a curator or an admin (review R1). It was a CBA event, which any client
could raise to make any object draggable.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_diag`
- `cba_xeh` _(external)_

Carries `skipWhenMissingDependencies` - the PBO is skipped rather than breaking the load order when something above is absent.

## Ships

12 functions.

## Functions

<details><summary>12</summary>

- `tacbft_logistics_fnc_addCargo`
- `tacbft_logistics_fnc_checkItemValidity`
- `tacbft_logistics_fnc_crateDraggable`
- `tacbft_logistics_fnc_createCargoCrate`
- `tacbft_logistics_fnc_doEmptyCrate`
- `tacbft_logistics_fnc_doFieldHospital`
- `tacbft_logistics_fnc_doStarterCrateSupplies`
- `tacbft_logistics_fnc_doSupplyCrate`
- `tacbft_logistics_fnc_getAllContainerItems`
- `tacbft_logistics_fnc_getContainer`
- `tacbft_logistics_fnc_setCargo`
- `tacbft_logistics_fnc_setCargoAttributes`

</details>
