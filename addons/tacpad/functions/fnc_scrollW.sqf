#include "script_component.hpp"
/*
 * Author: YonV
 * How much of a scrolling list's right edge to leave empty, so the scroll bar
 * never lies over a word (user, 2026-12-12: "any app that the scroll bar does not
 * cover text"): the game's own bar, read off RscControlsGroup, and a little air.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Width, in screen units <NUMBER>
 *
 * Example:
 * private _rowW = _bodyW - ([] call tacbft_tacpad_fnc_scrollW)
 *
 * Public: Yes
 */

if (isNil QGVAR(scrollBarW)) then {
    private _bar = getNumber (configFile >> "RscControlsGroup" >> "VScrollbar" >> "width");
    if (_bar <= 0) then {_bar = SCROLL_BAR_W};
    GVAR(scrollBarW) = _bar * SCROLL_AIR_K;
};
GVAR(scrollBarW)
