#include "script_component.hpp"
/*
 * Author: YonV
 * Mutes or unmutes the net whose chip carries this number (user, 2026-10-25:
 * "Ctrl and press 1-6 make a toggle mute"). The same numbering as
 * FUNC(netSelect) (FUNC(netChip)); the
 * active net does not change. With TFAR or ACRE the number is a chip of the
 * second radio's row instead (FUNC(radioChip)).
 *
 * Arguments:
 * 0: Chip number, 1 based <NUMBER>
 *
 * Return Value:
 * Toggled <BOOL>
 *
 * Example:
 * [2] call tacbft_devices_fnc_netMute
 *
 * Public: No
 */

params [["_number", 0, [0]]];

// TFAR and ACRE (no suite voice): the number is a chip of the second radio's
// row (FUNC(radioChip); user, 2026-12-20).
if (isNil QEFUNC(voice,setMute) || {isNil QEFUNC(voice,netState)}) exitWith {[1, _number] call FUNC(radioChip)};

private _entry = [_number] call FUNC(netChip);
_entry params ["", "", "", ["_netId", "", [""]], "", "", "", ["_kind", "", [""]]];
if (_netId isEqualTo "" || _kind isEqualTo NET_KIND_RING) exitWith {false};

private _state = ([] call OPTFUNC(voice,netState)) select {(_x param [0, ""]) isEqualTo _netId};
if (_state isEqualTo []) exitWith {false};

private _muted = !((_state select 0) param [4, false]);
[_netId, _muted] call OPTFUNC(voice,setMute);
["RADIO", format ["%1 %2.", (_state select 0) param [1, _netId], ["unmuted", "muted"] select _muted]] call EFUNC(notify,notify);
[] call FUNC(overlayTick);
true
