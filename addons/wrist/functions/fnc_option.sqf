#include "script_component.hpp"
/*
 * Author: YonV
 * F1: the current screen's option (docs/DESIGN_WATCH.md section 5): Time local
 * or Zulu, Squad range, Nav next waypoint, HALO above ground or sea level, Dive
 * metres or feet. Net has none - the key is not taken.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [] call tacbft_wrist_fnc_option
 *
 * Public: No
 */

private _handled = true;
switch (GVAR(screen)) do {
    case SCREEN_TIME: {GVAR(zulu) = !GVAR(zulu)};
    case SCREEN_SQUAD: {
        private _ranges = SQUAD_RANGES;
        private _at = [GVAR(rangeIndex), (_ranges find GVAR(squadRange)) max 0] select (GVAR(rangeIndex) isEqualTo OPTION_SETTING);
        GVAR(rangeIndex) = (_at + 1) % count _ranges;
    };
    case SCREEN_NAV: {GVAR(navIndex) = GVAR(navIndex) + 1};
    case SCREEN_HALO: {
        private _now = [GVAR(haloAlt), GVAR(haloAltitude)] select (GVAR(haloAlt) isEqualTo OPTION_SETTING);
        GVAR(haloAlt) = (ALT_AGL + ALT_ASL) - _now; // the other of the two
    };
    case SCREEN_DIVE: {
        private _now = [GVAR(diveUnits), GVAR(units)] select (GVAR(diveUnits) isEqualTo OPTION_SETTING);
        GVAR(diveUnits) = (UNITS_METRES + UNITS_FEET) - _now; // the other of the two
    };
    default {_handled = false};
};
if (_handled) then {[] call FUNC(render)};
_handled
