#include "script_component.hpp"
/*
 * Author: YonV
 * Works out this player's link state on the track tick
 * (docs/DESIGN_BFT_FUNCTIONS.md section 5, DESIGN_BFT_UI.md section 7):
 *
 * - red: no device and on foot
 * - white: a device equipped less than LINK_WHITE_S ago
 * - green: otherwise
 *
 * Raises the local CBA event tacbft_bft_linkChanged [new, old] on a change.
 *
 * Arguments:
 * 0: Mission time now <NUMBER>
 *
 * Return Value:
 * Link state <STRING>
 *
 * Example:
 * [CBA_missionTime] call tacbft_bft_fnc_linkUpdate
 *
 * Public: No
 */

params [["_now", 0, [0]]];

private _mounted = vehicle ACE_player isNotEqualTo ACE_player;
private _hasDevice = alive ACE_player && {_mounted || {[ACE_player] call FUNC(carriesDevice)}};

private _state = LINK_RED;
if (_hasDevice) then {
    if (GVAR(equippedAt) < 0) then {GVAR(equippedAt) = _now};
    _state = [LINK_GREEN, LINK_WHITE] select (_now - GVAR(equippedAt) < LINK_WHITE_S);
} else {
    GVAR(equippedAt) = -1;
};

private _was = GVAR(link);
if (_state isNotEqualTo _was) then {
    GVAR(link) = _state;
    // The NO LINK note's frozen-for timer runs from the moment a working link
    // went red. A player who never had a link gets no note.
    GVAR(redSince) = [-1, _now] select (_state isEqualTo LINK_RED && _was isNotEqualTo LINK_RED);
    [QGVAR(linkChanged), [_state, _was]] call CBA_fnc_localEvent;
};

_state
