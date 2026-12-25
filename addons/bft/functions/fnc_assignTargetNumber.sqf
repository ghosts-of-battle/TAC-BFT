#include "script_component.hpp"
/*
 * Author: YonV
 * Gives a track a target number: the caller's squad abbreviation, a dash and
 * the lowest digit 1-9 that squad is not using, for example "NMD-3"
 * (DESIGN_BFT_UI.md section 9). With all nine in use the oldest is recycled.
 * A track that already holds a live number keeps it. A number lasts
 * targetNumberLife minutes, then is free again; the enemy marker stays.
 *
 * Synced: a client hands it to the server, which keeps the list
 * (tacbft_bft_targetNumbers), broadcasts it and raises the global CBA event
 * tacbft_bft_targetNumberAssigned [track id, label].
 *
 * Arguments:
 * 0: Track id <STRING>
 * 1: Squad abbreviation (optional; the caller's own squad) <STRING>
 *
 * Return Value:
 * The label on the server; "" on a client, where it arrives with the broadcast <STRING>
 *
 * Example:
 * ["r3_1"] call tacbft_bft_fnc_assignTargetNumber
 *
 * Public: Yes
 */

params [["_id", "", [""]], ["_abbrev", "", [""]]];

if (_id isEqualTo "") exitWith {""};
if (_abbrev isEqualTo "" && {hasInterface}) then {_abbrev = [group ACE_player] call FUNC(squadAbbrev)};
if (_abbrev isEqualTo "") then {_abbrev = TN_ABBREV_FALLBACK};

if (!isServer) exitWith {
    [QGVAR(assignNumber), [_id, _abbrev]] call CBA_fnc_serverEvent;
    ""
};

private _now = CBA_missionTime;
private _life = GVAR(targetNumberLife) * SECONDS_PER_MINUTE;
// [track id, label, assigned at, abbreviation, digit]
private _numbers = (missionNamespace getVariable [QGVAR(targetNumbers), []]) select {_now - (_x select 2) < _life};

private _held = _numbers findIf {(_x select 0) isEqualTo _id};
if (_held >= 0) exitWith {(_numbers select _held) select 1};

private _mine = _numbers select {(_x select 3) isEqualTo _abbrev};
private _used = _mine apply {_x select 4};
private _digit = -1;
for "_d" from 1 to TN_DIGITS do {
    if !(_d in _used) exitWith {_digit = _d};
};
if (_digit < 0) then {
    // [assigned at, index] - the oldest first
    private _order = [];
    {_order pushBack [_x select 2, _forEachIndex]} forEach _mine;
    _order sort true;
    private _recycled = _mine select ((_order select 0) select 1);
    _digit = _recycled select 4;
    _numbers = _numbers - [_recycled];
};

private _label = format ["%1-%2", _abbrev, _digit];
_numbers pushBack [_id, _label, _now, _abbrev, _digit];
GVAR(targetNumbers) = _numbers;
publicVariable QGVAR(targetNumbers);
[QGVAR(targetNumberAssigned), [_id, _label]] call CBA_fnc_globalEvent;
_label
