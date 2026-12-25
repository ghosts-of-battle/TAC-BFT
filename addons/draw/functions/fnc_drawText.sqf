#include "script_component.hpp"
/*
 * Author: YonV
 * A word on the map at a world point (a transparent icon carrying the text).
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Position [x, y] <ARRAY>
 * 2: Text <STRING>
 * 3: RGBA <ARRAY>
 * 4: Size <NUMBER> (optional, default TEXT_PX)
 * 5: Alignment "left", "right" or "center" <STRING> (optional, default "center")
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _pos, "PL BLUE", _rgba] call tacbft_draw_fnc_drawText
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_pos", [], [[]]], ["_text", "", [""]], ["_rgba", [1, 1, 1, 1], [[]]], ["_size", TEXT_PX, [0]], ["_align", "center", [""]]];

if (_text isEqualTo "" || {count _pos < 2}) exitWith {};
_map drawIcon [BLANK_ICON, _rgba, [_pos # 0, _pos # 1], 0, 0, 0, _text, 2, _size, MAP_FONT, _align];
