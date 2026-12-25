#include "script_component.hpp"
/*
 * Author: YonV
 * Lays the walking view out for one device on one edge: the frame, the
 * ground, the status cells, the map, the squad list, the talking
 * chip and the call strip, from the screen rectangle FUNC(overlayLayout)
 * answers and the rows FUNC(overlayRows) cuts it into. The net cells are
 * placed by FUNC(overlayDraw), because how many there are changes with the
 * radio in hand.
 *
 * Run once per placement, not per tick - FUNC(overlayTick) calls it only
 * when the device, the edge, the size, the opacity or the colour scheme has
 * changed.
 *
 * OPACITY is the player's (GVAR(overlayOpacity)): every control's fade is
 * one minus it, so the whole device - frame included - goes see-through
 * together.
 *
 * Arguments:
 * 0: The layer's display <DISPLAY>
 * 1: Device class in CfgTacbftDevices <STRING>
 * 2: Edge for a side device - "left" or "right" <STRING>
 *
 * Return Value:
 * Placed <BOOL>
 *
 * Example:
 * [_display, "phone", ""] call tacbft_devices_fnc_overlayPlace
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_device", "phone", [""]], ["_edge", "right", [""]]];

if (isNull _display) exitWith {false};

([_device, _edge] call FUNC(overlayLayout)) params ["_framePos", "_screenPos", "_texture"];
if (_texture isEqualTo "") exitWith {false};

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink"];
// The rows switch on the device's class, not its name (notes, 2026-10-30).
GVAR(overlayClass) = [_device] call FUNC(deviceClass);
private _rows = [_screenPos] call FUNC(overlayRows);
private _textH = _rows get "textH";
private _wash = [_ground # 0, _ground # 1, _ground # 2, OVERLAY_WASH_ALPHA];

// The key hints, beside each key in the screen (FUNC(overlayDraw) fills them).
[_display, _device, _framePos, _screenPos] call FUNC(hintPlace);
// The boot screen, the first time this device shows in a life (FUNC(boot)).
[_display, _device, _screenPos] call FUNC(boot);

private _frame = _display displayCtrl IDC_OVERLAY_FRAME;
_frame ctrlSetText _texture;
_frame ctrlSetPosition _framePos;

// The ground is the scheme's, fully opaque: the device is a thing in the
// hand, not a window over the world.
private _groundCtrl = _display displayCtrl IDC_OVERLAY_GROUND;
_groundCtrl ctrlSetPosition _screenPos;
_groundCtrl ctrlSetBackgroundColor [_ground # 0, _ground # 1, _ground # 2, 1];

private _call = _display displayCtrl IDC_OVERLAY_CALL;
_call ctrlSetPosition (_rows get "call");
_call ctrlSetFontHeight _textH;
_call ctrlSetBackgroundColor COLOUR_BAR_SCRIM;

// The quick-answer strip (2026-11-06), on the call strip's scrim.
private _ask = _display displayCtrl IDC_OVERLAY_ASK;
_ask ctrlSetPosition (_rows get "ask");
_ask ctrlSetFontHeight _textH;
_ask ctrlSetBackgroundColor COLOUR_BAR_SCRIM;

// The status cells: the row's type size; FUNC(overlayDraw) fits each cell's
// text under it by measure every tick.
{
    private _cell = _display displayCtrl IDC_OVERLAY_CELL(_forEachIndex);
    _cell ctrlSetPosition _x;
    // Numbers: the monospace (the two type roles, notes 2026-10-30).
    _cell ctrlSetFont FONT_MONO_BOLD;
    _cell ctrlSetFontHeight _textH;
} forEach (_rows get "status");

// The talking box on a wash of the ground, so it reads over any map.
private _talk = _display displayCtrl IDC_OVERLAY_TALK;
_talk ctrlSetPosition (_rows get "talk");
_talk ctrlSetFontHeight _textH;
_talk ctrlSetBackgroundColor _wash;

// The squad list: one column over the phone's map, two under the side
// devices'. Its height on the phone follows its length (FUNC(overlayDraw)).
private _squadRects = _rows get "squad";
{
    private _ctrl = _display displayCtrl _x;
    if (_forEachIndex < count _squadRects) then {
        _ctrl ctrlSetPosition (_squadRects select _forEachIndex);
        _ctrl ctrlSetFontHeight _textH;
        _ctrl ctrlShow true;
    } else {
        _ctrl ctrlShow false;
    };
} forEach [IDC_OVERLAY_SQUAD, IDC_OVERLAY_SQUAD2];

private _fade = 1 - (GVAR(overlayOpacity) max 0 min 1);
{
    _x ctrlSetFade _fade;
    _x ctrlCommit 0;
} forEach (allControls _display);

// THE MAP IS MOVED WITH ctrlMapSetPosition, AFTER THE COMMIT. It is declared
// 0 x 0 at the top left (overlay.hpp), and a map moved with ctrlSetPosition
// keeps that declared viewport for its world transform - so ctrlMapAnimAdd
// centred the player on the old origin, not on the screen hole, and the phone
// showed the squad's marks with the player off the edge (user screenshot,
// 2026-10-20). ctrlMapSetPosition moves the control and its transform together.
// The view's map (OVERLAY_MAP_IDCS).
// Open on the player at the player's zoom; FUNC(overlayFollow) keeps it there.
{
    private _map = _display displayCtrl _x;
    _map ctrlMapSetPosition (_rows get "map");
    // Where it stands, for the number key (tacbft_bft_fnc_drawMemberKey).
    _map setVariable [QEGVAR(bft,mapRect), _rows get "map"];
    // ...at the walking view's text size (user, 2026-12-24: "too small",
    // after half and then a quarter more), times the player's Squad names
    // size (user, 2026-12-24: "Add a setting to change it").
    _map setVariable [QEGVAR(bft,memberKeySize), _textH * MEMBER_KEY_WALK_K * GVAR(squadNamesSize)];
    // None on the flight panels (user, 2026-12-24: "not needed for flight").
    _map setVariable [QEGVAR(bft,memberKeyOff), _device in FLY_PANEL_FRAMES];
    [_map] call FUNC(overlayFollow);
} forEach OVERLAY_MAP_IDCS;

// THE COMPASS on the walking view's map, top left (user, 2026-12-24: "just a
// simple arrow, no big box"; "always points north depending on where I
// turn"), sized off the view's text. Shown over the map only
// (FUNC(sidePage)); it turns itself (tacbft_tacpad_fnc_compass).
ctrlDelete (_display getVariable [QGVAR(walkCompass), controlNull]);
(_rows get "map") params ["_mapX", "_mapY"];
// 25% smaller on the handhelds (user, 2026-12-24).
private _compassLineH = ([TEXT_BODY] call EFUNC(tacpad,textH)) * (_textH / ([] call EFUNC(tacpad,fontH))) * HANDHELD_COMPASS_K;
([_compassLineH] call EFUNC(tacpad,compassSize)) params ["_compassW", "_compassH"];
private _compass = _display ctrlCreate [QEGVAR(tacpad,bodyPlain), -1];
_compass ctrlSetPosition [_mapX + _textH * WALK_COMPASS_INSET_K * pixelW / pixelH, _mapY + _textH * WALK_COMPASS_INSET_K, _compassW, _compassH];
_compass ctrlCommit 0;
_compass ctrlEnable false;
[_compass, [0, 0], _compassLineH] call EFUNC(tacpad,compass);
_display setVariable [QGVAR(walkCompass), _compass];

true
