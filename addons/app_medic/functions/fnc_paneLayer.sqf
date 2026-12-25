#include "script_component.hpp"
/*
 * Author: YonV
 * MEDIC's layer on MAP FIRST's map while it is open (docs/new/
 * PLAN_ATAK_STYLE.md step 15): every man of your squad who is not OK marked in
 * his state's triage colour (TRIAGE_COLOURS: arrest and unconscious red,
 * wounded yellow, dead grey) with his name and state, and the picked patient
 * (GVAR(patient)) ringed.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as tacbft_tacpad_fnc_registerPaneLayer has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_app_medic_fnc_paneLayer
 *
 * Public: No
 */

private _items = [];
private _colours = TRIAGE_COLOURS;
private _words = STATE_WORDS;
{
    private _state = ([_x] call FUNC(patientState)) param [0, STATE_OK];
    if (_state isEqualTo STATE_OK) then {continue};
    private _colour = _colours select (PANE_STATE_TRIAGE select _state);
    _items pushBack ["mark", _x, format ["%1 %2", name _x, _words select _state], _colour];
} forEach units group (call CBA_fnc_currentUnit);

if (!isNull GVAR(patient)) then {_items pushBack ["pick", GVAR(patient), name GVAR(patient)]};
_items
