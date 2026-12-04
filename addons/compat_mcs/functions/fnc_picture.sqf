#include "script_component.hpp"
/*
 * Author: YonV
 * Client: the MCS air picture for the player's side, the one our map layer
 * (FUNC(mapDraw)) and the DRONES and EW apps read. Read the way MCS's own
 * command post reads it (mcs_fnc_cpTracks), from MCS's public state and its
 * own functions:
 *
 *   command posts  every Land_MCS_CommandPost_F standing. MCS gives a post no
 *                  side - its map shows whoever looks at it - so every post is
 *                  listed.
 *   masts          the mast containers of the side's network, or nobody's yet
 *                  (mcs_net "" or the side's name): on the air or not
 *                  (mcs_fnc_mastActive), their range (mcs_fnc_jamRange), name
 *   tracks         every drone in the air a mast on the air sees: within
 *                  mcs_radarRange of its head (mcs_fnc_mastPos) with a clear
 *                  line (mcs_fnc_pathLoss under mcs_radarLoss), with MCS's
 *                  friend-or-foe (mcs_fnc_droneIff), its jam state
 *                  (FUNC(droneJam)), the mast that sees it, its frequency
 *                  (FUNC(droneFreq)) and MCS's track number (mcs_track)
 *
 * Kept for PICTURE_CACHE_S, so every reader in a frame gets the same answer.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [posts [OBJECT, ...],
 *  masts [[mast, on air, range m, name], ...],
 *  tracks [[drone, iff, jam state, mast, MHz, track number], ...]] <ARRAY>
 *
 * Example:
 * ([] call tacbft_compat_mcs_fnc_picture) params ["_posts", "_masts", "_tracks"]
 *
 * Public: Yes
 */

if (!hasInterface) exitWith {[[], [], []]};
if (time - GVAR(pictureAt) < PICTURE_CACHE_S) exitWith {GVAR(picture)};
GVAR(pictureAt) = time;

private _side = str side group player;
private _range = missionNamespace getVariable ["mcs_radarRange", 0];
private _loss = missionNamespace getVariable ["mcs_radarLoss", 0];

private _posts = (entities [[CLASS_CP], [], false, true]) select {alive _x};

private _masts = ((missionNamespace getVariable ["mcs_radars", []]) select {
    !isNull _x && {alive _x} && {(_x getVariable ["mcs_net", ""]) in ["", _side]}
}) apply {
    [_x, [_x] call mcs_fnc_mastActive, [_x] call mcs_fnc_jamRange, _x getVariable ["mcs_callsign", ""]]
};

private _seen = [];
private _tracks = [];
{
    _x params ["_m", "_on"];
    if (!_on) then {continue};
    private _from = [_m] call mcs_fnc_mastPos;
    {
        if (_x in _seen || {!alive _x} || {isTouchingGround _x} || {!([_x] call mcs_fnc_isDrone)}) then {continue};
        if (([_from, getPosASL _x, _m, _x] call mcs_fnc_pathLoss) >= _loss) then {continue};
        _seen pushBack _x;
        _tracks pushBack [
            _x,
            [_side, _x] call mcs_fnc_droneIff,
            ([_x] call FUNC(droneJam)) select 0,
            _m,
            [_x] call FUNC(droneFreq),
            _x getVariable ["mcs_track", 0]
        ];
    } forEach ((ASLToAGL _from) nearEntities [["Air"], _range]);
} forEach _masts;

GVAR(picture) = [_posts, _masts, _tracks];
GVAR(picture)
