#include "script_component.hpp"
/*
 * Author: YonV
 * A quick-reply tile pressed under the opened thread (FUNC(readerQuickTiles)'s
 * tiles, drawn by FUNC(readerQuick) on the tablet and FUNC(readerThreadList)
 * on a list host). A card is filed as itself, so the thread's state still
 * moves; one with a line left to fill opens in the composer, on this thread; a
 * phrase is a free-text reply carrying the words on the tile.
 *
 * The tile carries QGVAR(quickAct), QGVAR(quickId), QGVAR(quickPayload),
 * QGVAR(quickText) and QGVAR(quickKey) (the free-text field).
 *
 * Arguments:
 * 0: The tile's press <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_ctrl] call tacbft_tacpad_fnc_readerTilePress
 *
 * Public: No
 */

params [["_ctrl", controlNull, [controlNull]]];

if (isNull _ctrl) exitWith {};
private _act = _ctrl getVariable [QGVAR(quickAct), ""];
private _id = _ctrl getVariable [QGVAR(quickId), ""];
private _payload = _ctrl getVariable [QGVAR(quickPayload), []];
// THE THREAD STAYS OPEN WITH THE REPLY IN IT (user, 2026-12-24: "why did it
// just make the message disappear? They should have just attached the message
// to the thread"), as a reply from the composer does (FUNC(composeSend)).
private _fnc_reopen = {
    [GVAR(readerThread), {{[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame}] call EFUNC(messaging,open);
};

switch (_act) do {
    case QUICK_FILE: {
        [_id, _payload, [], GVAR(readerThread)] call EFUNC(messaging,submit);
        call _fnc_reopen;
        if (GVAR(readerAdjust) isNotEqualTo []) then {
            GVAR(readerAdjust) = [];
            {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
        };
    };
    case QUICK_OPEN: {
        [GVAR(readerThread), _id] call FUNC(composeOpen);
    };
    case QUICK_PICK: {
        GVAR(readerAdjust) = [GVAR(readerThread), _payload param [0, ""]];
        {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
    };
    case QUICK_BACK: {
        GVAR(readerAdjust) = [];
        {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
    };
    // SEND SITREP on a TIC thread (user, 2026-11-02): the SITREP in
    // the composer, in this thread, its location and ACE state filled.
    case QUICK_SITREP: {
        [GVAR(readerThread)] call FUNC(sitrepAfterTic);
    };
    // A NEW TASK IN THE THREAD (2026-11-02): the asset's own card -
    // a new CAS REQUEST, a NEXT LIFT - in the composer, in this thread.
    case QUICK_TASK: {
        [GVAR(readerThread), _id] call FUNC(taskInThread);
    };
    // MY GRID: your grid as words (FUNC(myGrid)).
    case QUICK_GRID: {
        ["freetext", [[_ctrl getVariable [QGVAR(quickKey), ""], [] call FUNC(myGrid)]], [], GVAR(readerThread)] call EFUNC(messaging,submit);
        call _fnc_reopen;
    };
    default {
        ["freetext", [[_ctrl getVariable [QGVAR(quickKey), ""], _ctrl getVariable [QGVAR(quickText), ""]]], [], GVAR(readerThread)] call EFUNC(messaging,submit);
        call _fnc_reopen;
    };
};
