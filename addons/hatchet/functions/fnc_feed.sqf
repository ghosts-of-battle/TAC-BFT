#include "script_component.hpp"
/*
 * Author: YonV
 * The BFT on the cockpit's map page. Hatchet draws the targets the side's sensors
 * report; the live friendly tracks are reported as those, and taken back when a
 * track goes stale, the link is denied or the player leaves the cockpit.
 *
 * Not with cTab loaded: Hatchet then feeds the page from cTab itself, and clears
 * what others reported.
 *
 * Arguments:
 * 0: The aircraft, objNull to take everything back <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_vehicle] call tacbft_hatchet_fnc_feed
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]]];

private _side = side group player;
private _now = [];
if (!isNull _vehicle && {isNil "cTabBFTmembers"} && {(([] call EFUNC(bft,linkState)) # 0) isNotEqualTo LINK_DENIED}) then {
    {
        _x params ["_record", "_state"];
        private _object = _record # REC_OBJECT;
        if (_state isNotEqualTo STATE_LIVE || {isNull _object}) then {continue};
        _object = vehicle _object;
        if (_object isNotEqualTo _vehicle) then {_now pushBackUnique _object};
    } forEach (["", KINDS_FRIENDLY] call EFUNC(bft,getTracks));
};

{
    if (isNull _x) then {continue};
    _side reportRemoteTarget [_x, -1];
    _x confirmSensorTarget [_side, false];
} forEach (GVAR(fed) - _now);
{
    _side reportRemoteTarget [_x, GVAR(feedEvery) + FEED_MARGIN];
    _x confirmSensorTarget [_side, true];
} forEach _now;
GVAR(fed) = _now;
