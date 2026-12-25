#include "script_component.hpp"
/*
 * Author: YonV
 * A line in the cockpit's advisory list, cleared by the pilot like Hatchet's own
 * NEW JVMF MSG.
 *
 * Arguments:
 * 0: The aircraft <OBJECT>
 * 1: Text <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_vehicle, "TIC 034127"] call tacbft_hatchet_fnc_advise
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_text", "", [""]]];
if (isNull _vehicle || _text isEqualTo "") exitWith {};

[FN_ADVISORY, [_vehicle, _text, {}, false, false]] call FUNC(run);
