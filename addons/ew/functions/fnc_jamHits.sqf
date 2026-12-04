#include "script_component.hpp"
/*
 * Author: YonV
 * Client: whether his jammer sits on a track right now, for the screens only
 * (the server decides what is jammed): a broadband barrage on its band, a
 * targeted barrage within half TARGET_BW_MHZ of its MHz, a sweep, or a spot
 * on that very track.
 *
 * Arguments:
 * 0: His jammer (FUNC(jamView)) <HASHMAP>
 * 1: Track, in the slice's layout (FUNC(publish)) <ARRAY>
 *
 * Return Value:
 * On it <BOOL>
 *
 * Example:
 * [_view, _track] call tacbft_ew_fnc_jamHits
 *
 * Public: No
 */

params [["_view", createHashMap, [createHashMap]], ["_track", [], [[]]]];

if !(_view getOrDefault ["onAir", false]) exitWith {false};

_track params [["_id", ""], ["_band", ""], "", "", "", "", "", "", "", "", "", ["_mhz", 0]];

switch (_view get "mode") do {
    case MODE_BARRAGE: {
        _band isEqualTo (_view get "band") && {!(_view get "targeted") || {abs (_mhz - (_view get "freq")) <= TARGET_BW_MHZ / 2}}
    };
    case MODE_SWEEP: {_band in VEHICLE_BANDS};
    case MODE_SPOT: {_id isEqualTo (_view get "track")};
    default {false};
}
