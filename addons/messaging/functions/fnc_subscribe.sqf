#include "script_component.hpp"
/*
 * Author: YonV
 * Subscribes this player to a named net, or takes him off it (user,
 * 2026-12-24: "I need people to subscribe to channels ... a checkbox field next
 * to each channel"). Everyone still sees every net and its unread count; a
 * subscriber is also one of its members (FUNC(srvMembers)), so a new message
 * reaches him whole and notifies him (FUNC(cltReceive), FUNC(netLevel)).
 *
 * Kept in the player's profile - net names are stable across missions - and
 * sent to the server now and at every join (XEH_postInit, FUNC(srvSubs)).
 *
 * Arguments:
 * 0: Net name, as the MSG nets list spells it, e.g. "FIRES" <STRING>
 * 1: On (true) or off (false); nil flips it <BOOL> (optional)
 *
 * Return Value:
 * Subscribed now <BOOL>
 *
 * Example:
 * ["FIRES", true] call tacbft_messaging_fnc_subscribe
 *
 * Public: Yes
 */

params [["_net", "", [""]], ["_on", nil, [true]]];

_net = toUpper trim _net;
if (_net isEqualTo "") exitWith {false};

private _has = _net in GVAR(netSubs);
if (isNil "_on") then {_on = !_has};
if (_on) then {GVAR(netSubs) pushBackUnique _net} else {GVAR(netSubs) = GVAR(netSubs) - [_net]};

profileNamespace setVariable [QGVAR(netSubs), GVAR(netSubs)];
saveProfileNamespace;
[player, GVAR(netSubs)] remoteExecCall [QFUNC(srvSubs), SERVER_OWNER];
_on
