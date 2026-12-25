#include "script_component.hpp"
/*
 * Author: YonV
 * Sends a list host's message line (FUNC(phoneLine)) - SEND, or Enter in the
 * line (the ATAK's keys, tacbft_atak_fnc_keyDown): the words as a free-text
 * message, a reply in the picked thread (GVAR(readerThread)) when one is open,
 * else a new message on the picked channel (GVAR(readerNet)); ALL is a view
 * and takes none. TAC//MSG's own send (EFUNC(messaging,submit)); a refusal is
 * said and the words stay in the line.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [] call tacbft_tacpad_fnc_readerLineSend
 *
 * Public: No
 */

private _display = uiNamespace getVariable [QGVAR(reader), displayNull];
if (isNull _display || {isNil QEFUNC(messaging,submit)}) exitWith {false};
private _edit = _display displayCtrl IDC_RD_INPUT;
private _text = trim ([GVAR(chatDraft), ctrlText _edit] select !isNull _edit);
if (_text isEqualTo "") exitWith {false};

private _key = ((["freetext"] call EFUNC(messaging,template)) getOrDefault ["order", []]) param [0, CHAT_FREE_KEY];
private _result = switch (true) do {
    case (GVAR(readerThread) isNotEqualTo ""): {
        ["freetext", [[_key, _text]], [], GVAR(readerThread)] call EFUNC(messaging,submit)
    };
    case (GVAR(readerNet) isEqualTo READER_NET_ALL): {[false, PHONE_WORD_NO_SEND]};
    default {
        ["freetext", [[_key, _text]], [[GVAR(readerNet), true] call FUNC(netBox)]] call EFUNC(messaging,submit)
    };
};
if (isNil "_result" || {!(_result isEqualType [])}) then {_result = [true]};
_result params [["_sent", true], ["_why", ""]];
if (!_sent) exitWith {
    if (!isNil QEFUNC(notify,notify)) then {[CHAT_NOTE_TITLE, _why] call EFUNC(notify,notify)};
    false
};
GVAR(chatDraft) = "";
if (!isNull _edit) then {_edit ctrlSetText ""};
{[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
true
