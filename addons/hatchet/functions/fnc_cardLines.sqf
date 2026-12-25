#include "script_component.hpp"
/*
 * Author: YonV
 * A message cut to the cockpit's lines: its title, then its answers one after
 * another, as many on a line as fit. A 9-line's are said by their number, any
 * other card's by their label. A word is cut in two only when it is longer than a
 * line.
 *
 * Arguments:
 * 0: Card id <STRING>
 * 1: Its values, field key to value <HASHMAP>
 *
 * Return Value:
 * Lines, none longer than JVMF_WIDTH <ARRAY of STRINGs>
 *
 * Example:
 * ["cas", _values] call tacbft_hatchet_fnc_cardLines
 *
 * Public: No
 */

params [["_card", "", [""]], ["_values", createHashMap, [createHashMap]]];

private _template = [_card] call EFUNC(messaging,template);
private _titles = createHashMap;
{_titles set [toUpper trim (_x # 2), _x # 1]} forEach (_template getOrDefault ["lines", []]);

private _message = createHashMapFromArray [["templateId", _card], ["payload", _values toArray false]];
private _said = ([_message] call EFUNC(tacpad,readerKvRows)) apply {
    _x params ["_label", "_value"];
    private _title = _titles getOrDefault [_label, ""];
    if (_card isEqualTo AIR_CARD_CAS && {(_title find TITLE_LINE) isEqualTo 0}) then {_label = _title select [count TITLE_LINE]};
    [format ["%1 %2", _label, _value], _value] select (_card isEqualTo TEXT_CARD)
};

private _lines = [];
if (_card isNotEqualTo TEXT_CARD) then {
    _lines pushBack ((toUpper (_template getOrDefault ["short", _card])) select [0, JVMF_WIDTH]);
};
private _first = count _lines;
{
    private _text = toUpper ((_x splitString (toString [9, 10, 13])) joinString " ");
    private _last = count _lines - 1;
    // Beside the answer before it, where there is room. Never beside the title.
    if (_last >= _first && {count (_lines # _last) + 2 + count _text <= JVMF_WIDTH}) then {
        _lines set [_last, format ["%1, %2", _lines # _last, _text]];
        continue;
    };
    private _line = "";
    {
        private _word = _x;
        if (_line isNotEqualTo "" && {count _line + 1 + count _word > JVMF_WIDTH}) then {
            _lines pushBack _line;
            _line = "";
        };
        while {count _word > JVMF_WIDTH} do {
            _lines pushBack (_word select [0, JVMF_WIDTH]);
            _word = _word select [JVMF_WIDTH];
        };
        _line = [format ["%1 %2", _line, _word], _word] select (_line isEqualTo "");
    } forEach (_text splitString " ");
    if (_line isNotEqualTo "") then {_lines pushBack _line};
} forEach _said;
_lines
