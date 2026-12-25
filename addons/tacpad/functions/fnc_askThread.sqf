#include "script_component.hpp"
/*
 * Author: YonV
 * Puts a thread's quick replies on the device keys, or takes them down
 * (docs/new/DESIGN_OS.md 9a: "a reply on a key, shown in the screen, sent with
 * one press"; from the walking MSG page, tacbft_devices_fnc_msgReply). The
 * replies are the tablet's quick tiles for that thread (FUNC(askItems),
 * FUNC(readerQuickTiles)), so the two never differ. The strip reads REPLY and
 * the thread's subject; F1-F4 are the replies, Shift + up / down page them;
 * one reply sent, the strip comes down (FUNC(askKey)).
 *
 * A thread whose bodies are not cached yet is fetched first
 * (tacbft_messaging_fnc_open); the strip goes up when they arrive. A thread
 * an asset's question already holds keeps that question.
 *
 * Arguments:
 * 0: Thread id, "" to take down the replies this put up <STRING>
 * 1: Subject, for the strip <STRING> (optional, default "")
 *
 * Return Value:
 * None
 *
 * Example:
 * ["T0007", "CONTACT NORTH"] call tacbft_tacpad_fnc_askThread
 *
 * Public: No
 */

params [["_threadId", "", [""]], ["_subject", "", [""]]];

if (!hasInterface) exitWith {};

// Down: only the replies this put up.
private _gone = false;
{
    if ((_y getOrDefault ["kind", ""]) isEqualTo ASK_MODE_THREAD && _x isNotEqualTo _threadId) then {
        GVAR(asks) deleteAt _x;
        _gone = true;
    };
} forEach +GVAR(asks);
if (_threadId isEqualTo "" || {_threadId in GVAR(asks)}) exitWith {
    if (_gone) then {[] call FUNC(askChanged)};
};
if (isNil QEFUNC(messaging,open)) exitWith {
    if (_gone) then {[] call FUNC(askChanged)};
};

private _fnc_up = {
    params ["_threadId", "_subject"];
    // An asset's question that came in meanwhile keeps the keys.
    if (_threadId in GVAR(asks)) exitWith {};
    GVAR(asks) set [_threadId, createHashMapFromArray [
        ["kind", ASK_MODE_THREAD],
        ["text", _subject],
        ["who", ASK_THREAD_WHO],
        ["flash", false],
        ["at", CBA_missionTime]
    ]];
    [] call FUNC(askChanged);
};

private _cache = missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap];
if (_threadId in _cache) exitWith {[_threadId, _subject] call _fnc_up};
if (_gone) then {[] call FUNC(askChanged)};
[_threadId, compile format ["[%1, %2] call %3", str _threadId, str _subject, _fnc_up]] call EFUNC(messaging,open);
