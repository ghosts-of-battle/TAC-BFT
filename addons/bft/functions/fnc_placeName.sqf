#include "script_component.hpp"
/*
 * Author: YonV
 * The nearest named place to a position, for runway and helipad labels.
 *
 * Arguments:
 * 0: Position <ARRAY>
 *
 * Return Value:
 * Name, "" when none is near <STRING>
 *
 * Example:
 * [getPosATL player] call tacbft_bft_fnc_placeName
 *
 * Public: No
 */

params [["_pos", [0, 0, 0], [[]]]];

private _near = nearestLocations [_pos, NAMED_PLACES, NAMED_RADIUS];
if (_near isEqualTo []) exitWith {""};
text (_near select 0)
