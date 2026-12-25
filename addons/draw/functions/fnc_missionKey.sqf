#include "script_component.hpp"
/*
 * Author: YonV
 * The key items are saved under: the mission's name, and the TAC//PAC
 * mission when there is one, so another mission's drawings never load.
 *
 * Arguments:
 * 0: Format, STORE_KEY or STORE_KEY_MINE <STRING>
 *
 * Return Value:
 * Key <STRING>
 *
 * Example:
 * [STORE_KEY] call tacbft_draw_fnc_missionKey
 *
 * Public: No
 */

params [["_format", STORE_KEY, [""]]];

private _pac = missionNamespace getVariable [QEGVAR(pac,missionName), ""];
if !(_pac isEqualType "") then {_pac = ""};
format [_format, [missionName, format ["%1_%2", missionName, _pac]] select (_pac isNotEqualTo "")]
