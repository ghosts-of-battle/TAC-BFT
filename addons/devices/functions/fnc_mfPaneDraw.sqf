#include "script_component.hpp"
/*
 * Author: YonV
 * The open pane app's layer on MAP FIRST's map, every map frame (docs/new/
 * PLAN_ATAK_STYLE.md step 15): what its tacbft_tacpad_fnc_registerPaneLayer
 * code answers - the pick ringed in the accent with its label and range and
 * bearing from you, marks, lines and rings on the ground.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_devices_fnc_mfPaneDraw
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

private _app = uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""];
// The ring's size and the range and bearing are the draw addon's.
if (_app isEqualTo "" || {isNil QEFUNC(draw,mapScale)} || {isNil QEFUNC(draw,rbText)}) exitWith {};
private _code = EGVAR(tacpad,paneLayers) getOrDefault [_app, {}];
if (_code isEqualTo {}) exitWith {};
private _items = [_map] call _code;
if (isNil "_items" || {!(_items isEqualType [])}) exitWith {};

private _mpp = [_map] call EFUNC(draw,mapScale);
private _accent = [] call FUNC(mfAccent);
private _me = getPosASL (call CBA_fnc_currentUnit);
private _fnc_at = {
    params ["_at"];
    if (_at isEqualType objNull) exitWith {[[], getPosASL _at] select !isNull _at};
    if (_at isEqualType [] && {count _at >= 2}) exitWith {_at};
    []
};

{
    _x params [["_kind", "", [""]], ["_a", []], ["_b", ""], ["_c", []]];
    private _rgba = [_accent, _c] select (_c isEqualTypeArray [0, 0, 0, 0]);
    switch (_kind) do {
        case "pick": {
            private _at = [_a] call _fnc_at;
            if (_at isEqualTo []) exitWith {};
            private _r = MF_PANE_PICK_PX * _mpp;
            _map drawEllipse [_at, _r, _r, 0, _accent, ""];
            _map drawEllipse [_at, _r * MF_PANE_PICK_INNER, _r * MF_PANE_PICK_INNER, 0, _accent, ""];
            _map drawLine [_me, _at, _accent];
            private _text = [str _b, _b] select (_b isEqualType "");
            _text = format ["%1  %2", _text, [_me, _at] call EFUNC(draw,rbText)];
            _map drawIcon [MF_PANE_BLANK, _accent, _at getPos [(_r + MF_PANE_LABEL_PX * _mpp), 180], 0, 0, 0, _text, 2, MF_PANE_TEXT, MF_PANE_FONT, "center"];
        };
        case "mark": {
            private _at = [_a] call _fnc_at;
            if (_at isEqualTo []) exitWith {};
            _map drawIcon [MF_PANE_DOT, _rgba, _at, MF_PANE_DOT_PX, MF_PANE_DOT_PX, 0, [str _b, _b] select (_b isEqualType ""), 2, MF_PANE_TEXT, MF_PANE_FONT, "right"];
        };
        case "line": {
            private _from = [_a] call _fnc_at;
            private _to = [_b] call _fnc_at;
            if (_from isEqualTo [] || {_to isEqualTo []}) exitWith {};
            _map drawLine [_from, _to, _rgba];
        };
        case "circle": {
            private _at = [_a] call _fnc_at;
            if (_at isEqualTo [] || {!(_b isEqualType 0)}) exitWith {};
            _map drawEllipse [_at, _b, _b, 0, _rgba, ""];
        };
    };
} forEach _items;
