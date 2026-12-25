#include "script_component.hpp"
/*
 * Author: YonV
 * The edge of the flight panel that has the F keys. Two flight panels: the
 * item says (user, 2026-12-24: "the right version of it has the F keys on the
 * right, the left have the left"; FLY_DUAL_KEYS_EDGE); that panel shows the
 * apps, the other the map (FUNC(overlayPair)). One flight panel: its own edge
 * (FUNC(overlayEdge)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * An edge from EDGES <STRING>
 *
 * Example:
 * [] call tacbft_devices_fnc_overlayKeysEdge
 *
 * Public: No
 */

(createHashMapFromArray FLY_DUAL_KEYS_EDGE) getOrDefault [[] call FUNC(overlayItem), [PANEL_DEVICE] call FUNC(overlayEdge)]
