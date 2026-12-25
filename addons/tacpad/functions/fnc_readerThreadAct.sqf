#include "script_component.hpp"
/*
 * Author: YonV
 * A button on the opened thread (the tablet's FUNC(readerThreadView) and
 * FUNC(readerQuick), a list host's FUNC(readerThreadList)):
 *
 *     follow     NOTIFY: NET -> FOLLOWING -> MUTED, the thread's own override
 *                (EFUNC(messaging,follow)); the press carries QGVAR(followThread)
 *     pin        PIN TO MAP: the thread's anchor as a marker on this player's map
 *     ack        ACK: roger where the state takes it (QGVAR(ackTemplate)
 *                "roger"), else ROGER as free text
 *     template   + TEMPLATE: the composer on this thread
 *     grid       + GRID: your own grid into the reply box
 *     marker     + MARKER: the marker list opens or shuts (FUNC(readerMarkers))
 *
 * Arguments:
 * 0: Which <STRING>
 * 1: The button's press <CONTROL> (optional, default controlNull)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["pin"] call tacbft_tacpad_fnc_readerThreadAct
 *
 * Public: No
 */

params [["_act", "", [""]], ["_ctrl", controlNull, [controlNull]]];

switch (_act) do {
    case "follow": {
        private _th = _ctrl getVariable [QGVAR(followThread), ""];
        if (_th == "" || {isNil QEFUNC(messaging,follow)}) exitWith {};
        private _cur = (missionNamespace getVariable [QEGVAR(messaging,threadFollow), createHashMap]) getOrDefault [_th, -1];
        [_th, [0, 1, -1] select (_cur + 1)] call EFUNC(messaging,follow);
        {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
    };
    case "pin": {
        private _t = ((missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [GVAR(readerThread), []]) param [0, createHashMap];
        private _anchor = _t getOrDefault ["anchorPos", []];
        if (_anchor isEqualTo []) exitWith {
            ["READER", "This thread has no grid to pin.", "high"] call EFUNC(messaging,notify);
        };
        private _m = createMarkerLocal [format ["tacbft_reader_%1_%2", GVAR(readerThread), diag_frameNo], _anchor];
        _m setMarkerTypeLocal "mil_objective";
        _m setMarkerColorLocal "ColorRed";
        _m setMarkerTextLocal (_t getOrDefault ["subject", "THREAD"]);
        ["READER", "Pinned to your map.", "normal"] call EFUNC(messaging,notify);
    };
    case "ack": {
        if ((_ctrl getVariable [QGVAR(ackTemplate), ""]) == "roger") exitWith {
            ["roger", [], [], GVAR(readerThread)] call EFUNC(messaging,submit);
        };
        private _key = ((["freetext"] call EFUNC(messaging,template)) getOrDefault ["order", []]) param [0, "Text.A"];
        ["freetext", [[_key, "ROGER"]], [], GVAR(readerThread)] call EFUNC(messaging,submit);
    };
    case "template": {
        [GVAR(readerThread), "", true] call FUNC(composeOpen);
    };
    case "grid": {
        private _d = uiNamespace getVariable [QGVAR(reader), displayNull];
        if (isNull _d) exitWith {};
        private _box = _d displayCtrl IDC_RD_INPUT;
        private _at = getPosATL player;
        // At the player's own figures, tacbft_devices_gridDigits (tablet review
        // 2026-11-01, 2.7), through the devices' one grid formatter; the engine's
        // square where the devices are not loaded.
        private _grid = if (isNil QEFUNC(devices,overlayGrid)) then {mapGridPosition _at} else {[_at] call EFUNC(devices,overlayGrid)};
        _box ctrlSetText trim format ["%1 %2", trim (ctrlText _box), _grid];
        GVAR(chatDraft) = ctrlText _box;
        ctrlSetFocus _box;
    };
    case "marker": {
        GVAR(readerMarkers) = !GVAR(readerMarkers);
        {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
    };
};
