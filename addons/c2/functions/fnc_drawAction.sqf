#include "script_component.hpp"
/*
 * Author: YonV
 * One press on a C2 DRAW cell (tacpad_apps' c2Cells: under the map tools, and
 * in the tablet's BFT-only drop-down). The measure is drawn straight on the
 * map, with no trip through the C2 app:
 *
 *   phase_line / boundary / axis / area / point
 *            start a measure of that type: the map tools' ROUTE takes the
 *            presses on the map as its points. The same cell again cancels.
 *   undo     the last point is taken back
 *   done     the measure is saved (server, FUNC(srvMeasureSave)) under the
 *            next free number of its type, and the drawing ends
 *   delete   the last measure this man made is removed (server,
 *            FUNC(srvMeasureDelete))
 *
 * AREA is saved as an OBJECTIVE and POINT as a CHECKPOINT; AXIS as an arrow
 * where its type allows one. The other types are made in the C2 app. Team
 * leads and ATLs only (FUNC(canEdit)). GVAR(drawing) is the cell being
 * drawn, "" for none.
 *
 * Arguments:
 * 0: The cell's id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["phase_line"] call tacbft_c2_fnc_drawAction
 *
 * Public: No
 */

// The cells that start a measure, and the type id each one saves.
#define DRAW_TYPES createHashMapFromArray [["phase_line", "phase_line"], ["boundary", "boundary"], ["axis", "axis"], ["area", "objective"], ["point", "checkpoint"]]
#define ROUTE_TOOL "route"

params [["_action", "", [""]]];

if (!hasInterface || {!([player] call FUNC(canEdit))} || {isNil QEFUNC(maptools,start)}) exitWith {};

private _fnc_note = {
    params ["_text"];
    [NOTE_TITLE, _text, NOTE_WARN] call EFUNC(notify,notify);
};
private _fnc_end = {
    if ((missionNamespace getVariable [QEGVAR(maptools,tool), ""]) isEqualTo ROUTE_TOOL) then {[] call OPTFUNC(maptools,stop)};
    missionNamespace setVariable [QEGVAR(maptools,route), []];
    GVAR(drawing) = "";
};
// A drawing whose ROUTE was ended by another map tool is no drawing.
if ((missionNamespace getVariable [QEGVAR(maptools,tool), ""]) isNotEqualTo ROUTE_TOOL) then {GVAR(drawing) = ""};
private _route = missionNamespace getVariable [QEGVAR(maptools,route), []];

switch (true) do {
    // --- a type: start it, or cancel it when it is the one being drawn -------
    case (_action in DRAW_TYPES): {
        if (_action isEqualTo GVAR(drawing)) exitWith {[] call _fnc_end};
        // ROUTE started afresh: starting it empties the last route.
        if ((missionNamespace getVariable [QEGVAR(maptools,tool), ""]) isEqualTo ROUTE_TOOL) then {
            missionNamespace setVariable [QEGVAR(maptools,route), []];
        } else {
            [ROUTE_TOOL] call OPTFUNC(maptools,start);
        };
        GVAR(drawing) = _action;
    };
    case (_action isEqualTo "undo"): {
        if (GVAR(drawing) isNotEqualTo "" && {_route isNotEqualTo []}) then {_route deleteAt (count _route - 1)};
    };
    case (_action isEqualTo "done"): {
        if (GVAR(drawing) isEqualTo "") exitWith {["Pick what to draw first."] call _fnc_note};
        private _type = DRAW_TYPES get GVAR(drawing);
        private _shapes = ([_type] call EFUNC(bft,measureType)) getOrDefault ["shapes", []];
        private _fits = ROUTE_SHAPES select {(_x # 0) in _shapes};
        if (_fits isEqualTo []) exitWith {["That type is drawn in the C2 app."] call _fnc_note};
        (_fits # 0) params ["_shape", "_need"];
        if (count _route < _need) exitWith {[format ["Press %1 point%2 on the map first.", _need, ["s", ""] select (_need isEqualTo 1)]] call _fnc_note};
        private _points = if (_shape isEqualTo SHAPE_POINT) then {[_route select -1]} else {+_route};
        // The next free number of its type on this side.
        private _side = side group player;
        private _last = 0;
        {
            if ((_x get "type") isEqualTo _type && {(_x get "side") isEqualTo _side}) then {_last = _last max parseNumber (_x get "name")};
        } forEach ([] call FUNC(measureList));
        [player, [
            ["type", _type],
            ["name", str (_last + 1)],
            ["shape", _shape],
            ["points", _points apply {[_x # 0, _x # 1]}]
        ]] remoteExecCall [QFUNC(srvMeasureSave), SERVER_OWNER];
        [] call _fnc_end;
    };
    case (_action isEqualTo "delete"): {
        private _uid = getPlayerUID player;
        private _mine = ([] call FUNC(measureList)) select {((_x get "by") param [0, ""]) isEqualTo _uid};
        if (_mine isEqualTo []) exitWith {["You have made no measure to delete."] call _fnc_note};
        [player, (_mine select -1) get "id"] remoteExecCall [QFUNC(srvMeasureDelete), SERVER_OWNER];
    };
    default {};
};
