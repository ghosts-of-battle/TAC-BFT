#include "script_component.hpp"
/*
 * Author: YonV
 * What the bar can place, read once, by what it is for (user, 2026-12-13):
 *
 * - the icon tabs (TABS_ICONS): unit types, whose class the side picked makes
 *   (FUNC(unitIcon)), and marker classes; a class our own addons define that is
 *   listed nowhere goes to POINTS (found by its source addon, so a new marker
 *   of ours shows there on its own), the game's flags to PLACES
 * - the graphic tabs (TABS_GRAPHIC): ATTACK's axis arrows, and the ATTACK,
 *   DEFEND and OBSTACLES graphics (FUNC(tasks))
 * - the colours: the sides' first (STD_COLOURS), then nine of the game's
 *   CfgMarkerColors (BAR_SWATCHES); with the app6 setting off the side row
 *   takes the game's own side colours (the setting clears this cache)
 *
 * Arguments:
 * None
 *
 * Return Value:
 * 0: Tabs [[id, label, tooltip, [[entry, icon, name, own colours], ...]], ...]; a
 *    unit type's icon is the friend's <ARRAY>
 * 1: Colours [[key, name, RGBA], ...] <ARRAY>
 *
 * Example:
 * ([] call tacbft_draw_fnc_catalog) params ["_tabs", "_colours"]
 *
 * Public: No
 */

if (!isNil QGVAR(catalogCache)) exitWith {GVAR(catalogCache)};

private _cfgMarkers = configFile >> "CfgMarkers";
private _fnc_entry = {
    params ["_class", "_own"];
    [_class, getText (_cfgMarkers >> _class >> "icon"), toUpper getText (_cfgMarkers >> _class >> "name"), _own]
};

// Ours, and the flags.
private _modPrefix = toLowerANSI (QUOTE(PREFIX) + "_");
private _lead = FLAGS_LEAD apply {toLowerANSI _x};
private _ours = [];
private _flags = [];
{
    if (getNumber (_x >> "scope") < 1 || {getText (_x >> "icon") isEqualTo ""}) then {continue};
    private _class = configName _x;
    private _sources = configSourceAddonList _x;
    if (_sources isNotEqualTo [] && {(_sources findIf {(toLowerANSI _x) find _modPrefix != 0}) < 0}) then {
        _ours pushBack toLowerANSI _class;
    } else {
        if ((toLowerANSI _class) find FLAG_PREFIX isEqualTo 0) then {
            private _rank = _lead find toLowerANSI _class;
            _flags pushBack [[_rank, count _lead] select (_rank < 0), _forEachIndex, _class];
        };
    };
} forEach ("true" configClasses _cfgMarkers);
_flags sort true;

private _tasks = [] call FUNC(tasks);
private _unitTypes = UNIT_TYPES;
private _listed = [];
private _tabs = TABS_ICONS apply {
    _x params ["_id", "_label", "_tip", "_list"];
    private _entries = [];
    {
        if (_x find PICK_UNIT isEqualTo 0) then {
            private _type = _x select [count PICK_UNIT];
            private _class = [_type, COLOUR_DEFAULT] call FUNC(unitIcon);
            _entries pushBack [_x, getText (_cfgMarkers >> _class >> "icon"), (_unitTypes # (_unitTypes findIf {(_x # 0) isEqualTo _type})) # 1, false];
        } else {
            if (!isClass (_cfgMarkers >> _x)) then {continue};
            private _lower = toLowerANSI _x;
            _listed pushBack _lower;
            _entries pushBack ([_x, _lower in _ours] call _fnc_entry);
        };
    } forEach _list;
    // An icon per arrow and task graphic, no words (user, 2026-12-05: "i only
    // want to see icons not words"); the name is over the icons once picked.
    if (_id isEqualTo TAB_ATTACK) then {
        {_entries pushBack [PICK_AXIS + (_x # 0), BAR_GRAPHIC_ICON("axis_" + (_x # 0)), "AXIS: " + (_x # 1), false]} forEach AXES;
    };
    if (_id in TABS_GRAPHIC) then {
        private _rows = [];
        {
            if ((_y # 0) isEqualTo _id) then {_rows pushBack [PICK_TASK + _x, BAR_GRAPHIC_ICON("task_" + toLower _x), _y # 1, false]};
        } forEach _tasks;
        _rows sort true;
        _entries append _rows;
    };
    if (_id isEqualTo TAB_PLACES) then {
        {_entries pushBack ([_x # 2, true] call _fnc_entry)} forEach (_flags select [0, FLAGS_MAX]);
    };
    [_id, _label, _tip, _entries]
};
private _points = (_tabs # (_tabs findIf {(_x # 0) isEqualTo TAB_POINTS})) # 3;
{_points pushBack ([_x, true] call _fnc_entry)} forEach (_ours - _listed);
_tabs = _tabs select {(_x # 3) isNotEqualTo []};

private _colours = (STD_COLOURS) apply {[_x # 0, _x # 1, [_x # 0] call FUNC(colourOf)]};
// Then one row of the game's colours, the mockup's nine (BAR_SWATCHES).
{
    private _cfg = configFile >> "CfgMarkerColors" >> _x;
    if (!isClass _cfg || {count getArray (_cfg >> "color") != 4}) then {continue};
    _colours pushBack [_x, toUpper getText (_cfg >> "name"), (_cfg >> "color") call BIS_fnc_colorConfigToRGBA];
} forEach BAR_SWATCHES;

GVAR(catalogCache) = [_tabs, _colours];
GVAR(catalogCache)
