#include "script_component.hpp"
/*
 * Author: YonV
 * Where the admin panel lives on the host: the tablet's whole map, above the
 * cursor readout (MAP FIRST), or the host's own rectangle on the vanilla map.
 *
 * Arguments:
 * 0: The host display <DISPLAY>
 *
 * Return Value:
 * [x, y, w, h] in screen units <ARRAY>
 *
 * Example:
 * [_display] call tacbft_app_adminpanel_fnc_area
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (!(_display getVariable [QEGVAR(devices,mapFirst), false])) exitWith {+HOST_RECT};

private _rows = _display getVariable [QEGVAR(devices,rows), createHashMap];
(_rows getOrDefault ["map", +HOST_RECT]) params ["_x", "_top", "_w", "_h"];
private _cursorH = (_rows getOrDefault ["cursor", [0, 0, 0, 0]]) # 3;
[_x, _top, _w, _h - _cursorH]
