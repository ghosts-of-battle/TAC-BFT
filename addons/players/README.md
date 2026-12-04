# Players

`tacbft_players`

The two-argument INFO/WARNING/ERROR/LOG the Roomba scripts were written against, plus the notification colours and the logistics shorthand. Included AFTER tacbft's macros so the #undef in there lands on the right definitions.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_diag`
- `cba_xeh` _(external)_

Carries `skipWhenMissingDependencies` - the PBO is skipped rather than breaking the load order when something above is absent.

## Ships

12 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_players_enableClanTag` | CHECKBOX | Use squad tags in names |

## Functions

<details><summary>12</summary>

- `tacbft_players_fnc_exportRanks`
- `tacbft_players_fnc_getClanTag`
- `tacbft_players_fnc_getRank`
- `tacbft_players_fnc_hasClanTag`
- `tacbft_players_fnc_isCurator`
- `tacbft_players_fnc_platoonNet`
- `tacbft_players_fnc_platoonOf`
- `tacbft_players_fnc_setRank`
- `tacbft_players_fnc_setRankOverride`
- `tacbft_players_fnc_unit_getName`
- `tacbft_players_fnc_unit_getSquadName`
- `tacbft_players_fnc_unit_getVariables`

</details>
