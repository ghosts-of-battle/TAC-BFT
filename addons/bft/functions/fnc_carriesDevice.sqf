#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a man carries a device that reports his position: the phone, a side
 * device, the RDC or the Android, in a slot or in a pocket
 * (docs/DESIGN_BFT_FUNCTIONS.md section 3). An AI soldier counts as carrying
 * one while the aiCarry setting is on.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Carries a device <BOOL>
 *
 * Example:
 * [player] call tacbft_bft_fnc_carriesDevice
 *
 * Public: Yes
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit || {!(_unit isKindOf "CAManBase")}) exitWith {false};
if (GVAR(aiCarry) && {alive _unit} && {!isPlayer _unit}) exitWith {true};

private _carried = (assignedItems _unit) + (items _unit);
(DEVICE_ITEMS findIf {_x in _carried}) >= 0
