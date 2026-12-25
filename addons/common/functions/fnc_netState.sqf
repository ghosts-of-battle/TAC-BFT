#include "script_component.hpp"
/*
 * Author: YonV
 * The local player's nets, from whichever voice system is loaded
 * (FUNC(netSystem)), in the suite voice API's shape - so the device net rows,
 * the HUD radio widget and the tablet read one list (docs/PORT.md P6).
 *
 * - SUITE VOICE: its own netState, untouched.
 * - ACRE: one row per radio the player carries. The name is the radio's
 *   channel ("CH 3"), the active row is ACRE's current radio, the ear is the
 *   radio's spatial setting. ACRE channels are 1-based.
 * - TFAR: the active SW radio and the active LR radio, a row each. TFAR
 *   channels are 0-based (as DIVINER's radio column shows them, +1); the ear
 *   is the stereo setting (0 both, 1 left, 2 right).
 *
 * READ ONLY. ACRE and TFAR keep their own keys and radios; the row only shows.
 * Neither mod says whether a net can be reached or how good it is, so a radio
 * row is always reachable at quality 1, never muted. Nor do they say which of
 * the player's radios another man is heard on, so the only talker on a row is
 * the player himself: ACRE's isBroadcasting, TFAR's tangent event
 * (GVAR(netTx), kept by XEH_postInit). Everyone heard: FUNC(netTalkers).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[netId, name, kind, active, muted, ear "L"|"B"|"R", reachable,
 *   talkers [[unit, quality], ...], quality 0-1], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_common_fnc_netState
 *
 * Public: Yes
 */

if (!hasInterface || {isNull player}) exitWith {[]};

private _system = [] call FUNC(netSystem);
if (_system isEqualTo NET_SYSTEM_VOICE) exitWith {[] call OPTFUNC(voice,netState)};

private _me = call CBA_fnc_currentUnit;
private _out = [];

if (_system isEqualTo NET_SYSTEM_ACRE) exitWith {
    // EVERY RADIO, THE VEHICLE'S RACKS TOO (user, 2026-12-24: "What good is it
    // if I can only edit one channel?"; "including the vehicle mounts"): the
    // chips' own list (FUNC(netRadios)), each by its name and channel.
    private _current = [] call acre_api_fnc_getCurrentRadio;
    {
        _x params ["_radio", "_short", "", "_channel", "_ear", "_tx"];
        private _active = _radio isEqualTo _current;
        private _talkers = [[], [[_me, 1]]] select _tx;
        _out pushBack [_radio, format ["%1 CH %2", _short, _channel], NET_KIND_RADIO, _active, false, _ear, true, _talkers, 1];
    } forEach ([] call FUNC(netRadios));
    _out
};

if (_system isEqualTo NET_SYSTEM_TFAR) exitWith {
    private _ears = [NET_EAR_BOTH, NET_EAR_LEFT, NET_EAR_RIGHT];
    private _sw = [call TFAR_fnc_activeSwRadio] param [0, "", [""]];
    if (_sw isNotEqualTo "") then {
        private _id = NET_TFAR_SW + _sw;
        private _talkers = [[], [[_me, 1]]] select (GVAR(netTx) isEqualTo NET_TFAR_SW);
        private _ear = _ears param [[_sw] call TFAR_fnc_getSwStereo, NET_EAR_BOTH];
        _out pushBack [_id, format ["SR CH %1", ([_sw] call TFAR_fnc_getSwChannel) + 1], NET_KIND_RADIO, true, false, _ear, true, _talkers, 1];
    };
    private _lr = [call TFAR_fnc_activeLrRadio] param [0, [], [[]]];
    if (count _lr > 1) then {
        private _id = format ["%1%2", NET_TFAR_LR, _lr select 1];
        private _talkers = [[], [[_me, 1]]] select (GVAR(netTx) isEqualTo NET_TFAR_LR);
        private _ear = _ears param [_lr call TFAR_fnc_getLrStereo, NET_EAR_BOTH];
        _out pushBack [_id, format ["LR CH %1", (_lr call TFAR_fnc_getLrChannel) + 1], NET_KIND_RADIO, false, false, _ear, true, _talkers, 1];
    };
    _out
};

_out
