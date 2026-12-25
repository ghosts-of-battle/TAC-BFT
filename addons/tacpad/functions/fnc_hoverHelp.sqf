#include "script_component.hpp"
/*
 * Author: YonV
 * Gives a control help text that shows when the mouse rests on it for
 * HELP_WAIT seconds (user, 2026-12-24: buttons and icons, "hovering over it for
 * more than 2 or 3 seconds causes helper text"). Called again, it only changes
 * the text. Code in place of the text is called with [control] when the help
 * shows and gives the text then, for help that must say what is true now.
 *
 * Arguments:
 * 0: Control <CONTROL>
 * 1: Text, "" for none, or code giving it <STRING, CODE>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_button, "F3: LAYERS"] call tacbft_tacpad_fnc_hoverHelp
 *
 * Public: Yes
 */

params [["_ctrl", controlNull, [controlNull]], ["_text", "", ["", {}]]];

if (isNull _ctrl) exitWith {};
_ctrl setVariable [QGVAR(helpText), _text];
if (_ctrl getVariable [QGVAR(helpOn), false]) exitWith {};
_ctrl setVariable [QGVAR(helpOn), true];

_ctrl ctrlAddEventHandler ["MouseEnter", {
    params ["_ctrl"];
    private _display = ctrlParent _ctrl;
    _display setVariable [QGVAR(helpWaiting), _ctrl];
    [{
        params ["_ctrl"];
        if (isNull _ctrl) exitWith {};
        private _display = ctrlParent _ctrl;
        if ((_display getVariable [QGVAR(helpWaiting), controlNull]) isNotEqualTo _ctrl) exitWith {};
        private _text = _ctrl getVariable [QGVAR(helpText), ""];
        if (_text isEqualType {}) then {_text = [_ctrl] call _text};
        if !(_text isEqualType "") then {_text = ""};
        [_display, _text] call FUNC(helpShow);
    }, [_ctrl], HELP_WAIT] call CBA_fnc_waitAndExecute;
}];
_ctrl ctrlAddEventHandler ["MouseExit", {
    params ["_ctrl"];
    [ctrlParent _ctrl] call FUNC(helpHide);
}];
