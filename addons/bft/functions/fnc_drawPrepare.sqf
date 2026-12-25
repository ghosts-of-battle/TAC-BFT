#include "script_component.hpp"
/*
 * Author: YonV
 * Builds the list FUNC(drawTracks) draws every frame, once per track tick -
 * only the artificial horizon redraws faster than the tick
 * (docs/DESIGN_BFT_FUNCTIONS.md section 10):
 *
 * - the open device's layers (FUNC(layerShow)): a track shows when its side's
 *   layer is on; aircraft and boats go with their side (user, 2026-12-20).
 *   Friendly aircraft show altitude and heading (KINDS_ALT) and are never
 *   rolled up. GROUPS rolls friendlies up, RANGE leaves far tracks out
 * - colour by kind from the colour settings; stale tracks at the stale fade
 * - label per trackLabels; a stale or reported track shows its age
 * - the no-GPS slash flag
 * - target numbers, fading over their last TN_FADE_S seconds
 * - rows other addons register for a layer (FUNC(registerLayer)); shaped rows
 *   (lines, areas, corridors, measure points, labels) go to GVAR(drawShapes)
 *   with their geometry, outside the draw
 *   budget, for FUNC(shapeDraw)
 * - at most maxTracksDrawn: the farthest tracks outside your squad go first
 * - SETTINGS > BFT's filters (FUNC(filter)): friendly, enemy, range, max age
 *
 * The men FUNC(drawMembers) draws as circles (the member list: your squad, or
 * every tracked group with "All tracked") are not in it - it draws them from
 * the same records - unless the squad is rolled up.
 *
 * Entry: [pos, icon, colour RGBA, label, gpsOk, target number label, its RGBA,
 * track id, kind, object, size factor, dashed, zoom rule, target number text
 * factor, echelon text, shape, ring radius]. Id, kind and object are for the
 * icon menus (FUNC(hitTest)).
 *
 * Arguments:
 * 0: Mission time now <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [CBA_missionTime] call tacbft_bft_fnc_drawPrepare
 *
 * Public: No
 */

params [["_now", 0, [0]]];

private _device = [] call FUNC(viewClass);
private _show = createHashMap;
{_show set [_x, [_device, _x] call FUNC(layerShow)]} forEach LAYERS;
GVAR(drawShow) = _show;

private _colours = createHashMapFromArray [
    [KIND_SQUAD, GVAR(colourFriendly)],
    [KIND_FRIENDLY, GVAR(colourFriendly)],
    [KIND_FRIENDLY_AIR, GVAR(colourFriendly)],
    [KIND_HOSTILE, GVAR(colourHostile)],
    [KIND_NEUTRAL, GVAR(colourNeutral)],
    [KIND_UNKNOWN, GVAR(colourUnknown)],
    [KIND_RUNWAY, GVAR(colourRunway)],
    [KIND_HELIPAD, HELIPAD_RGBA]
];
private _affils = createHashMapFromArray [
    [KIND_SQUAD, AFFIL_FRIENDLY],
    [KIND_FRIENDLY, AFFIL_FRIENDLY],
    [KIND_FRIENDLY_AIR, AFFIL_FRIENDLY],
    [KIND_HOSTILE, AFFIL_HOSTILE],
    [KIND_NEUTRAL, AFFIL_NEUTRAL],
    [KIND_UNKNOWN, AFFIL_UNKNOWN]
];
private _layerOf = createHashMapFromArray [
    [KIND_SQUAD, LAYER_SQUAD],
    [KIND_FRIENDLY, LAYER_FRIENDLY],
    [KIND_FRIENDLY_AIR, LAYER_FRIENDLY],
    [KIND_HOSTILE, LAYER_ENEMY],
    [KIND_NEUTRAL, LAYER_NEUTRAL],
    [KIND_UNKNOWN, LAYER_UNKNOWN],
    [KIND_RUNWAY, LAYER_RUNWAYS],
    [KIND_HELIPAD, LAYER_HELIPADS]
];
private _fade = GVAR(staleFade) / PERCENT;
private _labels = GVAR(trackLabels);

// SETTINGS > BFT's FILTERS (FUNC(filter), DESIGN_BFT_UI.md section 11).
private _friendly = [FILTER_FRIENDLY] call FUNC(filter);
private _enemy = [FILTER_ENEMY] call FUNC(filter);
private _maxAge = ([FILTER_MAX_AGE] call FUNC(filter)) * SECONDS_PER_MINUTE;
private _nearby = [0, GVAR(nearbyRadius)] select (([FILTER_RANGE] call FUNC(filter)) isEqualTo RANGE_NEARBY);

// Target numbers still alive, by track id: [label, alpha]
private _numbersShow = _show get LAYER_NUMBERS;
private _life = GVAR(targetNumberLife) * SECONDS_PER_MINUTE;
private _numbers = createHashMap;
if (_numbersShow isNotEqualTo SHOW_NO) then {
    {
        _x params ["_trackId", "_label", "_at"];
        private _left = _life - (_now - _at);
        if (_left <= 0) then {continue};
        _numbers set [_trackId, [_label, (_left / TN_FADE_S) min 1]];
    } forEach (missionNamespace getVariable [QGVAR(targetNumbers), []]);
};
private _tnColour = GVAR(colourTargetNumber) select [0, 3];

// [distance, isSquad, entry]
private _rows = [];
private _origin = getPosATL ACE_player;
private _circles = missionNamespace getVariable [QGVAR(memberUnits), []];
private _squadRolled = (_show get LAYER_SQUAD) isEqualTo SHOW_ROLLED;
// Roll-ups by group: str group -> [position sum, tracks, group, kind, first id, object]
private _rollups = createHashMap;

{
    _x params ["_rec", "_state"];
    private _kind = _rec select TRACK_KIND;
    private _object = _rec select TRACK_OBJECT;
    private _source = _rec select TRACK_SOURCE;
    private _type = _rec select TRACK_TYPE;
    private _squad = _kind isEqualTo KIND_SQUAD;
    private _layer = _layerOf getOrDefault [_kind, LAYER_ENEMY];
    private _how = _show getOrDefault [_layer, SHOW_NO];
    if (_how isEqualTo SHOW_NO) then {continue};
    if (_object in _circles && {!_squadRolled}) then {continue};
    if (_kind in [KIND_FRIENDLY, KIND_FRIENDLY_AIR] && _friendly isNotEqualTo FRIENDLY_ALL) then {continue};
    if (_squad && _friendly isEqualTo FRIENDLY_NONE) then {continue};
    if (_kind in KINDS_REPORTED && {_enemy isEqualTo ENEMY_NONE || {_maxAge > 0 && {_now - (_rec select TRACK_LAST) > _maxAge}}}) then {continue};
    if (_kind isEqualTo KIND_RUNWAY && !GVAR(showRunways)) then {continue};
    if (_kind isEqualTo KIND_HELIPAD && !GVAR(showHelipads)) then {continue};

    private _pos = _rec select TRACK_POS;
    private _distance = _origin distance2D _pos;
    if (_nearby > 0 && {!_squad} && {!(_kind in KINDS_TERRAIN)} && _distance > _nearby) then {continue};
    private _zoom = ZOOM_ANY;
    private _shape = SHAPE_ICON;
    private _extraLabel = "";
    private _rollUp = false;
    private _hidden = false;

    private _alt = _kind in KINDS_ALT;
    switch (_how) do {
        case SHOW_ROLLED: {_rollUp = !_alt};
        case SHOW_ZOOM: {
            // Helipads "when zoomed in": the pads themselves, never the clusters.
            if (((_rec param [TRACK_EXTRA, [ZOOM_ANY]]) select 0) isEqualTo ZOOM_OUT) then {_hidden = true} else {_zoom = ZOOM_IN};
        };
        case SHOW_CONE: {_shape = SHAPE_RUNWAY};
        default {};
    };
    if (_alt) then {
        private _feet = round ((_rec param [TRACK_ALT, 0]) * FEET_PER_METRE / FEET_ROUND) * FEET_ROUND;
        _extraLabel = format [" %1FT %2", _feet, [round (_rec select TRACK_DIR), 3] call CBA_fnc_formatNumber];
    };
    if (_hidden) then {continue};
    if (_kind isEqualTo KIND_RUNWAY) then {_shape = SHAPE_RUNWAY};
    if (_kind isEqualTo KIND_HELIPAD) then {
        _shape = SHAPE_HELIPAD;
        if (_how isNotEqualTo SHOW_ZOOM) then {_zoom = (_rec param [TRACK_EXTRA, [ZOOM_ANY]]) select 0};
    };

    if (_rollUp) then {
        private _unit = [_object, effectiveCommander _object] select (!isNull _object && {!(_object isKindOf "CAManBase")});
        private _group = group _unit;
        if (isNull _group) exitWith {_rollUp = false};
        private _key = str _group;
        private _sum = _rollups getOrDefault [_key, [[0, 0, 0], 0, _group, _kind, _rec select TRACK_ID, _object, _state]];
        _sum set [0, (_sum select 0) vectorAdd _pos];
        _sum set [1, (_sum select 1) + 1];
        _rollups set [_key, _sum];
    };
    if (_rollUp) then {continue};

    private _stale = _state isEqualTo STATE_STALE;
    private _person = _source isEqualTo SOURCE_PERSON;
    private _colour = (_colours getOrDefault [_kind, GVAR(colourUnknown)]) select [0, 3];
    _colour pushBack ([1, _fade] select _stale);

    private _label = "";
    if (_labels isNotEqualTo LABEL_OFF) then {
        _label = _rec select TRACK_CALLSIGN;
        if (_shape isEqualTo SHAPE_RUNWAY) then {
            _label = format ["%1  %2", (_rec select TRACK_EXTRA) select 1, _label];
        };
        if (_stale || _person || _labels isEqualTo LABEL_CALLSIGN_AGE) then {
            private _age = [_now - (_rec select TRACK_LAST)] call FUNC(ageText);
            _label = [format ["%1 %2", _label, _age], _age] select (_label isEqualTo "");
        };
        private _note = _rec param [TRACK_NOTE, ""];
        if (_note isNotEqualTo "") then {_label = format ["%1 - %2", _label, _note]};
        _label = _label + _extraLabel;
    };

    private _icon = switch (_shape) do {
        case SHAPE_HELIPAD: {getText (configFile >> "CfgMarkers" >> HELIPAD_MARKER >> "icon")};
        case SHAPE_RUNWAY: {TRACK_BLANK};
        default {[_affils getOrDefault [_kind, AFFIL_UNKNOWN], _type] call FUNC(trackIcon)};
    };
    (_numbers getOrDefault [_rec select TRACK_ID, ["", 0]]) params ["_tn", "_tnAlpha"];
    // The runway's drawn data rides in the ring slot: [length, touchdown, cone].
    private _ring = 0;
    if (_shape isEqualTo SHAPE_RUNWAY) then {
        (_rec select TRACK_EXTRA) params ["_length", "", "_touch"];
        _ring = [_length, _touch, _how isEqualTo SHOW_CONE && GVAR(showApproachCones), _rec select TRACK_DIR];
    };

    _rows pushBack [
        _distance,
        _squad,
        [_pos, _icon, _colour, _label, _rec select TRACK_GPS, _tn, _tnColour + [_tnAlpha], _rec select TRACK_ID, _kind, _object,
            1, false, _zoom, 1, (ECHELONS) param [_rec param [TRACK_ECHELON, 0], ""], _shape, _ring]
    ];
} forEach ([] call FUNC(getTracks));

// ROLL-UPS: one icon per group at its middle, echelon dots over it, a count.
{
    _y params ["_sum", "_tracks", "_group", "_kind", "_id", "_object", "_state"];
    private _pos = _sum vectorMultiply (1 / _tracks);
    private _men = count units _group;
    private _echelon = 1;
    {if (_men >= _x) then {_echelon = _forEachIndex + 1}} forEach ECHELON_MEN;
    private _colour = (_colours getOrDefault [_kind, GVAR(colourFriendly)]) select [0, 3];
    _colour pushBack ([1, _fade] select (_state isEqualTo STATE_STALE));
    private _icon = [AFFIL_FRIENDLY, _group getVariable [QGVAR(type), "inf"]] call FUNC(trackIcon);
    private _label = ["", format ["%1 (%2)", groupId _group, _men]] select (_labels isNotEqualTo LABEL_OFF);
    (_numbers getOrDefault [_id, ["", 0]]) params ["_tn", "_tnAlpha"];
    _rows pushBack [
        _origin distance2D _pos,
        _group isEqualTo group ACE_player,
        [_pos, _icon, _colour, _label, true, _tn, _tnColour + [_tnAlpha], _id, _kind, _object,
            1, false, ZOOM_ANY, 1, (ECHELONS) select _echelon, SHAPE_ICON, 0]
    ];
} forEach _rollups;

// REGISTERED LAYERS (FUNC(registerLayer)). A point row [pos, marker class,
// label, RGBA, type, ring m] joins the track list; a shaped row [shape,
// points, size, RGBA, label, type, dash, fillAlpha, alt] goes to
// GVAR(drawShapes) with its geometry, outside the draw budget.
private _types = [] call FUNC(measureTypes);
private _shapes = [];
{
    private _layer = _x;
    private _how = _show getOrDefault [_layer, SHOW_NO];
    if (_how isEqualTo SHOW_NO) then {continue};
    {
        private _provided = [_device] call _x;
        if !(_provided isEqualType []) then {continue};
        {
            if ((_x param [SROW_SHAPE, []]) isEqualType "") then {
                _x params [["_shape", "", [""]], ["_points", [], [[]]], ["_size", 0, [0, []]], ["_colour", [], [[]]], ["_label", "", [""]],
                    ["_type", "", [""]], ["_dash", SROW_FROM_TYPE, [0]], ["_fill", SROW_FROM_TYPE, [0]], ["_alt", [], [[]]], "", ["_icon", "", [""]]];
                if (_points isEqualTo []) then {continue};
                private _kind = _types getOrDefault [_type, createHashMap];
                if (_colour isEqualTo []) then {_colour = _kind getOrDefault ["colour", MEASURE_RGBA_DEFAULT]};
                if (_dash < 0) then {_dash = _kind getOrDefault ["dash", 0]};
                if (_fill < 0) then {_fill = _kind getOrDefault ["fillalpha", 0]};
                private _rgba = [_colour param [0, 1], _colour param [1, 1], _colour param [2, 1], _colour param [3, 1]];
                // Names off with the labels; a label shape is its text.
                if (_labels isEqualTo LABEL_OFF && _shape isNotEqualTo SHAPE_LABEL) then {_label = ""};
                _shapes pushBack [_shape, _points, _size, _rgba, _label, _type, _dash, _fill, _alt,
                    [_shape, _points, _size] call FUNC(shapeGeometry), _icon];
                continue;
            };
            _x params [["_pos", [], [[]]], ["_class", "", [""]], ["_label", "", [""]], ["_colour", [1, 1, 1, 1], [[]]], ["_type", "", [""]], ["_ring", 0, [0]]];
            if (_pos isEqualTo []) then {continue};
            private _markerLayer = [_class] call FUNC(markerLayer);
            if ((_show getOrDefault [_markerLayer, SHOW_YES]) isEqualTo SHOW_NO) then {continue};
            _rows pushBack [
                _origin distance2D _pos,
                false,
                [_pos, getText (configFile >> "CfgMarkers" >> _class >> "icon"), _colour, ["", _label] select (_labels isNotEqualTo LABEL_OFF), true, "", [0, 0, 0, 0],
                    "", SOURCE_REGISTERED, objNull, 1, false, ZOOM_ANY, 1, "", SHAPE_ICON, _ring]
            ];
        } forEach _provided;
    } forEach (GVAR(layerProviders) getOrDefault [_layer, []]);
} forEach (keys GVAR(layerProviders));

// The draw budget: squad first, then nearest first.
private _cap = round GVAR(maxTracksDrawn);
if (count _rows > _cap) then {
    private _squadRows = _rows select {_x select 1};
    private _others = _rows select {!(_x select 1)};
    // [distance, index] - both numbers, so sort never compares the entries
    private _order = [];
    {_order pushBack [_x select 0, _forEachIndex]} forEach _others;
    _order sort true;
    _order resize ((_cap - count _squadRows) max 0 min count _order);
    _rows = _squadRows + (_order apply {_others select (_x select 1)});
};

GVAR(drawList) = _rows apply {_x select 2};
GVAR(drawShapes) = _shapes;
