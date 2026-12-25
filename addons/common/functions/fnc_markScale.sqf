#include "script_component.hpp"
/*
 * Author: YonV
 * How big a placed mark is drawn on a map, a share of its S / M / L size (user,
 * 2026-12-24: "as I zoom out, they are not covering the entire map"): full
 * size up to MARK_FULL_SCALE, then smaller with the map as it zooms out, never
 * under MARK_MIN_K.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * Share of the mark's size, 0-1 <NUMBER>
 *
 * Example:
 * private _k = [_map] call tacbft_common_fnc_markScale
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if (isNull _map) exitWith {1};
((MARK_FULL_SCALE / ((ctrlMapScale _map) max MARK_FULL_SCALE)) max MARK_MIN_K)
