#include "script_component.hpp"
/*
 * Author: YonV
 * THE QUICK LOOK (user, 2026-12-13: "the arros keys to be quick look to apps the
 * players defins in settings hold key to see release to go back to bft"): while
 * LEFT or RIGHT is held, the walking device shows the page of the app the
 * player set for it (SETTINGS > KEYS); FUNC(lookEnd) on the release goes back to
 * the map. UP / DOWN zoom (FUNC(overlayZoom)).
 *
 * Arguments:
 * 0: KEY_INDEX_LEFT or KEY_INDEX_RIGHT <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [4] call tacbft_devices_fnc_lookStart
 *
 * Public: No
 */

params [["_index", -1, [0]]];

// A held key presses again and again.
if ((GVAR(look) param [0, -1]) isEqualTo _index) exitWith {true};
private _slot = [] call FUNC(overlaySlot);
if (_slot < 0) exitWith {false};
private _app = ([_slot] call FUNC(lookValues)) param [LOOK_KEYS find _index, ""];
if (_app isEqualTo "") exitWith {false};
if !([_slot, _app] call FUNC(overlayPageSet)) exitWith {false};
GVAR(look) = [_index, _slot];
true
