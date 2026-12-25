#include "script_component.hpp"
/*
 * Author: YonV
 * MSG's layer on MAP FIRST's map while the reader is open in its WIDE pane
 * (docs/new/PLAN_ATAK_STYLE.md step 15): the picked thread's grid (its
 * anchor, what PIN TO MAP pins) ringed with its subject and range and bearing
 * from you, and its sender - the first message's - marked, while he is in the
 * mission.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as FUNC(registerPaneLayer) has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_tacpad_fnc_readerPaneLayer
 *
 * Public: No
 */

if (GVAR(readerThread) isEqualTo "") exitWith {[]};
private _cached = (missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [GVAR(readerThread), []];
_cached params [["_thread", createHashMap, [createHashMap]], ["_messages", [], [[]]]];

private _items = [];
private _uid = (_messages param [0, createHashMap]) getOrDefault ["fromUid", ""];
if (_uid isNotEqualTo "") then {
    private _from = allPlayers select {getPlayerUID _x isEqualTo _uid};
    if (_from isNotEqualTo []) then {_items pushBack ["mark", _from # 0, format ["%1 %2", READER_PANE_FROM, name (_from # 0)]]};
};
private _anchor = _thread getOrDefault ["anchorPos", []];
if (_anchor isNotEqualTo []) then {_items pushBack ["pick", _anchor, _thread getOrDefault ["subject", READER_PANE_THREAD]]};
_items
