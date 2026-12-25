#include "script_component.hpp"
/*
 * Author: YonV
 * Adds a map tool to the tablet. TAC-BFT's own tools and other mods' come in
 * this way. MORE lists them all; TAC-BFT's own can also be put on an F key
 * (SETTINGS > KEYS).
 *
 * A tool with a pane opens it at the map's right on a press, and closes it on
 * the next; the pane's code draws into the body it is given and answers the
 * height it used (-1 for all of it). A tool without one runs its press code.
 *
 * Arguments:
 * 0: Tool id <STRING>
 * 1: Label, a short word <STRING>
 * 2: Order in MORE, lower first <NUMBER>
 * 3: Press, called with [display] <CODE> (optional, default {})
 * 4: Flyout, called with [body, width, height] <CODE> (optional, default none)
 * 5: Flyout width, design units <NUMBER> (optional, default MF_FLY_W_U)
 * 6: Called with [display] when its flyout closes <CODE> (optional, default {})
 * 7: Two-column width, design units: the flyout is drawn again this wide, the
 *    flyout code given true as a 4th argument, when it is taller than the map
 *    <NUMBER> (optional, default 0: never)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["layers", "LAYERS", 60, {}, {_this call my_fnc_layers}] call tacbft_devices_fnc_mfRegisterTool
 *
 * Public: Yes
 */

params [["_id", "", [""]], ["_label", "", [""]], ["_order", 0, [0]], ["_press", {}, [{}]], ["_flyout", {}, [{}]], ["_flyW", MF_FLY_W_U, [0]], ["_onClose", {}, [{}]], ["_twoW", 0, [0]]];

if (_id isEqualTo "") exitWith {};
if (isNil QGVAR(mfTools)) then {GVAR(mfTools) = createHashMap};
GVAR(mfTools) set [_id, [_label, _order, _press, _flyout, _flyW, _onClose, _twoW]];
