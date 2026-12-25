#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a man reads wounded, and whether there is no RF link to him: the two
 * tests behind the squad list's "+" and no-link flags (FUNC(overlaySquad)) and
 * behind the same marks on the walking view's map (FUNC(overlayMarks)), kept
 * in one place so the list and the map never disagree.
 *
 * WOUNDED: ACE's bleeding or unconscious state, or vanilla damage where ACE
 * medical is absent.
 *
 * NO LINK: a player's RF nodes carry his UID between underscores (the
 * adapters' "<mod>_<uid>_<kind>" ids), so he is linked when any node the
 * player reaches carries it. Only for another player, and only while the
 * player has RF nodes of his own - an AI or a mission without RF is unknown,
 * not unlinked.
 *
 * Arguments:
 * 0: The man <OBJECT>
 * 1: RF summary from FUNC(overlayRf) <HASHMAP>
 *
 * Return Value:
 * [wounded <BOOL>, no link <BOOL>] <ARRAY>
 *
 * Example:
 * ([_man, tacbft_devices_overlayRf] call tacbft_devices_fnc_overlayMemberFlags) params ["_wounded", "_noLink"]
 *
 * Public: No
 */

params [["_man", objNull, [objNull]], ["_rf", createHashMap, [createHashMap]]];

private _wounded = lifeState _man isEqualTo "INCAPACITATED"
    || {_man getVariable ["ace_isUnconscious", false]}
    || {(_man getVariable ["ace_medical_woundBleeding", 0]) > 0}
    || {damage _man > WOUNDED_DAMAGE};

private _noLink = false;
private _unit = call CBA_fnc_currentUnit;
private _haveRf = (_rf getOrDefault ["nodes", []]) isNotEqualTo [];
private _uid = getPlayerUID _man;
if (_haveRf && _man isNotEqualTo _unit && _uid isNotEqualTo "" && {isPlayer _man}) then {
    private _tag = format ["_%1_", _uid];
    _noLink = ((_rf getOrDefault ["peers", []]) findIf {_tag in _x}) < 0;
};

[_wounded, _noLink]
