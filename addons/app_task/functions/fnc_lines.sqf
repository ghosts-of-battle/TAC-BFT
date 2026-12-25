#include "script_component.hpp"
/*
 * Author: YonV
 * The tasking's lines as the page draws them: the filled ones, as the message
 * reader has them (tacbft_tacpad_fnc_readerKvRows), a 9-line's with their own
 * numbers, its lines 4 and 6 bold.
 *
 * Arguments:
 * 0: Card id <STRING>
 * 1: Its values <HASHMAP>
 *
 * Return Value:
 * [label, value, bold] each <ARRAY>
 *
 * Example:
 * [_card, _values] call tacbft_app_task_fnc_lines
 *
 * Public: No
 */

params [["_card", "", [""]], ["_values", createHashMap, [createHashMap]]];
if (_card isEqualTo "") exitWith {[]};

private _titles = createHashMap;
{_titles set [toUpper trim (_x # 2), _x # 1]} forEach (([_card] call EFUNC(messaging,template)) getOrDefault ["lines", []]);

private _message = createHashMapFromArray [["templateId", _card], ["payload", _values toArray false]];
([_message] call EFUNC(tacpad,readerKvRows)) apply {
    _x params ["_label", "_value", "_bold"];
    private _title = _titles getOrDefault [_label, ""];
    private _number = ["", _title select [count TITLE_LINE]] select (_title find TITLE_LINE isEqualTo 0);
    [
        [format ["%1 %2", _number, _label], _label] select (_number isEqualTo ""),
        _value,
        _bold || {_card isEqualTo AIR_CARD_CAS && _title isEqualTo TITLE_ELEVATION}
    ]
}
