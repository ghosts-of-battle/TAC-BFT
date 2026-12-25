#include "script_component.hpp"
/*
 * Author: YonV
 * One button of the BFT page: outlined, or filled in the accent when it is
 * the chosen value.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Position [x, y, w, h] <ARRAY>
 * 2: Label <STRING>
 * 3: Chosen <BOOL>
 * 4: Called with [control] when pressed <CODE>
 * 5: Data, kept on the button as tacbft_bft_data <ANY>
 *
 * Return Value:
 * The button <CONTROL>
 *
 * Example:
 * [_body, _rect, "ALL", true, {}, 0] call tacbft_bft_fnc_appButton
 *
 * Public: No
 */

params [
    ["_parent", controlNull, [controlNull]],
    ["_pos", [0, 0, 0, 0], [[]], 4],
    ["_label", "", [""]],
    ["_chosen", false, [false]],
    ["_handler", {}, [{}]],
    ["_data", 0]
];

if (isNull _parent) exitWith {controlNull};

private _ground = ["ground"] call EFUNC(tacpad,theme);
private _ink = ["ink"] call EFUNC(tacpad,theme);
if (_chosen) then {
    [_parent, _pos, ["accent"] call EFUNC(tacpad,theme)] call EFUNC(tacpad,drawFill);
    [_parent, _pos, _label, _ground, TEXT_LABEL, true, "center", true] call EFUNC(tacpad,drawText);
} else {
    [_parent, _pos, _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
    [_parent, _pos, _label, _ink, TEXT_LABEL, true, "center", true] call EFUNC(tacpad,drawText);
};
private _hit = [_parent, _pos, _handler] call EFUNC(tacpad,drawHit);
_hit setVariable [QGVAR(data), _data];
_hit
