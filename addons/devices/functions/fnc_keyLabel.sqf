#include "script_component.hpp"
/*
 * Author: YonV
 * One of the mod's CBA keybinds as the player has it bound, for a line that
 * tells him which key to press: modifiers, then the key's own name - "NUM 9",
 * "CTRL+NUM 4"; UNBOUND when he cleared it, -- when there is no such bind.
 *
 * With parts, the modifiers and the key apart, for a label that has to
 * shorten them (FUNC(hintDraw)).
 *
 * Arguments:
 * 0: Keybind action id, in the TAC-BFT category <STRING>
 * 1: Parts (optional, default false) <BOOL>
 *
 * Return Value:
 * Key label, upper case <STRING>; with parts [modifier words, key] <ARRAY>
 *
 * Example:
 * [QEGVAR(tacpad_apps,ticKey)] call tacbft_devices_fnc_keyLabel
 *
 * Public: No
 */

params [["_action", "", [""]], ["_parts", false, [false]]];

private _bind = [TACBFT_CATEGORY, _action] call CBA_fnc_getKeybind;
if (isNil "_bind") exitWith {[KEY_LABEL_NONE, [[], KEY_LABEL_NONE]] select _parts};

(_bind param [5, [0, []]]) params [["_dik", 0, [0]], ["_mods", [], [[]]]];
if (_dik <= 1) exitWith {[KEY_LABEL_UNBOUND, [[], KEY_LABEL_UNBOUND]] select _parts};

private _words = [];
{
    if (_mods param [_forEachIndex, false]) then {_words pushBack _x};
} forEach ["SHIFT", "CTRL", "ALT"];
private _key = toUpper (((keyName _dik) splitString """") joinString "");
if (_parts) exitWith {[_words, _key]};
_words pushBack _key;

toUpper (_words joinString "+")
