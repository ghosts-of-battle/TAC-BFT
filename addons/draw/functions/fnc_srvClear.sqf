#include "script_component.hpp"
/*
 * Author: YonV
 * Server: an admin clears this mission's items (DESIGN_BFT_UI.md section 14,
 * "An admin action clears a mission's saved items"), their C2 measures with
 * them, and writes the empty store at once. Pressed in SETTINGS > MARKS
 * (FUNC(clearAll)).
 *
 * Arguments:
 * 0: Who sent it <OBJECT>
 *
 * Return Value:
 * Items cleared <NUMBER>
 *
 * Example:
 * [player] remoteExecCall ["tacbft_draw_fnc_srvClear", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (!isServer || {!([_unit] call EFUNC(common,senderIs))} || {isNull _unit}) exitWith {0};
if (([_unit] call EFUNC(bft,isAdmin)) isNotEqualTo true) exitWith {
    [NOTE_TITLE, "Only an admin clears the mission's drawings.", NOTE_WARN] remoteExecCall [QEFUNC(notify,notify), _unit];
    0
};
private _count = count GVAR(store);
{[_unit, _y, true] call FUNC(srvC2)} forEach GVAR(store);
GVAR(store) = createHashMap;
{[_x] call FUNC(srvPublish)} forEach [west, east, independent, civilian];
[true] call FUNC(srvSave);
INFO_2("draw: %1 cleared %2 items",name _unit,_count);
_count
