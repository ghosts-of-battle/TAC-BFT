#include "script_component.hpp"
/*
 * Author: YonV
 * The waiting questions changed: the walking view redraws its strip now, not
 * on its next tick (the devices listen to QGVAR(askChanged)).
 *
 * A YES / NO QUESTION SAYS ITS KEYS (user, 2026-12-06: "any yes no questions
 * has a pop up saying < f9 yes, > f10 no"): a question with two answers is on
 * the device arrows - LEFT the first, RIGHT the second (FUNC(askKey)) - and a
 * popup names them with the keys as bound, once per question.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_tacpad_fnc_askChanged
 *
 * Public: No
 */

([] call FUNC(askCurrent)) params ["_id", "_ask"];
if (_id isNotEqualTo "" && {!isNil QEFUNC(notify,notify)}) then {
    private _items = [_id, _ask] call FUNC(askItems);
    private _text = _ask getOrDefault ["text", ""];
    private _seen = format ["%1/%2", _id, _text];
    if ((count _items) isEqualTo ASK_YES_NO && _seen isNotEqualTo GVAR(askYesNo)) then {
        GVAR(askYesNo) = _seen;
        private _fnc_key = {
            params ["_action", "_fallback"];
            if (isNil QEFUNC(devices,keyLabel)) exitWith {_fallback};
            [_action] call EFUNC(devices,keyLabel)
        };
        private _who = _ask getOrDefault ["who", ""];
        [
            [_who, ASK_YES_NO_TITLE] select (_who isEqualTo ""),
            format [ASK_YES_NO_FORMAT, _text,
                [QEGVAR(devices,button_left), ASK_LEFT_MARK] call _fnc_key, (_items # 0) # 0,
                [QEGVAR(devices,button_right), ASK_RIGHT_MARK] call _fnc_key, (_items # 1) # 0]
        ] call EFUNC(notify,notify);
    };
};

[QGVAR(askChanged), []] call CBA_fnc_localEvent;
