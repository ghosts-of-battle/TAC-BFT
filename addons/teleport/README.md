# Teleport

`tacbft_teleport`

The menu. IDCs are tacbft's own block rather than the 7000s the mission version used - 7000 is inside the range other people's dialogs sit in.

**Who may add a point (review S7).** `tacbft_teleport_fnc_addPoint` runs on the
server. The server's own calls (Eden init fields, the patrol base) pass; a
request a client sends by `remoteExec` - the Zeus "Add teleport point" module -
is taken only from an admin by the server's records or a player who holds a
curator module.

**The point list is the server's.** It lives in the server's `localNamespace`
and only that copy is read and changed by server code (`addPoint`,
`deletePoint`, `listCheck`). `tacbft_teleport_list` in `missionNamespace` is a
copy for the menus; a client that publishes over it gets the server's list
published back at once.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_notify`
- `cba_settings` _(external)_
- `cba_xeh` _(external)_

Carries `skipWhenMissingDependencies` - the PBO is skipped rather than breaking the load order when something above is absent.

## Ships

13 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_teleport_actionRadius` | SLIDER | Action visibility radius |
| `tacbft_teleport_actionTime` | SLIDER | Teleportation time |

## Functions

<details><summary>13</summary>

- `tacbft_teleport_fnc_addAction`
- `tacbft_teleport_fnc_addPoint`
- `tacbft_teleport_fnc_applyTheme`
- `tacbft_teleport_fnc_deletePoint`
- `tacbft_teleport_fnc_listCheck`
- `tacbft_teleport_fnc_listPublish`
- `tacbft_teleport_fnc_onButtonClick`
- `tacbft_teleport_fnc_onLBSelChanged`
- `tacbft_teleport_fnc_onLoad`
- `tacbft_teleport_fnc_open`
- `tacbft_teleport_fnc_teleport`
- `tacbft_teleport_fnc_zenDialog`
- `tacbft_teleport_fnc_zenModules`

</details>
