#include "script_component.hpp"
/*
 * Author: YonV
 * The range rings on the walking view's map: two rings round the player, each
 * labelled with its radius at its top. Drawn every frame on the map's Draw
 * event, after FUNC(overlayFollow) has centred it, so they stay on him.
 *
 * THE RADII FOLLOW THE ZOOM (user, 2026-12-05: "the rings are missing"): fixed
 * at 25 m and 50 m they fell outside the map at a closer zoom than the design's.
 * The biggest pair of RING_SETS whose outer ring fits the map's half height is
 * drawn - 25 / 50 at the design's zoom.
 *
 * Arguments (map Draw event):
 * 0: The map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_devices_fnc_overlayDrawRings}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

private _unit = call CBA_fnc_currentUnit;
if (isNull _unit) exitWith {};

private _pos = getPosVisual _unit;
// Metres in the map's half height: screen height of RING_PROBE_M north.
private _probe = (_map ctrlMapWorldToScreen _pos) select 1;
private _probeTop = (_map ctrlMapWorldToScreen (_pos vectorAdd [0, RING_PROBE_M, 0])) select 1;
private _perMetre = ((_probe - _probeTop) / RING_PROBE_M) max 1e-9;
private _halfM = ((ctrlPosition _map) select 3) / 2 / _perMetre;
private _radii = RING_SETS select 0;
{
    if ((_x select 1) <= _halfM * RING_FILL) then {_radii = _x};
} forEach RING_SETS;
{
    _map drawEllipse [_pos, _x, _x, 0, COLOUR_RING, ""];
    _map drawIcon [
        BLANK_ICON,
        COLOUR_RING,
        _pos vectorAdd [0, _x, 0],
        0, 0, 0,
        format ["%1 m", _x],
        0, RING_TEXT_SIZE, "RobotoCondensed", "center"
    ];
} forEach _radii;
