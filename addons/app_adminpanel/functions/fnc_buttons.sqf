#include "script_component.hpp"
/*
 * Author: YonV
 * A row of buttons sharing the width.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Top <NUMBER>
 * 2: Width <NUMBER>
 * 3: Row height <NUMBER>
 * 4: The buttons, each [label, code, data, on, rgba] (see FUNC(button)) <ARRAY>
 *
 * Return Value:
 * The top of the next row <NUMBER>
 *
 * Example:
 * _top = [_body, _top, _w, _rowH, [["GO TO", _code]]] call tacbft_app_adminpanel_fnc_buttons
 *
 * Public: No
 */

params [["_parent", controlNull, [controlNull]], ["_top", 0, [0]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_buttons", [], [[]]]];

if (_buttons isEqualTo []) exitWith {_top};
private _pad = PAD * HOST_W;
private _bw = (_w - _pad * (count _buttons - 1)) / count _buttons;
{
    _x params [["_label", ""], ["_code", {}], ["_data", []], ["_on", false], ["_rgba", []]];
    [_parent, [_forEachIndex * (_bw + _pad), _top, _bw, _rowH], _label, _code, _data, _on, _rgba] call FUNC(button);
} forEach _buttons;
_top + _rowH + PAD * HOST_H
