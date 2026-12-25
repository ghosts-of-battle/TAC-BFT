#include "script_component.hpp"
/*
 * Author: YonV
 * Hangs on an ATAK map what the tablet's map carries (tacbft_devices_fnc_onLoad,
 * fnc_overlayOpen): you and your team (BFT's member icons, you as the large
 * icon with your facing), Point Man's route, the drawings on the draw
 * channels, the map tools' measures, the follow (FUNC(follow)) and the heading
 * line (FUNC(heading)). On the full screen too: BFT's tap menu on a track and
 * the radial menu on a held press (tacbft_tacpad_fnc_radialAttach).
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: Full screen - it takes presses <BOOL> (optional, default false)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, true] call tacbft_atak_fnc_mapPrepare
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_full", false, [false]]];

if (isNull _map || {_map getVariable [QGVAR(prepared), false]}) exitWith {};
_map setVariable [QGVAR(prepared), true];

// Followed first, so everything below is drawn on the map as it now stands.
_map ctrlAddEventHandler ["Draw", {_this call FUNC(follow)}];
_map ctrlAddEventHandler ["Draw", {_this call FUNC(heading)}];
if (!isNil QEFUNC(pointman,attach)) then {[_map] call OPTFUNC(pointman,attach)};
if ((missionNamespace getVariable [QEGVAR(draw,on), false]) && {!isNil QEFUNC(draw,attach)}) then {[_map] call EFUNC(draw,attach)};
if ((missionNamespace getVariable [QEGVAR(maptools,on), false]) && {!isNil QEFUNC(maptools,attach)}) then {[_map] call EFUNC(maptools,attach)};
if (!isNil QEFUNC(bft,drawMembers)) then {
    _map setVariable [QEGVAR(bft,memberDraw), true];
    _map setVariable [QEGVAR(bft,drawSelf), true];
    _map setVariable [QEGVAR(bft,selfLarge), true];
    // The marks in MIL-STD-2525 fills (MARK COLOURS), read by
    // tacbft_bft_fnc_drawTracks from the map each frame; kept up to date by
    // the ticks (FUNC(walkTick), FUNC(screenTick)).
    _map setVariable [QEGVAR(bft,kindFills), MARK_FILLS_SCREEN];
    _map ctrlAddEventHandler ["Draw", {_this call EFUNC(bft,drawMembers)}];
    if (_full) then {
        _map ctrlAddEventHandler ["MouseButtonClick", {_this call EFUNC(bft,mapClick)}];
    };
};
if (_full) then {
    [_map] call EFUNC(tacpad,radialAttach);
    [_map, {(ctrlParent _this) setVariable [QGVAR(follow), false]}] call EFUNC(tacpad,mapDragBreak);
};
