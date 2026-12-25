#include "script_component.hpp"
/*
 * Author: YonV
 * Sets how risky it is to transmit on a net (owner, 2026-12-24): the net and
 * channel chips at the foot of the tablet and the walking devices show it as
 * a coloured bar - green the channel is clear and safe, yellow transmitting
 * is risky, red transmitting is dangerous. TAC-BFT has no electronic-warfare
 * source of its own; another mod (a Spectrum Warfare mod) calls this. Every
 * net is clear until one does.
 *
 * Local to the machine it runs on: call it where the player is. A change
 * raises the local CBA event "tacbft_devices_netRiskChanged" [net, level] and
 * redraws the chips.
 *
 * Arguments:
 * 0: Net - a voice net's id (tacbft_common_fnc_netState) or name, or with
 *    TFAR or ACRE a radio channel's name as the radio set-up names it ("PLT").
 *    Case does not matter <STRING>
 * 1: Level - 0 clear, 1 risky, 2 dangerous <NUMBER> (optional, default 0)
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * ["PLT", 2] call tacbft_devices_fnc_setNetRisk
 *
 * Public: Yes
 */

params [["_net", "", [""]], ["_level", NET_RISK_CLEAR, [0]]];

if (_net isEqualTo "") exitWith {false};
private _key = toUpper _net;
_level = ((round _level) max NET_RISK_CLEAR) min NET_RISK_DANGER;
if (_level isEqualTo (GVAR(netRisk) getOrDefault [_key, NET_RISK_CLEAR])) exitWith {true};

if (_level isEqualTo NET_RISK_CLEAR) then {
    GVAR(netRisk) deleteAt _key;
} else {
    GVAR(netRisk) set [_key, _level];
};
// The chips' change keys read the stamp (FUNC(overlayDraw), FUNC(tabletNets)).
GVAR(netRiskStamp) = GVAR(netRiskStamp) + 1;
[QGVAR(netRiskChanged), [_net, _level]] call CBA_fnc_localEvent;
if (hasInterface) then {[] call FUNC(overlayTick)};
true
