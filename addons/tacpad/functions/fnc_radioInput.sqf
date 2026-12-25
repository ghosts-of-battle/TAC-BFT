#include "script_component.hpp"
/*
 * Author: YonV
 * A box on the radio board to type a value in. Enter sends it
 * (FUNC(radioPress)); a button beside it can send it too - hang the box on the
 * button as QGVAR(radioBox).
 *
 * Arguments:
 * 0: Board body <CONTROL>
 * 1: Position [x, y, w, h] <ARRAY>
 * 2: Text in the box <STRING>
 * 3: Tooltip <STRING>
 * 4: What the value is for, as FUNC(radioPress) takes it <STRING>
 * 5: Radio id <ANY>
 *
 * Return Value:
 * The box <CONTROL>
 *
 * Example:
 * [_body, _rect, "", "A name", "save", ""] call tacbft_tacpad_fnc_radioInput
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_text", "", [""]], ["_tip", "", [""]], ["_what", "", [""]], "_id"];

([] call FUNC(theme)) params ["", "_ink", "", "_line"];

private _box = (ctrlParent _body) ctrlCreate [QGVAR(input), -1, _body];
_box ctrlSetPosition _rect;
_box ctrlSetFontHeight ([] call FUNC(fontH));
_box ctrlSetTextColor _ink;
_box ctrlSetText _text;
_box ctrlSetTooltip _tip;
_box ctrlCommit 0;
_box setVariable [QGVAR(radioPress), [_what, _id]];
[_body, _rect, _line, RULE_THIN] call FUNC(drawFrame);

_box ctrlAddEventHandler ["KeyDown", {
    params ["_box", "_key"];
    if !(_key in [READER_KEY_ENTER, READER_KEY_NUM_ENTER]) exitWith {false};
    ((_box getVariable [QGVAR(radioPress), []]) + [ctrlText _box]) call FUNC(radioPress);
    true
}];
_box
