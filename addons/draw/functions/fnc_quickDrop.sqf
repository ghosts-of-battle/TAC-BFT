#include "script_component.hpp"
/*
 * Author: YonV
 * Drops one of the player's eight marks (FUNC(quickMark)) at a point, on his
 * DROP MARK channel - saved like any mark the draw bar places (shared with the
 * channel, or kept in MY MAP) - with its label, when one was typed.
 *
 * Arguments:
 * 0: Point [x, y] <ARRAY>
 * 1: Mark, 1 to 8 <NUMBER> (optional, default the one last used)
 * 2: Label <STRING> (optional, default "")
 *
 * Return Value:
 * Dropped <BOOL>
 *
 * Example:
 * [getPosASL player, 1, "OP 2"] call tacbft_draw_fnc_quickDrop
 *
 * Public: Yes
 */

([] call FUNC(quickState)) params ["_last", "_channel"];
params [["_pos", [], [[]]], ["_mark", _last, [0]], ["_text", "", [""]]];

([_mark] call FUNC(quickMark)) params ["", "", "_colourKey", "_icon"];
[_pos, _icon, _colourKey, _channel, trim _text] call FUNC(dropPoint)
