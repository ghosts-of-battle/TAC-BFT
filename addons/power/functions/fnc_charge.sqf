#include "script_component.hpp"
/*
 * Author: YonV
 * Connect charging pack: the key and the ACE action. Charges every device
 * carried over Charge time, then FUNC(chargeEnd) fills them and takes one
 * charge. Stopping early uses none.
 *
 * With ACE: ACE's progress bar, which stops as ACE's bars do (not checked in
 * game which inputs stop it). Without ACE: a timer (FUNC(chargeTick)) that
 * stops on the key again, on death, with no pack left or on a move of more
 * than CHARGE_MOVE_M.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * A charge started <BOOL>
 *
 * Example:
 * [] call tacbft_power_fnc_charge
 *
 * Public: No
 */

// The key again stops a timed charge.
if (GVAR(charging) && GVAR(chargePfh) >= 0) exitWith {
    [false] call FUNC(chargeEnd);
    false
};

private _block = [] call FUNC(chargeBlock);
if (_block isNotEqualTo "") exitWith {
    [NOTE_TITLE, _block] call EFUNC(notify,notify);
    false
};

GVAR(charging) = true;

if (!isNil QACEFUNC(common,progressBar)) exitWith {
    [
        GVAR(chargeTime), [],
        {[true] call FUNC(chargeEnd)},
        {[false] call FUNC(chargeEnd)},
        BAR_TEXT,
        {[] call FUNC(chargeHold)},
        CHARGE_ACE_EXCEPTIONS
    ] call ACEFUNC(common,progressBar);
    true
};

GVAR(chargeStart) = [CBA_missionTime, getPosASL player];
GVAR(chargePfh) = [{[] call FUNC(chargeTick)}, CHARGE_TICK, []] call CBA_fnc_addPerFrameHandler;
[NOTE_TITLE, format [NOTE_START, round GVAR(chargeTime)]] call EFUNC(notify,notify);
true
