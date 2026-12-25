#include "script_component.hpp"
/*
 * Author: YonV
 * The ATAK's full screen has opened. Dresses it in the carried ATAK's frame,
 * puts the map on the whole screen, makes the dialog the tacpad shell's host -
 * so TAC//MSG's reader and composer, TAC//C2 and TIMER open here, as panes from
 * the right (FUNC(paneRect)) - and builds what floats over the map
 * (FUNC(chrome)). The tablet's printed keys and knobs become presses over the
 * art. Opened by FUNC(bmsOpen), it is the battle management handheld's,
 * wearing that frame: its printed keys are its keys (FUNC(bmsKey)).
 *
 * Arguments:
 * 0: The dialog's display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};

uiNamespace setVariable [QGVAR(screen), _display];
GVAR(up) = true;
GVAR(panel) = "";
private _frame = GVAR(screenFrame);
([_frame, true] call FUNC(layout)) params ["_framePos", "_screenPos", "_texture", "_holePos"];
_display setVariable [QGVAR(rect), _screenPos];
_display setVariable [QGVAR(hole), _holePos];
_display setVariable [QGVAR(frame), _frame];
_display setVariable [QGVAR(follow), true];

private _frameCtrl = _display displayCtrl IDC_FRAME;
_frameCtrl ctrlSetText _texture;
_frameCtrl ctrlSetPosition _framePos;
_frameCtrl ctrlCommit 0;

// The map on the whole screen, opened on you at your walking zoom (the
// handheld's own on its full screen, FUNC(bmsOpen)).
// ctrlMapSetPosition: a map moved with ctrlSetPosition keeps its declared viewport.
// The map fills the case's opening, not past it: laid on the larger screen it
// drew over the case (user, 2026-12-24: "The screen is overlapping the
// corners ... the frame should be on top of the screen").
private _bms = GVAR(bms);
private _map = _display displayCtrl IDC_HOST_MAP;
_map ctrlMapSetPosition _holePos;
// Where it stands, for the number key (tacbft_bft_fnc_drawMemberKey).
_map setVariable [QEGVAR(bft,mapRect), _holePos];
// The squad list at the one text size, as the bar, the readout and the radio
// chip (user, 2026-12-24: "All same font and font size"). The BMS handheld's
// is its status bar's, the suite's (user, 2026-12-24: "the where I'm pointing
// ... should be the same font size as the squad").
_map setVariable [QEGVAR(bft,memberKeySize), [ATAK_LIST_U * ATAK_TEXT_K * (([_screenPos] call FUNC(unit)) # 1), [] call EFUNC(tacpad,fontH)] select _bms];
_map ctrlMapAnimAdd [0, [ZOOM_NOW, missionNamespace getVariable [QEGVAR(devices,phoneZoom), ZOOM_DEFAULT]] select _bms, getPosASL (call CBA_fnc_currentUnit)];
ctrlMapAnimCommit _map;
[_map, true] call FUNC(mapPrepare);

// The handheld's printed keys, as presses over the art: its app keys and
// arrows (FUNC(bmsKey)), each named for what it opens. The phones print none.
private _cfg = configFile >> "CfgTacbftDevices" >> _frame;
private _presses = [];
if (_bms) then {
    private _keyJobs = createHashMapFromArray BMS_PRINTED;
    private _arrowHelp = createHashMapFromArray BMS_ARROW_HELP;
    {
        _x params ["_name"];
        private _job = _keyJobs get _name;
        private _help = _arrowHelp getOrDefault [_job, _name];
        // An app key's help reads the key's app when it shows, not when the
        // screen opened: SETTINGS > KEYS can change it with the screen up.
        if (_job isEqualType 0) then {
            _help = {
                params ["_ctrl"];
                private _job = _ctrl getVariable [QGVAR(id), -1];
                private _name = ((BMS_PRINTED select {(_x # 1) isEqualTo _job}) param [0, [""]]) # 0;
                private _app = [missionNamespace getVariable [BMS_KEY_VARS param [_job, ""], ""]] call EFUNC(devices,appName);
                [_name, format [BMS_KEY_HELP, _name, _app]] select (_app isNotEqualTo "")
            };
        };
        _presses pushBack [_job, _x select [2, 4], _help];
    } forEach ((getArray (_cfg >> "keys")) select {(_x # 0) in _keyJobs});
};
_framePos params ["_fx", "_fy", "_fw", "_fh"];
{
    _x params ["_id", "_box", ["_help", "", ["", {}]]];
    _box params ["_kx", "_ky", "_kw", "_kh"];
    private _button = _display ctrlCreate [KEY_BUTTON_CLASS, -1];
    _button ctrlSetPosition [_fx + _kx * _fw, _fy + _ky * _fh, _kw * _fw, _kh * _fh];
    _button ctrlCommit 0;
    _button setVariable [QGVAR(id), _id];
    _button ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        private _id = _ctrl getVariable [QGVAR(id), ""];
        // A printed F key is that F key (FUNC(fkey)); a knob or the left keys
        // the ATAK's own press. Every key on the handheld's frame is its key.
        if (_id isEqualType 0 || GVAR(bms)) exitWith {[_id, ctrlParent _ctrl] call FUNC(fkey)};
        [ctrlParent _ctrl, _id] call FUNC(press);
    }];
    if (!isNil QEFUNC(tacpad,hoverHelp)) then {[_button, _help] call EFUNC(tacpad,hoverHelp)};
} forEach _presses;

// THE SHELL'S HOST. Its ESC and map-press handlers first, then this addon's
// keys (FUNC(keyDown) answers for a press the shell's handler closed an app on).
uiNamespace setVariable [QEGVAR(tacpad,appCurrent), ""];
// Every app in the pane laid out as a narrow list (HOST_LIST).
EGVAR(tacpad,paneList) = true;
uiNamespace setVariable [QEGVAR(tacpad,paneHandler), {
    params ["_kind"];
    [_kind] call FUNC(paneRect)
}];
[_holePos, _display] call EFUNC(tacpad,setHost);
[_display] call EFUNC(tacpad,appExits);
_display displayAddEventHandler ["KeyDown", {_this call FUNC(keyDown)}];
// SHIFT, CTRL AND ALT FOLLOWED HERE TOO (tacbft_devices_fnc_altTrack): a Ctrl
// let go over this screen never reached the mission display, so the walking
// view kept showing the radio channels after it closed (user, 2026-12-24: "a
// weird P", the platoon channel, "it's not supposed to be there").
if (!isNil QEFUNC(devices,altTrack)) then {
    _display displayAddEventHandler ["KeyDown", {[_this, true] call EFUNC(devices,altTrack); false}];
    _display displayAddEventHandler ["KeyUp", {[_this, false] call EFUNC(devices,altTrack); false}];
};

// Built one frame later, when the dialog is live (the tablet's lesson,
// tacbft_devices_fnc_onLoad: controls made inside onLoad were not seen).
[{
    params ["_display", "_screenPos", "_frame", "_holePos"];
    if (isNull _display) exitWith {};
    EGVAR(tacpad,mapOnly) = true;
    [] call EFUNC(tacpad,open);
    private _notify = [_display, _screenPos, true, _frame, _holePos] call FUNC(chrome);
    _display setVariable [QGVAR(chromeKey), [] call FUNC(chromeKey)];
    _display setVariable [QGVAR(notifyRect), _notify];
    missionNamespace setVariable [QEGVAR(devices,notifyRect), _notify];
    [_display] call FUNC(chromeTick);
    GVAR(screenPFH) = [FUNC(screenTick), TICK, _display] call CBA_fnc_addPerFrameHandler;
}, [_display, _screenPos, _frame, _holePos]] call CBA_fnc_execNextFrame;
