#include "script_component.hpp"
/*
 * Author: YonV
 * Who the player hears talking with ACRE or TFAR loaded, himself included.
 * The suite voice has its own (tacbft_voice_fnc_talking).
 *
 * Read from the two mods' source:
 * - ACRE: acre_sys_core_keyedMicRadios holds every man one of the player's
 *   radios is receiving, acre_sys_core_speakers every man speaking near him.
 *   A man in the second with a radio keyed is one whose radio he does not
 *   receive, so he is not listed.
 * - TFAR (both builds): TFAR_isReceiving on a man is true while the player's
 *   radio receives him; TFAR_isSpeaking is true while he speaks at all, so it
 *   counts as direct voice only within TFAR's longest speaking range.
 *
 * Neither says which of the player's radios a man is heard on, so his net id
 * is "". The player's own is the radio he transmits on.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[unit, net id, NET_KIND_RADIO or NET_KIND_DIRECT], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_common_fnc_netTalkers
 *
 * Public: Yes
 */

if (!hasInterface || {isNull player}) exitWith {[]};

private _system = [] call FUNC(netSystem);
private _me = call CBA_fnc_currentUnit;

if (_system isEqualTo NET_SYSTEM_ACRE) exitWith {
    private _speakers = missionNamespace getVariable ["acre_sys_core_speakers", []];
    private _radio = (missionNamespace getVariable ["acre_sys_core_keyedMicRadios", []]) - [_me, objNull];
    private _out = _radio apply {[_x, "", NET_KIND_RADIO]};
    _out append (((_speakers - [_me, objNull] - _radio) select {
        (_x getVariable ["acre_sys_core_currentSpeakingRadio", ""]) isEqualTo ""
    }) apply {[_x, "", NET_KIND_DIRECT]});
    switch (true) do {
        case ([_me] call acre_api_fnc_isBroadcasting): {
            _out pushBack [_me, [[] call acre_api_fnc_getCurrentRadio] param [0, "", [""]], NET_KIND_RADIO];
        };
        case (_me in _speakers): {_out pushBack [_me, "", NET_KIND_DIRECT]};
    };
    _out
};

if (_system isEqualTo NET_SYSTEM_TFAR) exitWith {
    private _out = [];
    {
        switch (true) do {
            case (_x isEqualTo _me && GVAR(netTx) isNotEqualTo ""): {
                private _id = if (GVAR(netTx) isEqualTo NET_TFAR_SW) then {
                    NET_TFAR_SW + ([call TFAR_fnc_activeSwRadio] param [0, "", [""]])
                } else {
                    format ["%1%2", NET_TFAR_LR, ([call TFAR_fnc_activeLrRadio] param [0, [], [[]]]) param [1, ""]]
                };
                _out pushBack [_x, _id, NET_KIND_RADIO];
            };
            case (_x isNotEqualTo _me && {_x getVariable ["TFAR_isReceiving", false]}): {
                _out pushBack [_x, "", NET_KIND_RADIO];
            };
            case (_x getVariable ["TFAR_isSpeaking", false] && {_x distance _me <= TFAR_VOICE_RANGE}): {
                _out pushBack [_x, "", NET_KIND_DIRECT];
            };
        };
    } forEach allPlayers;
    _out
};

[]
