#include "script_component.hpp"
/*
 * Author: YonV
 * One button of a list host's reader (FUNC(readerPhone) and its columns): as
 * wide as its word at the one text size, a list row high. Filled in the
 * accent for the one that sends or starts, outlined in ink for the rest, dim
 * and with no press when it cannot be used now.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: [x, y, height] <ARRAY>
 * 2: Word <STRING>
 * 3: Style - "fill", "line" or "dim" <STRING>
 * 4: The press, gets [control] <CODE> (optional, default {})
 *
 * Return Value:
 * [The press control (controlNull when dim), width] <ARRAY>
 *
 * Example:
 * ([_head, [_x, 0, _rowH], "NEW", "fill", {...}] call tacbft_tacpad_fnc_phoneButton) params ["_hit", "_w"]
 *
 * Public: No
 */

params [["_parent", controlNull, [controlNull]], ["_at", [0, 0, 0], [[]], 3], ["_word", "", [""]], ["_style", "line", [""]], ["_code", {}, [{}]]];

_at params ["_bx", "_by", "_bh"];
private _bw = ([_word, true] call FUNC(textWidth)) + 2 * LIST_PAD_X;
if (isNull _parent) exitWith {[controlNull, _bw]};

private _ink = ["ink"] call FUNC(theme);
private _ground = +(["ground"] call FUNC(theme));
_ground set [3, 1];
private _rect = [_bx, _by, _bw, _bh];
private _hit = controlNull;
switch (_style) do {
    case "fill": {
        [_parent, _rect, ["accent"] call FUNC(theme)] call FUNC(drawFill);
        [_parent, _rect, _word, _ground, TEXT_BODY, true, "center", false, "", false] call FUNC(drawText);
        _hit = [_parent, _rect, _code] call FUNC(drawHit);
    };
    case "dim": {
        private _dim = ["dim"] call FUNC(theme);
        [_parent, _rect, _dim, RULE_THIN] call FUNC(drawFrame);
        [_parent, _rect, _word, _dim, TEXT_BODY, true, "center", false, "", false] call FUNC(drawText);
    };
    default {
        [_parent, _rect, _ink, RULE_THIN] call FUNC(drawFrame);
        [_parent, _rect, _word, _ink, TEXT_BODY, true, "center", false, "", false] call FUNC(drawText);
        _hit = [_parent, _rect, _code] call FUNC(drawHit);
    };
};
[_hit, _bw]
