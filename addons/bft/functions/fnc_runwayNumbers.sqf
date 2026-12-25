#include "script_component.hpp"
/*
 * Author: YonV
 * A runway's numbers from its heading, both ends: "09 / 27" (DESIGN_VIEWS.md
 * section 6). Used for the terrain's runways (FUNC(scanAirfields)) and the
 * hand-drawn landing strips (FUNC(shapeDraw)).
 *
 * Arguments:
 * 0: Heading, degrees <NUMBER>
 *
 * Return Value:
 * Numbers <STRING>
 *
 * Example:
 * [92] call tacbft_bft_fnc_runwayNumbers
 *
 * Public: No
 */

params [["_heading", 0, [0]]];

private _number = round ((((_heading % FULL_TURN) + FULL_TURN) % FULL_TURN) / DEGREES_PER_NUMBER);
if (_number isEqualTo 0) then {_number = RUNWAY_NUMBERS};
private _other = ((_number + RUNWAY_HALF_TURN - 1) % RUNWAY_NUMBERS) + 1;
format ["%1 / %2", [_number, 2] call CBA_fnc_formatNumber, [_other, 2] call CBA_fnc_formatNumber]
