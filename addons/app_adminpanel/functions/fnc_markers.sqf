#include "script_component.hpp"
/*
 * Author: YonV
 * Exports every map marker, TAC-BFT's marks with the game's own (user,
 * 2026-12-24: "a way to export all markers", to both): COPY puts them on the
 * clipboard as createMarker lines, to paste into another mission or a debug
 * console; SAVE keeps them in the admin's profile, one set per map; LOAD puts
 * that set back, leaving a marker whose name is already on the map alone.
 * Admins only (the admin panel's MISSION page).
 *
 * Arguments:
 * 0: "copy", "save" or "load" <STRING>
 *
 * Return Value:
 * Markers handled <NUMBER>
 *
 * Example:
 * ["copy"] call tacbft_app_adminpanel_fnc_markers
 *
 * Public: No
 */

params [["_action", "", [""]]];

private _key = format [MARKS_PROFILE, worldName];

if (_action isEqualTo "load") exitWith {
    private _saved = profileNamespace getVariable [_key, []];
    private _made = 0;
    {
        _x params ["_name", "_pos", "_shape", "_type", "_colour", "_text", "_size", "_dir", "_alpha", "_brush", "_line"];
        if (_name in allMapMarkers) then {continue};
        // Made locally, then one global change sends the whole marker to all.
        private _m = createMarkerLocal [_name, _pos];
        if (_m isEqualTo "") then {continue};
        _m setMarkerShapeLocal _shape;
        if (_shape isEqualTo "ICON") then {_m setMarkerTypeLocal _type};
        _m setMarkerColorLocal _colour;
        _m setMarkerTextLocal _text;
        _m setMarkerSizeLocal _size;
        _m setMarkerDirLocal _dir;
        _m setMarkerBrushLocal _brush;
        if (count _line >= MARKS_LINE_MIN) then {_m setMarkerPolylineLocal _line};
        _m setMarkerAlpha _alpha;
        _made = _made + 1;
    } forEach _saved;
    [NOTE_TITLE, format [MARKS_LOADED, _made, count _saved], RGBA_GOOD] call EFUNC(notify,notify);
    _made
};

private _all = allMapMarkers apply {
    [_x, markerPos _x, markerShape _x, markerType _x, markerColor _x, markerText _x, markerSize _x, markerDir _x, markerAlpha _x, markerBrush _x, markerPolyline _x]
};

if (_action isEqualTo "save") exitWith {
    profileNamespace setVariable [_key, _all];
    saveProfileNamespace;
    [NOTE_TITLE, format [MARKS_SAVED, count _all, worldName], RGBA_GOOD] call EFUNC(notify,notify);
    count _all
};

if (_action isEqualTo "copy") exitWith {
    private _lines = _all apply {
        _x params ["_name", "_pos", "_shape", "_type", "_colour", "_text", "_size", "_dir", "_alpha", "_brush", "_line"];
        private _set = [
            format ["_m setMarkerShape %1;", str _shape],
            format ["_m setMarkerColor %1;", str _colour],
            format ["_m setMarkerText %1;", str _text],
            format ["_m setMarkerSize %1;", _size],
            format ["_m setMarkerDir %1;", _dir],
            format ["_m setMarkerAlpha %1;", _alpha],
            format ["_m setMarkerBrush %1;", str _brush]
        ];
        if (_shape isEqualTo "ICON") then {_set pushBack format ["_m setMarkerType %1;", str _type]};
        if (count _line >= MARKS_LINE_MIN) then {_set pushBack format ["_m setMarkerPolyline %1;", _line]};
        format ["_m = createMarker [%1, %2]; if (_m != """") then {%3};", str _name, _pos, _set joinString " "]
    };
    copyToClipboard (([format [MARKS_HEADER, worldName, count _all], "private _m = """";"] + _lines) joinString endl);
    [NOTE_TITLE, format [MARKS_COPIED, count _all], RGBA_GOOD] call EFUNC(notify,notify);
    count _all
};

0
