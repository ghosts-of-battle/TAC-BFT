#include "script_component.hpp"
/*
 * Author: YonV
 * A row of buttons across a page, all one width. A button with no code is dead.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Left edge, top and width <ARRAY>
 * 2: [label, "line", "fill" or "alarm", code, data, help] each; the data is on the button as
 *    tacbft_tacpad_apps_pageData; the help (optional) shows when the mouse rests on a live
 *    button (tacbft_tacpad_fnc_hoverHelp) <ARRAY>
 *
 * Return Value:
 * Where the next thing goes <NUMBER>
 *
 * Example:
 * _y = [_body, [_x, _y, _w], [["SEND", "line", {...}]]] call tacbft_flight_fnc_buttons
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_area", [0, 0, 0], [[]], 3], ["_buttons", [], [[]]]];
_area params ["_x0", "_y", "_w"];
if (isNull _body || _buttons isEqualTo []) exitWith {_y};

private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _h = ([TEXT_LABEL] call EFUNC(tacpad,textH)) + 2 * _padY;
private _each = (_w - (count _buttons - 1) * _pad) / count _buttons;
{
    _x params ["_label", "_style", ["_code", {}], ["_data", ""], ["_help", ""]];
    private _hit = [_body, [_x0 + _forEachIndex * (_each + _pad), _y, _each, _h], _label, _style, _code, _data] call EFUNC(tacpad_apps,appPageButton);
    if (_help isNotEqualTo "") then {[_hit, _help] call EFUNC(tacpad,hoverHelp)};
} forEach _buttons;
_y + _h + _padY
