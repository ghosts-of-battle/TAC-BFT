#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the track list on a map control, every frame, off the list
 * FUNC(drawPrepare) built on the last tick (DESIGN_BFT_UI.md sections 6, 7, 9):
 * the NATO frame in its kind's colour (faded when stale), its label beside it
 * (off when zoomed out), a diagonal slash when the last report missed for lack
 * of GPS, the target number below right, echelon dots over a rolled-up unit.
 * Runways are a bar along the heading with their numbers, and in the Airspace
 * view a thin approach cone;
 * helipads an H, clusters only zoomed out (DESIGN_VIEWS.md sections 6, 7).
 * Shaped layer rows (measures: lines, areas, corridors, points, labels) are
 * drawn first, under the tracks, by FUNC(shapeDraw).
 * With the link red, a NO LINK note with a frozen-for timer sits at the top of
 * the map. The map never blanks.
 *
 * Called from FUNC(drawMembers), which every BFT map hangs on its Draw event.
 *
 * Arguments:
 * 0: The map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_bft_fnc_drawTracks
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if (!GVAR(on) || {isNull _map}) exitWith {};

private _scale = ctrlMapScale _map;
private _labels = _scale <= TRACK_LABEL_MAX_SCALE;
private _zoomedIn = _scale <= ZOOM_IN_SCALE;
// The one text size, for the signs drawn as text (H, echelon dots).
private _textSize = if (isNil QEFUNC(tacpad,fontH)) then {LABEL_SIZE_ALONE} else {[] call EFUNC(tacpad,fontH)};
private _fnc_screen = {
    params ["_sx", "_sy", "_dx", "_dy"];
    _map ctrlMapScreenToWorld [_sx + _dx * pixelW, _sy + _dy * pixelH]
};

// A MAP MAY ASK FOR TARGETS AS A MARK: its control carries
// tacbft_bft_targetMark - [texture, RGBA, label RGBA, size px, text size,
// font, label], set by the walking view (tacbft_devices_fnc_overlayOpen). A
// track holding a live target number is then that mark alone.
private _targetMark = _map getVariable [QGVAR(targetMark), []];
private _asMark = _targetMark isNotEqualTo [];
_targetMark params [["_markIcon", ""], ["_markColour", []], ["_markInk", []], ["_markPx", 0], ["_markTextSize", 0], ["_markFont", ""], ["_markLabel", ""]];

// A MAP MAY ASK FOR ITS OWN FILLS BY KIND: its control carries
// tacbft_bft_kindFills - kind -> [r, g, b], set by the ATAK (tacbft_atak:
// MIL-STD-2525 fills, user 2026-12-24). A kind it does not name keeps its
// colour setting; the track's alpha (its stale fade) stays.
private _kindFills = _map getVariable [QGVAR(kindFills), createHashMap];
private _ownFills = _kindFills isNotEqualTo createHashMap;

// HEIGHT SHADING under everything (FUNC(drawHeight)), when its layer is on.
[_map] call FUNC(drawHeight);

// SHAPED ROWS FIRST (FUNC(registerLayer)): lines, areas, corridors, measure
// points and labels, under the tracks so a track is never hidden by a fill.
{[_map, _x] call FUNC(shapeDraw)} forEach GVAR(drawShapes);

// Fire team colours, for players as dots (below).

{
    _x params ["_pos", "_icon", "_colour", "_label", "_gpsOk", "_tn", "_tnColour", "", ["_kind", ""], ["_object", objNull],
        "", "", ["_zoom", ZOOM_ANY], "", ["_echelon", ""], ["_shape", SHAPE_ICON], ["_ring", 0]];
    // A FRIENDLY WITH A LIVE LINK MOVES IN REAL TIME (user, 2026-12-24: "The
    // icons seem to be not really moving very well"): where he is now, every
    // frame. Stale (faded) or no GPS, he stays where he last reported.
    if (_gpsOk && {_kind in KINDS_LIVE} && {_object isEqualType objNull} && {alive _object} && {(_colour param [3, 1]) >= 1}) then {
        _pos = getPosATLVisual _object;
    };
    if (_ownFills) then {
        private _fill = _kindFills getOrDefault [_kind, []];
        if (_fill isNotEqualTo []) then {_colour = (_fill select [0, 3]) + [_colour param [3, 1]]};
    };
    if (_zoom isEqualTo ZOOM_IN && !_zoomedIn) then {continue};
    if (_zoom isEqualTo ZOOM_OUT && _zoomedIn) then {continue};
    private _text = ["", _label] select _labels;

    if (_shape isEqualTo SHAPE_RUNWAY) then {
        _ring params ["_length", "_touch", "_cone", "_heading"];
        [_map, _pos, RUNWAY_HALF_W, _length, _heading, _colour, _text, [[], _touch] select _cone] call FUNC(drawRunway);
        continue;
    };

    if (_asMark && _tn isNotEqualTo "") then {
        _map drawIcon [_markIcon, _markInk, _pos, _markPx, _markPx, 0, _markLabel, 0, _markTextSize, _markFont, "right"];
        _map drawIcon [_markIcon, _markColour, _pos, _markPx, _markPx, 0, "", 0];
        continue;
    };

    // ONE ICON SIZE (user, 2026-12-24): every track the same; the label its
    // own, outlined, no box behind it (user, 2026-12-24: "it's got a shading
    // box behind it. Doesn't need to have it") (FUNC(drawLabel)).
    private _px = TRACK_SIZE;
    _map drawIcon [_icon, _colour, _pos, _px, _px, 0, "", 0];
    [_map, _pos, _text, _colour, "right", _px, false] call FUNC(drawLabel);
    if (_shape isEqualTo SHAPE_HELIPAD) then {
        _map drawIcon [TRACK_BLANK, _colour, _pos, 0, 0, 0, HELIPAD_TEXT, LABEL_OUTLINE, _textSize, LABEL_FONT, "center"];
    };
    if (_ring > 0) then {
        _map drawEllipse [_pos, _ring, _ring, 0, _colour, ""];
    };

    if (!_gpsOk || _tn isNotEqualTo "" || _echelon isNotEqualTo "") then {
        private _screen = _map ctrlMapWorldToScreen _pos;
        _screen params ["_sx", "_sy"];
        private _half = _px * TRACK_SLASH_PX;
        if (!_gpsOk) then {
            _map drawLine [[_sx, _sy, -_half, _half] call _fnc_screen, [_sx, _sy, _half, -_half] call _fnc_screen, TRACK_SLASH_RGBA];
        };
        if (_tn isNotEqualTo "") then {
            private _offset = _px * TN_OFFSET;
            [_map, [_sx, _sy, _offset, _offset] call _fnc_screen, _tn, _tnColour] call FUNC(drawLabel);
        };
        if (_echelon isNotEqualTo "") then {
            _map drawIcon [
                TRACK_BLANK, _colour, [_sx, _sy, 0, -_px * ECHELON_OFFSET] call _fnc_screen,
                0, 0, 0, _echelon, LABEL_OUTLINE, _textSize, LABEL_FONT, "center"
            ];
        };
    };
} forEach GVAR(drawList);

// The icon menu's pins: path, range line, lock (FUNC(drawOverlays)).
[_map] call FUNC(drawOverlays);

// NO LINK: the link went red. Everything above is frozen where it was.
if (GVAR(link) isEqualTo LINK_RED && GVAR(redSince) >= 0) then {
    (ctrlPosition _map) params ["_cx", "_cy", "_cw", "_ch"];
    private _frozen = [CBA_missionTime - GVAR(redSince), "MM:SS"] call BIS_fnc_secondsToString;
    [
        _map, _map ctrlMapScreenToWorld [_cx + _cw / 2, _cy + _ch * NOLINK_TOP],
        format ["NO LINK  %1", _frozen], (LINK_COLOURS) get LINK_RED, "center"
    ] call FUNC(drawLabel);
};
