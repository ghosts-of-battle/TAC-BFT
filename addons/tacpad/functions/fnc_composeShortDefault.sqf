#include "script_component.hpp"
/*
 * Author: YonV
 * Which form a card opens on: the short one with the setting Message templates
 * on SHORT (EGVAR(messaging,templateSet)). A PAC's own choice
 * (PAC_TEMPLATE_FORM_VAR) goes first. The switch on the card still flips it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Open on the SIMPLE (short) form <BOOL>
 *
 * Example:
 * GVAR(composeShortOn) = [] call tacbft_tacpad_fnc_composeShortDefault
 *
 * Public: No
 */

private _pac = missionNamespace getVariable [PAC_TEMPLATE_FORM_VAR, ""];
if (_pac isEqualType "" && _pac isNotEqualTo "") exitWith {(toLower _pac) isEqualTo FORM_SIMPLE};

(missionNamespace getVariable [QEGVAR(messaging,templateSet), ""]) isEqualTo TEMPLATE_SET_SHORT
