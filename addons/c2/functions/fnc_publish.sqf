#include "script_component.hpp"
/*
 * Author: YonV
 * Sends the measures and plain drawings to every client as
 * GVAR(measureList) - one [key, value] pair array per measure, oldest first -
 * only when the list changed. JIP clients get it from the public variable.
 * Server only.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [] call tacbft_c2_fnc_publish
 *
 * Public: No
 */

if (!isServer) exitWith {false};
private _list = values GVAR(measures);
private _keys = _list apply {[_x getOrDefault ["created", 0], _x getOrDefault ["id", ""]]};
{_x pushBack _forEachIndex} forEach _keys;
_keys sort true;
private _pairs = _keys apply {(_list select (_x # 2)) toArray false};
if (_pairs isEqualTo GVAR(measureList)) exitWith {false};
GVAR(measureList) = _pairs;
publicVariable QGVAR(measureList);
true
