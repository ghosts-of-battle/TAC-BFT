#include "script_component.hpp"
/*
 * Author: YonV
 * Adds a provider to the radial menu (docs/new/PLAN_ATAK_STYLE.md, step 2).
 * Any addon, TAC-BFT's or another mod's, adds its targets and items this way.
 *
 * A TARGET provider is called with [map, screen point, world point] and answers
 * what the press landed on, or [] for nothing of its own: a hashmap with
 * "kind" (its own word, e.g. "track"), "target" (its data), "title" and
 * "lines" (the tapped-point box's name and its own lines, under the grid,
 * height and range the wheel adds), "at" (what the box measures to - an
 * object, or [x, y]; default the press) and "details" when a details drawer
 * should show more lines than the box. The lowest order asks first; the first
 * answer wins. Nothing claimed is a point on the map, kind "point".
 *
 * An ITEM provider is called with [context] - the context hashmap: "map",
 * "screen", "pos", "kind", "target", "title", "lines" - and answers its items,
 * each [label, code, enabled, danger, icon]: code is called with [context]
 * when the item is pressed; a disabled item shows faded and does nothing;
 * danger tints the item's icon in the bad colour (DELETE); icon is optional, a
 * texture path for the segment's white line icon - without it the wheel picks
 * one by label (RADIAL_ICONS), else a plain one. The label is the segment's
 * name, shown while the mouse is on it. Items are listed by provider order.
 *
 * Arguments:
 * 0: Provider id, one per provider <STRING>
 * 1: Code <CODE>
 * 2: "target" or "items" <STRING> (optional, default "items")
 * 3: Order <NUMBER> (optional, default RADIAL_ORDER_DEFAULT)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["bft", {...}, "target", 10] call tacbft_tacpad_fnc_registerRadial
 *
 * Public: Yes
 */

params [["_id", "", [""]], ["_code", {}, [{}]], ["_role", "items", [""]], ["_order", RADIAL_ORDER_DEFAULT, [0]]];

if (_id isEqualTo "") exitWith {};
if (isNil QGVAR(radialTargetProviders)) then {GVAR(radialTargetProviders) = createHashMap};
if (isNil QGVAR(radialItemProviders)) then {GVAR(radialItemProviders) = createHashMap};

([GVAR(radialItemProviders), GVAR(radialTargetProviders)] select (_role isEqualTo "target")) set [_id, [_order, _code]];
