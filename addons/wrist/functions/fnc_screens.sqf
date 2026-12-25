#include "script_component.hpp"
/*
 * Author: YonV
 * The screens in the watch's cycle now (docs/DESIGN_WATCH.md sections 5, 6, 10):
 * each one switched on in the settings; Squad only when paired and the BFT is
 * loaded, Net only when paired and a voice system is up. Time is the fallback
 * when everything else is off.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Screen ids, in cycle order <ARRAY>
 *
 * Example:
 * [] call tacbft_wrist_fnc_screens
 *
 * Public: No
 */

private _paired = [] call FUNC(paired);
private _out = WRIST_SCREENS select {
    private _screen = _x;
    (missionNamespace getVariable [format ["%1_%2", QGVAR(screen), _screen], true])
    && {!(_screen in WRIST_PAIRED_SCREENS) || {_paired && {switch (_screen) do {
        case SCREEN_SQUAD: {!isNil QEFUNC(bft,getTracks)};
        case SCREEN_NET: {!isNil QEFUNC(common,netSystem) && {([] call EFUNC(common,netSystem)) isNotEqualTo ""}};
        default {true};
    }}}}
};
[_out, [SCREEN_TIME]] select (_out isEqualTo [])
