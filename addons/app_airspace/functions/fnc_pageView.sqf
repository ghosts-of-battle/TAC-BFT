#include "script_component.hpp"
/*
 * Author: YonV
 * AIRSPACE's page on the phone, the side devices and the flying panels
 * (tacbft_devices_fnc_overlayPage): a conflict and the way out of it first, then the
 * measures nearest first.
 *
 * Arguments:
 * 0: The tile (unused) <ARRAY>
 * 1: Lines the page has room for <NUMBER>
 * 2: Slot (unused) <NUMBER>
 * 3: Text colour <ARRAY>
 * 4: Dim colour <ARRAY>
 *
 * Return Value:
 * Lines of structured text <ARRAY>
 *
 * Example:
 * [_tile, 12, 0, _ink, _dim] call tacbft_app_airspace_fnc_pageView
 *
 * Public: No
 */

params ["", ["_room", 1, [0]], "", ["_ink", [], [[]]], ["_dim", [], [[]]]];

private _vehicle = [] call EFUNC(flight,aircraft);
if (isNull _vehicle) exitWith {[]};

private _out = [];
{
    private _colour = [[], FLIGHT_RED] select (_x # ROW_CONFLICT);
    private _where = if (_x # ROW_INSIDE) then {"INSIDE"} else {[SAY_DIST, _x # ROW_DISTANCE] call EFUNC(flight,say)};
    _out pushBack [_x # ROW_LABEL, _where, _colour];
    _out pushBack ["", _x # ROW_BAND];
    if (_x # ROW_CONFLICT) then {_out pushBack ["", _x # ROW_ADVICE, _colour]};
} forEach ([_vehicle] call FUNC(rows));
if (_out isEqualTo []) then {_out = [["", AIRSPACE_NONE_DETAIL]]};

["AIRSPACE", [SAY_ALT, (getPosATL _vehicle) # 2] call EFUNC(flight,say), _out, _room, _ink, _dim] call EFUNC(flight,viewLines)
