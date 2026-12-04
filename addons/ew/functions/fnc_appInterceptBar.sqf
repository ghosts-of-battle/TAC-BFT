#include "script_component.hpp"
/*
 * Author: YonV
 * INTERCEPT's bottom bar (FUNC(appIntercept)), the MCS lock-and-jam bar:
 *
 *   < >      lock the signal before / after the locked one in the list
 *   RELEASE  drop the lock
 *   MAP      put the map on the locked signal (FUNC(showOnMap))
 *   LOCKED   its MHz, band and class
 *   JAM      his jammer on, targeted on the locked signal: the requests the
 *            old EA controls sent - mode barrage, filter targeted, freq on
 *            the track, on - in one FUNC(jamSet). While he already transmits
 *            on it, the button stops him (jamSet "on" false, the transmit
 *            switch's own request).
 *
 * JAM is dead, and says why, without a jammer, for anyone not ISR (targeted
 * tuning is ISR's - the server refuses it), with nothing locked, or on a
 * signal with no frequency his jammer can tune to.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The bar's rectangle [x, y, w, h] <ARRAY>
 * 2: The list as shown, in order <ARRAY>
 * 3: The locked track, [] for none <ARRAY>
 * 4: His jammer (FUNC(jamView)) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _rect, _shown, _locked, _view] call tacbft_ew_fnc_appInterceptBar
 *
 * Public: No
 */

params [
    ["_body", controlNull, [controlNull]],
    ["_rect", [0, 0, 0, 0], [[]], 4],
    ["_shown", [], [[]]],
    ["_locked", [], [[]]],
    ["_view", createHashMap, [createHashMap]]
];

_rect params ["_bx", "_by", "_bw", "_bh"];

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _pad = PAD * HOST_W;

_locked params [["_id", ""], ["_band", ""], "", "", "", ["_fix", []], "", "", "", ["_cuts", []], "", ["_mhz", 0]];
private _mapAt = if (_fix isNotEqualTo []) then {_fix} else {(_cuts param [count _cuts - 1, [[]]]) select 0};
private _isr = _view get "isr";
private _n = count _shown;
private _at = _shown findIf {(_x select 0) isEqualTo _id};
private _prevId = if (_n == 0) then {""} else {(_shown select ((((_at max 0) - 1) + _n) mod _n)) select 0};
private _nextId = if (_n == 0) then {""} else {(_shown select (((_at max -1) + 1) mod _n)) select 0};

private _fnc_lock = {
    params ["_ctrl"];
    GVAR(locked) = _ctrl getVariable [QGVAR(data), ""];
    [] call FUNC(appRedraw);
};

private _btnW = _bw * INTERCEPT_BTN_W;
private _x0 = _bx;
{
    _x params ["_label", "_handler", "_data", "_enabled"];
    [_body, [_x0, _by, _btnW - _pad, _bh], _label, false, _handler, _data, _enabled] call FUNC(appButton);
    _x0 = _x0 + _btnW;
} forEach [
    [ARROW_PREV, _fnc_lock, _prevId, _n > 0],
    [ARROW_NEXT, _fnc_lock, _nextId, _n > 0],
    ["RELEASE", _fnc_lock, "", _id isNotEqualTo ""],
    ["MAP", {
        params ["_ctrl"];
        [_ctrl getVariable [QGVAR(data), []]] call FUNC(showOnMap);
    }, _mapAt, _id isNotEqualTo "" && {count _mapAt >= 2}]
];

// What is locked, in words.
private _jamW = _bw * INTERCEPT_JAM_W;
private _textW = _bx + _bw - _jamW - _pad - _x0;
private _what = if (_id isEqualTo "") then {"NOTHING LOCKED"} else {
    format ["LOCKED %1 MHZ %2 %3 %2 %4 %2 %5", [_mhz] call FUNC(mhzText), MIDDOT, _band, [_locked, _isr] call FUNC(classShown), _id]
};
[_body, [_x0 + _pad, _by, _textW - _pad, _bh], _what, [_muted, _ink] select (_id isNotEqualTo ""), TEXT_BODY, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);

// JAM: targeted on the locked signal, or stop when already on it.
private _onIt = (_view get "onAir") && (_view get "targeted") && {_band isEqualTo (_view get "band")} && {abs (_mhz - (_view get "freq")) <= TARGET_BW_MHZ / 2};
private _jam = switch (true) do {
    case (!(_view get "hasJammer")): {["JAM - NO JAMMER", [], false]};
    case (!_isr): {["JAM - TARGETED IS ISR ONLY", [], false]};
    case (_id isEqualTo ""): {["JAM - LOCK A SIGNAL", [], false]};
    case (_mhz <= 0 || {!(_band in VEHICLE_BANDS)}): {["JAM - NOTHING TO TUNE TO", [], false]};
    case (_onIt): {[format ["JAMMING %1 - STOP", [_mhz] call FUNC(mhzText)], [["on", false]], true]};
    default {[format ["JAM %1 MHZ", [_mhz] call FUNC(mhzText)], [["mode", MODE_BARRAGE], ["filter", FILTER_TARGETED], ["freq", _id], ["on", true]], true]};
};
[_body, [_bx + _bw - _jamW, _by, _jamW, _bh], _jam select 0, true, {
    params ["_ctrl"];
    [player, _ctrl getVariable [QGVAR(data), []]] call FUNC(jamSet);
}, _jam select 1, _jam select 2] call FUNC(appButton);
