#include "script_component.hpp"
/*
 * Author: YonV
 * One of this player's drawing changes onto his UNDO list, in the order he
 * made them: UNDO_SERVER for a shared one (the server keeps the item, see
 * FUNC(srvHistory)), or [UNDO_MINE, id, before, after] for MY MAP
 * (FUNC(mineSave)).
 * The redo list empties: a new change ends what could be redone.
 *
 * Arguments:
 * 0: The entry <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [[UNDO_MINE, _id, _before, _item]] call tacbft_draw_fnc_undoPush
 *
 * Public: No
 */

params [["_entry", [], [[]]]];

if (!hasInterface || {_entry isEqualTo []} || {!([] call EFUNC(common,fromServer))}) exitWith {};

GVAR(undo) pushBack _entry;
if (count GVAR(undo) > UNDO_MAX) then {GVAR(undo) deleteAt 0};
GVAR(redo) = [];
[] call FUNC(barRedraw);
