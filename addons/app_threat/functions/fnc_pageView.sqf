#include "script_component.hpp"
/*
 * Author: YonV
 * THREAT's page on the phone, the side devices and the flying panels
 * (tacbft_devices_fnc_overlayPage): the launches, then what is nearest, each with its
 * bearing and distance.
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
 * [_tile, 12, 0, _ink, _dim] call tacbft_app_threat_fnc_pageView
 *
 * Public: No
 */

params ["", ["_room", 1, [0]], "", ["_ink", [], [[]]], ["_dim", [], [[]]]];

private _vehicle = [] call EFUNC(flight,aircraft);
if (isNull _vehicle) exitWith {[]};

private _out = ([_vehicle] call FUNC(contacts)) apply {
    private _launch = (_x # ROW_KIND) isEqualTo KIND_LAUNCH;
    private _far = if (_launch) then {_x # ROW_WHEN} else {[SAY_DIST, _x # ROW_DISTANCE] call EFUNC(flight,say)};
    [
        [_x # ROW_LABEL, KIND_LAUNCH] select _launch,
        format ["%1  %2", [_x # ROW_BEARING] call FUNC(bearing), _far],
        [[], FLIGHT_RED] select (_launch || {(_x # ROW_DISTANCE) < (_x # ROW_RING)})
    ]
};
if (_out isEqualTo []) then {_out = [["", "NOTHING REPORTED"]]};

["THREAT", ([] call FUNC(range)) # 1, _out, _room, _ink, _dim] call EFUNC(flight,viewLines)
