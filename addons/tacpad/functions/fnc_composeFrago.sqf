#include "script_component.hpp"
/*
 * Author: YonV
 * FRAGO in a thread (docs/DESIGN_MESSAGE_TEMPLATES.md, 2026-11-09: "it opens
 * the thread's current tasking template with the last values filled in. You
 * change what changes; the card it makes shows only the changed lines, old
 * value and new. One added line: reason, optional."). The composer opens on
 * the thread's current order (EFUNC(messaging,currentOrder) over the cached
 * bodies - the last tasking card with every FRAGO since laid over), its values
 * in; GVAR(composeFrago) holds [card id, the values it opened with], which
 * FUNC(composeCard) marks the changed lines against and FUNC(composeSend)
 * turns into the FRAGO card's payload (FUNC(composeFragoPayload)). Every
 * opener of the FRAGO card ends here (FUNC(composeOpen), the picker).
 *
 * Arguments:
 * 0: Thread id <STRING>
 * 1: Already asked the server for it - open on what is there <BOOL> (optional, default false)
 *
 * Return Value:
 * Opened <BOOL>
 *
 * Example:
 * ["T0004"] call tacbft_tacpad_fnc_composeFrago
 *
 * Public: No
 */

params [["_threadId", "", [""]], ["_fetched", false, [false]]];

if (_threadId isEqualTo "" || isNil QEFUNC(messaging,currentOrder)) exitWith {false};

private _cached = (missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [_threadId, []];
// NOT FETCHED YET (2026-11-10: "i could not send a frago"): a thread this
// machine has not opened - a FRAGO off the ask keys or a tile before the
// bodies came - has no bodies here, so no order. It is asked for, and the
// FRAGO opens once it is in (FRAGO_FETCH_WAIT s).
if (!_fetched && {(_cached param [1, []]) isEqualTo []}) exitWith {
    [_threadId, {{[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame}] call EFUNC(messaging,open);
    [
        {(((missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [_this, []]) param [1, []]) isNotEqualTo []},
        {[_this, true] call FUNC(composeFrago)},
        _threadId,
        FRAGO_FETCH_WAIT,
        {[_this, true] call FUNC(composeFrago)}
    ] call CBA_fnc_waitUntilAndExecute;
    true
};
private _bodies = (_cached param [1, []]) apply {
    if (_x isEqualType []) then {createHashMapFromArray _x} else {_x}
};
([_bodies] call EFUNC(messaging,currentOrder)) params ["_cardId", "_payload"];
// Said on the pane as well (2026-11-10): the popup is drawn behind the tablet.
if (_cardId isEqualTo "") exitWith {
    INFO_3("composeFrago: %1 - no order in %2 cached message(s)%3",_threadId,count _bodies,[ARR_2("",", after the fetch")] select _fetched);
    ["FRAGO", FRAGO_NO_ORDER, "high"] call EFUNC(messaging,notify);
    GVAR(composeError) = format [NOT_SENT_LINE, FRAGO_NO_ORDER];
    {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
    false
};

private _opened = [_threadId, _cardId, false, "", _payload] call FUNC(composeOpen);
INFO_3("composeFrago: %1 - order '%2', composer opened %3",_threadId,_cardId,_opened);
if (!_opened) exitWith {false};

GVAR(composeFrago) = [_cardId, createHashMapFromArray _payload];
GVAR(composeNote) = format [FRAGO_NOTE, _threadId];
true
