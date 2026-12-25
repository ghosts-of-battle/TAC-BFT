#include "script_component.hpp"
/*
 * Author: YonV
 * An air measure warning for this aircrew, on the server's word
 * (FUNC(srvTick)): entering a restricted zone, a no fly area, an impact
 * area, a threat ring, crossing a gun-target line. Taken only from the
 * server.
 *
 * Arguments:
 * 0: The warning <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["ENTERING ROZ HAWK 0-300"] remoteExecCall ["tacbft_c2_fnc_airWarn", _crew]
 *
 * Public: No
 */

params [["_text", "", [""]]];

if (!hasInterface || _text isEqualTo "" || {!([] call EFUNC(common,fromServer))}) exitWith {};
[NOTE_TITLE, _text, NOTE_WARN] call EFUNC(notify,notify);
