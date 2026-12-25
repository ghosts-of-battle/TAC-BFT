#include "script_component.hpp"
/*
 * Author: YonV
 * A charge ends. Done: every carried device below full is filled and one
 * charge is taken from a pack. Stopped: nothing is used.
 *
 * Arguments:
 * 0: Ran to the end <BOOL>
 *
 * Return Value:
 * Devices were charged <BOOL>
 *
 * Example:
 * [true] call tacbft_power_fnc_chargeEnd
 *
 * Public: No
 */

params [["_done", false, [false]]];

if (!GVAR(charging)) exitWith {false};
GVAR(charging) = false;
if (GVAR(chargePfh) >= 0) then {
    [GVAR(chargePfh)] call CBA_fnc_removePerFrameHandler;
    GVAR(chargePfh) = -1;
};

if (!_done) exitWith {
    [NOTE_TITLE, NOTE_STOPPED] call EFUNC(notify,notify);
    false
};

private _low = ([] call FUNC(carried)) select {([_x] call FUNC(level)) < LEVEL_FULL};
if (_low isEqualTo []) exitWith {
    [NOTE_TITLE, NOTE_FULL] call EFUNC(notify,notify);
    false
};
if !([] call FUNC(takeCharge)) exitWith {
    [NOTE_TITLE, NOTE_NO_PACK] call EFUNC(notify,notify);
    false
};

{
    [_x, LEVEL_FULL] call FUNC(setLevel);
} forEach _low;

[NOTE_TITLE, format [NOTE_DONE, (_low apply {[_x] call FUNC(name)}) joinString ", ", [] call FUNC(packCharges)]] call EFUNC(notify,notify);
true
