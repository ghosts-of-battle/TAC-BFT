# Pointing

`tacbft_pointing`

Pointing gestures.

In a vehicle, the point key sends the point by `remoteExecCall` to the
server's `srvPoint`, which takes the pointer from the sender, checks he is in
a vehicle (not a static weapon) and the point is in reach, and sends it to the
crew's `pointed`, which takes it only from the server and hands it to DUI's
radar. It was the `tacbft_pointing_pointed` CBA event, which any client could
raise to show any man pointing (review R1).

<!-- generated below this line by tools/gen_addon_readmes.py - do not edit -->

## Requires

- `tacbft_common`

## Ships

3 functions.

## CBA settings

| Setting | Type | Name |
|---|---|---|
| `tacbft_pointing_vehicleEnabled` | CHECKBOX | Enable pointing in vehicles |

## Functions

<details><summary>3</summary>

- `tacbft_pointing_fnc_keyPressVehicle`
- `tacbft_pointing_fnc_pointed`
- `tacbft_pointing_fnc_srvPoint`

</details>
