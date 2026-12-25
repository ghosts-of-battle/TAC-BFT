#include "script_component.hpp"
/*
 * Author: YonV
 * Registers the loaded voice mod's RADIO app (docs/new/DESIGN_OS.md 7.0b):
 * the board (FUNC(radioBoard)), with the saved setups on it - only there, not in
 * the ACE menu (user, 2026-12-20). One voice mod is ever loaded, so there is one
 * spec. tacbft_radio_acre and tacbft_radio_tfar call this.
 *
 * Arguments:
 * 0: Spec <HASHMAP>
 *    "app"      app id
 *    "title"    the app's title
 *    "none"     the line shown with no radio carried
 *    "store"    profile key the saved setups are kept under
 *    "read"     code, gives [radios, top buttons] (FUNC(radioBoard))
 *    "act"      code called with [what, radio id, value] for a press
 *    "snapshot" code, gives what a setup keeps
 *    "restore"  code called with [snapshot, part], gives the radios set; the
 *               board's LOAD gives RADIO_PART_ALL, the whole setup
 *    "reach"    optional code called with [men], gives a level each, in order:
 *               REACH_UNKNOWN, REACH_OUT, 1 to REACH_BARS, or REACH_KEEP
 *               (FUNC(reachBars), FUNC(reachTick)); without it no reach bars
 *
 * Return Value:
 * None
 *
 * Example:
 * [_spec] call tacbft_tacpad_fnc_radioRegister
 *
 * Public: Yes
 */

params [["_spec", createHashMap, [createHashMap]]];

if (!hasInterface) exitWith {};

GVAR(radioSpec) = _spec;
private _app = _spec get "app";
[_app, {[_this select 0] call FUNC(radioBoard)}] call FUNC(registerApp);

// LAST is what the radios were set to when the board closed, kept only when
// something was changed on it: a board opened on fresh radios after a respawn
// must not overwrite the setup it was opened to bring back.
[QGVAR(appClosed), {
    params [["_closed", "", [""]]];
    if (_closed isNotEqualTo (GVAR(radioSpec) getOrDefault ["app", ""])) exitWith {};
    GVAR(radioScroll) = 0;
    if (!GVAR(radioChanged)) exitWith {};
    GVAR(radioChanged) = false;
    [RADIO_SETUP_LAST, [] call (GVAR(radioSpec) get "snapshot")] call FUNC(radioSetupSet);
}] call CBA_fnc_addEventHandler;
