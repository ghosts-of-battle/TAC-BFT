#include "script_component.hpp"
/*
 * Author: YonV
 * A list host's card preview (FUNC(composeCard)) as tall as its text again,
 * after a keystroke rewrote it: the preview grows or shrinks (never under the
 * lines it was drawn with), and what stands under it moves with it - the
 * card's foot, the card itself, and SEND and its line under the card
 * (FUNC(composePane)). No redraw, so the box being typed in keeps the focus.
 * Off a list host the preview has a fixed column and this does nothing.
 *
 * Arguments:
 * 0: The preview <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_pv] call tacbft_tacpad_fnc_composePreviewFit
 *
 * Public: No
 */

params [["_pv", controlNull, [controlNull]]];

if (!HOST_LIST || {isNull _pv}) exitWith {};
private _card = ctrlParentControlsGroup _pv;
if (isNull _card) exitWith {};
private _root = ctrlParentControlsGroup _card;

(ctrlPosition _pv) params ["", "_pvY", "", "_was"];
private _now = (ctrlTextHeight _pv) max (_pv getVariable [QGVAR(previewMinH), _was]);
private _step = _now - _was;
if (abs _step < pixelH) exitWith {};

_pv ctrlSetPositionH _now;
_pv ctrlCommit 0;

// Everything in a group that starts at or under a line moves by the step.
private _display = ctrlParent _pv;
private _fnc_shift = {
    params ["_group", "_from", ["_skip", controlNull]];
    {
        private _y0 = (ctrlPosition _x) select 1;
        if (_x isNotEqualTo _skip && {_y0 >= _from - pixelH}) then {
            _x ctrlSetPositionY (_y0 + _step);
            _x ctrlCommit 0;
        };
    } forEach ((allControls _display) select {(ctrlParentControlsGroup _x) isEqualTo _group});
};

[_card, _pvY + _was, _pv] call _fnc_shift;
(ctrlPosition _card) params ["", "_cardY", "", "_cardH"];
_card ctrlSetPositionH (_cardH + _step);
_card ctrlCommit 0;
if (!isNull _root) then {[_root, _cardY + _cardH] call _fnc_shift};
