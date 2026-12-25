#include "script_component.hpp"
/*
 * Author: YonV
 * Steps the tablet's RADIO app to its previous or next tab - NETS, then the
 * tabs addons add (RADIO_TABS_ALL; TAC-VOIP's CALLS and MANAGE) - for the tab
 * keys while the tablet is up and RADIO is the open app. The tab is the app's own (tacbft_tacpad_apps_radioTab in
 * uiNamespace), and the app is redrawn on it next frame, as its tab row does.
 *
 * Arguments:
 * 0: Step, -1 or +1 <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [1] call tacbft_devices_fnc_tabletRadioTab
 *
 * Public: No
 */

params [["_step", 1, [0]]];

private _tabs = RADIO_TABS_ALL;
private _tab = uiNamespace getVariable [QEGVAR(tacpad_apps,radioTab), RADIO_TAB_NETS];
private _at = (_tabs find _tab) max 0;
uiNamespace setVariable [QEGVAR(tacpad_apps,radioTab), _tabs select ((_at + _step + count _tabs) mod count _tabs)];
[{["radio"] call EFUNC(tacpad,openApp)}] call CBA_fnc_execNextFrame;
true
