#include "script_component.hpp"
/*
 * Author: YonV
 * The walking view's pop-up hint: a card over the first device's map for the
 * page it shows (GVAR(tips), TIP_SMALL_PREFIX), until a device key is pressed
 * (FUNC(tipSmallClose)). Once for each page. Called on the walking view's tick
 * (FUNC(overlayDraw)); drawn again only when the page or the device changed.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * A card is up <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_tipSmall
 *
 * Public: No
 */

private _display = uiNamespace getVariable [OVERLAY_DISPLAY_VARS select 0, displayNull];
if (isNull _display) exitWith {GVAR(tipSmallId) = ""; false};
private _id = TIP_SMALL_PREFIX + (GVAR(pages) param [0, PAGE_MAP]);
private _due = CBA_missionTime >= GVAR(bootUntil) && {!GVAR(radioOpen)} && {[_id] call FUNC(tipDue)};
private _ctrl = _display getVariable [QGVAR(tipCtrl), controlNull];
if (!_due) exitWith {
    GVAR(tipSmallId) = "";
    ctrlDelete _ctrl;
    false
};
(ctrlPosition (_display displayCtrl IDC_OVERLAY_MAP)) params ["_mx", "_my", "_mw", "_mh"];
private _key = [_id, _mx, _my, _mw, _mh, EGVAR(tacpad,textScale)];
if (!isNull _ctrl && {_key isEqualTo (_display getVariable [QGVAR(tipKey), []])}) exitWith {true};
ctrlDelete _ctrl;
_display setVariable [QGVAR(tipKey), _key];
GVAR(tipSmallId) = _id;

(GVAR(tips) get _id) params ["_title", "_lines"];
private _w = _mw * TIP_SMALL_W_K;
// The one text size, smaller only when the longest line is wider than the screen.
private _all = [_title] + _lines + [TIP_SMALL_CLOSE];
private _textH = [false] call EFUNC(tacpad,fontH);
private _widest = selectMax (_all apply {_x getTextWidth [FONT_LABEL_BOLD, _textH]});
_textH = _textH * ((_w * HINT_SHRINK_K / _widest) min 1);
private _h = (count _all + 1) * _textH;
_ctrl = _display ctrlCreate ["RscStructuredText", -1];
_ctrl ctrlSetPosition [_mx + (_mw - _w) / 2, _my + (_mh - _h) / 2, _w, _h];
_ctrl ctrlSetFontHeight _textH;
_ctrl ctrlSetBackgroundColor COLOUR_BAR;
_ctrl ctrlCommit 0;
_ctrl ctrlSetStructuredText parseText format [
    "<t align='center' font='%1' color='%2'>%3</t><br/><t align='center' font='RobotoCondensed' color='%2'>%4</t><br/><t align='center' font='RobotoCondensed' color='%5'>%6</t>",
    FONT_LABEL_BOLD, HTML_TEXT, [_title] call EFUNC(tacpad,xmlSafe),
    (_lines apply {[_x] call EFUNC(tacpad,xmlSafe)}) joinString "<br/>", HTML_DIM, TIP_SMALL_CLOSE
];
_display setVariable [QGVAR(tipCtrl), _ctrl];
true
