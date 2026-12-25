#include "script_component.hpp"
/*
 * Author: YonV
 * The device's arrow keys on a list host's TAC//MSG (FUNC(readerPhone); the
 * ATAK's and the NGBM handheld's big screen's keys, tacbft_atak_fnc_fkey and
 * tacbft_atak_fnc_bmsKey; "Up / Down move the pick"):
 *
 *     up / down     the thread before / after in MESSAGES, opened
 *                   (FUNC(readerPick)); from none, the newest or the oldest
 *     left / right  the channel before / after in CHANNELS
 *
 * While a message is written the arrows do nothing here, so they cannot step
 * off the card being filled in.
 *
 * Arguments:
 * 0: "up", "down", "left" or "right" <STRING>
 *
 * Return Value:
 * Handled - false with no reader up on a list host <BOOL>
 *
 * Example:
 * ["down"] call tacbft_tacpad_fnc_chatKey
 *
 * Public: Yes
 */

params [["_key", "", [""]]];

if (!HOST_LIST || {isNull (uiNamespace getVariable [QGVAR(reader), displayNull])}) exitWith {false};
if (GVAR(composeOn)) exitWith {true};
private _step = [1, -1] select (_key in ["up", "left"]);

switch (_key) do {
    case "up";
    case "down": {
        private _ids = (([] call FUNC(readerThreadRows)) # 1) apply {_x getOrDefault ["threadId", ""]};
        if (_ids isEqualTo []) exitWith {true};
        private _at = _ids find GVAR(readerThread);
        _at = [(_at + _step) max 0 min (count _ids - 1), [count _ids - 1, 0] select (_step > 0)] select (_at < 0);
        [_ids # _at] call FUNC(readerPick);
        true
    };
    case "left";
    case "right": {
        private _nets = (([] call FUNC(chatRows)) apply {_x # 0}) + [READER_NET_ALL];
        private _at = ((_nets find GVAR(readerNet)) max 0) + _step;
        GVAR(readerNet) = _nets select ((_at + count _nets) mod count _nets);
        GVAR(readerThread) = "";
        GVAR(chatDraft) = "";
        {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
        true
    };
    default {false};
};
