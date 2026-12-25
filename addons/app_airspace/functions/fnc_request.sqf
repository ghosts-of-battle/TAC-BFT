#include "script_component.hpp"
/*
 * Author: YonV
 * REQUEST: writes to C2 for the picked measure - to enter it, or to cross it; the
 * crew changes the words before it goes.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 * 1: The measure's label <STRING>
 *
 * Return Value:
 * Opened <BOOL>
 *
 * Example:
 * [_vehicle, "ROZ HAWK"] call tacbft_app_airspace_fnc_request
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_label", "", [""]]];

private _text = format ["%1 REQUESTS TO ENTER %2 AT %3",
    ([_vehicle] call EFUNC(flight,name)) # 0, _label,
    [SAY_ALT, (getPosATL _vehicle) # 2] call EFUNC(flight,say)
];
private _to = ["", "B:" + NET_REQUEST] select (NET_REQUEST in ([] call EFUNC(messaging,netNames)));
["", TEXT_CARD, false, _to, [[TEXT_FIELD, _text]]] call EFUNC(tacpad,composeOpen)
