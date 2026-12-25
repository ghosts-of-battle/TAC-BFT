#include "script_component.hpp"
/*
 * Author: YonV
 * Lays a clickable, see-through button over each key printed on the device
 * frame, so the art is the button. Each CfgTacbftDevices keys[] entry names its
 * key and where it is, measured off the art (art/devices/frames/
 * frames_layout.json, written into frames.hpp by tools/gen_devices.py); the
 * name gives the button index FUNC(softKey) takes (KEY_NAME_INDEX). Large
 * devices print F1-F8 and the four arrows, the small ones F1-F4 and the arrows.
 * A printed POWER key (the vehicle tablet's) closes the device (KEY_POWER).
 *
 * THE ART'S KEY NAMES SHOW; THE BIND IS ON HOVER (user, 2026-11-01:
 * "way too small, put the F1 F2 etc back, then the keybind on hover"). The
 * tooltip names the key's CBA bind the way SETTINGS writes it (FUNC(keyLabel))
 * - a rebind shows the new key the next time the tablet opens.
 * What each key does is on its label in the strip (FUNC(hintPlace)).
 *
 * Arguments:
 * 0: The device dialog <DISPLAY>
 * 1: Frame class in CfgTacbftDevices <STRING>
 * 2: Frame position [x, y, w, h] - the canvas, as FUNC(layout) placed it <ARRAY>
 *
 * Return Value:
 * Number of buttons laid <NUMBER>
 *
 * Example:
 * [_display, "large", _framePos] call tacbft_devices_fnc_keyButtons
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_device", "", [""]], ["_framePos", [], [[]], 4]];
if (isNull _display) exitWith {0};

private _keys = getArray (configFile >> "CfgTacbftDevices" >> _device >> "keys");
_framePos params ["_fx", "_fy", "_fw", "_fh"];

private _indices = createHashMapFromArray KEY_NAME_INDEX;
private _values = [] call FUNC(keyValues);
private _laid = 0;
{
    _x params [["_name", "", [""]], "", ["_kx", 0, [0]], ["_ky", 0, [0]], ["_kw", 0, [0]], ["_kh", 0, [0]]];
    // The power key closes the device (KEY_POWER).
    if (_name isEqualTo KEY_POWER) then {
        private _power = _display ctrlCreate [QGVAR(keyButton), IDC_TABLET_KEY(_laid)];
        _power ctrlSetPosition [_fx + _kx * _fw, _fy + _ky * _fh, _kw * _fw, _kh * _fh];
        _power ctrlCommit 0;
        _power ctrlAddEventHandler ["ButtonClick", {[] call FUNC(close)}];
        [_power, KEY_POWER_HELP] call EFUNC(tacpad,hoverHelp);
        _laid = _laid + 1;
        continue;
    };
    private _index = _indices getOrDefault [_name, -1];
    if (_index < 0) then {continue};

    private _button = _display ctrlCreate [QGVAR(keyButton), IDC_TABLET_KEY(_laid)];
    _button ctrlSetPosition [_fx + _kx * _fw, _fy + _ky * _fh, _kw * _fw, _kh * _fh];
    _button ctrlCommit 0;
    _button setVariable [QGVAR(keyIndex), _index];
    _button ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        [_ctrl getVariable [QGVAR(keyIndex), -1]] call FUNC(softKey);
    }];
    // The tooltip names the printed key and its bind, not a numpad digit it
    // may not be on.
    private _label = [format ["%1_%2", QGVAR(button), [toLower _name, _name] select (_name select [0, 1] isEqualTo "F")]] call FUNC(keyLabel);
    private _slot = [_index, _index - KEY_INDEX_F5 + SOFT_KEY_COUNT] select (_index >= KEY_INDEX_F5);
    private _tip = if (_index < SOFT_KEY_COUNT || _index >= KEY_INDEX_F5) then {
        private _word = [_values param [_slot, ""]] call FUNC(keyWord);
        format ["%1 (%2): %3", _name, _label, [_word, "not set"] select (_word isEqualTo "")]
    } else {
        format ["%1 (%2)", (createHashMapFromArray TABLET_ARROW_TIPS) get _name, _label]
    };
    [_button, _tip] call EFUNC(tacpad,hoverHelp);
    _laid = _laid + 1;
} forEach _keys;

_laid
