#include "script_component.hpp"
/*
 * Author: YonV
 * Runs one of the mod's own apps on the ATAK, in the ATAK's pane (the tacpad
 * shell hosts them; FUNC(paneRect) places them). One window at a time: the
 * ATAK's own panel closes first.
 *
 *     chat      TAC//MSG, the tablet's reader laid out for this screen
 *               (tacbft_tacpad_fnc_readerPhone): channels, the channel's
 *               threads, the conversation or the thread, NEW, the composer,
 *               quick replies, a message line and SEND
 *     c2        TAC//C2, the squad view only (user, 2026-12-24: "in the ATAK,
 *               I only want it to be a squad view") - tacbft_c2_viewForced is
 *               "squad" while it shows, cleared when it closes (XEH_postInit)
 *     reports   a new message on the card picker
 *     timer     TAC//TIMER
 *
 * No CALL FOR FIRE or MEDEVAC tile (user, 2026-12-24: "That was never asked
 * for ... Those are supposed to be on the radial menu"): MSG ABOUT on the
 * radial has them.
 *
 * Arguments:
 * 0: The full screen <DISPLAY>
 * 1: App id (APPS) <STRING>
 *
 * Return Value:
 * Opened <BOOL>
 *
 * Example:
 * [_display, "timer"] call tacbft_atak_fnc_appRun
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_id", "", [""]]];

if (isNull _display) exitWith {false};
[_display, ""] call FUNC(panel);

private _messaging = !isNil QEFUNC(messaging,templateIds);
private _opened = switch (_id) do {
    case "c2": {
        missionNamespace setVariable [QEGVAR(c2,viewForced), C2_VIEW_SQUAD];
        private _ok = [APP_C2, [], true] call EFUNC(tacpad,openApp);
        if (!_ok) then {missionNamespace setVariable [QEGVAR(c2,viewForced), ""]};
        _ok
    };
    case "chat": {_messaging && {[] call EFUNC(tacpad,openReader)}};
    case "timer": {[APP_TIMER, [], true] call EFUNC(tacpad,openApp)};
    case "reports": {_messaging && {["", "", true] call EFUNC(tacpad,composeOpen)}};
    default {false};
};
if (isNil "_opened" || {!(_opened isEqualType true)}) then {_opened = false};
if (!_opened) then {
    [NOTE_TITLE, WORD_NONE] call EFUNC(notify,notify);
};
// Its button pressed again closes it (FUNC(press)).
GVAR(appOpen) = ["", _id] select _opened;
_opened
