#include "script_component.hpp"
/*
 * Author: YonV
 * What each printed key does on a device's screen now, for its label
 * (docs/new/DESIGN_OS.md section 5; FUNC(hintDraw)).
 *
 * THE TABLET: the nets while a radio modifier is held (FUNC(keyNets)). THE
 * WALKING VIEW, only with tacbft_devices_hintsSmall on (off: nothing in the
 * screen, user 2026-12-24): the nets on the device that has the keys, a
 * question waiting on the keys (tacbft_tacpad_fnc_askView) its answers beside
 * F1-F4, or a yes / no beside LEFT / RIGHT, and Shift + up / down paging beside
 * UP / DOWN when the answers run over a page.
 *
 * WITH THE KEY LABELS SETTINGS, on keys left free - tacbft_devices_hintsBasic
 * the tablet's, tacbft_devices_hintsSmall the phone's and the side devices', off
 * unless the player turns it on (user, 2026-12-13):
 *     tablet   app keys: the app or map tool each opens (FUNC(keyWord)), the
 *              open one HINT_OPEN, one with an alert HINT_ALERT, MORE for an app
 *              on another page and the page shown under it; UP /
 *              DOWN: zoom, or scroll with an app open; LEFT / RIGHT: a yes /
 *              no waiting, else PREV / NEXT APP (MOVE CALL while the call's
 *              window is up)
 *     walking  app keys: the page each shows, BFT on the one shown; UP /
 *              DOWN: zoom; LEFT / RIGHT: the app each shows while held
 *              (FUNC(lookValues)). While Shift is held, UP / DOWN: what they do
 *              in the page (the MSG pick, GVAR(pageKeys): TIMER, SQUAD)
 *     two      flight panels (FUNC(sideKey)): the F-key panel's F1-F4 the
 *              apps set for them, Shift held F3 / F4 PREV / NEXT APP, UP /
 *              DOWN PICK or SCROLL, LEFT BACK, RIGHT DEEPER; the map panel's
 *              ZOOM OUT, ZOOM IN, its map layer and its app
 *
 * Each label carries its icon (FUNC(keyIcon), user 2026-12-24); an answer, a
 * net or a page key has none and stays words.
 *
 * With the walking RADIO app open the screen labels its own keys: no labels.
 *
 * Arguments:
 * 0: The tablet (true) or a walking-view device (false) <BOOL>
 * 1: Walking-view slot (GVAR(overlayUp)) <NUMBER> (optional, default 0)
 *
 * Return Value:
 * Key name -> [word, HINT_PLAIN / HINT_OPEN / HINT_ALERT, line under it, icon, icon under it] <HASHMAP>
 *
 * Example:
 * [false, 0] call tacbft_devices_fnc_hintWords
 *
 * Public: No
 */

params [["_tablet", true, [true]], ["_slot", 0, [0]]];

private _words = createHashMap;
private _fnc_name = {
    params ["_app"];
    if (_app in ["", PAGE_MAP]) exitWith {HINT_BFT};
    [_app] call FUNC(appName)
};
private _fnc_set = {
    params ["_key", "_word", "_state", ["_under", ""], ["_icon", ""], ["_underIcon", ""]];
    if (_key in _words || _word isEqualTo "") exitWith {};
    _words set [_key, [_word, _state, _under, _icon, _underIcon]];
};
// The nets, while a radio modifier is held: the number keys are theirs, an
// empty one too.
private _fnc_nets = {
    params ["_keys"];
    {
        _words set [_keys select _forEachIndex, [_x, HINT_OPEN]];
    } forEach ([] call FUNC(keyNets));
};

if (_tablet) exitWith {
    private _display = uiNamespace getVariable [QGVAR(display), displayNull];
    private _current = uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""];
    private _flyout = _display getVariable [QGVAR(mfFlyout), ""];
    [KEY_NETS_TABLET] call _fnc_nets;
    if (!GVAR(hintsBasic)) exitWith {_words};
    ([] call FUNC(keyPage)) params ["_values", "_page", "_pages"];
    private _alerts = _display getVariable [QGVAR(mfAlerts), []];
    {
        private _value = _x;
        private _isTool = _value find TOOL_KEY_PREFIX isEqualTo 0;
        private _tool = ["", _value select [count TOOL_KEY_PREFIX]] select _isTool;
        private _open = if (_isTool) then {_flyout isEqualTo _tool} else {
            _current isNotEqualTo "" && {((createHashMapFromArray APP_OPEN_AS) getOrDefault [_value, _value]) isEqualTo _current}
        };
        private _isMore = _tool isEqualTo MF_TOOL_MORE;
        private _alert = if (_isMore) then {(_alerts - _values) isNotEqualTo []} else {_value in _alerts};
        private _state = [[HINT_PLAIN, HINT_OPEN] select _open, HINT_ALERT] select _alert;
        private _under = ["", format [MF_HINT_PAGE, _page, _pages]] select (_isMore && _pages > 1);
        [HINT_APP_KEYS select _forEachIndex, [_value] call FUNC(keyWord), _state, _under, [_value] call FUNC(keyIcon)] call _fnc_set;
    } forEach _values;
    // The zoom keys, app open or not (FUNC(mfKey)).
    private _upDown = MF_HINT_ZOOM;
    private _upDownIcons = KEY_ICON_ZOOM;
    ["UP", _upDown select 0, HINT_PLAIN, "", [_upDownIcons select 0] call FUNC(keyIcon)] call _fnc_set;
    ["DOWN", _upDown select 1, HINT_PLAIN, "", [_upDownIcons select 1] call FUNC(keyIcon)] call _fnc_set;
    if ((_display getVariable [QGVAR(callCtrls), []]) isNotEqualTo []) exitWith {
        ["LEFT", HINT_MOVE_CALL, HINT_PLAIN, "", [KEY_ICON_MOVE] call FUNC(keyIcon)] call _fnc_set;
        ["RIGHT", HINT_MOVE_CALL, HINT_PLAIN, "", [KEY_ICON_MOVE] call FUNC(keyIcon)] call _fnc_set;
        _words
    };
    // A two-answer question waiting: yes / no (FUNC(softKey)).
    if (!isNil QEFUNC(tacpad,askView)) then {
        private _view = [] call EFUNC(tacpad,askView);
        if (count _view isEqualTo 0 || {(_view get "sent") isNotEqualTo ""} || {(_view get "pages") isNotEqualTo 1}) exitWith {};
        private _answers = (_view get "words") select {_x isNotEqualTo ""};
        if (count _answers isNotEqualTo HINT_YES_NO) exitWith {};
        ["LEFT", _answers select 0, HINT_OPEN] call _fnc_set;
        ["RIGHT", _answers select 1, HINT_OPEN] call _fnc_set;
    };
    // The app before / after (FUNC(softKey), FUNC(workspaces)).
    ["LEFT", HINT_PREV_APP, HINT_PLAIN, "", [KEY_ICON_PREV] call FUNC(keyIcon)] call _fnc_set;
    ["RIGHT", HINT_NEXT_APP, HINT_PLAIN, "", [KEY_ICON_NEXT] call FUNC(keyIcon)] call _fnc_set;
    _words
};

// The walking view. The RADIO app shows on the first device (FUNC(overlayDraw)).
if (GVAR(radioOpen) && _slot isEqualTo 0) exitWith {_words};
// NO LABELS IN THE SCREEN unless the player turns them on, not even a
// question's answers or the nets (user, 2026-12-24: "There were never supposed
// to be any hints"); the arrows' keys are on the frame (FUNC(hintDraw)).
if (!GVAR(hintsSmall)) exitWith {_words};
private _edge = (GVAR(overlayUp) param [_slot, ["", ""]]) param [1, ""];
private _keysDevice = count GVAR(overlayUp) < OVERLAY_SLOTS || {_edge isEqualTo ([] call FUNC(overlayKeysEdge))};
if (_keysDevice) then {[KEY_NETS_SMALL] call _fnc_nets};

if (_keysDevice && {!isNil QEFUNC(tacpad,askView)}) then {
    private _view = [] call EFUNC(tacpad,askView);
    if (count _view isEqualTo 0 || {(_view get "sent") isNotEqualTo ""}) exitWith {};
    private _answers = _view get "words";
    private _pages = _view get "pages";
    private _yesNo = _pages isEqualTo 1 && {count (_answers select {_x isNotEqualTo ""}) isEqualTo HINT_YES_NO};
    if (_yesNo) then {
        ["LEFT", _answers select 0, HINT_OPEN] call _fnc_set;
        ["RIGHT", _answers select 1, HINT_OPEN] call _fnc_set;
    };
    // F1-F4 are the question's while it waits, an empty one too (askKey):
    // no app hint on them. With a yes / no its words are on LEFT / RIGHT.
    {
        if !(_x in _words) then {_words set [_x, [["", _answers param [_forEachIndex, ""]] select !_yesNo, HINT_OPEN]]};
    } forEach (HINT_APP_KEYS select [0, SOFT_KEY_COUNT]);
    if (_pages > 1) then {
        ["UP", HINT_PAGE_UP, HINT_OPEN] call _fnc_set;
        ["DOWN", format [HINT_PAGE_DOWN, _view get "page", _pages], HINT_OPEN] call _fnc_set;
    };
};

private _pages = PAGE_LIST;
// TWO FLIGHT PANELS (FUNC(overlayPair), FUNC(sideKey)). The F-key panel: F1-F4
// the apps set for them, the one shown lit; with Shift held F1 / F2 ZOOM IN /
// OUT (the map panel's map) and F3 / F4 PREV / NEXT APP; its arrows (the arrow
// keys) PICK or SCROLL, BACK, DEEPER. The map panel's keys (Alt + F1-F4): ZOOM
// OUT, ZOOM IN, the map layer set for its third key, the app set for its fourth.
private _pair = [] call FUNC(overlayPair);
if (_pair isNotEqualTo []) exitWith {
    if (!_keysDevice) exitWith {
        ["UP", MF_HINT_ZOOM select 1, HINT_PLAIN, "", [KEY_ICON_ZOOM select 1] call FUNC(keyIcon)] call _fnc_set;
        ["DOWN", MF_HINT_ZOOM select 0, HINT_PLAIN, "", [KEY_ICON_ZOOM select 0] call FUNC(keyIcon)] call _fnc_set;
        private _layer = MAP_KEY_LAYERS findIf {(_x # 0) isEqualTo GVAR(mapKey3)};
        if (_layer >= 0) then {["LEFT", (MAP_KEY_LAYERS # _layer) # 2, HINT_PLAIN] call _fnc_set};
        if (GVAR(mapKey4) isNotEqualTo "") then {
            ["RIGHT", [GVAR(mapKey4)] call _fnc_name, HINT_PLAIN, "", [GVAR(mapKey4)] call FUNC(keyIcon)] call _fnc_set;
        };
        _words
    };
    private _page = GVAR(pages) param [_pair # 0, PAGE_MAP];
    if (GVAR(modsHeld) # 0) then {
        ["F1", MF_HINT_ZOOM select 0, HINT_OPEN, "", [KEY_ICON_ZOOM select 0] call FUNC(keyIcon)] call _fnc_set;
        ["F2", MF_HINT_ZOOM select 1, HINT_OPEN, "", [KEY_ICON_ZOOM select 1] call FUNC(keyIcon)] call _fnc_set;
        ["F3", HINT_PREV_APP, HINT_OPEN, "", [KEY_ICON_PREV] call FUNC(keyIcon)] call _fnc_set;
        ["F4", HINT_NEXT_APP, HINT_OPEN, "", [KEY_ICON_NEXT] call FUNC(keyIcon)] call _fnc_set;
    };
    private _apps = [_slot] call FUNC(keyValues);
    {
        private _app = _apps param [_forEachIndex, ""];
        if (_app isEqualTo "") then {continue};
        private _open = _app isEqualTo _page;
        [_x, [_app] call _fnc_name, [HINT_PLAIN, HINT_OPEN] select _open, "", [_app] call FUNC(keyIcon)] call _fnc_set;
    } forEach (HINT_APP_KEYS select [0, SOFT_KEY_COUNT]);
    private _picks = (GVAR(sidePicks) getOrDefault [_page, 0]) > 0 && !GVAR(sideDeep) && _page isNotEqualTo PAGE_MAP;
    private _upDown = [HINT_SCROLL, HINT_PICK] select _picks;
    private _upDownIcons = [KEY_ICON_SCROLL, KEY_ICON_PICK] select _picks;
    ["UP", _upDown select 0, HINT_PLAIN, "", [_upDownIcons select 0] call FUNC(keyIcon)] call _fnc_set;
    ["DOWN", _upDown select 1, HINT_PLAIN, "", [_upDownIcons select 1] call FUNC(keyIcon)] call _fnc_set;
    if (GVAR(sideDeep)) then {
        ["LEFT", HINT_BACK, HINT_PLAIN, "", [KEY_ICON_BACK] call FUNC(keyIcon)] call _fnc_set;
    };
    if (_picks) then {
        ["RIGHT", HINT_DEEPER, HINT_PLAIN, "", [KEY_ICON_DEEPER] call FUNC(keyIcon)] call _fnc_set;
    };
    _words
};
private _now = GVAR(pages) param [_slot, PAGE_MAP];
if (_keysDevice) then {
    private _apps = [_slot] call FUNC(keyValues);
    {
        private _app = _apps param [_forEachIndex, ""];
        if (_app isEqualTo "") then {continue};
        // An app key's walking page is its app's (TAC//MSG: the MSG tile's).
        private _page = _app;
        if !(_page in _pages) then {continue};
        [_x, [[_page] call _fnc_name, HINT_BFT] select (_page isEqualTo _now), HINT_PLAIN, "", [[_page, PAGE_MAP] select (_page isEqualTo _now)] call FUNC(keyIcon)] call _fnc_set;
    } forEach (HINT_APP_KEYS select [0, SOFT_KEY_COUNT]);
};
// Shift held: what Shift + up / down do in the page shown (FUNC(overlayPageKey)).
if (_keysDevice && {GVAR(modsHeld) # 0}) then {
    {
        _x params ["_key", "_word"];
        [_key, _word, HINT_OPEN] call _fnc_set;
    } forEach ([_slot] call (GVAR(pageKeys) getOrDefault [_now, {[]}]));
    if (_now isEqualTo MSG_APP) then {
        ["UP", HINT_MSG_PICK select 0, HINT_OPEN, "", [KEY_ICON_PICK select 0] call FUNC(keyIcon)] call _fnc_set;
        ["DOWN", HINT_MSG_PICK select 1, HINT_OPEN, "", [KEY_ICON_PICK select 1] call FUNC(keyIcon)] call _fnc_set;
    };
};
// UP / DOWN zoom (FUNC(overlayZoom)), and the quick looks.
["UP", MF_HINT_ZOOM select 0, HINT_PLAIN, "", [KEY_ICON_ZOOM select 0] call FUNC(keyIcon)] call _fnc_set;
["DOWN", MF_HINT_ZOOM select 1, HINT_PLAIN, "", [KEY_ICON_ZOOM select 1] call FUNC(keyIcon)] call _fnc_set;
private _looks = [_slot] call FUNC(lookValues);
{
    private _app = _looks param [_forEachIndex, ""];
    if (_app isEqualTo "" || {!(_app in _pages)}) then {continue};
    [_x, [_app] call _fnc_name, HINT_PLAIN, "", [_app] call FUNC(keyIcon)] call _fnc_set;
} forEach LOOK_KEY_NAMES;
_words
