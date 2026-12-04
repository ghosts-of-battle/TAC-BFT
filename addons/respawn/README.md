# Respawn

`tacbft_respawn`

Respawn handling, including the force-respawn call a trigger can make:

    [west] call tacbft_respawn_fnc_forceRespawn;

Only the dead are affected, which is why it is safe to fire from a trigger that
may run more than once.

**Off the server it is a request (review S7).** The filter runs on the
calling machine and only the players it picked go to the server by
`remoteExec` (`tacbft_respawn_fnc_forceRespawnRequest`); the server takes it
only from an admin by its own records or a player holding a curator module,
respawns only those of them who are dead players, and never runs code a
client sent. The Zeus "Respawn sides" / "Respawn player" modules go the same
way. The server tells each dead man by `remoteExec`
(`tacbft_respawn_fnc_forceLocal`), which a client takes only from the server.
A trigger that is not server-only still works: the server's own copy fires.

Turning respawn on or off and changing the delay (the two CBA settings) go
from the server to every player by `remoteExec` (`enable`, `disable`,
`adjustTimeLocal`), which a client takes only from the server.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_common`
- `tacbft_notify`

## Ships

12 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_respawn_enabled` | CHECKBOX | Enable respawn |
| `tacbft_respawn_time` | SLIDER | Respawn delay |

## Functions

<details><summary>12</summary>

- `tacbft_respawn_fnc_addZeusModules`
- `tacbft_respawn_fnc_adjustTime`
- `tacbft_respawn_fnc_adjustTimeLocal`
- `tacbft_respawn_fnc_disable`
- `tacbft_respawn_fnc_enable`
- `tacbft_respawn_fnc_forceLocal`
- `tacbft_respawn_fnc_forceRespawn`
- `tacbft_respawn_fnc_forceRespawnRequest`
- `tacbft_respawn_fnc_gearManaged`
- `tacbft_respawn_fnc_onPlayerKilled`
- `tacbft_respawn_fnc_onPlayerRespawn`
- `tacbft_respawn_fnc_toggle`

</details>
