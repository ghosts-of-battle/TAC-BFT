#include "script_component.hpp"
/*
 * Author: YonV
 * The board's rows: every crewed aircraft of the player's side whose group he may
 * read on the map (tacbft_bft_fnc_canRead). Drones are not on it. What a crew's
 * machine shares (tacbft_flight_fnc_tick) is read off the aircraft; an AI one has
 * what the game knows. A crew that reads its messages on the cockpit's own screen
 * has that screen's name after its number (tacbft_flight_cockpit, set by the addon
 * that links it).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Rows, columns as the ROW_* defines <ARRAY>
 *
 * Example:
 * private _rows = [] call tacbft_app_airboard_fnc_rows
 *
 * Public: No
 */

private _side = side group player;
private _out = [];
{
    private _vehicle = _x;
    if (!alive _vehicle || {_vehicle isKindOf "ParachuteBase"} || {unitIsUAV _vehicle}) then {continue};
    private _lead = [_vehicle] call EFUNC(flight,crewLead);
    private _ai = isNull _lead;
    private _group = group ([_lead, effectiveCommander _vehicle] select _ai);
    if (isNull _group || {side _group isNotEqualTo _side} || {!([_group] call EFUNC(bft,canRead))}) then {continue};

    ([_vehicle] call EFUNC(flight,name)) params ["_callsign", "_type"];
    private _arms = _vehicle getVariable [QEGVAR(flight,armsWord), ""];
    if (_ai || _arms isEqualTo "") then {_arms = ([_vehicle] call EFUNC(flight,arms)) # 0};
    (_vehicle getVariable [QEGVAR(flight,last), []]) params [["_said", ""], ["_at", 0]];
    _out pushBack [
        _vehicle,
        _callsign,
        _type,
        [trim format ["%1 %2", {isPlayer _x} count crew _vehicle, _vehicle getVariable [QEGVAR(flight,cockpit), ""]], CREW_AI] select _ai,
        _vehicle getVariable [QGVAR(mission), ""],
        [_vehicle] call EFUNC(flight,status),
        fuel _vehicle,
        _arms,
        [_vehicle] call EFUNC(flight,station),
        (_vehicle getVariable [QEGVAR(flight,task), []]) param [0, ""],
        [format ["%1 %2", [_at, "HH:MM"] call BIS_fnc_timeToString, _said], ""] select (_said isEqualTo "")
    ];
} forEach (vehicles select {_x isKindOf "Air"});
_out
