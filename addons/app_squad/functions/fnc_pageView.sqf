#include "script_component.hpp"
/*
 * Author: YonV
 * SQUAD's small-device view (DESIGN_OS.md 7.1 and 7.3: "a quick view-only
 * version", filters all / squad / platoon), on the walking devices' SQUAD
 * page (tacbft_devices_fnc_overlayPage, registered in XEH_postInit). A table
 * (tacbft_devices_fnc_overlayTable; user, 2026-12-20: "UGLY you can do so
 * much better"): the head says SQUAD and what it shows, a row of column
 * names, then one line each, in columns that line up.
 *
 *     SQUAD       his own squad: #, NAME, STATE, RANGE, BRG - you first
 *                 in bold, your range YOU
 *     PLATOON     the squads of his platoon (tacbft_players_fnc_platoonOf;
 *                 without it his own squad): SQUAD, UP (effective of all),
 *                 and DOWN / WIA / KIA counts
 *     ALL         every squad on his side with a player in it, the same way
 *     foot        men or squads
 *
 * The filter steps with Shift + UP / DOWN (FUNC(pageKeys)). A man's state is
 * the table's (FUNC(app)): KIA, DOWN (unconscious), WIA (under
 * SQUAD_HURT_BELOW health), OK, in its colour. Squads in the table's order:
 * the mission's declared squads first.
 *
 * Arguments:
 * 0: The page's entry (FUNC(page)) <ARRAY>
 * 1: Lines of text the page has room for <NUMBER>
 * 2: Slot (unused: one filter for both devices) <NUMBER>
 * 3: Text colour <ARRAY>
 * 4: Dim colour <ARRAY>
 *
 * Return Value:
 * The table (tacbft_devices_fnc_overlayTable) <HASHMAP>
 *
 * Example:
 * [_tile, 12, 0, _ink, _dim] call tacbft_app_squad_fnc_pageView
 *
 * Public: No
 */

params ["", ["_room", 0, [0]], "", ["_ink", [], [[]]], ["_dim", [], [[]]]];

private _fnc_hex = {[_this] call EFUNC(tacpad,hexOf)};
private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};
private _fnc_state = {
    params ["_unit"];
    private _out = if (isNil QEFUNC(common,isUnconscious)) then {
        lifeState _unit == "INCAPACITATED"
    } else {
        [_unit] call EFUNC(common,isUnconscious)
    };
    switch (true) do {
        case (!alive _unit): {"dead"};
        case (_out): {"out"};
        case (round ((1 - damage _unit) * PERCENT) < SQUAD_HURT_BELOW): {"hurt"};
        default {VIEW_OK};
    }
};
// The health swatches (hue is the data here, as on the table); the dead in
// the dim ink, since KIA's near-black is lost on a dark screen.
private _colours = createHashMapFromArray [["dead", _dim], ["out", HEALTH_UNCON], ["hurt", HEALTH_WIA], [VIEW_OK, HEALTH_OK]];
private _words = createHashMapFromArray VIEW_STATES;

(VIEW_FILTERS select ((GVAR(pageFilter) max 0) min (count VIEW_FILTERS - 1))) params ["_filter", "_filterWord"];
private _own = group player;
// The head, the column names and the foot take three lines.
private _shown = (_room - VIEW_CHROME_LINES) max 1;
private _fnc_cell = {
    params ["_text", "_colour", ["_bold", false], ["_mono", false]];
    format ["<t font='%1' color='%2'>%3</t>",
        [["RobotoCondensed", "RobotoCondensedBold"] select _bold, FONT_MONO] select _mono,
        _colour call _fnc_hex, _text call _fnc_safe]
};
private _fnc_titles = {(_this apply {[_x, _dim] call _fnc_cell})};

// --- SQUAD: his own men -------------------------------------------------------
if (_filter isEqualTo VIEW_FILTER_SQUAD) exitWith {
    private _men = (units _own) select {!isNull _x};
    // You first.
    _men = [player] + (_men - [player]);
    private _me = getPosATL player;
    private _rows = [VIEW_COLS_SQUAD_TITLES call _fnc_titles];
    {
        private _state = [_x] call _fnc_state;
        private _self = _x isEqualTo player;
        // The number the map writes beside him (tacbft_bft_fnc_memberNumber).
        private _number = if (isNil QEFUNC(bft,memberNumber)) then {((units _own) find _x) + 1} else {[_x] call EFUNC(bft,memberNumber)};
        _rows pushBack [
            [str _number, _dim, false, true] call _fnc_cell,
            [name _x, _ink, _self] call _fnc_cell,
            [_words get _state, _colours get _state, true] call _fnc_cell,
            [[format [VIEW_RANGE, round (player distance _x)], VIEW_YOU] select _self, [_ink, _dim] select _self, false, true] call _fnc_cell,
            [["", format [VIEW_BEARING, [(round (_me getDir _x)) mod SQUAD_BEARING_FULL, SQUAD_BEARING_DIGITS] call CBA_fnc_formatNumber]] select !_self, _ink, false, true] call _fnc_cell
        ];
    } forEach (_men select [0, _shown]);
    createHashMapFromArray [
        ["head", [VIEW_TITLE, toUpper groupId _own]],
        ["cols", VIEW_COLS_SQUAD],
        ["rows", _rows],
        ["foot", format [VIEW_MEN, count _men]]
    ]
};

// --- PLATOON and ALL: one squad a line ----------------------------------------
private _groups = allGroups select {side _x == side _own && {(units _x) findIf {isPlayer _x} > -1}};
private _ordered = [];
if (!isNil QEFUNC(messaging,squadNets)) then {
    {
        private _name = _x;
        private _i = _groups findIf {groupId _x == _name};
        if (_i > -1) then {_ordered pushBack (_groups deleteAt _i)};
    } forEach ([] call EFUNC(messaging,squadNets));
};
_ordered append _groups;
if !(_own in _ordered) then {_ordered = [_own] + _ordered};

if (_filter isEqualTo VIEW_FILTER_PLATOON) then {
    if (isNil QEFUNC(players,platoonOf)) exitWith {_ordered = [_own]};
    private _mine = toUpper ([groupId _own] call OPTFUNC(players,platoonOf));
    _ordered = _ordered select {
        _x isEqualTo _own || {_mine isNotEqualTo "" && {(toUpper ([groupId _x] call OPTFUNC(players,platoonOf))) isEqualTo _mine}}
    };
};

private _rows = [VIEW_COLS_GROUPS_TITLES call _fnc_titles];
{
    private _states = ((units _x) select {!isNull _x}) apply {[_x] call _fnc_state};
    private _mine = _x isEqualTo _own;
    private _row = [
        [toUpper groupId _x, _ink, _mine] call _fnc_cell,
        [format [VIEW_EFFECTIVE, {_x isEqualTo VIEW_OK} count _states, count _states], _ink, false, true] call _fnc_cell
    ];
    // DOWN, WIA, KIA: a count in its colour, blank when none.
    {
        _x params ["_id"];
        private _n = {_x isEqualTo _id} count _states;
        _row pushBack ([["", str _n] select (_n > 0), _colours get _id, true, true] call _fnc_cell);
    } forEach (VIEW_STATES select {(_x # 0) isNotEqualTo VIEW_OK});
    _rows pushBack _row;
} forEach (_ordered select [0, _shown]);
createHashMapFromArray [
    ["head", [VIEW_TITLE, [_filterWord, VIEW_ALL_HEAD] select (_filter isEqualTo VIEW_FILTER_ALL)]],
    ["cols", VIEW_COLS_GROUPS],
    ["rows", _rows],
    ["foot", format [VIEW_SQUADS, count _ordered]]
]
