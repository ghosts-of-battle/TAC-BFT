#include "script_component.hpp"
/*
 * Author: YonV
 * The radial wheel following the mouse (FUNC(radialOpen)): the segment under
 * it is lit, and its name shows in the tapped-point box's last row - faded
 * when it is disabled. Off the ring the row says how many actions there are.
 * An item with choices opens them (FUNC(radialSub)).
 * Called on the wheel's press control as the mouse moves and rests.
 *
 * Arguments:
 * 0: The wheel's press control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_hit] call tacbft_tacpad_fnc_radialHover
 *
 * Public: No
 */

params [["_hit", controlNull, [controlNull]]];

private _group = ctrlParentControlsGroup _hit;
if (isNull _group) exitWith {};
private _index = [_group] call FUNC(radialPick);
// RESTING ON ONE ACTION brings its help line after HELP_WAIT (user,
// 2026-12-24); moving to another takes it down and starts again.
if (_index isEqualTo (_group getVariable [QGVAR(radialHover), -1])) exitWith {
    if (_index < 0 || {_group getVariable [QGVAR(radialHelpShown), false]}) exitWith {};
    if (diag_tickTime - (_group getVariable [QGVAR(radialHoverAt), diag_tickTime]) < HELP_WAIT) exitWith {};
    _group setVariable [QGVAR(radialHelpShown), true];
    private _label = ((_group getVariable [QGVAR(radialItems), []]) param [_index, []]) param [0, ""];
    // Under the box's name row, not by the mouse, where it would cover the
    // next action round the ring.
    (ctrlPosition _group) params ["_gx", "_gy"];
    (ctrlPosition (_group getVariable [QGVAR(radialName), controlNull])) params [["_nx", 0], ["_ny", 0], "", ["_nh", 0]];
    [ctrlParent _group, (createHashMapFromArray RADIAL_HELP) getOrDefault [_label, ""], [_gx + _nx, _gy + _ny + _nh]] call FUNC(helpShow);
};
_group setVariable [QGVAR(radialHover), _index];
_group setVariable [QGVAR(radialHoverAt), diag_tickTime];
_group setVariable [QGVAR(radialHelpShown), false];
[ctrlParent _group] call FUNC(helpHide);
// AN ITEM WITH CHOICES opens them beside it (user, 2026-12-24: "mousing over
// that button should open up into a couple of choices"); another segment
// takes them down, the mouse off the ring on its way to them does not.
[_group, _index] call FUNC(radialSub);

private _items = _group getVariable [QGVAR(radialItems), []];
private _lit = _group getVariable [QGVAR(radialLit), controlNull];
private _name = _group getVariable [QGVAR(radialName), controlNull];

if (_index < 0) exitWith {
    _lit ctrlShow false;
    [_name, _group getVariable [QGVAR(radialIdle), ""], RADIAL_BOX_DIM, RADIAL_TEXT, false, "left", false, "", false] call FUNC(retext);
};

(_items # _index) params ["_label", "", "_enabled"];
_lit ctrlSetText format [RADIAL_LIT_FILE, RADIAL_ART_DIR, count _items, _index];
_lit ctrlShow true;
[_name, _label, [RADIAL_BOX_DIM, RADIAL_BOX_INK] select _enabled, RADIAL_TEXT, true, "left", false, "", false] call FUNC(retext);
