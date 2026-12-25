#include "script_component.hpp"
/*
 * Author: YonV
 * An app's layer on the map while it is open as a pane in MAP FIRST
 * (docs/new/PLAN_ATAK_STYLE.md step 15). The code is called every map frame
 * while the app is the open one, with [map], and answers a list of things to
 * draw; the host draws them (devices: tacbft_devices_fnc_mfPaneDraw):
 *
 *   ["pick", at, label]                 the picked row: ringed in the accent,
 *                                       its label and range and bearing from you
 *   ["mark", at, label, rgba]           a mark: a dot and its label
 *   ["line", from, to, rgba]            a line
 *   ["circle", at, radius m, rgba]      a ring on the ground (an impact ring)
 *
 * "at", "from" and "to" are a position or an object (followed as it moves).
 * Another mod's app registers the same way.
 *
 * Arguments:
 * 0: App id <STRING>
 * 1: Code <CODE>
 *
 * Return Value:
 * Registered <BOOL>
 *
 * Example:
 * ["squad", {[["pick", _unit, name _unit]]}] call tacbft_tacpad_fnc_registerPaneLayer
 *
 * Public: Yes
 */

params [["_app", "", [""]], ["_code", {}, [{}]]];

if (_app isEqualTo "" || {_code isEqualTo {}}) exitWith {false};
GVAR(paneLayers) set [_app, _code];
true
