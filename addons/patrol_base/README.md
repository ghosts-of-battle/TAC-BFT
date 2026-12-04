# Patrol Base

`tacbft_patrol_base`

A buildable patrol base anyone can deploy - kit items and props,
a Zeus drop, a name popup and a map marker.

**Radio relay** (user, 2026-10-20): a built base carries a radio base station
on its mast (`tacbft_pac_fnc_baseStation`, RF profile `base`), for the
builder's side. It relays the side's nets round the base and links by
satellite, in one hop at any distance, to the staging zone and every other
base while the mast has open sky. Unbuilding the base, or the mast being
destroyed or deleted, takes it down. Setting "Patrol base radio relay"
(default on). See docs/DESIGN_RF.md "Base stations".

**The server checks who asks (review S7).** Requests go to the server by
`remoteExec`, never a CBA event:

- **Build** (`tacbft_patrol_base_fnc_serverBuild`): only the name travels. The
  builder is the sending machine's player; position, direction and side are
  his, read on the server, which re-checks alive, on foot, kits in range and
  the base limit. The on-deploy hook runs a frame later as the server's own
  code.
- **Unbuild** (`tacbft_patrol_base_fnc_serverUnbuild`): taken only from a
  living player within 10 m of the beacon.
- **Zeus kit drop** (`tacbft_patrol_base_fnc_dropKits`): taken only from an
  admin by the server's records or a player holding a curator module; the
  kit count is the server's "Kits required" setting.

A mission that whitelists `CfgRemoteExec` must list these three.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `tacbft_common`
- `tacbft_notify`

Carries `skipWhenMissingDependencies` - the PBO is skipped rather than breaking the load order when something above is absent.

## Ships

2 unit classes, 2 weapon/item classes, 13 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_patrol_base_enabled` | CHECKBOX | Enabled |
| `tacbft_patrol_base_radioRelay` | CHECKBOX | Patrol base radio relay |
| `tacbft_patrol_base_maxCount` | SLIDER | Max patrol bases |
| `tacbft_patrol_base_kitCount` | SLIDER | Kits required |
| `tacbft_patrol_base_kitRange` | SLIDER | Kit gather range (m) |
| `tacbft_patrol_base_beaconClass` | EDITBOX | Base object |
| `tacbft_patrol_base_onDeployCode` | EDITBOX | On-deploy init (SQF) |
| `tacbft_patrol_base_onUndeployCode` | EDITBOX | On-undeploy init (SQF) |

## Functions

<details><summary>13</summary>

- `tacbft_patrol_base_fnc_addUnbuildAction`
- `tacbft_patrol_base_fnc_addZeusModule`
- `tacbft_patrol_base_fnc_canPickupKit`
- `tacbft_patrol_base_fnc_countKits`
- `tacbft_patrol_base_fnc_dropKits`
- `tacbft_patrol_base_fnc_establishPatrolBase`
- `tacbft_patrol_base_fnc_initPlayer`
- `tacbft_patrol_base_fnc_kitPickup`
- `tacbft_patrol_base_fnc_promptName`
- `tacbft_patrol_base_fnc_runHook`
- `tacbft_patrol_base_fnc_serverBuild`
- `tacbft_patrol_base_fnc_serverUnbuild`
- `tacbft_patrol_base_fnc_spawnKits`

</details>
