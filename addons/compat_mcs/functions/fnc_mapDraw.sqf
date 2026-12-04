#include "script_component.hpp"
/*
 * Author: YonV
 * The MCS layer on our maps (Draw handler, FUNC(mapHook)), from the side's
 * air picture (FUNC(picture)), in the tacpad theme:
 *
 *   command posts  an HQ symbol and "CP"
 *   masts          the jamming range as a ring (filled faintly while on the
 *                  air), the mast icon and its name - on the air in the
 *                  theme's green, stowed or without power muted
 *   tracks         every drone the side's masts see at its position: friend
 *                  green, hostile in the accent, unknown yellow, with MCS's
 *                  track number; a jammed one ringed in the accent and
 *                  JAMMED (blinking), a killed one KILLED
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_compat_mcs_fnc_mapDraw}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if (isNull _map) exitWith {};

([] call FUNC(picture)) params ["_posts", "_masts", "_tracks"];
if (_posts isEqualTo [] && {_masts isEqualTo []}) exitWith {};

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);
private _yellow = ["swatchYellow"] call EFUNC(tacpad,theme);
private _alpha = {params ["_rgba", "_a"]; [_rgba select 0, _rgba select 1, _rgba select 2, _a]};

private _hq = getText (configFile >> "CfgMarkers" >> "b_hq" >> "icon");
private _uav = getText (configFile >> "CfgMarkers" >> "b_uav" >> "icon");

{
    _map drawIcon [_hq, _ink, getPosASL _x, MAP_ICON_PX, MAP_ICON_PX, 0, " CP", 2, MAP_TEXT_SIZE, MAP_FONT, "right"];
} forEach _posts;

{
    _x params ["_m", "_on", "_range", "_name"];
    private _pos = getPosASL _m;
    private _rgba = [_muted, _green] select _on;
    if (_on) then {
        _map drawEllipse [_pos, _range, _range, 0, [_rgba, MAP_FILL_ALPHA] call _alpha, MAP_FILL_TEXTURE];
    };
    _map drawEllipse [_pos, _range, _range, 0, [_rgba, MAP_RING_ALPHA] call _alpha, ""];
    _map drawIcon [ICON_MAST, _rgba, _pos, MAP_ICON_PX, MAP_ICON_PX, 0, " " + _name, 2, MAP_TEXT_SIZE, MAP_FONT, "right"];
} forEach _masts;

private _blink = (time % MAP_BLINK_S) < MAP_BLINK_ON;
{
    _x params ["_d", "_iff", "_state", "", "", "_number"];
    private _pos = getPosASL _d;
    private _rgba = switch (_iff) do {
        case IFF_FRIEND: {_green};
        case IFF_HOSTILE: {_accent};
        default {_yellow};
    };
    private _label = format [" T-%1", _number];
    if (_state isEqualTo JAM_SOFT) then {
        _map drawEllipse [_pos, MAP_JAM_RING_M, MAP_JAM_RING_M, 0, _accent, ""];
        if (_blink) then {_label = _label + " JAMMED"};
    };
    if (_state isEqualTo JAM_HARD) then {_label = _label + " KILLED"};
    _map drawIcon [_uav, _rgba, _pos, MAP_ICON_PX, MAP_ICON_PX, 0, _label, 2, MAP_TEXT_SIZE, MAP_FONT, "right"];
} forEach _tracks;
