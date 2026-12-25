#include "script_component.hpp"
/*
 * Author: YonV
 * What stops a charge now, as the notice that says so; "" when it can run.
 * The ACE action shows only on "".
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Reason, or "" <STRING>
 *
 * Example:
 * ([] call tacbft_power_fnc_chargeBlock) isEqualTo ""
 *
 * Public: No
 */

if (GVAR(batteryTime) <= 0) exitWith {NOTE_OFF};
if (GVAR(charging)) exitWith {NOTE_BUSY};
if (isNull player || {!alive player}) exitWith {NOTE_NO_DEVICE};
private _carried = [] call FUNC(carried);
if (_carried isEqualTo []) exitWith {NOTE_NO_DEVICE};
if ((_carried findIf {([_x] call FUNC(level)) < LEVEL_FULL}) < 0) exitWith {NOTE_FULL};
if (([] call FUNC(packCharges)) <= 0) exitWith {NOTE_NO_PACK};
""
