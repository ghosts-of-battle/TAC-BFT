# Spectator

`tacbft_spectator`

Spectator camera for the dead and for admins.

**Who may switch it (review R1).** `start`, `stop` and `reloadLocal` run on a
player's own machine: called there (death, respawn, unconscious), or sent by
the server by `remoteExec` (`enable`, `disable`, `restart`, all server only),
and a remote call is taken only from the server. They were CBA events any
client could raise to force every player in or out of spectator.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_common`
- `A3_Functions_F_Exp_A` _(external)_

## Ships

11 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_spectator_enabled` | CHECKBOX | Enable spectator |
| `tacbft_spectator_allowUnconscious` | CHECKBOX | Allow spectator for unconscious |
| `tacbft_spectator_enabledUnconscious` | CHECKBOX | Enable spectator (CLIENT) |
| `tacbft_spectator_unconsciousDelay` | SLIDER | Unconscious spectator delay |
| `tacbft_spectator_sides` | LIST | Sides available for spectating |
| `tacbft_spectator_sidesUnconscious` | LIST | Sides available for spectating |
| `tacbft_spectator_civilianSide` | CHECKBOX | Allow civilian spectating |
| `tacbft_spectator_civilianSideUnconscious` | CHECKBOX | Allow civilian spectating |
| `tacbft_spectator_allowAI` | CHECKBOX | Allow AI spectating |
| `tacbft_spectator_allowAIUnconscious` | CHECKBOX | Allow AI spectating |
| `tacbft_spectator_freeCamera` | CHECKBOX | Allow free camera |
| `tacbft_spectator_freeCameraUnconscious` | CHECKBOX | Allow free camera |
| `tacbft_spectator_TPPCamera` | CHECKBOX | Allow TPP Camera |
| `tacbft_spectator_TPPCameraUnconscious` | CHECKBOX | Allow TPP Camera |

## Functions

<details><summary>11</summary>

- `tacbft_spectator_fnc_EGSpectator`
- `tacbft_spectator_fnc_addPlayerStatePanel`
- `tacbft_spectator_fnc_canSpectate`
- `tacbft_spectator_fnc_disable`
- `tacbft_spectator_fnc_enable`
- `tacbft_spectator_fnc_onDisplayLoad`
- `tacbft_spectator_fnc_reloadLocal`
- `tacbft_spectator_fnc_restart`
- `tacbft_spectator_fnc_start`
- `tacbft_spectator_fnc_stop`
- `tacbft_spectator_fnc_toggle`

</details>
