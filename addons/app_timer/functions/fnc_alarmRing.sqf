#include "script_component.hpp"
/*
 * Author: YonV
 * An alarm has come due: a notification, and a beep every ALARM_BEEP_PERIOD
 * seconds until GVAR(alarmRingUntil) - ALARM_RING_SECS, or until it is
 * silenced (FUNC(alarmSilence); the roster's RINGING - SILENCE). A second
 * alarm mid-ring moves the end back; there is one beeper.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_timer_fnc_alarmRing
 *
 * Public: No
 */

if (!hasInterface) exitWith {};

GVAR(alarmRingUntil) = time + ALARM_RING_SECS;
["Alarm", "Your alarm is going off.", ALARM_NOTE_COLOUR] call EFUNC(notify,notify);

if (GVAR(alarmBeepPFH) >= 0) exitWith {};
GVAR(alarmBeepPFH) = [{
    params ["", "_handle"];
    if (time >= GVAR(alarmRingUntil)) exitWith {
        GVAR(alarmBeepPFH) = -1;
        [_handle] call CBA_fnc_removePerFrameHandler;
    };
    playSoundUI [ALARM_BEEP_SOUND];
}, ALARM_BEEP_PERIOD, []] call CBA_fnc_addPerFrameHandler;
