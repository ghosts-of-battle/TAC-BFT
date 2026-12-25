#include "script_component.hpp"
/*
 * Author: YonV
 * Takes one charge from the emptiest charging pack carried; a pack at 0
 * charges is gone. The engine has no command to change one magazine's count
 * in place, so every pack is taken out and put back with its count (each may
 * land in another container - not checked in game).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * A charge was taken <BOOL>
 *
 * Example:
 * [] call tacbft_power_fnc_takeCharge
 *
 * Public: No
 */

if (isNull player) exitWith {false};
private _packs = ((magazinesAmmo player) select {(_x # 0) isEqualTo PACK_CLASS && {(_x # 1) > 0}}) apply {_x # 1};
if (_packs isEqualTo []) exitWith {false};

_packs sort true;
private _used = (_packs deleteAt 0) - 1;
if (_used > 0) then {_packs pushBack _used};

player removeMagazines PACK_CLASS;
{
    player addMagazine [PACK_CLASS, _x];
} forEach _packs;
true
