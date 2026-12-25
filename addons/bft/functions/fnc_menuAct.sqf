#include "script_component.hpp"
/*
 * Author: YonV
 * A row of an icon menu was pressed. Run on the next frame: the menu that
 * holds the button is deleted or rebuilt, never inside its own click.
 *
 * MARKER opens TYPE / SIZE / NOTE; each opens its page, and a pick on the page
 * edits the reported track (FUNC(editTrack)). NOTE's SAVE reads the line.
 *
 * Arguments:
 * 0: Action <STRING>
 * 1: Data: the picked type, size index, or "save" <STRING>
 * 2: Hit [id, kind, object, pos] <ARRAY>
 * 3: Map control <CONTROL>
 * 4: Screen point [x, y] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["details", "", _hit, _map, _point] call tacbft_bft_fnc_menuAct
 *
 * Public: No
 */

[{
    params ["_act", "_data", "_hit", "_map", "_point"];
    private _id = _hit select 0;
    switch (true) do {
        case (_act isEqualTo "back"): {[_map, _hit, _point] call FUNC(menuOpen)};
        case (_act in [ACT_DETAILS, ACT_MARKER, ACT_TYPE, ACT_SIZE, ACT_NOTE] && _data isEqualTo ""): {
            [_map, _hit, _point, _act] call FUNC(menuOpen);
        };
        case (_act isEqualTo ACT_TYPE): {
            [] call FUNC(menuClose);
            [_id, "type", _data] call FUNC(editTrack);
        };
        case (_act isEqualTo ACT_SIZE): {
            [] call FUNC(menuClose);
            [_id, "echelon", parseNumber _data] call FUNC(editTrack);
        };
        case (_act isEqualTo ACT_NOTE): {
            private _text = ctrlText (uiNamespace getVariable [QGVAR(noteBox), controlNull]);
            [] call FUNC(menuClose);
            [_id, "note", trim (_text select [0, NOTE_MAX])] call FUNC(editTrack);
        };
        default {
            [] call FUNC(menuClose);
            [_act, _hit] call FUNC(act);
        };
    };
}, _this] call CBA_fnc_execNextFrame;
