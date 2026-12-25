#include "script_component.hpp"
/*
 * Author: YonV
 * Runs a radio mod's side of the layouts (FUNC(radioPlan)): every RADIO_PLAN_S
 * seconds the radios this player carries that his layout has not set yet are
 * handed to it, once each. A radio keeps its mark, so one picked up from
 * another man stays as he left it. A new plan from the PAC, or a layout picked
 * on the RADIO app (FUNC(radioLayoutPick)), sets them all again.
 *
 * Arguments:
 * 0: The radios carried and ready, asked each time: [[mark key, radio], ...] <CODE>
 * 1: Sets one radio from the player's layout (FUNC(radioPlanEntry)), called with [radio] <CODE>
 *
 * Return Value:
 * None
 *
 * Example:
 * [FUNC(planRadios), FUNC(planSet)] call tacbft_common_fnc_radioPlanRun
 *
 * Public: Yes
 */

params [["_fnc_radios", {}, [{}]], ["_fnc_set", {}, [{}]]];

if (!hasInterface) exitWith {};

[{
    (_this # 0) params ["_fnc_radios", "_fnc_set"];
    private _layout = [] call FUNC(radioLayout);
    if (_layout isEqualTo [] || {!alive player}) exitWith {};

    private _stamp = hashValue [_layout, GVAR(radioLayoutStamp)];
    {
        _x params ["_key", "_radio"];
        private _mark = format [QGVAR(planned_%1), _key];
        if ((missionNamespace getVariable [_mark, ""]) isEqualTo _stamp) then {continue};
        missionNamespace setVariable [_mark, _stamp, true];
        [_radio] call _fnc_set;
    } forEach ([] call _fnc_radios);
}, RADIO_PLAN_S, [_fnc_radios, _fnc_set]] call CBA_fnc_addPerFrameHandler;
