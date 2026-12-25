#include "script_component.hpp"
/*
 * Author: YonV
 * The walking devices' RADIO page (FUNC(overlayPage); user, 2026-12-20: "you
 * can do better too simple"): a table (FUNC(overlayTable)) of every net you
 * have, as tacbft_common_fnc_netState reports them from TFAR, ACRE or the
 * suite's voice:
 *
 *     head    RADIO, and which radio system
 *     NET     its name - bold and green when it is the one you talk on
 *     STATE   TALK (the active net), MUTED, NO LINK, else LISTEN
 *     EAR     L, R or BOTH
 *     ON AIR  who is talking on it now
 *     foot    QUIET, or how many are talking
 *
 * No radio and no voice: a line that says so.
 *
 * Arguments:
 * 0: The page's entry <ARRAY> (unused)
 * 1: Lines of text the page has room for <NUMBER>
 * 2: Slot <NUMBER> (unused)
 * 3: Text colour <ARRAY>
 * 4: Dim colour <ARRAY>
 * 5: A side panel asks for its list (FUNC(sideList)) <BOOL> (optional, default false)
 *
 * Return Value:
 * The table <HASHMAP>; asked for the list, FUNC(radioList)'s <HASHMAP>
 *
 * Example:
 * [_tile, 8, 0, _ink, _dim] call tacbft_devices_fnc_radioPageView
 *
 * Public: No
 */

params ["", ["_room", 0, [0]], "", ["_ink", [], [[]]], ["_dim", [], [[]]], ["_list", false, [false]]];

// A side panel's list, layout A (FUNC(sideList)).
if (_list) exitWith {[] call FUNC(radioList)};

private _fnc_hex = {[_this] call EFUNC(tacpad,hexOf)};
private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};
private _fnc_cell = {
    params ["_text", "_colour", ["_bold", false], ["_mono", false]];
    format ["<t font='%1' color='%2'>%3</t>",
        [["RobotoCondensed", "RobotoCondensedBold"] select _bold, FONT_MONO] select _mono,
        _colour call _fnc_hex, _text call _fnc_safe]
};
private _titles = RADIO_PAGE_TITLES apply {[_x, _dim] call _fnc_cell};

private _system = [] call EFUNC(common,netSystem);
if (_system isEqualTo "") exitWith {
    createHashMapFromArray [
        ["head", [RADIO_PAGE_TITLE, RADIO_PAGE_NO_SYSTEM]],
        ["cols", RADIO_PAGE_COLS],
        ["rows", [_titles, [[RADIO_PAGE_NONE, _dim] call _fnc_cell]]],
        ["foot", ""]
    ]
};

private _nets = [] call EFUNC(common,netState);
// The one you talk on first.
private _active = _nets select {_x param [3, false]};
_nets = _active + (_nets - _active);
private _rows = [_titles];
private _onAir = 0;
{
    _x params [["_netId", ""], ["_name", ""], "", ["_isActive", false], ["_muted", false], ["_ear", RADIO_PAGE_EAR_BOTH], ["_reach", true], ["_talkers", []]];
    // A talker is [unit, level] or the unit.
    private _who = (_talkers apply {
        private _unit = if (_x isEqualType []) then {_x param [0, objNull]} else {_x};
        if (_unit isEqualType objNull && {!isNull _unit}) then {name _unit} else {""}
    }) select {_x isNotEqualTo ""};
    _onAir = _onAir + count _who;
    private _state = switch (true) do {
        case (!_reach): {[RADIO_PAGE_NO_LINK, COLOUR_WARN]};
        case (_muted): {[RADIO_PAGE_MUTED, _dim]};
        case (_isActive): {[RADIO_PAGE_TALK, COLOUR_NET_OK]};
        default {[RADIO_PAGE_LISTEN, _ink]};
    };
    _rows pushBack [
        [toUpper ([_name, _netId] select (_name isEqualTo "")), [_ink, COLOUR_NET_OK] select _isActive, _isActive] call _fnc_cell,
        [_state # 0, _state # 1, true] call _fnc_cell,
        [(createHashMapFromArray RADIO_PAGE_EARS) getOrDefault [_ear, ""], _ink, false, true] call _fnc_cell,
        [toUpper (_who joinString ", "), _ink, true] call _fnc_cell
    ];
} forEach (_nets select [0, (_room - RADIO_PAGE_CHROME_LINES) max 1]);
if (_nets isEqualTo []) then {
    _rows pushBack [[RADIO_PAGE_NO_NETS, _dim] call _fnc_cell];
};

createHashMapFromArray [
    ["head", [RADIO_PAGE_TITLE, (createHashMapFromArray RADIO_PAGE_SYSTEMS) getOrDefault [_system, toUpper _system]]],
    ["cols", RADIO_PAGE_COLS],
    ["rows", _rows],
    ["foot", [RADIO_PAGE_QUIET, format [RADIO_PAGE_TALKING, _onAir]] select (_onAir > 0)]
]
