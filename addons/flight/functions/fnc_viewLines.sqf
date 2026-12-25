#include "script_component.hpp"
/*
 * Author: YonV
 * A flight app's page on the phone and the side devices, the flying view: its
 * title, then a line per value, as tacbft_devices_fnc_overlayPage takes them.
 *
 * Arguments:
 * 0: Title <STRING>
 * 1: What stands beside it, "" for nothing <STRING>
 * 2: [label, value, RGBA or [], the label's RGBA or [] (optional)] each <ARRAY>
 * 3: Lines the page has room for <NUMBER>
 * 4: Text colour <ARRAY>
 * 5: Dim colour <ARRAY>
 *
 * Return Value:
 * Lines of structured text <ARRAY>. While a side panel asks for its list
 * (tacbft_devices_pageAskList; layout A, tacbft_devices_fnc_sideList): the
 * list - the title and what stands beside it the header, a label / value row
 * per value <HASHMAP>
 *
 * Example:
 * ["STATE", "HAWK 1", [["FUEL", "62%", []]], 12, _ink, _dim] call tacbft_flight_fnc_viewLines
 *
 * Public: No
 */

params [["_title", "", [""]], ["_beside", "", [""]], ["_rows", [], [[]]], ["_room", 1, [0]], ["_ink", [], [[]]], ["_dim", [], [[]]]];

// A side panel's list (layout A): every value a label / value row.
if (missionNamespace getVariable [QEGVAR(devices,pageAskList), false]) exitWith {
    createHashMapFromArray [
        ["head", [_title, _beside, ""]],
        ["rows", _rows apply {_x params ["_label", "_value", ["_colour", []], ["_labelColour", []]]; [SIDE_ROW_PAIR, _label, _value, _colour, _labelColour]}],
        ["pick", -1],
        ["foot", ""]
    ]
};

private _inkHex = [_ink] call EFUNC(tacpad,hexOf);
private _dimHex = [_dim] call EFUNC(tacpad,hexOf);
private _lines = [format ["<t font='RobotoCondensedBold' color='%1'>%2</t>  <t color='%3'>%4</t>",
    _inkHex, [_title] call EFUNC(tacpad,xmlSafe), _dimHex, [_beside] call EFUNC(tacpad,xmlSafe)]];
{
    _x params ["_label", "_value", ["_colour", []], ["_labelColour", []]];
    private _hex = if (_colour isEqualTo []) then {_inkHex} else {[_colour] call EFUNC(tacpad,hexOf)};
    private _labelHex = if (_labelColour isEqualTo []) then {_dimHex} else {[_labelColour] call EFUNC(tacpad,hexOf)};
    _lines pushBack format ["<t align='left' color='%1'>%2</t>  <t align='left' color='%3'>%4</t>",
        _labelHex, [_label] call EFUNC(tacpad,xmlSafe), _hex, [_value] call EFUNC(tacpad,xmlSafe)];
} forEach (_rows select [0, (_room - 1) max 1]);
_lines
