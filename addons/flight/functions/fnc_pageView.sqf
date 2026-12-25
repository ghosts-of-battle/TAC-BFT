#include "script_component.hpp"
/*
 * Author: YonV
 * FLIGHT, the aircraft's status on the phone, the side devices and the flight
 * panels (user, 2026-12-24, two flight panels: "Next one should be like flight
 * status info. Make sure it fits on the screen"). Made for the 3:5 panel, not
 * a tablet page cut down: one label / value per line, which the panel draws in
 * its own text size and scrolls (FUNC(viewLines), tacbft_devices_fnc_sideDraw).
 *
 *     STATUS            on ground, en route, on station, RTB (FUNC(status))
 *     SPEED, HEIGHT     in the flight units (FUNC(say)); the height over the
 *                       ground or the sea
 *     HEADING, ENGINE
 *     FUEL              the word green, amber from JOKER, red from BINGO
 *                       (FUNC(fuelColour)); the minutes left at the last five
 *                       minutes' burn (FUNC(burn)); JOKER / BINGO
 *     WEAPONS           in one word, then each kind's rounds, amber when low
 *                       (FUNC(arms))
 *     DAMAGE            the parts hit, amber, red from DAMAGE_RED; NONE green
 *
 * Arguments:
 * 0: The tile (unused) <ARRAY>
 * 1: Lines the page has room for <NUMBER>
 * 2: Slot (unused) <NUMBER>
 * 3: Text colour <ARRAY>
 * 4: Dim colour <ARRAY>
 *
 * Return Value:
 * Lines of structured text, or a side panel's list (FUNC(viewLines)) <ARRAY or HASHMAP>
 *
 * Example:
 * [_tile, 12, 0, _ink, _dim] call tacbft_flight_fnc_pageView
 *
 * Public: No
 */

params ["", ["_room", 1, [0]], "", ["_ink", [], [[]]], ["_dim", [], [[]]]];

private _vehicle = [] call FUNC(aircraft);
if (isNull _vehicle) exitWith {[]};

([_vehicle] call FUNC(name)) params ["_callsign"];
private _rows = [
    ["STATUS", [_vehicle] call FUNC(status), []],
    ["SPEED", [SAY_SPEED, vectorMagnitude velocity _vehicle] call FUNC(say), []],
    ["HEIGHT", [SAY_ALT, (getPos _vehicle) # 2] call FUNC(say), []],
    ["HEADING", ([(round getDirVisual _vehicle) mod DEG_FULL, FLIGHT_HEADING_DIGITS] call CBA_fnc_formatNumber) + toString [FLIGHT_DEGREE_SIGN], []],
    ["ENGINE", ["OFF", "ON"] select (isEngineOn _vehicle), []]
];

// The fuel.
([_vehicle] call FUNC(limits)) params ["_joker", "_bingo"];
// The word FUEL coloured, the number plain (user, 2026-12-24).
_rows pushBack ["FUEL", format ["%1%2", round (fuel _vehicle * PERCENT), "%"], [], [_vehicle] call FUNC(fuelColour)];
private _minutes = [_vehicle] call FUNC(burn);
_rows pushBack ["ENDURANCE", [format [FLIGHT_MINUTES, floor _minutes], FLIGHT_MEASURING] select (_minutes isEqualTo BURN_UNKNOWN), []];
_rows pushBack ["JOKER / BINGO", format ["%1%3 / %2%3", round (_joker * PERCENT), round (_bingo * PERCENT), "%"], []];

// The weapons.
([_vehicle] call FUNC(arms)) params ["_word", "_kinds"];
_rows pushBack ["WEAPONS", _word, [[_word] call FUNC(armsColour), []] select (_word isEqualTo ARMS_GREEN)];
{
    _x params ["_name", "_left", "_low"];
    _rows pushBack [_name, str _left, [[], FLIGHT_AMBER] select _low];
} forEach _kinds;

// The damage: the parts hit, worst first.
private _hit = ([_vehicle] call EFUNC(devices,vehicleDamage)) select {(_x # 1) >= DAMAGE_AMBER};
_hit = [_hit, [], {_x # 1}, "DESCEND"] call BIS_fnc_sortBy;
if (_hit isEqualTo []) then {
    _rows pushBack ["DAMAGE", "NONE", FLIGHT_GREEN];
} else {
    {
        _x params ["_part", "_worst"];
        _rows pushBack [["", "DAMAGE"] select (_forEachIndex isEqualTo 0), format ["%1 %2%3", _part, round (_worst * PERCENT), "%"], [FLIGHT_AMBER, FLIGHT_RED] select (_worst >= DAMAGE_RED)];
    } forEach _hit;
};

[FLIGHT_STATUS_TITLE, _callsign, _rows, _room, _ink, _dim] call FUNC(viewLines)
