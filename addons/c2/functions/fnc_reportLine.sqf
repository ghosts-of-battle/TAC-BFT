#include "script_component.hpp"
/*
 * Author: YonV
 * One report line for C2.reports (TAC-BFT docs/DESIGN_C2_APP.md, Server
 * tick): "<squad> <STATUS> <name> <grid> <hh:mm>".
 *
 * Arguments:
 * 0: Squad name <STRING>
 * 1: What happened, the status word or the override text <STRING>
 * 2: The measure's name, "" for none <STRING>
 * 3: Where <ARRAY>
 *
 * Return Value:
 * Line <STRING>
 *
 * Example:
 * ["TACBFT 1-1", "CROSSED", "PL BLUE", getPosATL player] call tacbft_c2_fnc_reportLine
 *
 * Public: No
 */

params [["_squad", "", [""]], ["_word", "", [""]], ["_name", "", [""]], ["_pos", [0, 0, 0], [[]]]];

([_squad, _word, _name, mapGridPosition _pos, [] call FUNC(clock)] select {_x isNotEqualTo ""}) joinString " "
