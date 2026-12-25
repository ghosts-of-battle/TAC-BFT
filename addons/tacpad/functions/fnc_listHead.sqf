#include "script_component.hpp"
/*
 * Author: YonV
 * A small section header of a list host's pane (HOST_LIST: the ATAK): its
 * name in dim capitals, a short word after it (a count, what is picked),
 * and, when it folds, + (shut) or - (open) at the right; a press folds or
 * unfolds it. Lower than a row: LIST_HEAD_K text lines.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Where [x, y, w] <ARRAY>
 * 2: Name <STRING>
 * 3: Open: -1 does not fold, 0 shut, 1 open <NUMBER> (optional, default -1)
 * 4: What a press does, given [the header's button]; its value is LIST_ROW_VALUE <CODE> (optional, default {})
 * 5: Value <ANY> (optional, default "")
 * 6: The word after the name <STRING> (optional, default "")
 *
 * Return Value:
 * Height used <NUMBER>
 *
 * Example:
 * _y = _y + ([_body, [0, _y, _w], "UNITS", 1, {}, "units", "3/5"] call tacbft_tacpad_fnc_listHead)
 *
 * Public: Yes
 */

params [["_body", controlNull, [controlNull]], ["_where", [], [[]], 3], ["_name", "", [""]], ["_open", -1, [0]], ["_code", {}, [{}]], ["_value", ""], ["_after", "", [""]]];

if (isNull _body) exitWith {0};
_where params ["_hx", "_hy", "_hw"];
private _h = LIST_HEAD_K * ([TEXT_BODY] call FUNC(textH));
private _dim = ["dim"] call FUNC(theme);
private _padX = LIST_PAD_X;
private _text = [_name, format ["%1  %2", _name, _after]] select (_after isNotEqualTo "");
private _signW = [0, (LIST_SHUT_WORD getTextWidth [FONT_LABEL_BOLD, [] call FUNC(fontH)]) + 2 * _padX] select (_open >= 0);
[_body, [_hx + _padX, _hy, _hw - 2 * _padX - _signW, _h], _text, _dim, TEXT_LABEL, true, "left", false, "", false] call FUNC(drawText);
if (_open < 0) exitWith {_h};
[_body, [_hx + _hw - _padX - _signW, _hy, _signW, _h], [LIST_SHUT_WORD, LIST_OPEN_WORD] select (_open > 0), _dim, TEXT_LABEL, true, "right", false, "", false] call FUNC(drawText);
private _hit = [_body, [_hx, _hy, _hw, _h], _code] call FUNC(drawHit);
_hit setVariable [LIST_ROW_VALUE, _value];
_h
