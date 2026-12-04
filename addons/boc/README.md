# Backpack On Chest

`tacbft_boc`

Backpack on chest, re-prefixed into tacbft.

The old `zade_boc_fnc_*` names still redirect, with a warning, to the
`tacbft_boc_fnc_*` of the same name. `chestpackItems`, `chestpackMagazines`
and `loadChestpack` have no such function and no longer redirect (review L4).

No CBA events any more (review R1). Emptying a pack is done with global
commands by the machine moving it (`clearAllCargo`), not the old
`clearAllCargo` / `clearCargoBackpacks` events any client could raise to
empty any container. The server adds its HandleDisconnect handler once at
postInit, not on a `handleDisconnect` event that added another on every
raise.

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_main`
- `ace_common` _(external)_

## Ships

2 unit classes, 37 functions.

## Eden modules

### Add Chestpack

`tacbft_boc_ModuleAdd`, category bocr

Classname of the disered chestpack

### Backpack on Chest

`tacbft_boc_ModuleOnChest`, category bocr

Classname of the backpack which should be added after putting the backpack on chest.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_boc_disabled` | CHECKBOX | Disable BackpackOnChest |
| `tacbft_boc_walk` | CHECKBOX | Force Walking |

## Functions

<details><summary>37</summary>

- `tacbft_boc_fnc_EHAnimDone`
- `tacbft_boc_fnc_EHGetIn`
- `tacbft_boc_fnc_EHGetOut`
- `tacbft_boc_fnc_EHHandleDisconnect`
- `tacbft_boc_fnc_EHKilled`
- `tacbft_boc_fnc_actionCutLoweringLine`
- `tacbft_boc_fnc_actionLower`
- `tacbft_boc_fnc_actionOnBack`
- `tacbft_boc_fnc_actionOnChest`
- `tacbft_boc_fnc_actionSwap`
- `tacbft_boc_fnc_addChestpack`
- `tacbft_boc_fnc_addItemToChestpack`
- `tacbft_boc_fnc_addMagToChestpack`
- `tacbft_boc_fnc_arsenal_onButtonClick`
- `tacbft_boc_fnc_arsenal_opened`
- `tacbft_boc_fnc_arsenal_postInit`
- `tacbft_boc_fnc_arsenal_updateUI`
- `tacbft_boc_fnc_canAddItemToChestpack`
- `tacbft_boc_fnc_canCutLoweringLine`
- `tacbft_boc_fnc_canLower`
- `tacbft_boc_fnc_canMovePack`
- `tacbft_boc_fnc_chestpack`
- `tacbft_boc_fnc_chestpackContainer`
- `tacbft_boc_fnc_chestpackLoadout`
- `tacbft_boc_fnc_chestpackToHolder`
- `tacbft_boc_fnc_chestpackVariables`
- `tacbft_boc_fnc_clearAllCargo`
- `tacbft_boc_fnc_clearAllItemsFromChestpack`
- `tacbft_boc_fnc_clearCargoBackpacks`
- `tacbft_boc_fnc_itemMass`
- `tacbft_boc_fnc_legacyRedirect`
- `tacbft_boc_fnc_moduleAdd`
- `tacbft_boc_fnc_moduleOnChest`
- `tacbft_boc_fnc_removeChestpack`
- `tacbft_boc_fnc_removeItemFromChestpack`
- `tacbft_boc_fnc_removeMagFromChestpack`
- `tacbft_boc_fnc_setBackpackLoadout`

</details>
