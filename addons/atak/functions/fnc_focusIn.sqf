#include "script_component.hpp"
/*
 * Author: YonV
 * Puts the full screen's focus into what was just drawn, unless it is in there
 * already (a text box the draw focused keeps it).
 *
 * THE PRESSED BUTTON GOES WITH THE REDRAW. A menu tile closes the menu it is
 * on, a pick in a pane draws the pane again, and the button that had the
 * focus is deleted. The engine hands the focus to another control and draws
 * that one on top (the reader's blank pane, user 2026-12-13, tacbft_tacpad
 * fnc_readerGround): a pane's ground left with it covers the pane's rows -
 * "it just goes to a blank screen", "a gray screen" (user, 2026-12-24). Not
 * checked in game which control the engine picks; this leaves it no choice.
 *
 * Arguments:
 * 0: The full screen <DISPLAY>
 * 1: The pane's group, or its body <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, _body] call tacbft_atak_fnc_focusIn
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_group", controlNull, [controlNull]]];

if (isNull _display || {isNull _group}) exitWith {};
private _focus = focusedCtrl _display;
while {!isNull _focus && _focus isNotEqualTo _group} do {
    _focus = ctrlParentControlsGroup _focus;
};
if (isNull _focus) then {ctrlSetFocus _group};
