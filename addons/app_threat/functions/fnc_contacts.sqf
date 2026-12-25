#include "script_component.hpp"
/*
 * Author: YonV
 * What can hurt an aircraft, as the side knows it: reported enemy air defense and
 * aircraft on the map, enemy symbols drawn on it, threat rings, and missile launches
 * at this aircraft. The launches first, newest on top, then the nearest. Inside what
 * RANGE looks at, or inside its ring; of the kind SHOW is on.
 *
 * A launch has a bearing and no distance: that is all a warning receiver knows.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 * 1: Every kind, whatever SHOW says <BOOL> (optional, default false)
 *
 * Return Value:
 * Rows, columns as the ROW_* defines; the ring is 0 for none <ARRAY>
 *
 * Example:
 * private _rows = [_vehicle] call tacbft_app_threat_fnc_contacts
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_all", false, [false]]];
if (isNull _vehicle) exitWith {[]};

private _me = getPosASL _vehicle;
private _found = [];
private _symbols = createHashMapFromArray SYMBOLS;
private _fnc_add = {
    params ["_id", "_kind", "_label", "_pos", "_ring"];
    if ((_found findIf {(_x # ROW_KIND) isEqualTo _kind && {(_x # ROW_POS) distance2D _pos < SAME_M}}) >= 0) exitWith {};
    _found pushBack [_id, _kind, [_label, _kind] select (_label isEqualTo ""), _pos, _me getDir _pos, _me distance2D _pos, _ring, ""];
};

// Threat rings first: one with its own size stands over the symbol inside it.
private _side = side group player;
{
    if ((_x get "type") isNotEqualTo MEASURE_RING || {(_x get "side") isNotEqualTo _side}) then {continue};
    private _size = _x get "size";
    if !(_size isEqualType 0) then {_size = _size param [0, GVAR(aaRange)]};
    private _points = _x get "points";
    if (_points isEqualTo []) then {continue};
    [_x get "id", KIND_AA, toUpper (_x get "name"), _points # 0, _size] call _fnc_add;
} forEach ([] call EFUNC(c2,measureList));

{
    _x params ["_record"];
    private _kind = _symbols getOrDefault [_record # REC_TYPE, ""];
    if (_kind isEqualTo "") then {continue};
    [str (_record # 0), _kind, toUpper (_record # REC_CALLSIGN), _record # REC_POS, [0, GVAR(aaRange)] select (_kind isEqualTo KIND_AA)] call _fnc_add;
} forEach (["", ["hostile"]] call EFUNC(bft,getTracks));

{
    if ((_x get "kind") isNotEqualTo DRAW_MARKER) then {continue};
    private _icon = toLowerANSI (_x getOrDefault ["icon", ""]);
    if (_icon find SYMBOL_HOSTILE isNotEqualTo 0) then {continue};
    private _kind = _symbols getOrDefault [_icon select [count SYMBOL_HOSTILE], ""];
    if (_kind isEqualTo "") then {continue};
    [_x get "id", _kind, toUpper (_x getOrDefault ["text", ""]), (_x get "points") # 0, [0, GVAR(aaRange)] select (_kind isEqualTo KIND_AA)] call _fnc_add;
} forEach ([] call EFUNC(draw,items));

private _show = [SHOWS select GVAR(showAt), SHOW_ALL] select _all;
([] call FUNC(range)) params ["_reach"];
_found = _found select {
    (_show isEqualTo SHOW_ALL || {(_x # ROW_KIND) isEqualTo _show})
    && {(_x # ROW_DISTANCE) <= (_reach max (_x # ROW_RING))}
};
private _keyed = [];
{_keyed pushBack [_x # ROW_DISTANCE, _forEachIndex]} forEach _found;
_keyed sort true;

private _now = CBA_missionTime;
private _out = [];
if (_show in [SHOW_ALL, KIND_LAUNCH]) then {
    {
        _x params ["_id", "_bearing", "_what", "_at", "_when", "_clock"];
        if (_now - _when > LAUNCH_KEEP) then {continue};
        _out pushBack [_id, KIND_LAUNCH, _what, _at, _bearing, NO_DISTANCE, 0, [_clock, "HH:MM:SS"] call BIS_fnc_timeToString];
    } forEach GVAR(launches);
    reverse _out;
};
_out append (_keyed apply {_found select (_x # 1)});
_out
