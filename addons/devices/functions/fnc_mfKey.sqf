#include "script_component.hpp"
/*
 * Author: YonV
 * UP / DOWN on the large tablets (BMS, vehicle, flight): zoom the map in / out
 * (MF_ZOOM_K), app open or not, asked first by FUNC(softKey). They are the
 * zoom keys (user, 2026-12-24: "The up and down arrow, which are supposed to
 * be zoom keys, don't actually do anything anymore"): with the flight tablet's
 * vehicle status always open they only ever scrolled. An app scrolls on the
 * mouse wheel. Every other key is left to FUNC(softKey).
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: Key index, as FUNC(softKey) has it <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [_display, KEY_INDEX_UP] call tacbft_devices_fnc_mfKey
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_index", -1, [0]]];

if (isNull _display || {!(_index in [KEY_INDEX_UP, KEY_INDEX_DOWN])}) exitWith {false};

private _map = _display displayCtrl IDC_TABLET_MAP;
(ctrlPosition _map) params ["_px", "_py", "_pw", "_ph"];
private _centre = _map ctrlMapScreenToWorld [_px + _pw / 2, _py + _ph / 2];
private _scale = ctrlMapScale _map * ([MF_ZOOM_K, 1 / MF_ZOOM_K] select (_index isEqualTo KEY_INDEX_DOWN));
_map ctrlMapAnimAdd [0, _scale, _centre];
ctrlMapAnimCommit _map;
true
