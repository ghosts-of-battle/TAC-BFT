#include "script_component.hpp"
/*
 * Author: YonV
 * MOVE TO and HOLD AT, the board's short command cards (TAC-BFT
 * docs/DESIGN_C2_APP.md, Orders from the board), registered as builtin
 * cards (tacbft_messaging_fnc_registerTemplate, ["builtin", true]); a mission or
 * PAC card of the same id stands over them and must keep lines Squad, Measure, Time
 * (keys Squad.A, Measure.A, Time.A). A task card: the thread opens ISSUED, the
 * squad answers WILCO or CANTCO, and FUNC(srvFiled) puts the answer on the
 * board. Every machine, in postInit, after messaging's own cards.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * How many were registered <NUMBER>
 *
 * Example:
 * [] call tacbft_c2_fnc_registerTemplates
 *
 * Public: No
 */

if (isNil QEFUNC(messaging,registerTemplate)) exitWith {0};

private _lines = [
    ["Squad", "SQUAD", [["", "The squad the order is for", "text", [["required", true]]]]],
    ["Measure", "MEASURE", [["", "The measure, from the board's columns", "text", [["required", true]]]]],
    ["Time", "TIME", [["", "When - optional, e.g. NLT 1430", "text", []]]]
];
private _made = 0;
{
    _x params ["_id", "_title"];
    private _options = [
        ["kind", "root"],
        ["transitionsTo", ORDER_STATE],
        ["replyableWith", ORDER_REPLIES],
        ["subject", format ["%1 {%2} - {%3}", _title, ORDER_MEASURE_KEY, ORDER_SQUAD_KEY]],
        ["builtin", true]
    ];
    if (([_id, _title, _title, _lines, _options] call EFUNC(messaging,registerTemplate)) isNotEqualTo "") then {_made = _made + 1};
} forEach [[ORDER_MOVE, "MOVE TO"], [ORDER_HOLD, "HOLD AT"]];
_made
