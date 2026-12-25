#include "script_component.hpp"
/*
 * Author: YonV
 * Clears a reported track, and its target number, for everybody
 * (docs/DESIGN_BFT_FUNCTIONS.md section 7). A sampled track cannot be
 * cleared - it goes when it stops reporting.
 *
 * Arguments:
 * 0: Track id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["r3_1"] call tacbft_bft_fnc_clearTrack
 *
 * Public: Yes
 */

params [["_id", "", [""]]];

if (_id isEqualTo "") exitWith {};
if (!isServer) exitWith {
    [QGVAR(clearReported), [_id]] call CBA_fnc_serverEvent;
};

GVAR(reported) = (missionNamespace getVariable [QGVAR(reported), []]) select {(_x select TRACK_ID) isNotEqualTo _id};
publicVariable QGVAR(reported);
GVAR(targetNumbers) = (missionNamespace getVariable [QGVAR(targetNumbers), []]) select {(_x select 0) isNotEqualTo _id};
publicVariable QGVAR(targetNumbers);
