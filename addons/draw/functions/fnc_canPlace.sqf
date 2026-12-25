#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a unit may place on a channel: he is on it (one of its who[]).
 * MY MAP is everyone's.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Channel id <STRING>
 *
 * Return Value:
 * May place <BOOL>
 *
 * Example:
 * [player, "fires"] call tacbft_draw_fnc_canPlace
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_channel", "", [""]]];

if (isNull _unit) exitWith {false};
if (_channel isEqualTo CHANNEL_MINE) exitWith {true};
private _row = [_channel] call FUNC(channel);
if (_row isEqualTo []) exitWith {false};
((_row # 2) findIf {[_unit, _x] call FUNC(ruleMatch)}) > -1
