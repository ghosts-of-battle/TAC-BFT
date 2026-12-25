#include "script_component.hpp"
/*
 * Author: YonV
 * Stops the ringing alarm (FUNC(alarmRing)). The alarm has already fired; this
 * only ends the beeping.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Something was ringing <BOOL>
 *
 * Example:
 * [] call tacbft_app_timer_fnc_alarmSilence
 *
 * Public: No
 */

private _ringing = GVAR(alarmRingUntil) > time;
GVAR(alarmRingUntil) = -1;
if (GVAR(alarmBeepPFH) >= 0) then {
    [GVAR(alarmBeepPFH)] call CBA_fnc_removePerFrameHandler;
    GVAR(alarmBeepPFH) = -1;
};
_ringing
