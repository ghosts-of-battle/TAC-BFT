#include "script_component.hpp"
/*
 * Author: YonV
 * The default status-row providers: a hashmap of icon -> code, each
 * answering [icon word, short value, state] for its cell. Stored as
 * GVAR(overlayProviders) at preInit, so another addon can `set` its own over
 * one of these, or add one and put its icon in GVAR(overlayOrder).
 *
 * THE OLD TOP BAR, BACK (user, 2026-10-21: "more like your old top bar on the
 * phone and side devices", "just no net number it did not make sense, net %
 * maybe"):
 * - NET: how much of game voice's ten custom channels is still FREE, as a
 *   percent (tacbft_voice_fnc_channelUse; user: "reverse the % to available so
 *   it should read 70%") - amber at CHANNEL_WARN_PCT or less, red at none;
 *   dim when nothing is counted (voice unavailable).
 * - MESH: hops to the nearest relay on RF's data net ("2H"), "DIR" when only
 *   direct peers are in reach, red "--" with no path at all. From the RF
 *   client slice via FUNC(overlayRf), cached in GVAR(overlayRf).
 * - GPS: the grid you are in (FUNC(overlayGrid): 8 or 10 figures by Device
 *   grid digits).
 * - MSG: unread messages in the messaging index, red above none.
 * - BATT: the battery of the device in use (tacbft_power_fnc_level), "--"
 * with batteries off. FIRES went (2026-10-21): a placeholder that only said --.
 *
 * Every reach into another addon is guarded, because none of them is
 * required - a mission without RF gets a dim MESH cell, not an error.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Providers, icon -> code <HASHMAP>
 *
 * Example:
 * tacbft_devices_overlayProviders = [] call tacbft_devices_fnc_overlayProviders
 *
 * Public: No
 */

createHashMapFromArray [
    ["NET", {
        // THE VOICE SERVER'S LINK while it carries the voice (2026-12-04: the
        // room was live and no screen said so): ON, JOIN, or OFF in red. The
        // % of free channels is the game VON's.
        private _roomState = [] call OPTFUNC(adapter_livekit,roomState);
        if (isNil "_roomState") then {_roomState = [""]};
        private _room = _roomState param [0, "", [""]];
        if (_room isNotEqualTo "") exitWith {
            switch (_room) do {
                case NET_ROOM_LIVE: {["NET", NET_ROOM_ON_TEXT, STATE_OK]};
                case NET_ROOM_JOINING: {["NET", NET_ROOM_JOIN_TEXT, STATE_WARN]};
                default {["NET", NET_ROOM_OFF_TEXT, STATE_ALERT]};
            };
        };
        if (isNil QEFUNC(voice,channelUse)) exitWith {["NET", "--", STATE_OFF]};
        ([] call OPTFUNC(voice,channelUse)) params [["_used", -1, [0]], ["_of", 0, [0]]];
        if (_used < 0 || _of <= 0) exitWith {["NET", "--", STATE_OFF]};
        private _pct = round ((_of - _used) / _of * PERCENT) max 0;
        private _state = switch (true) do {
            case (_used >= _of): {STATE_ALERT};
            case (_pct <= CHANNEL_WARN_PCT): {STATE_WARN};
            default {STATE_OK};
        };
        ["NET", format ["%1%2", _pct, "%"], _state]
    }],

    ["MESH", {
        private _rf = missionNamespace getVariable [QGVAR(overlayRf), createHashMap];
        if (!(_rf getOrDefault ["ready", false]) || {(_rf getOrDefault ["nodes", []]) isEqualTo []}) exitWith {
            ["MESH", "--", STATE_OFF]
        };
        private _hops = _rf getOrDefault ["relayHops", -1];
        if (_hops > 0) exitWith {["MESH", format ["%1H", _hops], STATE_OK]};
        if ((_rf getOrDefault ["meshReach", 0]) > 0) exitWith {["MESH", "DIR", STATE_OK]};
        ["MESH", "--", STATE_ALERT]
    }],


    ["GPS", {
        ["GPS", [] call FUNC(overlayGrid), STATE_OK]
    }],

    // YOUR SPEED (user, 2026-12-24: "in between grid and heading, put a speed
    // box"), your vehicle's in one.
    ["SPD", {
        ["SPD", format [SPD_FORMAT, round speed vehicle (call CBA_fnc_currentUnit)], STATE_OK]
    }],

    // WHERE YOU FACE (user, 2026-12-24: "there should be something in the bar
    // up top that says ... what I'm facing"): your heading, your vehicle's in one.
    ["HDG", {
        private _unit = call CBA_fnc_currentUnit;
        private _heading = (round getDirVisual vehicle _unit) mod HDG_DEGREES;
        ["HDG", ([_heading, HDG_DIGITS] call CBA_fnc_formatNumber) + toString [HDG_DEGREE_SIGN], STATE_OK]
    }],


    ["BATT", {
        // The device in use (tacbft_power_fnc_level); -1 with batteries off.
        private _low = if (isNil QEFUNC(power,level)) then {POWER_NONE} else {[] call OPTFUNC(power,level)};
        if (_low < 0) exitWith {[BATT_ICON, "--", STATE_OFF]};
        private _state = switch (true) do {
            case (_low <= BATT_ALERT_K): {STATE_ALERT};
            case (_low <= BATT_WARN_K): {STATE_WARN};
            default {STATE_OK};
        };
        [BATT_ICON, format ["%1%2", round (_low * PERCENT), "%"], _state, [_low] call FUNC(battIcon)]
    }],

    ["MSG", {
        private _unread = 0;
        {
            if (_x isEqualType createHashMap) then {
                private _n = _x getOrDefault ["unread", 0];
                if (_n isEqualType 0) then {_unread = _unread + _n};
            };
        } forEach (missionNamespace getVariable [QEGVAR(messaging,index), []]);
        ["MSG", str _unread, [STATE_OK, STATE_ALERT] select (_unread > 0)]
    }]
]
