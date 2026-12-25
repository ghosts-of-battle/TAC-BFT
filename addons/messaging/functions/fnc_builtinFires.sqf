#include "script_component.hpp"
/*
 * Author: YonV
 * The three calls for fire the mod carries (part of FUNC(builtinCards)): by
 * grid, polar from the observer, and a shift from a known point. One player to
 * another; starters, as FUNC(builtinRequests) has them.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Cards, each [id, title, short, lines, options] <ARRAY>
 *
 * Example:
 * private _cards = [] call tacbft_messaging_fnc_builtinFires
 *
 * Public: No
 */

private _mission = [["required", true], ["exclusive", "mission"]];
private _targetGrid = [["required", true], ["source", "mapClick"], ["noCur", true]];
private _fnc_tick = {
    params ["_group", "_words"];
    private _letters = ["A", "B", "C", "D", "E", "F"];
    _words apply {[_letters select (_words find _x), _x, "bool", [["exclusive", _group]]]}
};

// The lines after the target; a polar and a shift also ask where the observer is.
private _fnc_common = {
    params ["_observerGrid"];
    private _observer = [["", "Observer call sign", "callsign", [["autoFill", "ownCallsign"]]]];
    if (_observerGrid) then {
        _observer pushBack ["", "Observer grid or map marker", "grid", [["source", "mapClick"]]];
    };
    [
        ["Warno 1", "TYPE OF MISSION", [
            ["A", "Adjust fire", "bool", _mission],
            ["B", "Fire for effect", "bool", _mission],
            ["C", "Suppress", "bool", _mission],
            ["D", "Immediate suppression", "bool", _mission]
        ]],
        ["Description", "TARGET DESCRIPTION", [["", "What, how many, in what cover", "textarea", []]]],
        ["Shape", "TARGET SHAPE (EMPTY = POINT)", (["shape", ["Point", "Area - the size is its radius", "Linear", "Creeping"]] call _fnc_tick) + [
            ["", "Size (m) - radius or length", "number", [["min", 0], ["max", CARD_FIRE_METRES_MAX]]]
        ]],
        ["End", "LINEAR / CREEPING - FAR END OR ATTITUDE", [
            ["", "Far end - grid or map marker", "grid", [["source", "mapClick"], ["noCur", true]]],
            ["", "Attitude (deg)", "number", [["min", 0], ["max", CARD_HEADING_MAX]]]
        ]],
        ["Engagement", "METHOD OF ENGAGEMENT", (["shell", ["HE", "Smoke", "Illumination", "Cluster", "Laser-guided", "Airburst"]] call _fnc_tick) + [
            ["", "Rounds per gun", "number", [["min", 1], ["max", CARD_FIRE_ROUNDS_MAX]]]
        ]],
        ["Danger Close", format ["DANGER CLOSE - UNDER %1 M", DANGER_CLOSE_ARTY], [
            ["DANGER CLOSE", "Danger close - tick to acknowledge", "bool", []],
            ["", "Distance to friendlies (m)", "number", [["min", 0], ["max", CARD_FIRE_METRES_MAX]]]
        ]],
        ["Method", "METHOD OF FIRE (EMPTY = ONE VOLLEY)", [
            ["INT", "Seconds between a gun's rounds", "number", [["min", 0], ["max", CARD_FIRE_INTERVAL_MAX]]],
            ["VOL", "Volleys", "number", [["min", 1], ["max", CARD_FIRE_VOLLEYS_MAX]]],
            ["CONT", "Or continuous for (min)", "number", [["min", 0], ["max", CARD_FIRE_MINUTES_MAX]]]
        ]],
        ["Control", "METHOD OF FIRE CONTROL", ["control", ["Fire when ready", "At my command", "Time on target", "Cannot observe"]] call _fnc_tick],
        ["TOT", "TIME ON TARGET (IF C)", [["", "1430, 143015, or +5 for 5 min from now", "time", []]]],
        ["Observer", "OBSERVER", _observer],
        ["Warno 2", "GUNS", [["", "Guns to fire; empty = all", "number", [["min", 0], ["max", CARD_FIRE_GUNS_MAX]]]]],
        ["Remarks", "REMARKS", [["", "Remarks", "textarea", []]]]
    ]
};

private _fnc_options = {
    params ["_subject", "_anchor", "_targetLine"];
    [
        ["priority", PRIORITY_FLASH],
        ["shortLines", [_targetLine, "Warno 1", "Description"]],
        ["anchor", _anchor],
        ["transitionsTo", "ISSUED"],
        ["replyableWith", REPLIES_TASK],
        ["subject", _subject],
        ["dangerClose", DANGER_CLOSE_ARTY],
        ["starter", true]
    ]
};

private _fnc_shift = {
    params ["_line", "_label", "_hint", "_words"];
    [_line, _label, [
        ["", _hint, "choice", [["choices", _words]]],
        ["", "Metres", "number", [["min", 0], ["max", CARD_FIRE_METRES_MAX]]]
    ]]
};

[
    ["callforfire", "CALL FOR FIRE - GRID", "CFF GRID", [
        ["Warno 3A", "TARGET - GRID", [["", "Target grid or map marker", "grid", _targetGrid]]]
    ] + ([false] call _fnc_common), ["CFF GRID {Warno3A.A} - {Description.A}", "Warno3A.A", "Warno 3A"] call _fnc_options],

    ["cffpolar", "CALL FOR FIRE - POLAR", "CFF POLAR", [
        ["Polar", "TARGET - POLAR FROM THE OBSERVER", [
            ["", "Direction (deg)", "number", [["required", true], ["min", 0], ["max", CARD_HEADING_MAX]]],
            ["", "Distance (m)", "number", [["required", true], ["min", 1], ["max", CARD_FIRE_POLAR_MAX]]]
        ]]
    ] + ([true] call _fnc_common), ["CFF POLAR {Polar.A} {Polar.B} - {Description.A}", "", "Polar"] call _fnc_options],

    ["cffshift", "CALL FOR FIRE - SHIFT", "CFF SHIFT", [
        ["Known", "KNOWN POINT", [["", "Grid or map marker of the known point", "grid", _targetGrid]]],
        ["Lateral", "SHIFT - LEFT / RIGHT (M)", "Left or right", ["LEFT", "RIGHT"]] call _fnc_shift,
        ["Range", "SHIFT - ADD / DROP (M)", "Add or drop", ["ADD", "DROP"]] call _fnc_shift,
        ["Vertical", "SHIFT - UP / DOWN (M)", "Up or down", ["UP", "DOWN"]] call _fnc_shift
    ] + ([true] call _fnc_common), ["CFF SHIFT {Known.A} - {Description.A}", "Known.A", "Known"] call _fnc_options]
]
