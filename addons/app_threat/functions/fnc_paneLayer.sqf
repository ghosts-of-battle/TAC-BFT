#include "script_component.hpp"
/*
 * Author: YonV
 * THREAT on the map while it is open: how far RANGE looks round the aircraft, a ring
 * round each threat that has one, a line along each launch's bearing, and the picked
 * row. The symbols themselves are the map's.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as tacbft_tacpad_fnc_registerPaneLayer has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_app_threat_fnc_paneLayer
 *
 * Public: No
 */

private _vehicle = [] call EFUNC(flight,aircraft);
if (isNull _vehicle) exitWith {[]};

([] call FUNC(range)) params ["_reach"];
private _out = [["circle", _vehicle, _reach, ["ink"] call EFUNC(tacpad,theme)]];
{
    private _pos = _x # ROW_POS;
    if ((_x # ROW_KIND) isEqualTo KIND_LAUNCH) then {
        _out pushBack ["line", _pos, _pos getPos [_reach, _x # ROW_BEARING], FLIGHT_RED];
        continue;
    };
    if ((_x # ROW_RING) > 0) then {_out pushBack ["circle", _pos, _x # ROW_RING, FLIGHT_RED]};
    if ((_x # ROW_ID) isEqualTo GVAR(picked)) then {_out pushBack ["pick", _pos, _x # ROW_LABEL]};
} forEach ([_vehicle] call FUNC(contacts));
_out
