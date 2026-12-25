#include "script_component.hpp"
/*
 * Author: YonV
 * The nets one man may see on a rail, in the order they are drawn.
 *
 * THE RAIL WAS SHOWING EVERY SQUAD IN THE TASK FORCE (having asked repeatedly:
 * the rail shows the nets section of the config, not every net). Fifteen squad nets he cannot read, on a
 * fifteen-row rail, above the three or four he can.
 *
 * Every declared squad's net was appended, for everybody. That was once the
 * ask and is not any more: a man sees the MSG nets and HIS OWN squad, no other.
 * No role decides which nets are his.
 *
 * ONE FUNCTION, THREE CALLERS. The reader rail, the tacpad panel's tab strip
 * and the compose target list each built this by hand, and the three had
 * already drifted. Same rule, same order, one place - which is the note
 * FUNC(netBox) opens with, for the same reason.
 *
 * NOT A PERMISSION CHECK. It answers what to DRAW. The server decides what a
 * man may read and what reaches him; if the two ever disagree, the server wins
 * and this is the bug.
 *
 * Arguments:
 * 0: The man <OBJECT> (optional, default player)
 *
 * Return Value:
 * Net names, named nets first, his own squad last <ARRAY>
 *
 * Example:
 * private _nets = [] call tacbft_messaging_fnc_railNets
 *
 * Public: Yes
 */

params [["_unit", player, [objNull]]];

// THE SAME LIST THE SERVER OPENS MAILBOXES FOR - see FUNC(netNames).
private _out = [] call FUNC(netNames);
// Less the nets that are not his to see (FUNC(netSeen)).
_out = _out select {[_unit, _x] call FUNC(netSeen)};

// AND HIS OWN SQUAD: he reads it because he is in it. Last, because it is the
// one row he can always find.
private _own = groupId (group _unit);
if (_own isNotEqualTo "") then {
    _out pushBackUnique _own;
};

_out
