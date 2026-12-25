#include "script_component.hpp"
/*
 * Author: YonV
 * Where an app's pane goes, when the host lays apps out as panes beside its
 * map (MAP FIRST; docs/new/PLAN_ATAK_STYLE.md step 13). The host sets
 * uiNamespace QGVAR(paneHandler), code that gets [pane kind] and answers a
 * screen rect; without one apps open as they always have, and this answers [].
 *
 * Arguments:
 * 0: App id <STRING>
 *
 * Return Value:
 * [x, y, w, h], or [] when apps are not panes <ARRAY>
 *
 * Example:
 * ["squad"] call tacbft_tacpad_fnc_appPaneRect
 *
 * Public: Yes
 */

params [["_app", "", [""]]];

private _handler = uiNamespace getVariable [QGVAR(paneHandler), {}];
if (_handler isEqualTo {}) exitWith {[]};
private _rect = [[_app] call FUNC(appPane)] call _handler;
if (isNil "_rect" || {!(_rect isEqualTypeArray [0, 0, 0, 0])}) exitWith {[]};
_rect
