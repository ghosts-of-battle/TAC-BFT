#include "script_component.hpp"
/*
 * Author: YonV
 * The picked aircraft on the map beside the board, with a line to its task.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as tacbft_tacpad_fnc_registerPaneLayer has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_app_airboard_fnc_paneLayer
 *
 * Public: No
 */

private _vehicle = GVAR(picked);
if (isNull _vehicle || {!alive _vehicle}) exitWith {[]};

private _out = [["pick", _vehicle, ([_vehicle] call EFUNC(flight,name)) # 0]];
(_vehicle getVariable [QEGVAR(flight,task), []]) params [["_subject", ""], ["_point", []]];
if (count _point >= 2) then {
    private _ink = ["ink"] call EFUNC(tacpad,theme);
    _out pushBack ["line", _vehicle, _point, _ink];
    _out pushBack ["mark", _point, _subject, _ink];
};
_out
