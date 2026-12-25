#include "script_component.hpp"
/*
 * Author: YonV
 * Whether this player may read a group's tracks: the group's tracker is on and
 * one of the player's codes is in what the group transmits. Your own group
 * always passes. A logged-in admin in god view reads every group.
 *
 * The same code match as FUNC(draw).
 *
 * Arguments:
 * 0: Group <GROUP>
 * 1: The viewer's codes, decrypt plus encrypt (optional, computed when empty) <ARRAY>
 * 2: God view (optional, default false) <BOOL>
 *
 * Return Value:
 * May read <BOOL>
 *
 * Example:
 * [group _unit] call tacbft_bft_fnc_canRead
 *
 * Public: No
 */

params [["_group", grpNull, [grpNull]], ["_myCodes", [], [[]]], ["_godView", false, [false]]];

if (isNull _group) exitWith {false};
if (_godView) exitWith {true};

private _playerGroup = group ACE_player;
if (_group isEqualTo _playerGroup) exitWith {true};
if !(_group getVariable [QGVAR(visible), GVAR(autoEnable) > 0]) exitWith {false};

if (_myCodes isEqualTo []) then {
    _myCodes = (_playerGroup getVariable [QGVAR(decryptCodes), []]) +
        (_playerGroup getVariable [QGVAR(encryptCodes), [str side _playerGroup]]);
};
private _theirCodes = _group getVariable [QGVAR(encryptCodes), [str side _group]];
(_myCodes arrayIntersect _theirCodes) isNotEqualTo []
