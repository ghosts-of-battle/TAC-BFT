#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the nav route on a map, in the player's two colours: the active leg, from
 * you to the next point (tacbft_draw_navActive), and the legs after it
 * (tacbft_draw_navRest), each point numbered when there are more than one, and on
 * your mark an arrow along the bearing to the first with its range and bearing. A
 * unit's point follows him each frame. A moving unit first: a line to where you
 * meet him and the INTERCEPT readout (FUNC(interceptText)).
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_draw_fnc_navDraw
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

private _points = (GVAR(navRoute) apply {[_x] call FUNC(rbPos)}) - [[]];
if (_points isEqualTo []) exitWith {};
private _me = getPosASL (call CBA_fnc_currentUnit);
_me = [_me # 0, _me # 1];
private _mpp = [_map] call FUNC(mapScale);

private _active = [GVAR(navActive)] call EFUNC(tacpad,rgbOf);
private _rest = [GVAR(navRest)] call EFUNC(tacpad,rgbOf);

// The legs after the next point first, so the active one lies over them.
if (count _points > 1) then {[_map, _points, _rest, NAV_WIDTH_PX, false, false, _mpp] call FUNC(drawPath)};
[_map, [_me, _points # 0], _active, NAV_WIDTH_PX, false, false, _mpp] call FUNC(drawPath);

private _numbered = count _points > 1;
{
    _map drawIcon [DOT_ICON, [_rest, _active] select (_forEachIndex isEqualTo 0), _x, NAV_POINT_PX, NAV_POINT_PX, 0, ["", str (_forEachIndex + 1)] select _numbered, 2, RB_TEXT_SIZE, RB_FONT, "right"];
} forEach _points;

private _to = _points # 0;
_map drawArrow [_me, _me getPos [NAV_ARROW_PX * _mpp, _me getDir _to], _active];
// The ETA at your own speed after the range and bearing (FUNC(navEta)).
private _eta = [GVAR(navRoute) select 0] call FUNC(navEta);
private _label = [format [NAV_LABEL_ETA, [_me, _to] call FUNC(rbText), _eta], format [NAV_LABEL, [_me, _to] call FUNC(rbText)]] select (_eta isEqualTo "");
_map drawIcon [BLANK_ICON, _active, _me getPos [NAV_LABEL_PX * _mpp, NAV_LABEL_DIR], 0, 0, 0, _label, 2, RB_TEXT_SIZE, RB_FONT, "center"];

// A moving unit: the line to where you meet it, and the readout under NAV's.
([GVAR(navRoute) select 0] call FUNC(interceptText)) params ["_intercept", "_meet"];
if (_intercept isNotEqualTo "") then {
    if (_meet isNotEqualTo []) then {
        _map drawLine [_me, _meet, _active];
        _map drawIcon [DOT_ICON, _active, _meet, NAV_POINT_PX, NAV_POINT_PX, 0];
    };
    _map drawIcon [BLANK_ICON, _active, _me getPos [2 * NAV_LABEL_PX * _mpp, NAV_LABEL_DIR], 0, 0, 0, _intercept, 2, RB_TEXT_SIZE, RB_FONT, "center"];
};
