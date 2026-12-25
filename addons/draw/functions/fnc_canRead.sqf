#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a unit sees an item: his side, and he is on its layer (who[],
 * FUNC(channels)). Two ways (user, 2026-12-20: "leaders down and players send
 * up"): a leader's mark (FUNC(leads)) reaches everyone on the layer; anyone
 * else's reaches his own squad and the leaders on it. The man who placed it
 * always sees it.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Item <HASHMAP>
 *
 * Return Value:
 * Sees it <BOOL>
 *
 * Example:
 * [player, _item] call tacbft_draw_fnc_canRead
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_item", createHashMap, [createHashMap]]];

if (isNull _unit || {count _item isEqualTo 0}) exitWith {false};
private _channel = _item getOrDefault ["channel", ""];
if (_channel isEqualTo CHANNEL_MINE) exitWith {true};
if ((_item getOrDefault ["side", sideUnknown]) isNotEqualTo side group _unit) exitWith {false};
// by: [uid, name, squad, placed as a leader]; a mark from before 2026-12-20
// has no fourth and goes up.
(_item getOrDefault ["by", []]) params [["_uid", ""], "", ["_squad", ""], ["_lead", false]];
if (_uid isEqualTo getPlayerUID _unit) exitWith {true};
private _who = ([_channel] call FUNC(channel)) param [2, []];
if ((_who findIf {[_unit, _x, _squad] call FUNC(ruleMatch)}) < 0) exitWith {false};
_lead isEqualTo true
|| {(toUpper _squad) isEqualTo toUpper groupId group _unit}
|| {[_unit] call FUNC(leads)}
