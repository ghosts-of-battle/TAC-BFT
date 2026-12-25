#include "script_component.hpp"
/*
 * Author: YonV
 * How far a man's radio sends, by TFAR's own numbers: tf_range of the best
 * radio he carries - short range, his backpack's, his vehicle seat's - times
 * his tf_sendingDistanceMultiplicator, as TFAR sends it to its voice code
 * (core fnc_doSRTransmit, fnc_doLRTransmit). Whether a radio is on is not read.
 *
 * Arguments:
 * 0: The man <OBJECT>
 *
 * Return Value:
 * Metres, 0 with no radio <NUMBER>
 *
 * Example:
 * [player] call tacbft_radio_tfar_fnc_reachRange
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {0};

private _best = 0;
{
    _best = _best max ([_x, "tf_range", 0] call TFAR_fnc_getWeaponConfigProperty);
} forEach (_unit call TFAR_fnc_radiosList);

// Not TFAR_fnc_lrRadiosList: for another man it adds this player's active one.
private _pack = _unit call TFAR_fnc_backpackLr;
if (!isNil "_pack") then {
    _best = _best max ([_pack select 0, "tf_range", 0] call TFAR_fnc_getLrRadioProperty);
};
private _seat = _unit call TFAR_fnc_vehicleLr;
if (!isNil "_seat") then {
    _best = _best max ([_seat select 0, "tf_range", 0] call TFAR_fnc_getLrRadioProperty);
};

_best * (_unit getVariable [SEND_MULT_VAR, 1])
