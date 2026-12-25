#include "script_component.hpp"
/*
 * Author: YonV
 * TIME / WEATHER: the time and date now and the four times of day, the
 * weather now and its four presets. The server sets them for everyone.
 *
 * Arguments:
 * 0: The page's body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH] call tacbft_app_adminpanel_fnc_pageWorld
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]]];

date params ["_year", "_month", "_day", "_hour", "_minute"];
private _top = [_body, 0, _w, _rowH, "TIME", format ["%1:%2 · %3/%4/%5", [_hour, 2] call CBA_fnc_formatNumber, [_minute, 2] call CBA_fnc_formatNumber, _day, _month, _year]] call FUNC(row);
_top = _top + PAD * HOST_H;
_top = [_body, _top, _w, _rowH, TIME_PRESETS apply {
    [_x # 1, {params ["_id"]; ["time", objNull, [_id]] call FUNC(act)}, [_x # 0]]
}] call FUNC(buttons);

private _pct = {str round ((_this # 0) * 100)};
_top = [_body, _top, _w, _rowH, "WEATHER", format ["CLOUD %1%4 · RAIN %2%4 · FOG %3%4", [overcast] call _pct, [rain] call _pct, [fog] call _pct, "%"]] call FUNC(row);
_top = _top + PAD * HOST_H;
[_body, _top, _w, _rowH, WEATHER_PRESETS apply {
    [_x # 1, {params ["_id"]; ["weather", objNull, [_id]] call FUNC(act)}, [_x # 0]]
}] call FUNC(buttons);
