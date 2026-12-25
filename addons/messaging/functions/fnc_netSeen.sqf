#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a man sees a named net on his rail (user, 2026-12-24): MEDICAL and
 * MIST for medics only - the ACE medic class or the medic trait (the medic app's
 * test when it is loaded); C2 and the nets under it for group leaders only;
 * every other net, MEDEVAC among them, for everyone. A leader tag of the
 * unit's own waits on TAC//UNIT.
 * Like FUNC(railNets), what to DRAW, not a permission check.
 *
 * Arguments:
 * 0: The man <OBJECT>
 * 1: Net name, as the nets list spells it <STRING>
 *
 * Return Value:
 * Shown to him <BOOL>
 *
 * Example:
 * [player, "MEDICAL.mist"] call tacbft_messaging_fnc_netSeen
 *
 * Public: Yes
 */

params [["_unit", objNull, [objNull]], ["_net", "", [""]]];

private _name = toUpper _net;
private _top = (_name splitString NET_SUB_SEP) param [0, ""];
if (_name in NET_MEDIC_ONLY) exitWith {
    if (!isNil QEFUNC(app_medic,isMedic)) exitWith {[_unit] call EFUNC(app_medic,isMedic)};
    (_unit getVariable [ACE_MEDIC_CLASS_VAR, 0]) > 0 || {_unit getUnitTrait "Medic"}
};
if (_top in NET_LEADERS_ONLY) exitWith {leader group _unit isEqualTo _unit};
true
