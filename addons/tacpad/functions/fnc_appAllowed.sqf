#include "script_component.hpp"
/*
 * Author: YonV
 * Whether this player is offered an app: its CfgTacbftApps class may carry
 * condition = "code" (CfgTacbftApps.hpp). An app without one is for everyone.
 *
 * Arguments:
 * 0: App id <STRING>
 *
 * Return Value:
 * Offered <BOOL>
 *
 * Example:
 * ["admin"] call tacbft_tacpad_fnc_appAllowed
 *
 * Public: Yes
 */

params [["_app", "", [""]]];

private _code = GVAR(appConditions) getOrDefaultCall [_app, {
    compile getText (configFile >> CFG_APPS >> _app >> "condition")
}, true];

_code isEqualTo {} || {([] call _code) isEqualTo true}
