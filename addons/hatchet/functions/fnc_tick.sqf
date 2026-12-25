#include "script_component.hpp"
/*
 * Author: YonV
 * The watch on the cockpit, once a second while the player is in one: the
 * aircraft's open taskings, so one sent before boarding is there too (FUNC(give)
 * takes each once), the BFT for the map page, new TIC alerts as advisories,
 * reported enemies when the setting says so, and the laser spot.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_hatchet_fnc_tick
 *
 * Public: No
 */

private _vehicle = [] call FUNC(aircraft);
if (isNull _vehicle) exitWith {
    if (!isNull GVAR(flying) || GVAR(fed) isNotEqualTo []) then {
        [objNull] call FUNC(feed);
        GVAR(flying) = objNull;
    };
};

private _alerts = missionNamespace getVariable [QEGVAR(common,alerts), []];
if (_vehicle isNotEqualTo GVAR(flying)) then {
    GVAR(flying) = _vehicle;
    // The air board says the aircraft reads messages on its own screen.
    if ((_vehicle getVariable [QEGVAR(flight,cockpit), ""]) isNotEqualTo COCKPIT_TAG) then {
        _vehicle setVariable [QEGVAR(flight,cockpit), COCKPIT_TAG, true];
    };
    // Alerts from before boarding are old news.
    {GVAR(ticUntil) = GVAR(ticUntil) max (_x # 4)} forEach _alerts;
};

// --- the taskings ----------------------------------------------------------
{
    private _row = _x;
    private _thread = _row get "threadId";
    ([_thread] call EFUNC(flight,taskBody)) params ["_card", "_values", "", "_tasking"];
    if (_card isEqualTo "") then {continue};
    private _id = _tasking getOrDefault ["id", ""];
    if (_id in GVAR(given)) then {continue};
    [
        _vehicle, _id, _thread, _tasking getOrDefault ["fromCallsign", ""],
        [_card, _values] call FUNC(cardLines),
        [_row, _card, _values] call EFUNC(flight,points)
    ] call FUNC(give);
} forEach ([_vehicle] call EFUNC(flight,tasks));

// --- the advisories --------------------------------------------------------
{
    _x params ["_source", "", "_grid", "", "_until"];
    if (_source isNotEqualTo ALERT_TIC || _until <= GVAR(ticUntil)) then {continue};
    [_vehicle, format ["TIC %1", _grid]] call FUNC(advise);
} forEach _alerts;
{GVAR(ticUntil) = GVAR(ticUntil) max (_x # 4)} forEach _alerts;

// --- the reported enemies --------------------------------------------------
if (GVAR(enemies)) then {
    {
        _x params ["_record"];
        if ((_record # REC_SOURCE) isNotEqualTo SOURCE_REPORTED) then {continue};
        private _name = format ["ENEMY %1", toUpper (_record # REC_TYPE)];
        [_vehicle, _record # REC_ID, "", "BFT", [], [[_name, _record # REC_POS]]] call FUNC(give);
    } forEach (["", [KIND_ENEMY]] call EFUNC(bft,getTracks));
};

// --- the map page and the laser --------------------------------------------
if (CBA_missionTime >= GVAR(feedAt)) then {
    GVAR(feedAt) = CBA_missionTime + GVAR(feedEvery);
    [_vehicle] call FUNC(feed);
};
[_vehicle] call FUNC(shareLaser);
