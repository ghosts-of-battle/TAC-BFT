#include "script_component.hpp"
/*
 * Author: YonV
 * Fills the left pane's list for its tab: players by group, vehicles, AI
 * groups, or the map's markers, each row cut by the filter. A row picks what it
 * names (a marker row moves the map to it).
 *
 * Arguments:
 * 0: The list body <CONTROL>
 * 1: Row height <NUMBER>
 *
 * Return Value:
 * The count line under the list <STRING>
 *
 * Example:
 * [_list, _rowH] call tacbft_app_adminpanel_fnc_list
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rowH", 0, [0]]];

if (isNull _body) exitWith {""};
{ctrlDelete _x} forEach ((allControls (ctrlParent _body)) select {(ctrlParentControlsGroup _x) isEqualTo _body});

(ctrlPosition _body) params ["", "", "_bw"];
private _w = _bw - ([] call EFUNC(tacpad,scrollW));
private _pad = PAD * HOST_W;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _ground = ["ground"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _filter = toLower trim GVAR(filter);
private _fnc_keep = {
    params ["_words"];
    _filter isEqualTo "" || {((_words apply {toLower _x}) findIf {(_x find _filter) >= 0}) >= 0}
};

private _top = 0;
// One row: [label, right word, its colour, on, code, data].
private _fnc_row = {
    params ["_label", "_right", "_rgba", "_on", "_code", "_data"];
    private _rect = [0, _top, _w, _rowH];
    if (_on) then {[_body, _rect, _ink] call EFUNC(tacpad,drawFill)};
    [_body, [_pad, _top, _w * 0.7, _rowH], _label, [_ink, _ground] select _on, TEXT_BODY, _on] call EFUNC(tacpad,drawText);
    if (_rgba isEqualTo []) then {_rgba = [_dim, _ground] select _on};
    [_body, [_w * 0.6, _top, _w * 0.4 - _pad, _rowH], _right, _rgba, TEXT_BODY, false, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [0, _top + _rowH - pixelH, _w, pixelH], _line] call EFUNC(tacpad,drawFill);
    private _hit = [_body, _rect, {
        params ["_ctrl"];
        (_ctrl getVariable [QGVAR(data), []]) call (_ctrl getVariable [QGVAR(run), {}]);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(run), _code];
    _hit setVariable [QGVAR(data), _data];
    _top = _top + _rowH;
};
private _fnc_heading = {
    params ["_text"];
    [_body, [_pad, _top, _w - _pad, _rowH], _text, _dim, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
    _top = _top + _rowH;
};
private _fnc_pick = {[_this # 0] call FUNC(pick)};

private _tab = uiNamespace getVariable [QGVAR(leftTab), "players"];
private _count = 0;
private _foot = "";
switch (_tab) do {
    case "vehicles": {
        private _all = vehicles select {
            alive _x && {_x isKindOf "LandVehicle" || {_x isKindOf "Air"} || {_x isKindOf "Ship"}}
        };
        {
            private _name = toUpper getText (configOf _x >> "displayName");
            if !([[_name]] call _fnc_keep) then {continue};
            private _crew = count crew _x;
            [_name, ["EMPTY", format ["%1 IN", _crew]] select (_crew > 0), [], _x isEqualTo GVAR(target), _fnc_pick, [_x]] call _fnc_row;
            _count = _count + 1;
        } forEach _all;
        _foot = format ["%1 VEHICLES", _count];
    };
    case "ai": {
        private _groups = allGroups select {
            !isPlayer leader _x && {side _x isNotEqualTo sideLogic} && {(units _x findIf {alive _x}) >= 0}
        };
        {
            private _name = toUpper groupId _x;
            if !([[_name, str side _x]] call _fnc_keep) then {continue};
            private _alive = {alive _x} count units _x;
            [_name, format ["%1 · %2", _alive, toUpper ([side _x] call EFUNC(common,sideToText))], [], (leader _x) isEqualTo GVAR(target), _fnc_pick, [leader _x]] call _fnc_row;
            _count = _count + 1;
        } forEach _groups;
        _foot = format ["%1 AI GROUPS", _count];
    };
    case "markers": {
        {
            private _name = [markerText _x, _x] select (markerText _x isEqualTo "");
            if !([[_name]] call _fnc_keep) then {continue};
            [toUpper _name, mapGridPosition markerPos _x, [], false, {[markerPos (_this # 0)] call FUNC(centre)}, [_x]] call _fnc_row;
            _count = _count + 1;
        } forEach allMapMarkers;
        _foot = format ["%1 MARKERS", _count];
    };
    default {
        private _players = (allPlayers - entities "HeadlessClient_F");
        private _byGroup = createHashMap;
        {
            if !([[name _x, groupId group _x]] call _fnc_keep) then {continue};
            (_byGroup getOrDefaultCall [groupId group _x, {[]}, true]) pushBack _x;
        } forEach _players;
        private _names = keys _byGroup;
        _names sort true;
        {
            [toUpper _x] call _fnc_heading;
            {
                private _unit = _x;
                private _word = ((RANKS select {(_x # 0) isEqualTo rank _unit}) param [0, ["", ""]]) # 1;
                private _rgba = [];
                if (lifeState _unit isEqualTo "INCAPACITATED") then {_word = "WIA"; _rgba = RGBA_BAD};
                if (!alive _unit) then {_word = "DEAD"; _rgba = RGBA_BAD};
                [toUpper name _unit, _word, _rgba, _unit isEqualTo GVAR(target), _fnc_pick, [_unit]] call _fnc_row;
                _count = _count + 1;
            } forEach (_byGroup get _x);
        } forEach _names;
        _foot = format ["%1 PLAYERS · %2 GROUPS", _count, count _names];
    };
};

_foot
