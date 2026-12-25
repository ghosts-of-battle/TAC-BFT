#include "script_component.hpp"
/*
 * Author: YonV
 * Breaks a key label into lines that fit its cell: only between words, never in
 * one. The type gets smaller when the longest word is wider than the cell, or
 * when the lines stand taller than it (user, 2026-12-12: "words can wrap").
 *
 * Arguments:
 * 0: The label <STRING>
 * 1: Cell width <NUMBER>
 * 2: Cell height <NUMBER>
 * 3: Type height to start from <NUMBER>
 *
 * Return Value:
 * [lines, type height] <ARRAY>
 *
 * Example:
 * (["RADIO 1 CH 4", 0.1, 0.06, 0.025] call tacbft_devices_fnc_hintFit) params ["_lines", "_size"]
 *
 * Public: No
 */

params [["_word", "", [""]], ["_w", 0, [0]], ["_h", 0, [0]], ["_size", 0, [0]]];

private _parts = _word splitString " ";
if (_parts isEqualTo [] || _w <= 0 || _size <= 0) exitWith {[[], _size]};
_size = _size min _h;
private _widest = selectMax (_parts apply {_x getTextWidth [MAP_FIRST_HINT_FONT, _size]});
if (_widest > _w) then {_size = _size * _w / _widest};

private _lines = [];
for "_try" from 0 to HINT_SHRINK_MAX do {
    _lines = [];
    {
        private _last = count _lines - 1;
        private _joined = if (_last < 0) then {""} else {format ["%1 %2", _lines # _last, _x]};
        if (_joined isNotEqualTo "" && {(_joined getTextWidth [MAP_FIRST_HINT_FONT, _size]) <= _w}) then {
            _lines set [_last, _joined];
        } else {
            _lines pushBack _x;
        };
    } forEach _parts;
    if (count _lines * _size <= _h) then {break};
    _size = _size * HINT_SHRINK_K;
};
[_lines, _size]
