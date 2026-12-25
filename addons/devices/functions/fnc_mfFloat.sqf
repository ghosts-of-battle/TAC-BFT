#include "script_component.hpp"
/*
 * Author: YonV
 * A piece that floats over MAP FIRST's map (docs/new/PLAN_ATAK_STYLE.md): a
 * group at the given place, made new each call - the one that had the name
 * before is deleted - and its body to draw into. Kept on the display by name.
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: Name <STRING>
 * 2: Place [x, y, w, h], screen coordinates <ARRAY>
 * 3: A body that scrolls, for content taller than the place <BOOL> (optional, default false)
 *
 * Return Value:
 * The body <CONTROL>
 *
 * Example:
 * [_display, "top", _rect] call tacbft_devices_fnc_mfFloat
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_name", "", [""]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_scroll", false, [false]]];

if (isNull _display) exitWith {controlNull};
private _floats = _display getVariable [QGVAR(mfFloats), createHashMap];
_display setVariable [QGVAR(mfFloats), _floats];
ctrlDelete ((_floats getOrDefault [_name, [controlNull]]) # 0);

private _group = _display ctrlCreate [QEGVAR(tacpad,panel), -1];
_group ctrlSetPosition _rect;
_group ctrlCommit 0;
private _body = _display ctrlCreate [[QEGVAR(tacpad,bodyPlain), QEGVAR(tacpad,body)] select _scroll, -1, _group];
_body ctrlSetPosition [0, 0, _rect # 2, _rect # 3];
_body ctrlCommit 0;
_floats set [_name, [_group, _body]];
_body
