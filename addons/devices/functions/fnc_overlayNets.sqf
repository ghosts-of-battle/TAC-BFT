#include "script_component.hpp"
/*
 * Author: YonV
 * The net chips of the page the net rows show - the walking view's bottom
 * row and the tablet's (docs/DESIGN_VOICE.md, "Nets on the devices"). The
 * nets are FUNC(netEntries)' (only nets the player is on, a net he cannot
 * reach drawn red, never hidden, the ear tag, receive only, a RING cell for
 * a ringing call), put on the eight net buttons by FUNC(netButtons); this
 * answers the four of the page shown.
 *
 * NUMBERED 1-8 STRAIGHT. A chip reads "<N> <NAME>": N is the SELECT NET N key
 * (FUNC(netSelect)), on either page. A radio channel's chip has no number
 * (FUNC(netChannels)): its channel is its key.
 *
 * NEVER A FREQUENCY. A net is a name.
 *
 * Arguments:
 * 0: FUNC(netButtons)' answer, when the caller already has it <ARRAY>
 *    (optional, default: asked here)
 * 1: All the buttons, not the page shown - the tablet's row <BOOL> (optional,
 *    default false)
 *
 * Return Value:
 * One entry per cell: [number (1-based, 0 for a channel),
 * label, active, net id, reachable, ear, muted, kind, quality 0-1,
 * transmitting, receive only] - kind "ring" for the ringing cell - or [] for
 * an empty cell; [] when he is on no net, or without the voice addon <ARRAY>
 *
 * Example:
 * private _nets = [] call tacbft_devices_fnc_overlayNets
 *
 * Public: Yes
 */

params [["_state", [], [[]]], ["_all", false, [false]]];

if (_state isEqualTo []) then {_state = [] call FUNC(netButtons)};
_state params [["_buttons", [], [[]]], ["_page", 0, [0]]];

private _first = [_page * NET_PAGE_SIZE, 0] select _all;
private _shown = _buttons select [_first, [NET_PAGE_SIZE, NET_BUTTONS] select _all];
if ((_shown findIf {_x isNotEqualTo []}) < 0) exitWith {[]};

private _out = [];
{
    if (_x isEqualTo []) then {
        _out pushBack [];
        continue;
    };
    private _entry = +_x;
    private _number = [_first + _forEachIndex + 1, 0] select ((_x select 7) isEqualTo NET_KIND_CHANNEL);
    _entry set [0, _number];
    // the name alone, for a row that colours the number apart (FUNC(overlayDraw))
    _entry set [11, _x select 1];
    if (_number > 0) then {_entry set [1, format ["%1 %2", _number, _x select 1]]};
    _out pushBack _entry;
} forEach _shown;

_out
