# Tasks

`tacbft_tasks`

Task helpers shared by the mission systems.

**Condition events (review R1).** A task's `conditionEvents*` names are no
longer CBA events: a CBA event carries no sender, so any client could raise one
and complete or show any task. Raise them with `tacbft_tasks_fnc_raise` on the
server. A client's call goes to the server by `remoteExec`, and only an admin
passes. A mission that raises a condition from a player's machine sends the
request to its own server function, which checks the player, then calls
`raise`. `onShowEvents` / `on<Type>Events` still go out as local CBA events
on the server, for mission scripts that listen there.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_common`

## Ships

13 functions.

## Functions

<details><summary>13</summary>

- `tacbft_tasks_fnc_cancelUnfinishedTasks`
- `tacbft_tasks_fnc_createTask`
- `tacbft_tasks_fnc_finishTask`
- `tacbft_tasks_fnc_handleFinish`
- `tacbft_tasks_fnc_handleOnFinished`
- `tacbft_tasks_fnc_handleOnShow`
- `tacbft_tasks_fnc_handleShow`
- `tacbft_tasks_fnc_onEvent`
- `tacbft_tasks_fnc_raise`
- `tacbft_tasks_fnc_readDestination`
- `tacbft_tasks_fnc_readOwners`
- `tacbft_tasks_fnc_readTitleAndDescription`
- `tacbft_tasks_fnc_showTask`

</details>
