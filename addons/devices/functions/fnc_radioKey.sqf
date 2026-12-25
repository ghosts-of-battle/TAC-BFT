#include "script_component.hpp"
/*
 * Author: YonV
 * A key pressed while the small devices' RADIO app is open: the soft keys F1-F4
 * (what FUNC(radioRows) labels them on this tab), the cursor (numpad 0 / .),
 * and the tabs (numpad 7 / 8).
 *
 * THE ORDER: the "radioKey" call hook first (tacbft_tacpad_callHooks -
 * TAC-VOIP: a ringing call owns F1 / F4 on every tab); then a tab another
 * addon added answers its own keys (GVAR(radioPages), its key code called
 * with [key, row under the cursor, view]); F4 left unhandled is BACK, which
 * closes the app. NETS: F1 mute, F2 ear, F3 set active.
 *
 * Arguments:
 * 0: Key - 0..3 for F1..F4, KEY_INDEX_LEFT / KEY_INDEX_RIGHT for the cursor,
 *    RADIO_TAB_PREV / RADIO_TAB_NEXT for the tabs <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [0] call tacbft_devices_fnc_radioKey
 *
 * Public: No
 */

params [["_key", -1, [0]]];

if (!GVAR(radioOpen) || {isNil QEFUNC(voice,netState)}) exitWith {false};

private _redraw = {
    [] call FUNC(overlayTick);
    true
};

if (_key in [RADIO_TAB_PREV, RADIO_TAB_NEXT]) exitWith {
    private _tabs = RADIO_TABS_ALL;
    private _at = (_tabs find GVAR(radioTab)) max 0;
    private _step = [-1, 1] select (_key isEqualTo RADIO_TAB_NEXT);
    GVAR(radioTab) = _tabs select ((_at + _step + count _tabs) mod count _tabs);
    GVAR(radioCursor) = 0;
    GVAR(radioGroupMode) = false;
    call _redraw
};

private _view = [] call FUNC(radioRows);
private _rows = _view get "rows";
private _chips = _view get "chips";
private _count = [count _rows, count _chips] select GVAR(radioGroupMode);

if (_key in [KEY_INDEX_LEFT, KEY_INDEX_RIGHT]) exitWith {
    if (_count > 0) then {
        private _step = [-1, 1] select (_key isEqualTo KEY_INDEX_RIGHT);
        GVAR(radioCursor) = (GVAR(radioCursor) + _step + _count) mod _count;
    };
    call _redraw
};

if (_key < 0 || _key >= SOFT_KEY_COUNT) exitWith {false};
if !(((_view get "keys") param [_key, ["", false]]) param [1, false]) exitWith {true};

if ([_key, _view] call (EGVAR(tacpad,callHooks) getOrDefault ["radioKey", {false}])) exitWith {call _redraw};

private _row = _rows param [GVAR(radioCursor), []];
private _page = GVAR(radioPages) select {(_x param [0, ""]) isEqualTo GVAR(radioTab)};
if (_page isNotEqualTo []) exitWith {
    private _done = [_key, _row, _view] call ((_page select 0) select 2);
    if (isNil "_done") then {_done = false};
    if (!_done && {_key isEqualTo SOFT_KEY_COUNT - 1}) then {[false] call FUNC(radioApp)};
    call _redraw
};

if (_key isEqualTo SOFT_KEY_COUNT - 1) exitWith {
    [false] call FUNC(radioApp);
    call _redraw
};

private _netId = _row param [3, ""];
if (_netId isEqualTo "") exitWith {call _redraw};
private _state = ([] call OPTFUNC(voice,netState)) select {(_x param [0, ""]) isEqualTo _netId};
(_state param [0, []]) params ["", "", "", "", ["_muted", false, [false]], ["_ear", "B", [""]]];
switch (_key) do {
    case 0: {[_netId, !_muted] call OPTFUNC(voice,setMute)};
    case 1: {[_netId, EARS select (((EARS find _ear) + 1) mod count EARS)] call OPTFUNC(voice,setEar)};
    case 2: {[_netId] call OPTFUNC(voice,setActive)};
};

call _redraw
