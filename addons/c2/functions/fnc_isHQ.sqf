#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a unit counts as HQ for the board: a leader (FUNC(canEdit)), or a
 * member of the messaging's command group (tacbft_messaging_commandGroup).
 * HQ may clear another squad's override and turn its TIC off.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * HQ <BOOL>
 *
 * Example:
 * [player] call tacbft_c2_fnc_isHQ
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {false};
if ([_unit] call FUNC(canEdit)) exitWith {true};
private _command = toUpper trim (missionNamespace getVariable [QEGVAR(messaging,commandGroup), ""]);
_command isNotEqualTo "" && {(toUpper groupId group _unit) isEqualTo _command}
