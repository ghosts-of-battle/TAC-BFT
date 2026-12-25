#include "script_component.hpp"
/*
 * Author: YonV
 * The C2 tile, for team leads and ATLs: how many measures the side has, and
 * the board's last event (FUNC(board) "last") - or, in tacbft_c2_reportMode
 * PROMPT, the prompted report while it can still be sent.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tile entries, [] or one [appId, kicker, qualifier, value, detail, state] <ARRAY>
 *
 * Example:
 * [] call tacbft_c2_fnc_tile
 *
 * Public: No
 */

if !([player] call FUNC(canEdit)) exitWith {[]};

private _side = side group player;
private _count = {(_x get "side") isEqualTo _side && {(_x get "type") isNotEqualTo ""}} count ([] call FUNC(measureList));
GVAR(event) params [["_text", ""], ["_at", -1]];
private _live = _text isNotEqualTo "" && {(CBA_missionTime - _at) <= REPORT_WINDOW};
// The action key as bound - F9, or numpad 9 in the numpad layout.
private _key = if (isNil QEFUNC(devices,keyLabel)) then {"F9"} else {[QEGVAR(watch,action)] call EFUNC(devices,keyLabel)};
(([_side] call FUNC(board)) getOrDefault ["last", ["", ""]]) params [["_last", "", [""]]];
private _detail = switch (true) do {
    case (_live): {format ["%1 - %2: REPORT", _text, _key]};
    case (_last isNotEqualTo ""): {_last};
    default {format ["%1 ON THE MAP", _count]};
};
[[APP_ID, "C2", "MEASURES", str _count, _detail, ["rest", "warn"] select _live]]
