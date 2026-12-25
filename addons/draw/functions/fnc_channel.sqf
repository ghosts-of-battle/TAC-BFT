#include "script_component.hpp"
/*
 * Author: YonV
 * One channel's row (FUNC(channels)).
 *
 * Arguments:
 * 0: Channel id <STRING>
 *
 * Return Value:
 * [id, name, who reads, who may place], [] for none <ARRAY>
 *
 * Example:
 * ["fires"] call tacbft_draw_fnc_channel
 *
 * Public: No
 */

params [["_id", "", [""]]];

private _rows = [] call FUNC(channels);
_rows param [_rows findIf {(_x # 0) isEqualTo _id}, []]
