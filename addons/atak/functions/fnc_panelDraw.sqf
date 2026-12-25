#include "script_component.hpp"
/*
 * Author: YonV
 * Draws an ATAK panel's body. Most are the mod's own panels, unchanged - the
 * ATAK is a new face on the same systems:
 *
 *     menu       every app, a row each (FUNC(menuDraw))
 *     contacts   your group, then the other players; MSG to one (FUNC(contactsDraw))
 *     marks      DROP MARK: tacbft_draw_fnc_quickPanel
 *     draw       the draw card: tacbft_draw_fnc_bar
 *     routes     NAV's route: tacbft_draw_fnc_navPanel
 *     layers     LAYERS: tacbft_bft_fnc_layersPanel
 *     tools      MAP TOOLS: tacbft_draw_fnc_toolsPanel, then RANGE LINE: tacbft_draw_fnc_rbPanel
 *     nav        the NAV TO target, its bearing and range (FUNC(navDraw))
 *     settings   every ATAK setting (FUNC(settingsDraw))
 *
 * The reused panels are the tablet's MAP FIRST tool panels as the devices
 * addon registered them (tacbft_devices mfTools), only those the mission has
 * on; with none, the panel says so. Each draws its list-host layout (HOST_LIST,
 * set while the full screen is up).
 *
 * Arguments:
 * 0: The full screen <DISPLAY>
 * 1: Panel id <STRING>
 * 2: The panel's body <CONTROL>
 *
 * Return Value:
 * Height the body took, -1 when the panel does not say <NUMBER>
 *
 * Example:
 * [_display, "marks", _body] call tacbft_atak_fnc_panelDraw
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_id", "", [""]], ["_body", controlNull, [controlNull]]];

if (isNull _body) exitWith {};
(_display getVariable [QGVAR(panelSize), [0, 0]]) params ["_w", "_h"];

private _used = switch (_id) do {
    case PANE_MENU: {[_body, _w, _h] call FUNC(menuDraw)};
    case "contacts": {[_body, _w, _h] call FUNC(contactsDraw)};
    case "settings": {[_body, _w, _h] call FUNC(settingsDraw)};
    case "nav": {[_body, _w, _h] call FUNC(navDraw)};
    default {
        private _registry = missionNamespace getVariable [QEGVAR(devices,mfTools), createHashMap];
        private _tools = ((createHashMapFromArray TOOL_PANELS) getOrDefault [_id, []]) select {_x in _registry};
        if (_tools isEqualTo []) exitWith {
            ([_display getVariable [QGVAR(rect), [0, 0, 0, 0]]] call FUNC(unit)) params ["_ux", "_uy"];
            [_body, [PANEL_PAD_U * _ux, PANEL_PAD_U * _uy, _w - 2 * PANEL_PAD_U * _ux, [TEXT_BODY] call EFUNC(tacpad,textH)], WORD_NONE, ["dim"] call EFUNC(tacpad,theme), TEXT_BODY] call EFUNC(tacpad,drawText);
            2 * PANEL_PAD_U * _uy + ([TEXT_BODY] call EFUNC(tacpad,textH))
        };
        // Each tool's panel in its own group, one under the other.
        private _rowY = 0;
        {
            private _sub = _display ctrlCreate [QEGVAR(tacpad,bodyPlain), -1, _body];
            _sub ctrlSetPosition [0, _rowY, _w, _h];
            _sub ctrlCommit 0;
            private _used = [_sub, _w, _h] call ((_registry get _x) # 3);
            if (isNil "_used" || {!(_used isEqualType 0)} || {_used < 0}) then {_used = _h};
            _sub ctrlSetPositionH _used;
            _sub ctrlCommit 0;
            _rowY = _rowY + _used;
        } forEach _tools;
        _rowY
    };
};
// What the body took, -1 when the panel does not say (FUNC(panelFit)).
if (isNil "_used" || {!(_used isEqualType 0)}) then {_used = -1};
_used
