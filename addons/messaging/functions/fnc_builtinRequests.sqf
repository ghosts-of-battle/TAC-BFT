#include "script_component.hpp"
/*
 * Author: YonV
 * The requests, the check-in, the BDA and the orders the mod carries (part of
 * FUNC(builtinCards)), one player to another: whoever it is sent to answers it
 * (ROGER, WILCO, ON TASK, CANTCO, CLOSE). Ids and line names are those of our
 * support core, so a mission that runs it reads them too. Each is a starter
 * (option "starter"): a built-in card another addon registers under the same id
 * takes its place (FUNC(registerTemplate)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Cards, each [id, title, short, lines, options] <ARRAY>
 *
 * Example:
 * private _cards = [] call tacbft_messaging_fnc_builtinRequests
 *
 * Public: No
 */

private _cards = [];
private _starter = ["starter", true];
private _task = [["transitionsTo", "ISSUED"], ["replyableWith", REPLIES_TASK], _starter];
private _remarks = ["Remarks", "REMARKS", [["", "Remarks", "textarea", []]]];
private _wind = ["Wind", "WIND", [["", "Surface wind - filled from the game", "text", [["autoFill", "wind"]]]]];
private _heading = ["Heading", "LAND HEADING", [["", "Degrees", "number", [["min", 0], ["max", CARD_HEADING_MAX]]]]];
private _lzTicks = [
    ["GREEN", "Secure, no threat", "bool", [["exclusive", "lz"]]],
    ["YELLOW", "Secure but threatened", "bool", [["exclusive", "lz"]]],
    ["RED", "Under fire", "bool", [["exclusive", "lz"]]]
];

private _fnc_marking = {
    params ["_label", "_hint"];
    [_label, [["", _hint, "choice", [["choices", MARKS_GROUND]]]]]
};

// A flight path: up to CARD_ROUTE_POINTS grids, in order.
private _fnc_points = {
    params ["_word"];
    private _fields = [];
    for "_n" from 1 to CARD_ROUTE_POINTS do {
        _fields pushBack ["", format ["%1 point %2 - grid or map marker, optional", _word, _n], "grid", [["source", "mapClick"], ["noCur", true]]];
    };
    _fields
};

// --- Reports -----------------------------------------------------------------

_cards pushBack ["checkin", "AIRFRAME CHECK-IN", "CHECK-IN", [
    ["Line 1", "AIRFRAME CALL SIGN", [["", "Call sign", "callsign", [["autoFill", "ownCallsign"]]]]],
    ["Line 2", "NUMBER AND TYPE OF AIRCRAFT", [["", "e.g. 2x AH-99", "text", []]]],
    ["Line 3", "POSITION AND ALTITUDE", [
        ["", "Grid or map marker", "grid", [["source", "mapClick"]]],
        ["ALT ", "Altitude (m)", "number", [["min", 0], ["max", CARD_ALT_MAX]]]
    ]],
    ["Line 4", "ORDNANCE", [["", "How many of each weapon", "textarea", []]]],
    ["Line 5", "TIME ON STATION (MIN)", [["", "Minutes available", "number", [["min", 0], ["max", CARD_STATION_MAX]]]]],
    ["Line 6", "ABORT CODE", [["", "From the flight lead", "text", []]]],
    ["Capabilities", "CAPABILITIES", [
        ["FMV", "Full-motion video", "bool", []],
        ["LASER", "Laser designator", "bool", []],
        ["IR", "IR pointer", "bool", []],
        ["NVG", "Night vision", "bool", []]
    ]],
    ["Laser", "LASER CODE", [["", "Four digits, 1111-1788", "number", [["min", CARD_LASER_MIN], ["max", CARD_LASER_MAX]]]]],
    ["Line 7", "REMARKS", [["", "Remarks", "textarea", []]]]
], [
    ["anchor", "Line3.A"],
    ["replyableWith", REPLIES_OPEN],
    ["shortLines", ["Line 1", "Line 5"]],
    ["subject", "CHECK-IN {Line1.A} - {Line2.A}"],
    _starter
]];

private _decision = [["exclusive", "decision"]];
_cards pushBack ["bda", "BATTLE DAMAGE ASSESSMENT", "BDA", [
    ["Target", "TARGET LOCATION", [["", "Target grid - in a thread, the thread's own point", "grid", [["source", "mapClick"], ["noCur", true], ["autoFill", "threadAnchor"]]]]],
    ["Result", "RESULT", [["", "What the strike did", "choice", [["required", true], ["choices", ["DESTROYED", "DAMAGED", "NO EFFECT", "NOT OBSERVED"]]]]]],
    ["Count", "COUNT", [["", "How many destroyed or damaged", "number", [["min", 0]]]]],
    ["Reattack", "DECISION", [
        ["RE-ATTACK", "Attack again", "bool", _decision],
        ["BACK TO STATION", "Wait for the next task", "bool", _decision],
        ["RTB", "Go home", "bool", _decision]
    ]],
    ["Remarks", "REMARKS", [["", "What was seen, what is left", "textarea", []]]]
], [
    ["kind", KIND_BOTH],
    ["anchor", "Target.A"],
    ["replyableWith", REPLIES_OPEN],
    ["shortLines", ["Result", "Reattack"]],
    ["subject", "BDA {Target.A} - {Result.A}"],
    _starter
]];

// --- Air support ---------------------------------------------------------------

// The 9-line (JP 3-09.3): lines 2 to 4 and the friendlies are filled by the
// composer from the IP, the target and where the sender stands.
_cards pushBack ["cas", "CAS REQUEST (9-LINE)", "CAS", [
    ["Control", "TYPE OF CONTROL", [
        ["1", "Type 1 - you see the aircraft and the target", "bool", [["exclusive", "control"]]],
        ["2", "Type 2 - you see the target, each pass cleared", "bool", [["exclusive", "control"]]],
        ["3", "Type 3 - cleared to engage within the limits given", "bool", [["exclusive", "control"]]]
    ]],
    ["Line 1", "IP / BP", [["", "Initial point - grid or map marker", "grid", [["source", "mapClick"], ["noCur", true]]]]],
    ["Line 2", "HEADING (IP TO TARGET)", [["", "Degrees - filled from the IP and the target", "text", [["autoFill", "ipHeading"]]]]],
    ["Line 3", "DISTANCE (IP TO TARGET)", [["", "Metres - filled from the IP and the target", "text", [["autoFill", "ipDistance"]]]]],
    ["Line 4", "TARGET ELEVATION", [["", "Metres - filled from the map", "text", [["autoFill", "targetElevation"]]]]],
    ["Line 5", "TARGET DESCRIPTION", [["", "What, how many, moving?", "textarea", [["required", true]]]]],
    ["Line 6", "TARGET LOCATION", [["", "Target grid or map marker", "grid", [["required", true], ["source", "mapClick"], ["noCur", true]]]]],
    ["Line 7", "MARK / CODE", [
        ["", "How the target is marked", "choice", [["choices", MARKS_TARGET]]],
        ["", "Laser code or mark detail", "text", []]
    ]],
    ["Line 8", "FRIENDLIES", [
        ["", "Direction and distance from the target - filled from your position", "text", [["autoFill", "friendlies"]]],
        ["DANGER CLOSE", format ["Under %1 m - tick to acknowledge", DANGER_CLOSE_CAS], "bool", []]
    ]],
    ["Line 9", "EGRESS", [["", "Way out - grid or map marker", "grid", [["source", "mapClick"], ["noCur", true]]]]],
    ["Remarks", "REMARKS", [["", "Restrictions, final attack heading, munitions", "textarea", []]]],
    ["TOT", "TIME ON TARGET", [["", "1430, 143015, or +5 for 5 min from now", "time", []]]]
], [
    ["priority", PRIORITY_FLASH],
    ["anchor", "Line6.A"],
    ["shortLines", ["Line 5", "Line 6", "Line 8"]],
    ["shortFields", ["Line8.B"]],
    ["subject", "CAS {Line6.A} - {Line5.A}"]
] + _task];

// The words of the attack run, in the 9-line's thread (docs/new/DESIGN_FLIGHT_APPS.md):
// the crew reads it back, calls IN and is CLEARED HOT by the one who asked; either says
// ABORT.
private _run = [["kind", KIND_REPLY], ["roots", ["cas"]], _starter];
_cards pushBack ["readback", "READBACK", "READBACK", [
    ["Text", "READBACK", [["", "Lines 4 and 6, and the restrictions", "textarea", [["required", true]]]]]
], [["allowedFrom", STATES_ANY_OPEN], ["subject", "READBACK {Text.A}"]] + _run];
_cards pushBack ["in", "IN", "IN", [
    ["Text", "DETAIL", [["", "Optional, e.g. FROM 090", "text", []]]]
], [
    ["transitionsTo", "IN_PROGRESS"],
    ["allowedFrom", ["RECEIPT", "ACCEPTED", "IN_PROGRESS"]],
    ["senderMustBe", "assignee"]
] + _run];
_cards pushBack ["clearedhot", "CLEARED HOT", "CLEARED HOT", [], [
    ["priority", PRIORITY_FLASH],
    ["allowedFrom", STATES_ANY_OPEN],
    ["senderMustBe", "issuer"]
] + _run];
_cards pushBack ["abort", "ABORT", "ABORT", [], [
    ["priority", PRIORITY_FLASH],
    ["allowedFrom", STATES_ANY_OPEN]
] + _run];

_cards pushBack ["onstation", "REQUEST ON STATION", "ON STATION", [
    ["Line 1", "TIME ON STATION (MIN)", [["", "Minutes wanted on station", "number", [["min", 1], ["max", CARD_STATION_MAX]]]]],
    ["Line 2", "AREA", [["", "Grid or map marker", "grid", [["required", true], ["source", "mapClick"]]]]],
    ["Remarks", "REMARKS", [["", "Threats, what it is wanted for", "textarea", []]]]
], [
    ["anchor", "Line2.A"],
    ["shortLines", ["Line 2"]],
    ["subject", "ON STATION {Line2.A}"]
] + _task];

// --- Lifts, drops, ground support ------------------------------------------------

_cards pushBack ["pickup", "PICKUP", "PICKUP", [
    ["Pickup", "PICKUP", [["", "Grid or map marker", "grid", [["required", true], ["source", "mapClick"]]]]],
    ["Pax", "PAX / LOAD", [["", "Passengers or load", "text", []]]],
    ["Marking"] + (["MARKING METHOD", "How the pickup is marked - the crew calls the colour"] call _fnc_marking),
    _heading,
    _wind,
    ["Obstacles", "OBSTACLES", [["", "Wires, trees, slope", "text", []]]],
    _remarks
], [
    ["anchor", "Pickup.A"],
    ["shortLines", ["Pickup"]],
    ["subject", "PICKUP {Pickup.A}"]
] + _task];

_cards pushBack ["hlz", "INSERTION (HLZ)", "INSERT", [
    ["Line 1", "DROP-OFF LZ", [["", "Grid or map marker", "grid", [["required", true], ["source", "mapClick"]]]]],
    ["Insert", "INSERTION", [
        ["LAND", "Land at the LZ", "bool", [["exclusive", "insert"]]],
        ["FAST ROPE", "Fast rope from the hover", "bool", [["exclusive", "insert"]]],
        ["RAPPEL", "Rappel from the hover", "bool", [["exclusive", "insert"]]]
    ]],
    ["Line 4", "SECURITY AT THE DROP-OFF", +_lzTicks],
    ["Line 5"] + (["MARKING METHOD", "How the LZ is marked - the crew calls the colour"] call _fnc_marking),
    _heading,
    ["Line 3", "PAX / LOAD", [["", "Passengers or load", "text", []]]],
    ["Line 6", "ROUTE TO THE LZ", ["Route"] call _fnc_points],
    ["Line 7", "EGRESS AFTER THE DROP", ["Egress"] call _fnc_points],
    _wind,
    ["Obstacles", "OBSTACLES", [["", "Wires, trees, slope", "text", []]]],
    _remarks
], [
    ["anchor", "Line1.A"],
    ["shortLines", ["Line 1", "Insert"]],
    ["subject", "INSERT {Line1.A}"]
] + _task];

_cards pushBack ["extract", "EXTRACTION (HLZ)", "EXTRACT", [
    ["Pickup", "PICKUP HLZ", [["", "Grid or map marker", "grid", [["required", true], ["source", "mapClick"]]]]],
    ["Station", "STATION", [["", "Where it holds until called in, optional", "grid", [["source", "mapClick"], ["noCur", true]]]]],
    ["Security", "LZ SECURITY", +_lzTicks],
    ["Marking"] + (["MARKING METHOD", "How the HLZ is marked - the crew calls the colour"] call _fnc_marking),
    ["Passengers", "NUMBER OF PASSENGERS", [["", "How many to lift", "number", [["min", 1], ["max", CARD_PAX_MAX]]]]],
    ["Egress", "EGRESS", ["Egress"] call _fnc_points],
    _wind,
    ["Obstacles", "OBSTACLES", [["", "Wires, trees, slope", "text", []]]],
    ["Remarks", "REMARKS", [["", "Threats at the pickup, casualties, who is in charge", "textarea", []]]]
], [
    ["anchor", "Pickup.A"],
    ["shortLines", ["Pickup", "Security"]],
    ["subject", "EXTRACT {Pickup.A}"]
] + _task];

_cards pushBack ["airdrop", "PARADROP", "PARADROP", [
    ["Line 1", "DROP ZONE", [["", "Grid or map marker", "grid", [["required", true], ["source", "mapClick"]]]]],
    ["Contents", "LOAD", [["", "Who or what jumps", "text", []]]],
    ["Marking"] + (["MARKING", "How the DZ is marked - the crew calls the colour"] call _fnc_marking),
    ["Line 6", "INGRESS LOCATION", [["", "Start of the run-in", "grid", [["source", "mapClick"], ["noCur", true]]]]],
    ["Line 7", "EGRESS LOCATION", [["", "Way out", "grid", [["source", "mapClick"], ["noCur", true]]]]],
    _remarks
], [
    ["anchor", "Line1.A"],
    ["shortLines", ["Line 1"]],
    ["subject", "PARADROP {Line1.A}"]
] + _task];

private _type = [["required", true], ["exclusive", "type"]];
_cards pushBack ["jump", "JUMP REQUEST", "JUMP", [
    ["Type", "TYPE", [
        ["HALO", "High altitude, low opening", "bool", _type],
        ["HAHO", "High altitude, high opening", "bool", _type],
        ["STATIC", "Static line", "bool", _type]
    ]],
    ["Passes", "PASSES", [["", "Passes over the DZ", "number", [["min", 1], ["max", CARD_PASSES_MAX]]]]],
    ["Red", "RED LIGHT", [["", "Grid or map marker - start of the run", "grid", [["required", true], ["source", "mapClick"], ["noCur", true]]]]],
    ["Green", "GREEN LIGHT", [["", "Grid or map marker - where the stick goes", "grid", [["required", true], ["source", "mapClick"], ["noCur", true]]]]],
    ["Pickup", "PICKUP", [["", "Grid or map marker, optional", "grid", [["source", "mapClick"]]]]],
    _remarks
], [
    ["anchor", "Green.A"],
    ["shortLines", ["Type", "Red", "Green"]],
    ["subject", "JUMP {Red.A} - {Green.A}"]
] + _task];

_cards pushBack ["qrf", "REACT/QRF LINK-UP", "QRF", [
    ["Line 2", "LINK-UP LOCATION", [["", "Grid or map marker", "grid", [["required", true], ["source", "mapClick"]]]]],
    ["Line 5", "ACTION ON ARRIVAL", [
        ["", "What the QRF does there", "choice", [["choices", CARD_QRF_ACTIONS]]],
        ["", "Detail", "text", []]
    ]],
    ["Signals", "RECOGNITION SIGNALS", [
        ["FAR ", "Far: smoke, panel, IR", "text", []],
        ["NEAR ", "Near: challenge and password", "text", []]
    ]],
    ["Line 3", "SUGGESTED ROUTE", [["", "Route to the link-up", "text", []]]],
    ["Line 4", "ATTACHMENTS NEEDED", [["", "Medic, engineer, armor", "text", []]]],
    ["Line 1", "WHO LINKS WITH WHO", [["", "Elements linking up", "text", []]]],
    _remarks
], [
    ["anchor", "Line2.A"],
    ["shortLines", ["Line 2", "Line 5"]],
    ["subject", "QRF LINK-UP {Line2.A} - {Line1.A}"]
] + _task];

private _items = [];
for "_n" from 1 to CARD_RESUPPLY_ITEMS do {
    _items pushBack [format ["Item %1", _n], format ["ITEM %1", _n], [
        ["", "What is needed", "text", [[], [["required", true]]] select (_n isEqualTo 1)],
        ["COUNT", "How many", "number", [["min", 1]]]
    ]];
};
_cards pushBack ["resupply", "RESUPPLY REQUEST", "RESUPPLY", _items + [
    ["Location", "DELIVERY POINT", [["", "Grid or map marker", "grid", [["required", true], ["source", "mapClick"]]]]],
    ["Method", "METHOD", [["", "How it is delivered", "choice", [["choices", CARD_RESUPPLY_METHODS]]]]],
    ["Marking"] + (["MARKING", "How the point is marked - the crew calls the colour"] call _fnc_marking),
    ["Remarks", "REMARKS", [["", "Threats at the point, who receives it", "textarea", []]]]
], [
    ["anchor", "Location.A"],
    ["shortLines", ["Item 1", "Location"]],
    ["subject", "RESUPPLY {Location.A} - {Method.A}"]
] + _task];

// --- Orders ------------------------------------------------------------------------

_cards pushBack ["opord", "OPORD", "OPORD", [
    ["Header", "OPORD", [["", "Title", "text", [["required", true]]], ["", "Date", "text", []]]],
    ["Situation", "1. SITUATION", [["", "Enemy, friendly, civil", "textarea", []]]],
    ["Mission", "2-3. MISSION AND EXECUTION", [["", "Who, what, where, when, why - and how", "textarea", []]]],
    ["AdminLog", "4. ADMIN AND LOGISTICS", [["", "Supply, medical, transport", "textarea", []]]],
    ["CommandSignal", "5. COMMAND AND SIGNAL", [["", "Chain of command, nets, signals", "textarea", []]]],
    ["ROE", "ROE", [["", "Rules of engagement", "textarea", []]]]
], [
    ["subject", "OPORD {Header.A}"],
    ["replyableWith", ["mettc"] + REPLIES_OPEN],
    ["shortLines", ["Header", "Mission"]],
    _starter
]];

_cards pushBack ["mettc", "METT-TC", "METT-TC", [
    ["Mission", "M - MISSION", [["", "The mission as you understand it", "textarea", []]]],
    ["Enemy", "E - ENEMY", [["", "Who, where, how strong, what they want", "textarea", []]]],
    ["Terrain", "T - TERRAIN AND WEATHER", [["", "Cover, obstacles, key ground, routes, weather", "textarea", []]]],
    ["Troops", "T - TROOPS AND SUPPORT", [["", "Own troops, attachments, support", "textarea", []]]],
    ["Time", "T - TIME", [["", "Time available, timings", "text", []]]],
    ["Civil", "C - CIVIL CONSIDERATIONS", [["", "Civilians, buildings, events", "textarea", []]]],
    ["Location", "LOCATION", [["", "Grid or map marker", "grid", [["source", "mapClick"]]]]]
], [
    ["kind", KIND_BOTH],
    ["subject", "METT-TC {Mission.A}"],
    ["anchor", "Location.A"],
    ["replyableWith", REPLIES_OPEN],
    ["shortLines", ["Mission", "Enemy", "Time"]],
    _starter
]];

_cards
