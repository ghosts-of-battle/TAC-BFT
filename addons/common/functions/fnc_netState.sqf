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
 * row is always reachable at quality 1, never muted. The only talker either
 * mod can name here is the player himself: ACRE's isBroadcasting, TFAR's
 * tangent event (GVAR(netTx), kept by XEH_postInit).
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
    private _current = [] call acre_api_fnc_getCurrentRadio;
    private _tx = [_me] call acre_api_fnc_isBroadcasting;
    {
        private _channel = [_x] call acre_api_fnc_getRadioChannel;
        private _ear = switch ([_x] call acre_api_fnc_getRadioSpatial) do {
            case "LEFT": {NET_EAR_LEFT};
            case "RIGHT": {NET_EAR_RIGHT};
            default {NET_EAR_BOTH};
        };
        private _active = _x isEqualTo _current;
        private _talkers = [[], [[_me, 1]]] select (_active && _tx);
        _out pushBack [_x, format ["CH %1", _channel], NET_KIND_RADIO, _active, false, _ear, true, _talkers, 1];
    } forEach ([] call acre_api_fnc_getCurrentRadioList);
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
