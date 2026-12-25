#include "script_component.hpp"
/*
 * Author: YonV
 * The LAYERS pane laid out for a list host's narrow pane (HOST_LIST: the
 * ATAK; user, 2026-12-24: "The Layers app has not been redesigned. It is
 * still the one for the big tablet ... It is not space conscious"). FUNC(layersPanel)
 * hands over to it there. Each heading (FUNC(layerGroups)) is a small header
 * with how many of its rows are on, and folds; under it a compact row a layer:
 * its name, its note in dim, a tick box at the right, ticked when it is on for
 * the device that is open. A press flips it (FUNC(setLayer)), which raises
 * QGVAR(layersChanged) and the host draws the pane again; a fold raises
 * LIST_REDRAW_EVENT. The headings folded stay folded while the game runs.
 *
 * Arguments:
 * 0: Body to draw in <CONTROL>
 * 1: Width <NUMBER>
 * 2: Height <NUMBER>
 *
 * Return Value:
 * Height used <NUMBER>
 *
 * Example:
 * [_body, _w, _h] call tacbft_bft_fnc_layersList
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body || _w <= 0) exitWith {0};
private _class = [] call FUNC(viewClass);
private _shut = uiNamespace getVariable [QGVAR(layersShut), []];
private _rowH = LIST_ROW_ONE;
private _rowY = 0;
// A heading pressed folds or unfolds.
private _fnc_fold = {
    params ["_ctrl"];
    private _title = _ctrl getVariable [LIST_ROW_VALUE, ""];
    private _folded = uiNamespace getVariable [QGVAR(layersShut), []];
    if (_title in _folded) then {_folded deleteAt (_folded find _title)} else {_folded pushBack _title};
    uiNamespace setVariable [QGVAR(layersShut), _folded];
    [LIST_REDRAW_EVENT, []] call CBA_fnc_localEvent;
};

{
    _x params ["_title", "_layers"];
    private _states = _layers apply {([_class, _x # 0] call FUNC(layerShow)) isNotEqualTo SHOW_NO};
    private _open = !(_title in _shut);
    private _onCount = {_x} count _states;
    _rowY = _rowY + ([_body, [0, _rowY, _w], _title, [0, 1] select _open, _fnc_fold, _title, format [LAYERS_LIST_COUNT, _onCount, count _states]] call EFUNC(tacpad,listHead));
    if (_open) then {
        {
            _x params ["_layer", "_label", ["_note", "", [""]]];
            private _on = _states # _forEachIndex;
            [_body, [0, _rowY, _w, _rowH], _label, false, {
                params ["_ctrl"];
                (_ctrl getVariable [LIST_ROW_VALUE, []]) call FUNC(setLayer);
            }, [_class, _layer, !_on], "", [], _note, [0, 1] select _on] call EFUNC(tacpad,listRow);
            _rowY = _rowY + _rowH;
        } forEach _layers;
    };
} forEach ([] call FUNC(layerGroups));
_rowY
