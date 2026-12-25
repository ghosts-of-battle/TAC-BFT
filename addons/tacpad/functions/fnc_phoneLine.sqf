#include "script_component.hpp"
/*
 * Author: YonV
 * The message line of a list host's reader (FUNC(readerNetList), on a
 * channel; FUNC(readerThreadList), in a thread): a box to type in and SEND
 * (FUNC(readerLineSend); Enter in the box too, tacbft_atak_fnc_keyDown). The
 * words are kept as they are typed (GVAR(chatDraft)), so a redraw - new
 * traffic, a press elsewhere - puts them back in the new box.
 *
 * Arguments:
 * 0: Parent - the reader's content group <CONTROL>
 * 1: [x, y, width] <ARRAY>
 *
 * Return Value:
 * Y under the line <NUMBER>
 *
 * Example:
 * _y = [_root, [_x0, _y, _innerW]] call tacbft_tacpad_fnc_phoneLine
 *
 * Public: No
 */

params [["_root", controlNull, [controlNull]], ["_at", [0, 0, 0], [[]], 3]];

_at params ["_lx", "_ly", "_lw"];
if (isNull _root) exitWith {_ly};
private _oneH = LIST_ROW_ONE;

// SEND at the right, as wide as its word or CHAT_SEND_K of the line.
private _sendW = (([CHAT_WORD_SEND, true] call FUNC(textWidth)) + 2 * LIST_PAD_X) max (_lw * CHAT_SEND_K);
private _sendX = _lx + _lw - _sendW;
private _ground = +(["ground"] call FUNC(theme));
_ground set [3, 1];
[_root, [_sendX, _ly, _sendW, _oneH], ["accent"] call FUNC(theme)] call FUNC(drawFill);
[_root, [_sendX, _ly, _sendW, _oneH], CHAT_WORD_SEND, _ground, TEXT_BODY, true, "center", false, "", false] call FUNC(drawText);
[_root, [_sendX, _ly, _sendW, _oneH], {[] call FUNC(readerLineSend)}] call FUNC(drawHit);

// The box, made last in its rectangle (FUNC(readerInput)).
private _boxRect = [_lx, _ly, _sendX - LIST_PAD_X - _lx, _oneH];
[_root, _boxRect, ["surface"] call FUNC(theme)] call FUNC(drawFill);
[_root, _boxRect, ["line"] call FUNC(theme), RULE_THIN] call FUNC(drawFrame);
private _edit = [_root, _boxRect, ["ink"] call FUNC(theme)] call FUNC(readerInput);
_edit ctrlSetText GVAR(chatDraft);
_edit ctrlAddEventHandler ["KeyUp", {
    params ["_ctrl"];
    GVAR(chatDraft) = ctrlText _ctrl;
}];
_ly + _oneH
