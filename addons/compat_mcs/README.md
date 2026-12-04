# Compat MCS

`tacbft_compat_mcs`

Military Container Systems (MCS, Noryzzo, Workshop 3844340520) and this mod on
one picture. The PBO is skipped when MCS is not loaded. MCS is read through its
public variables and functions; none of its code is copied.

| What | How |
|---|---|
| Jam state in our apps | `fnc_droneJam`: MCS's `mcs_jamState` (or the EW Drone Jammer's `EWDJ_jamState`) and `mcs_jamLevel`. The DRONES app shows a drone MCS soft-kills as JAMMED and one it hard-kills as KILLED. |
| MCS jammers heard by ES | `fnc_emitters`, server: every workstation `mcs_netPublic` lists as emitting is a `tacbft_ew_fnc_addEmitter` emitter on its container, VIDEO band, 47 dBm, for its network's side. ES DFs it and classes it JAM. |
| One MHz per drone | `fnc_freqSync`, server: a drone ES hears on the video band gets EW's track frequency (`tacbft_ew_fnc_trackMhz`) as its `mcs_freq`, so MCS and our apps show one number. Off when the EW Drone Jammer mod is loaded (MCS reads that mod's frequency then). Every drone on the air is an RF `drone` (VIDEO) node since 2026-11-27 (`tacbft_rf_fnc_droneLinks`), so ES hears them all. Drone40 relays and decoys are not (they keep their own nodes): those keep MCS's frequency. |
| MCS radar tracks in our apps | `fnc_picture`, client: the side's masts (`mcs_net` "" or the side), whether they are on the air, their range, and every drone they see, with MCS's friend-or-foe, jam state, frequency and track number. Read by the map layer, the DRONES app's AIR PICTURE and the EW app's RADAR tab. |
| Our maps show MCS | `fnc_mapDraw` on the vanilla map and the device host's map: command posts (every post: MCS gives a post no side), the side's masts with their range ring, and the tracks. Tacpad theme colours. |
| The command post uses our BFT | `CfgFunctions.hpp` points `mcs_fnc_cpDrawMap` at `fnc_cpDrawMap`, which runs MCS's own file with the own-forces layer held off and draws BFT's member dots instead. BFT's group markers are map markers and show on the post's map by themselves. The post's LAYERS button still switches the member dots. |
| ACM on the medical container | `compatibility/mcs_acm` (MCS and ACM loaded) adds "ACE + ACM" to the container's Eden attribute Medical Supplies. `fnc_acmFill` adds `ACM_MedicalSupplyCrate_Advanced` to the front shelf, and `ACM_MedicalSupplyCrate_Basic` and `ACM_CBRN_SupplyCrate` to the rear, on top of MCS's ACE crates. ACM's treatment locations need nothing: MCS sets `ace_medical_isMedicalFacility` on the container and ACM asks ACE. |

NOT RUN IN GAME.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_tacpad`
- `tacbft_bft`
- `cba_xeh` _(external)_
- `mcs_ew` _(external)_

Carries `skipWhenMissingDependencies` - the PBO is skipped rather than breaking the load order when something above is absent.

## Ships

10 functions.

## Functions

<details><summary>10</summary>

- `tacbft_compat_mcs_fnc_acmFill`
- `tacbft_compat_mcs_fnc_cpDrawMap`
- `tacbft_compat_mcs_fnc_droneFreq`
- `tacbft_compat_mcs_fnc_droneJam`
- `tacbft_compat_mcs_fnc_emitters`
- `tacbft_compat_mcs_fnc_freqSync`
- `tacbft_compat_mcs_fnc_mapDraw`
- `tacbft_compat_mcs_fnc_mapHook`
- `tacbft_compat_mcs_fnc_picture`
- `tacbft_compat_mcs_fnc_serverTick`

</details>
