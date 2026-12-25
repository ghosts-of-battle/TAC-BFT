#include "script_component.hpp"
/*
 * Author: YonV
 * A board column's name: the measure's label ("PL BLUE"), or a map marker's
 * text (its name when it has none).
 *
 * Arguments:
 * 0: Column key: a measure id or "mk:<marker>" <STRING>
 *
 * Return Value:
 * Name, "" for an empty or unknown column <STRING>
 *
 * Example:
 * ["M12"] call tacbft_c2_fnc_columnName
 *
 * Public: No
 */

params [["_key", "", [""]]];

if (_key isEqualTo "") exitWith {""};
if ((_key find MARKER_KEY) isEqualTo 0) exitWith {
    ([_key select [count MARKER_KEY]] call FUNC(markerGet)) param [0, ""]
};
private _measure = [_key] call FUNC(measureGet);
if (_measure isEqualTo createHashMap) exitWith {""};
[_measure] call FUNC(measureLabel)
