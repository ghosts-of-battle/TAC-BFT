#include "script_component.hpp"
/*
 * Author: YonV
 * A side panel's page (3:5: the side devices and the flight panels), layout A
 * (owner, 2026-12-23; FUNC(sideDraw)) - the side MAP screen stays as it is:
 *
 *     alone                  the page's list (FUNC(sideList)); the map's
 *                            page draws nothing
 *     two panels, the map    always the map (user, 2026-12-24: "the
 *                            non-primary one is a map")
 *     two panels, the app    always an app (FUNC(pairApp)): the page's list,
 *                            or after DEEPER its pick in full. Its keys are
 *                            FUNC(sideKey)'s
 *
 * The foot is the list's, else the page's Shift keys (GVAR(pageKeys)). While
 * key labels are on (tacbft_devices_hintsSmall) the labels keep their column
 * on the key edge.
 *
 * Arguments:
 * 0: The walking view <DISPLAY>
 * 1: Its rows (FUNC(overlayRows)) <HASHMAP>
 * 2: Allowed to take the screen <BOOL>
 * 3: Slot, 0 or 1 <NUMBER>
 *
 * Return Value:
 * Drawn <BOOL>
 *
 * Example:
 * [_display, _rows, true, 0] call tacbft_devices_fnc_sidePage
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_rows", createHashMap, [createHashMap]], ["_allowed", false, [false]], ["_slot", 0, [0]]];

if (isNull _display) exitWith {false};
private _area = _rows getOrDefault ["map", [0, 0, 0, 0]];
private _textH = _rows getOrDefault ["textH", 0];
private _role = _rows getOrDefault ["role", ""];
private _own = GVAR(pages) param [_slot, PAGE_MAP];
private _frame = (GVAR(overlayUp) param [_slot, [""]]) param [0, ""];
// The key labels' column, on the frame's key edge.
private _keyEdge = "";
if (GVAR(hintsSmall)) then {
    _keyEdge = ((getArray (configFile >> "CfgTacbftDevices" >> _frame >> "keys")) apply {_x param [1, ""]}) select {_x in EDGES} param [0, ""];
};
// The lines a view may fill: a screen's worth, two on a pair (the right
// panel shows what the left has no room for).
private _room = floor ((_area # 3) / ((_textH * TABLE_LINE_K) max MSG_PAGE_MIN_H));
// The compass shows over the map only (FUNC(overlayPlace)).
private _compass = _display getVariable [QGVAR(walkCompass), controlNull];
private _fnc_clear = {
    _compass ctrlShow true;
    [_display, _area, _rows, createHashMap, ""] call FUNC(sideDraw);
    false
};
if (!_allowed) exitWith {call _fnc_clear};

// --- two panels: the map panel shows the map -------------------------------
if (_role isEqualTo PAIR_ROLE_EXT) exitWith {call _fnc_clear};

// --- alone, or the app panel (on the map's page only when no app has one) ---
if (_own isEqualTo PAGE_MAP) exitWith {call _fnc_clear};
private _list = [_own, _slot, _room] call FUNC(sideList);
if (count _list isEqualTo 0) exitWith {call _fnc_clear};
_compass ctrlShow false;
private _pick = _list getOrDefault ["pick", -1];
// What up / down pick from on the app panel (FUNC(sideKey)).
GVAR(sidePicks) set [_own, [0, count (_list getOrDefault ["rows", []])] select (_pick >= 0)];
private _app = _role isEqualTo PAIR_ROLE_MAIN;

// DEEPER on the app panel: the pick in full (FUNC(sideKey)).
private _detail = _list getOrDefault ["detail", createHashMap];
if (_app && GVAR(sideDeep) && {count _detail > 0}) exitWith {
    private _screen = +_detail;
    _screen set ["pick", -1];
    _screen set ["foot", SIDE_FOOT_DEEP];
    _screen set ["first", GVAR(sideScroll)];
    // A message in full: its quick replies under it, by the key that sends
    // each (FUNC(sideReplies)).
    if (_own isEqualTo MSG_APP && {!isNil QEFUNC(tacpad,askView)}) then {
        private _view = [] call EFUNC(tacpad,askView);
        if (count _view isEqualTo 0) exitWith {};
        private _replies = [];
        {
            if (_x isEqualTo "") then {continue};
            _replies pushBack [SIDE_ROW_PAIR, [format ["%1_%2", QGVAR(button), toLower (HINT_APP_KEYS select _forEachIndex)]] call FUNC(keyLabel), _x, []];
        } forEach ((_view getOrDefault ["words", []]) select [0, BUTTON_F_COUNT]);
        if (_replies isEqualTo []) exitWith {};
        _screen set ["rows", (_screen getOrDefault ["rows", []]) + [[SIDE_ROW_HEAD, SIDE_REPLIES_HEAD]] + _replies];
    };
    // Scrolled past the end: it stays on the last row.
    GVAR(sideScroll) = ([_display, _area, _rows, _screen, _keyEdge] call FUNC(sideDraw)) # 0;
    true
};

private _screen = +_list;
private _turn = [] call (GVAR(pageArrows) getOrDefault [_own, {PAGE_ARROW_NONE}]);
if (isNil "_turn" || {!(_turn isEqualType 0)}) then {_turn = PAGE_ARROW_NONE};
_screen set ["arrow", round _turn];
// The foot: the list's, else what Shift + up / down do on this page.
if ((_screen getOrDefault ["foot", ""]) isEqualTo "") then {
    private _keys = [_slot] call (GVAR(pageKeys) getOrDefault [_own, {[]}]);
    if (isNil "_keys") then {_keys = []};
    _screen set ["foot", (_keys apply {format [SIDE_FOOT_SHIFT, _x param [0, ""], _x param [1, ""]]}) joinString SIDE_SEP];
};
// The app panel's keys: up / down pick or scroll, right opens the pick.
if (_app) then {
    _screen set ["foot", [SIDE_FOOT_SCROLL, SIDE_FOOT_PICK] select (_pick >= 0)];
    if (_pick < 0) then {_screen set ["first", GVAR(sideScroll)]};
};
private _first = ([_display, _area, _rows, _screen, _keyEdge] call FUNC(sideDraw)) # 0;
if (_app && _pick < 0) then {GVAR(sideScroll) = _first};
true
