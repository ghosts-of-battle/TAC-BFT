#include "script_component.hpp"
/*
 * Author: YonV
 * The server's answer to an admin action, shown as a notification. Only taken
 * from the server.
 *
 * Arguments:
 * 0: The words <STRING>
 * 1: It went wrong <BOOL> (optional, default false)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["Healed HALE.", false] remoteExecCall ["tacbft_app_adminpanel_fnc_cltNote", _owner]
 *
 * Public: No
 */

params [["_text", "", [""]], ["_bad", false, [false]]];

if !([] call EFUNC(common,fromServer)) exitWith {};
[NOTE_TITLE, _text, [RGBA_GOOD, RGBA_BAD] select _bad] call EFUNC(notify,notify);
[] call FUNC(redraw);
