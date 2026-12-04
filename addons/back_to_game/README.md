# Back To Game

`tacbft_back_to_game`

Reconnect handling: a player who drops and returns is offered
their position, loadout, vehicle and group back rather than starting over.

The joining client asks the server by `remoteExec` (`handleConnected`), which
takes the unit only if it is the sender's own and the Steam id from that unit;
the server offers the teleport by `remoteExec` (`handleTeleport`), taken only
from the server; the confirm button calls `teleportPlayer` on the player's own
machine (review S7). They were CBA events: any client could teleport every
player at once, or spend or take another player's save.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`

## Ships

11 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_back_to_game_enableAddon` | CHECKBOX | Enable Back To Game |
| `tacbft_back_to_game_teleportToLeader` | CHECKBOX | Teleport to leader |
| `tacbft_back_to_game_teleportToVehicle` | CHECKBOX | Teleport to vehicle |
| `tacbft_back_to_game_removeBody` | CHECKBOX | Remove body |

## Functions

<details><summary>11</summary>

- `tacbft_back_to_game_fnc_addHandler`
- `tacbft_back_to_game_fnc_deletePlayerData`
- `tacbft_back_to_game_fnc_dialogConfirm`
- `tacbft_back_to_game_fnc_dialogReject`
- `tacbft_back_to_game_fnc_getPlayerData`
- `tacbft_back_to_game_fnc_handleConnected`
- `tacbft_back_to_game_fnc_handleDisconnected`
- `tacbft_back_to_game_fnc_handleTeleport`
- `tacbft_back_to_game_fnc_hasDisconnected`
- `tacbft_back_to_game_fnc_savePlayerData`
- `tacbft_back_to_game_fnc_teleportPlayer`

</details>
