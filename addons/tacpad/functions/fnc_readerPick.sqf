#include "script_component.hpp"
/*
 * Author: YonV
 * Opens a thread in a list host's reader - a press in MESSAGES
 * (FUNC(readerThreads)), or up / down on the device (FUNC(chatKey)): the
 * tablet's row press (FUNC(readerRow)) - the thread picked, fetched (which
 * marks it read), and the reader drawn again; once more when the fetch is in.
 * The message line starts empty on another thread.
 *
 * Arguments:
 * 0: Thread id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["T12"] call tacbft_tacpad_fnc_readerPick
 *
 * Public: No
 */

params [["_id", "", [""]]];

if (_id isEqualTo "") exitWith {};
if (_id isNotEqualTo GVAR(readerThread)) then {GVAR(chatDraft) = ""};
GVAR(readerThread) = _id;
// A drop-down belongs to the thread it was opened on.
GVAR(readerMarkers) = false;
[_id, {{[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame}] call EFUNC(messaging,open);
{[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
