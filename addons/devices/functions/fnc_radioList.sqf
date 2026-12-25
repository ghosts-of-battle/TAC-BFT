#include "script_component.hpp"
/*
 * Author: YonV
 * The RADIO page as a side panel's list (layout A, FUNC(sideDraw)): a net an
 * item - its name and state (TALK, LISTEN, MUTED, NO LINK), then its ear and
 * who is on air - the one you talk on first. On two devices up / down pick a
 * net (GVAR(listPick), FUNC(sideKey)) and DEEPER shows it in full: state, ear,
 * who is on air, its transmit risk (FUNC(netRisk)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The list <HASHMAP>
 *
 * Example:
 * private _list = [] call tacbft_devices_fnc_radioList
 *
 * Public: No
 */

([] call EFUNC(tacpad,theme)) params ["", "_ink"];
private _dim = [_ink # 0, _ink # 1, _ink # 2, OVERLAY_DIM_ALPHA];
private _system = [] call EFUNC(common,netSystem);
if (_system isEqualTo "") exitWith {
    createHashMapFromArray [
        ["head", [RADIO_PAGE_TITLE, RADIO_PAGE_NO_SYSTEM, ""]],
        ["rows", [[SIDE_ROW_PAIR, RADIO_PAGE_NONE, "", []]]],
        ["pick", -1],
        ["foot", ""]
    ]
};

private _ears = createHashMapFromArray RADIO_PAGE_EARS;
private _paired = ([] call FUNC(overlayPair)) isNotEqualTo [];

// TFAR AND ACRE: A RADIO AN ITEM, ITS CHANNEL (user, 2026-12-24: "How can I
// switch channels in the radio app to configure the channel?"): DEEPER shows
// the picked radio, up / down step its channel (FUNC(sideKey)).
private _radios = [] call FUNC(netChannels);
if (_radios isNotEqualTo []) exitWith {
    private _count = count _radios;
    private _pick = [-1, ((GVAR(listPick) getOrDefault [RADIO_PANE_APP, 0]) max 0) min (_count - 1)] select _paired;
    private _lits = _radios apply {((_x # 2) select {_x # 1}) param [0, ["", false, "", false, 0]]};
    private _items = [];
    {
        (_lits # _forEachIndex) params ["_name", "", "_ear"];
        _items pushBack [SIDE_ROW_ITEM, _x # 0, _name, format [SIDE_EAR, _ears getOrDefault [_ear, _ear]], "", _ink, false, _forEachIndex isEqualTo 0];
    } forEach _radios;
    private _list = createHashMapFromArray [
        ["head", [RADIO_PAGE_TITLE, (createHashMapFromArray RADIO_PAGE_SYSTEMS) getOrDefault [_system, toUpper _system], ""]],
        ["rows", _items],
        ["pick", _pick],
        ["foot", ""]
    ];
    if (_pick >= 0) then {
        (_lits # _pick) params ["_name", "", "_ear", "", "_number"];
        _list set ["detail", createHashMapFromArray [
            ["head", [(_radios # _pick) # 0, "", format [SIDE_POS, _pick + 1, _count]]],
            ["big", [SIDE_RADIO_CHANNEL, (_radios # _pick) # 0, _name, COLOUR_NET_OK]],
            ["rows", [
                [SIDE_ROW_PAIR, SIDE_RADIO_CHANNEL, str _number, []],
                [SIDE_ROW_PAIR, SIDE_NET_EAR, _ears getOrDefault [_ear, _ear], []],
                [SIDE_ROW_PAIR, SIDE_NET_RISK, NET_RISK_WORDS select ([_name] call FUNC(netRisk)), NET_RISK_COLOURS select ([_name] call FUNC(netRisk))]
            ]]
        ]];
    };
    _list
};

private _nets = [] call EFUNC(common,netState);
private _active = _nets select {_x param [3, false]};
_nets = _active + (_nets - _active);
private _count = count _nets;
private _pick = [-1, ((GVAR(listPick) getOrDefault [RADIO_PANE_APP, 0]) max 0) min ((_count - 1) max 0)] select (_paired && _count > 0);
private _onAir = 0;
private _rows = [];
private _details = [];
{
    _x params [["_netId", ""], ["_name", ""], "", ["_isActive", false], ["_muted", false], ["_ear", RADIO_PAGE_EAR_BOTH], ["_reach", true], ["_talkers", []]];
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
    private _label = toUpper ([_name, _netId] select (_name isEqualTo ""));
    private _earWord = _ears getOrDefault [_ear, ""];
    private _whoText = toUpper (_who joinString ", ");
    _rows pushBack [SIDE_ROW_ITEM, _label, _state # 0, format [SIDE_EAR, _earWord], _whoText, _state # 1, _muted, _isActive];
    private _risk = [_netId, _name] call FUNC(netRisk);
    _details pushBack [_label, _state, _earWord, _whoText, _risk];
} forEach _nets;
if (_nets isEqualTo []) then {_rows pushBack [SIDE_ROW_PAIR, RADIO_PAGE_NO_NETS, "", []]};

private _list = createHashMapFromArray [
    ["head", [RADIO_PAGE_TITLE, (createHashMapFromArray RADIO_PAGE_SYSTEMS) getOrDefault [_system, toUpper _system], format [SIDE_NETS, _count]]],
    ["rows", _rows],
    ["pick", _pick],
    ["foot", [RADIO_PAGE_QUIET, format [RADIO_PAGE_TALKING, _onAir]] select (_onAir > 0)]
];
if (_pick >= 0) then {
    (_details # _pick) params ["_label", "_state", "_earWord", "_whoText", "_risk"];
    _list set ["detail", createHashMapFromArray [
        ["head", [_label, "", format [SIDE_POS, _pick + 1, _count]]],
        ["big", [SIDE_NET_STATE, _label, _state # 0, _state # 1]],
        ["rows", [
            [SIDE_ROW_PAIR, SIDE_NET_EAR, _earWord, []],
            [SIDE_ROW_PAIR, SIDE_NET_ONAIR, [_whoText, SIDE_NOBODY] select (_whoText isEqualTo ""), []],
            [SIDE_ROW_PAIR, SIDE_NET_RISK, NET_RISK_WORDS select _risk, NET_RISK_COLOURS select _risk]
        ]]
    ]];
};
_list
