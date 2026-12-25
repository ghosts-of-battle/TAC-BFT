#include "script_component.hpp"
/*
 * Author: YonV
 * What the small devices' RADIO app shows on its open tab, and what its soft
 * keys say (docs/DESIGN_VOICE.md, "Phone and side RADIO app"). Pure read:
 * FUNC(radioDraw) draws it and FUNC(radioKey) acts on it, so the keys always
 * act on the row the player can see.
 *
 *   NETS    one row per net he is on: name, ear, link, state, who talks.
 *           F1 MUTE - F2 EAR - F3 SET ACTIVE - F4 BACK
 *   other   a tab another addon added (GVAR(radioPages): [id, rows code,
 *           key code]); its rows code answers the view's fields. TAC-VOIP adds
 *           CALLS and MANAGE (DESIGN_OS.md O27: the base BFT has no calling).
 *
 * Then the "radioView" call hook may change the view in place, on every tab
 * (tacbft_tacpad_callHooks - TAC-VOIP: a ringing call takes F1 / F4).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * <HASHMAP>: header <STRING>, heads [[label, at]] <ARRAY>, rows - each
 * [name, tag, [[text, tone, at], ...], data] <ARRAY>, chips [label, ...]
 * <ARRAY>, keys - four [label, live] <ARRAY>, empty - what an empty list says
 * <STRING>, rightLast - the last column right of the name on the phone <BOOL>;
 * and whatever else a page or the hook puts there
 *
 * Example:
 * private _view = [] call tacbft_devices_fnc_radioRows
 *
 * Public: No
 */

private _me = call CBA_fnc_currentUnit;
private _fnc_names = {
    params ["_units"];
    toUpper (((_units select {!isNull _x && _x isNotEqualTo _me}) apply {name _x}) joinString ", ")
};

private _view = createHashMapFromArray [
    ["header", ""],
    ["heads", []],
    ["rows", []],
    ["chips", []],
    ["keys", []],
    ["empty", RADIO_EMPTY_TEXT],
    ["rightLast", false]
];

private _page = GVAR(radioPages) select {(_x param [0, ""]) isEqualTo GVAR(radioTab)};
if (_page isNotEqualTo []) then {
    _view merge [[] call ((_page select 0) select 1), true];
} else {
    _view set ["heads", [["NET", 0], ["EAR", 0.2], ["PTT", 0.26], ["LINK", 0.32], ["STATE", 0.47], ["TALKING", 0.72]]];
    // PTT is game voice's (tacbft_voice_fnc_pttKey; set on the tablet's
    // RADIO app): 1 the active net, 2-4 the key the net is on, else nothing.
    private _von = missionNamespace getVariable [QEGVAR(voice,active), false];
    private _callSize = [] call (EGVAR(tacpad,callHooks) getOrDefault ["callSize", {0}]);
    private _rows = [];
    {
        _x params [["_netId", "", [""]], ["_name", "", [""]], ["_kind", "", [""]], ["_active", false, [false]], ["_muted", false, [false]], ["_ear", "B", [""]], ["_reach", false, [false]], ["_talkers", [], [[]]]];
        if (_kind isEqualTo VOICE_KIND_DIRECT) then {continue};
        private _ptt = "";
        if (_von) then {
            private _key = [1, [_netId] call OPTFUNC(voice,pttKey)] select !_active;
            if (_key > 0) then {_ptt = str _key};
        };
        private _state = switch (true) do {
            case (!_reach): {["NO ROUTE", "alert"]};
            case (_kind isEqualTo VOICE_KIND_CALL): {[format ["LIVE %1 %2", MIDDOT, _callSize], "ok"]};
            case (_active): {["ACTIVE", "alert"]};
            case (_muted): {["MUTED", "dim"]};
            default {["MON", "ink"]};
        };
        _rows pushBack [
            toUpper _name,
            ["", "MUTE"] select _muted,
            [
                [_ear, "ink", 0.2],
                [_ptt, "ink", 0.26],
                [["NO ROUTE", "OK"] select _reach, ["alert", "ok"] select _reach, 0.32],
                [_state select 0, _state select 1, 0.47],
                [[_talkers apply {_x param [0, objNull]}] call _fnc_names, "alert", 0.72]
            ],
            _netId
        ];
    } forEach ([] call OPTFUNC(voice,netState));
    _view set ["rows", _rows];
    _view set ["keys", [[["MUTE", "UNMUTE"] select (((_rows param [GVAR(radioCursor), []]) param [1, ""]) isNotEqualTo ""), true], ["EAR", true], ["SET ACTIVE", true], ["BACK", true]]];
};

[_view] call (EGVAR(tacpad,callHooks) getOrDefault ["radioView", {}]);

_view
