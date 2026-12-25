#include "script_component.hpp"
/*
 * Author: YonV
 * A pilot wrote a message in the cockpit (Hatchet's own event, raised on every
 * machine). On the pilot's machine it goes to the AIR net as a line from the
 * aircraft. A waypoint transmitted from the flight computer also becomes a landing
 * zone on the map, on the channel the pilot's marks go to.
 *
 * The bridge's own messages never come back here: they raise no event (FUNC(give)).
 *
 * Arguments:
 * 0: Id <STRING>
 * 1: Sender <STRING>
 * 2: Recipient <STRING>
 * 3: Type <NUMBER>
 * 4: Its lines <ARRAY of STRINGs>
 * 5: Its positions <ARRAY>
 * 6: Its replies, the first is the sender's own <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["XMIT WAYPT", "Pilot", "ALL", 2, ["034127", "12", "LZ", ""], [[3400, 12700, 12]], [["14:30", "Pilot", "SENT", player]]] call tacbft_hatchet_fnc_composed
 *
 * Public: No
 */

params [["_id", "", [""]], "", "", ["_type", JVMF_TEXT, [0]], ["_lines", [], [[]]], ["_data", [], [[]]], ["_replies", [], [[]]]];
if (((_replies param [0, []]) param [3, objNull]) isNotEqualTo player) exitWith {};
private _vehicle = [] call FUNC(aircraft);
if (isNull _vehicle) exitWith {};

private _said = (_lines select {_x isEqualType "" && {trim _x isNotEqualTo ""}}) apply {trim _x};
if (_said isNotEqualTo []) then {[_vehicle, "", COCKPIT_TAG, _said joinString ", "] call EFUNC(flight,report)};

private _pos = _data param [0, []];
if (_id isNotEqualTo JVMF_WAYPOINT_ID || _type isNotEqualTo JVMF_POSITION || {count _pos < 2}) exitWith {};
// The LZ is a drop mark: none when drawing is off (tacbft_draw_on).
if !(missionNamespace getVariable [QEGVAR(draw,on), false]) exitWith {};
([] call EFUNC(draw,quickState)) params ["", "_channel"];
[_pos, LZ_MARKER, LZ_COLOUR, _channel, trim (_lines param [2, ""])] call EFUNC(draw,dropPoint);
