#include "script_component.hpp"
/*
 * Author: YonV
 * A pilot pressed ACK, WILCO, HAVECO or CANTCO on the JVMF page (Hatchet's own
 * event, raised on every machine). On the machine of the one who pressed it, on one
 * of the bridge's messages, it is the reply in that thread: ROGER, WILCO or CANTCO.
 * HAVECO, and one the thread does not take now, goes as text.
 *
 * Arguments:
 * 0: Who answered <STRING>
 * 1: The cockpit message's id <STRING>
 * 2: The word <STRING>
 * 3: The time <STRING>
 * 4: Their unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["Pilot", "TACBFT/M12/0", "WILCO", "14:30", player] call tacbft_hatchet_fnc_answered
 *
 * Public: No
 */

params ["", ["_id", "", [""]], ["_word", "", [""]], "", ["_unit", objNull, [objNull]]];
if (isNull _unit || _unit isNotEqualTo player) exitWith {};
private _thread = GVAR(threads) getOrDefault [_id, ""];
if (_thread isEqualTo "") exitWith {};

private _answers = ANSWERS;
(_answers param [_answers findIf {(_x # 0) isEqualTo _word}, []]) params ["", ["_card", ""], ["_values", []]];
if !(_card in ([_thread] call EFUNC(tacpad,threadLegal))) then {
    _card = TEXT_CARD;
    _values = [[TEXT_FIELD, _word]];
};
[_card, _values, [], _thread] call EFUNC(messaging,submit);
