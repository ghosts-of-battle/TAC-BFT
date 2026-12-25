#include "script_component.hpp"
/*
 * Author: YonV
 * A page's content as a side panel's list (layout A, FUNC(sideDraw)). The
 * app's view (GVAR(pageViews)) is called with a sixth argument, true, and
 * GVAR(pageAskList) set while it runs: a view that knows layout A answers a
 * list HashMap ("head", "rows", "pick", "foot", and "detail", the pick in
 * full that DEEPER shows on two devices: "head", "big", "rows"). Whatever else a
 * view answers is turned into one:
 *
 *     a table   (FUNC(overlayTable)'s HashMap, "cols") - its head line the
 *               header, each row an item: the first two cells its title, the
 *               third what stands right, the rest its second line; a row of
 *               column names (every cell dim) is left out
 *     lines     (structured text) - the first the header, each other one a row
 *     nothing   the app's live tile: kicker and qualifier the header, its
 *               value and detail a row each
 *
 * Arguments:
 * 0: Page, an app id <STRING>
 * 1: Slot the page is on <NUMBER>
 * 2: Lines of text the view may fill <NUMBER>
 *
 * Return Value:
 * The list <HASHMAP>, empty when the page has no tile <HASHMAP>
 *
 * Example:
 * private _list = [MSG_APP, 0, 20] call tacbft_devices_fnc_sideList
 *
 * Public: No
 */

params [["_page", "", [""]], ["_slot", 0, [0]], ["_room", 1, [0]]];

private _at = GVAR(pageTiles) findIf {(_x # 0) isEqualTo _page};
if (_at < 0) exitWith {createHashMap};
private _tile = GVAR(pageTiles) select _at;
([] call EFUNC(tacpad,theme)) params ["", "_ink"];
private _dim = [_ink # 0, _ink # 1, _ink # 2, OVERLAY_DIM_ALPHA];

GVAR(pageAskList) = true;
private _view = [_tile, _room, _slot, _ink, _dim, true] call (GVAR(pageViews) getOrDefault [_page, {[]}]);
GVAR(pageAskList) = false;
if (isNil "_view") then {_view = []};

// A list already.
if (_view isEqualType createHashMap && {!("cols" in _view)}) exitWith {_view};

// A table.
if (_view isEqualType createHashMap) exitWith {
    (_view getOrDefault ["head", ["", ""]]) params [["_left", "", [""]], ["_right", "", [""]]];
    private _dimHex = [_dim] call EFUNC(tacpad,hexOf);
    private _rows = [];
    {
        private _cells = _x;
        // The column names: every cell in the dim colour.
        if (_forEachIndex isEqualTo 0 && {count _cells > 1} && {(_cells findIf {(_x find _dimHex) < 0}) < 0}) then {continue};
        private _n = count _cells;
        private _titleN = [1, 2] select (_n > 3);
        _rows pushBack [SIDE_ROW_RICH,
            (_cells select [0, _titleN]) joinString " ",
            _cells param [_titleN, ""],
            (_cells select [_titleN + 1]) joinString "  ",
            ""];
    } forEach (_view getOrDefault ["rows", []]);
    createHashMapFromArray [
        ["head", [_left, "", _right]],
        ["rows", _rows],
        ["pick", -1],
        ["foot", _view getOrDefault ["foot", ""]]
    ]
};

// Lines.
if (_view isNotEqualTo []) exitWith {
    createHashMapFromArray [
        ["headText", _view # 0],
        ["rows", ((_view select [1]) select {_x isNotEqualTo ""}) apply {[SIDE_ROW_TEXT, _x]}],
        ["pick", -1],
        ["foot", ""]
    ]
};

// The tile.
_tile params ["", ["_kicker", "", [""]], ["_qualifier", "", [""]], ["_value", "", [""]], ["_detail", "", [""]], ["_state", "rest", [""]]];
private _stateColour = [_ink, COLOUR_NET_OK, COLOUR_WARN, COLOUR_ALERT, _dim] param [(PAGE_STATES find _state) max 0, _ink];
private _rows = [];
if (_value isNotEqualTo "") then {
    _rows pushBack [SIDE_ROW_TEXT, format ["<t font='%1' color='%2'>%3</t>", FONT_MONO_BOLD, [_stateColour] call EFUNC(tacpad,hexOf), [_value] call EFUNC(tacpad,xmlSafe)]];
};
if (_detail isNotEqualTo "") then {
    _rows pushBack [SIDE_ROW_TEXT, format ["<t color='%1'>%2</t>", [_ink] call EFUNC(tacpad,hexOf), [_detail] call EFUNC(tacpad,xmlSafe)]];
};
createHashMapFromArray [
    ["head", [_kicker, _qualifier, ""]],
    ["rows", _rows],
    ["pick", -1],
    ["foot", ""]
]
