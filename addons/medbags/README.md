# MedBags

`tacbft_medbags`

Medical bags and the items in them. Anyone may open the Boo Boo Bag, a Combat
Lifesaver (ACE medic class 1) the Medic Bag, and only a Medic (class 2) the
Trauma, Fluid and Drug kits. What each holds is a CBA setting below - ACE kit
by default, ACM's kit when ACM is loaded (`tacbft_acm` re-defaults them).

A bag is checked and taken only when its unpack bar completes, so one bag
issues once. Taking bags off a casualty gives you only what came off him: two
medics taking at once do not both get them (review L3).

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `A3_Props_F_Orange` _(external)_
- `tacbft_common`

## Ships

8 unit classes, 8 weapon/item classes, 16 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_medbags_contentsFirstAid` | EDITBOX | Boo Boo Bag contents |
| `tacbft_medbags_contentsMedicKit` | EDITBOX | Medic Bag contents |
| `tacbft_medbags_contentsTrauma` | EDITBOX | Trauma Kit contents |
| `tacbft_medbags_contentsFluid` | EDITBOX | Fluid Kit contents |
| `tacbft_medbags_contentsDrugKit` | EDITBOX | Drug Kit contents |
| `tacbft_medbags_contentsMopp` | EDITBOX | MOPP Bag contents |
| `tacbft_medbags_fillOrder` | LIST | Fill order |
| `tacbft_medbags_fillOverflow` | CHECKBOX | Overflow to the ground |

## Functions

<details><summary>16</summary>

- `tacbft_medbags_fnc_canTake`
- `tacbft_medbags_fnc_canUnpackDrugKit`
- `tacbft_medbags_fnc_canUnpackFirstAid`
- `tacbft_medbags_fnc_canUnpackFluid`
- `tacbft_medbags_fnc_canUnpackMedicKit`
- `tacbft_medbags_fnc_canUnpackMopp`
- `tacbft_medbags_fnc_canUnpackTrauma`
- `tacbft_medbags_fnc_doTake`
- `tacbft_medbags_fnc_doUnpackDrugKit`
- `tacbft_medbags_fnc_doUnpackFirstAid`
- `tacbft_medbags_fnc_doUnpackFluid`
- `tacbft_medbags_fnc_doUnpackMedicKit`
- `tacbft_medbags_fnc_doUnpackMopp`
- `tacbft_medbags_fnc_doUnpackTrauma`
- `tacbft_medbags_fnc_issueContents`
- `tacbft_medbags_fnc_stripBag`

</details>
