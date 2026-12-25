#include "script_component.hpp"
/*
 * Author: YonV
 * KICK, BAN and LOCK: the server's own commands, which the game takes only
 * from the logged-in admin (#login), sent from his machine. KICK and BAN take
 * two presses. The lock's state is told to the server for every admin's top
 * bar.
 *
 * Arguments:
 * 0: "kick", "ban" or "lock" <STRING>
 * 1: The man, for kick and ban <OBJECT> (optional, default objNull)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["kick", _man] call tacbft_app_adminpanel_fnc_serverCommand
 *
 * Public: No
 */

params [["_what", "", [""]], ["_man", objNull, [objNull]]];

if ((call BIS_fnc_admin) isNotEqualTo ADMIN_LOGGED_IN) exitWith {
    [NOTE_TITLE, "Kick, ban and lock need #login.", RGBA_BAD] call EFUNC(notify,notify);
};

if (_what isEqualTo "lock") exitWith {
    private _lock = !(GVAR(stats) param [3, false]);
    serverCommand (["#unlock", "#lock"] select _lock);
    ["lockState", objNull, [_lock]] call FUNC(act);
    [NOTE_TITLE, ["Server unlocked.", "Server locked."] select _lock, RGBA_GOOD] call EFUNC(notify,notify);
};

if (!isPlayer _man) exitWith {};
if (_man isEqualTo player) exitWith {[NOTE_TITLE, "Not yourself.", RGBA_BAD] call EFUNC(notify,notify)};
if !([_what] call FUNC(armed)) exitWith {};
serverCommand format ["#%1 %2", _what, name _man];
