#include "script_component.hpp"
/*
 * Author: YonV
 * The radios carried, one chip row each (user, 2026-12-20: "a second chip row
 * if there is a second radio, 3rd if 3 radios"; tacbft_devices_fnc_netChannels),
 * at most RADIO_ROWS_MAX: TFAR's short range radios, the active one first, then
 * its long range ones (backpack, vehicle), the active one first; ACRE's radios,
 * the current one first. TFAR and ACRE calls as FUNC(netState) makes them.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Per radio [radio (TFAR SR class, TFAR LR [object, id], ACRE id), short name
 * (FUNC(radioShort)), kind (RADIO_KIND_SR / RADIO_KIND_LR, an ACRE base
 * class), channel (1-based), ear "L"|"B"|"R", transmitting <BOOL>], [] with
 * another voice system <ARRAY>
 *
 * Example:
 * [] call tacbft_common_fnc_netRadios
 *
 * Public: Yes
 */

if (!hasInterface || {isNull player}) exitWith {[]};

private _system = [] call FUNC(netSystem);
private _out = [];

if (_system isEqualTo NET_SYSTEM_ACRE) exitWith {
    private _current = [[] call acre_api_fnc_getCurrentRadio] param [0, "", [""]];
    private _tx = [call CBA_fnc_currentUnit] call acre_api_fnc_isBroadcasting;
    private _radios = ([] call acre_api_fnc_getCurrentRadioList) select {_x isEqualType "" && _x isNotEqualTo _current};
    // THE VEHICLE'S RADIOS NEXT (user, 2026-12-24, ACRE in an aircraft: "the
    // vehicle radios are missing"): ACRE's rack radios came last and the
    // RADIO_ROWS_MAX cut took them; now right after the active one, named VEH.
    private _rackAll = (missionNamespace getVariable ["ACRE_ACCESSIBLE_RACK_RADIOS", []]) + (missionNamespace getVariable ["ACRE_HEARABLE_RACK_RADIOS", []]);
    private _racks = _radios select {_x in _rackAll};
    // AND THE SEAT'S RACK RADIOS NOT YET IN USE (user, 2026-12-24: "The lower
    // rack does have a 117 in it, but the devices are not picking up that
    // radio"): ACRE lists a rack radio as the player's only once he uses it
    // (ACE interact, or the intercom); a chip press starts using it
    // (FUNC(radioSetChannel)).
    {
        if (_x in _radios || _x isEqualTo _current) then {continue};
        _racks pushBack _x;
        _rackAll pushBack _x;
    } forEach ([] call FUNC(acreSeatRacks));
    _radios = _racks + (_radios - _racks);
    if (_current isNotEqualTo "") then {_radios = [_current] + _radios};
    {
        private _base = [_x] call acre_api_fnc_getBaseRadio;
        private _channel = [[_x] call acre_api_fnc_getRadioChannel] param [0, 0, [0]];
        private _ear = switch ([_x] call acre_api_fnc_getRadioSpatial) do {
            case "LEFT": {NET_EAR_LEFT};
            case "RIGHT": {NET_EAR_RIGHT};
            default {NET_EAR_BOTH};
        };
        private _short = [_base] call FUNC(radioShort);
        if (_x in _rackAll) then {_short = format ["%1 %2", RADIO_SHORT_VEHICLE, _short]};
        _out pushBack [_x, _short, _base, _channel, _ear, _tx && _x isEqualTo _current];
    } forEach (_radios select [0, RADIO_ROWS_MAX]);
    _out
};

if (_system isEqualTo NET_SYSTEM_TFAR) exitWith {
    private _ears = [NET_EAR_BOTH, NET_EAR_LEFT, NET_EAR_RIGHT];
    private _unit = call CBA_fnc_currentUnit;
    private _sw = [call TFAR_fnc_activeSwRadio] param [0, "", [""]];
    private _short = (_unit call TFAR_fnc_radiosList) select {_x isEqualType "" && _x isNotEqualTo _sw};
    if (_sw isNotEqualTo "") then {_short = [_sw] + _short};
    {
        _out pushBack [_x, [_x] call FUNC(radioShort), RADIO_KIND_SR, ([_x] call TFAR_fnc_getSwChannel) + 1, _ears param [[_x] call TFAR_fnc_getSwStereo, NET_EAR_BOTH], _x isEqualTo _sw && GVAR(netTx) isEqualTo NET_TFAR_SW];
    } forEach _short;
    // TFAR lists the active long range radio first.
    private _lr = [call TFAR_fnc_activeLrRadio] param [0, [], [[]]];
    {
        if (count _x < TFAR_LR_RADIO_PARTS) then {continue};
        private _object = _x # 0;
        private _name = [[typeOf _object] call FUNC(radioShort), RADIO_SHORT_VEHICLE] select (_object isKindOf "AllVehicles");
        _out pushBack [_x, _name, RADIO_KIND_LR, (_x call TFAR_fnc_getLrChannel) + 1, _ears param [_x call TFAR_fnc_getLrStereo, NET_EAR_BOTH], _x isEqualTo _lr && GVAR(netTx) isEqualTo NET_TFAR_LR];
    } forEach (_unit call TFAR_fnc_lrRadiosList);
    _out select [0, RADIO_ROWS_MAX]
};

_out
