#include "script_component.hpp"
/*
 * Author: YonV
 * A press or a typed value on the radio board (FUNC(radioBoard)). The setups
 * are handled here; everything else goes to the voice mod's "act" code. The
 * board is drawn again at the same scroll to show what the radio says now.
 *
 * Arguments:
 * 0: What - RADIO_ACT_SAVE, _LOAD, _DROP, or one of the voice mod's own <STRING>
 * 1: Radio id, or the setup's name <ANY>
 * 2: Value <ANY> (optional, default "")
 *
 * Return Value:
 * None
 *
 * Example:
 * ["volumeStep", "ACRE_PRC152_ID_1", 1] call tacbft_tacpad_fnc_radioPress
 *
 * Public: No
 */

params [["_what", "", [""]], "_id", ["_value", ""]];

private _spec = GVAR(radioSpec);
[] call FUNC(radioKeepScroll);

// Any press but the list's own closes the SETUP list.
if (_what isNotEqualTo RADIO_ACT_LIST) then {GVAR(radioListOpen) = false};

switch (_what) do {
    case RADIO_ACT_SAVE: {
        private _name = toUpper ((trim _value) select [0, RADIO_SETUP_NAME_MAX]);
        if (_name isEqualTo "") exitWith {};
        private _snapshot = [] call (_spec get "snapshot");
        if (_snapshot isNotEqualTo [] && {[_name, _snapshot] call FUNC(radioSetupSet)}) then {
            GVAR(radioPick) = RADIO_KEY_SETUP + _name;
        };
    };
    case RADIO_ACT_DROP: {
        [_id, []] call FUNC(radioSetupSet);
        GVAR(radioPick) = "";
    };
    // THE SETUP LIST (FUNC(radioBoard)): open or close it, pick an item, LOAD
    // the picked one - a presave of the mission's or one of his own.
    case RADIO_ACT_LIST: {GVAR(radioListOpen) = !GVAR(radioListOpen)};
    case RADIO_ACT_PICK: {GVAR(radioPick) = _value};
    case RADIO_ACT_APPLY: {
        private _cut = count RADIO_KEY_SETUP;
        if ((_value select [0, _cut]) isEqualTo RADIO_KEY_SETUP) then {
            GVAR(radioChanged) = true;
            [_value select [_cut], RADIO_PART_ALL] call FUNC(radioSetupLoad);
        } else {
            [_value select [count RADIO_KEY_LAYOUT]] call EFUNC(common,radioLayoutPick);
        };
    };
    default {
        if (_what isEqualTo RADIO_ACT_FREQ && {!([] call EFUNC(common,canSetRadio))}) exitWith {
            [_spec get "title", RADIO_LOCKED_NOTE] call EFUNC(notify,notify);
        };
        GVAR(radioChanged) = true;
        [_what, _id, _value] call (_spec get "act");
    };
};

// A moment later, not at once: the press is still running on a control the
// redraw deletes, and the standalone TFAR's mute answers on its own thread.
[{[_this] call FUNC(openApp)}, _spec get "app", RADIO_REDRAW_S] call CBA_fnc_waitAndExecute;
