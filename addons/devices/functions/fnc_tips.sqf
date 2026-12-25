#include "script_component.hpp"
/*
 * Author: YonV
 * THE POP-UP HINTS' WORDS (user, 2026-12-12), read once in preInit into
 * GVAR(tips). "map" is the tablet's map; a map tool and an app go by their own
 * id; "small:<page>" is a page of the phone and the side devices
 * (TIP_SMALL_PREFIX). Another addon may set one for its own app.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * What the hint is about -> [title, lines] <HASHMAP>
 *
 * Example:
 * private _tips = [] call tacbft_devices_fnc_tips
 *
 * Public: No
 */

createHashMapFromArray [
    [TIP_MAP, ["THE MAP", [
        "HOLD LEFT MOUSE ON THE MAP: THE ACTION MENU",
        "CLICK A MARK OR A MAN: HIS DETAILS",
        "DRAG: MOVE THE MAP.   WHEEL: ZOOM",
        "CROSSHAIR, TOP LEFT: CENTRE ON YOU AND FOLLOW",
        "KEYS F1 TO F8: WHAT IS WRITTEN BESIDE THEM",
        "MORE: THE KEYS CHANGE TO THE NEXT PAGE",
        "LEFT / RIGHT: THE APP BEFORE, THE APP AFTER",
        "HOLD THE RADIO KEY: THE KEYS ARE YOUR NETS",
        "CHANGE THE KEYS IN SETTINGS > KEYS"
    ]]],
    ["drop", ["DROP MARK", [
        "PRESS ONE OF YOUR 8 MARKS, THEN PRESS THE MAP",
        "WHO SEES IT: PICK BEFORE YOU DROP",
        "CHANGE THE 8 IN SETTINGS > MARKS"
    ]]],
    ["draw", ["DRAW", [
        "PICK WHAT IT IS FOR, THEN AN ICON, THEN PRESS THE MAP",
        "THE SIDE SETS A UNIT'S SHAPE: FRIEND OR HOSTILE",
        "LINE: RIGHT MOUSE ENDS IT",
        "PLACE KEEPS IT.   CANCEL DROPS IT",
        "DOUBLE-CLICK YOUR OWN TO CHANGE IT, DELETE REMOVES IT"
    ]]],
    ["tools", ["MAP TOOLS", [
        "PICK A TOOL, THEN PRESS THE MAP",
        "PRESS THE TOOL AGAIN TO STOP IT",
        "CLEAR TAKES THE DRAWINGS OFF"
    ]]],
    ["rb", ["RANGE LINE", [
        "NEW LINE, THEN PRESS THE START, THEN THE END",
        "A LINE ON A UNIT MOVES WITH IT",
        "X TAKES A LINE DOWN, CLEAR TAKES ALL"
    ]]],
    ["nav", ["NAV", [
        "PICK ON MAP, THEN PRESS A POINT OR A UNIT",
        "CLEAR ENDS IT"
    ]]],
    ["contacts", ["CONTACTS", [
        "YOUR GROUP FIRST, THEN THE OTHER GROUPS",
        "PRESS A NAME: THE MAP GOES THERE"
    ]]],
    ["layers", ["LAYERS", [
        "PRESS A LAYER TO SHOW OR HIDE IT",
        "EACH DEVICE KEEPS ITS OWN LAYERS"
    ]]],
    [READER_APP_ID, ["TAC//MSG", [
        "YOUR MESSAGES. PICK ONE TO READ AND ANSWER IT",
        "YOUR MESSAGE KEY OPENS AND CLOSES IT"
    ]]],
    ["squad", ["SQUAD", [
        "YOUR MEN: STATE, AMMO, LINK",
        "PRESS A MAN FOR HIS PAGE"
    ]]],
    ["radio", ["RADIO", [
        "YOUR RADIOS AND NETS",
        "HOLD THE RADIO KEY: F1 TO F8 ARE YOUR NETS"
    ]]],
    ["c2", ["TAC//C2", [
        "BOARD: WHICH SQUAD HAS REACHED WHAT",
        "MAP AND DRAW: ADD A MEASURE",
        "LIST: EVERY MEASURE"
    ]]],
    ["medic", ["MEDIC", [
        "THE PATIENT'S READINGS AND WOUNDS"
    ]]],
    ["arty", ["ARTY", [
        "CALCULATOR: YOUR GUN, THE TARGET, THE SOLUTION",
        "RANGE TABLES: PICK A CHARGE ALONG THE TOP"
    ]]],
    ["airtask", ["TASK", [
        "YOUR TASKING, OFF ITS MESSAGE",
        "STEER GOES TO THE NEXT POINT, ON THE MAP TOO",
        "WILCO TAKES IT.   OPEN SHOWS THE MESSAGES"
    ]]],
    ["airspace", ["AIRSPACE", [
        "THE AIRSPACE NEAR YOU, AGAINST YOUR HEIGHT",
        "RED: YOU ARE IN IT, AND IT SAYS THE WAY OUT",
        "PRESS ONE, THEN REQUEST TO ASK C2 TO ENTER IT"
    ]]],
    ["airthreat", ["THREAT", [
        "ENEMY AIR DEFENSE, AIRCRAFT, AND LAUNCHES AT YOU",
        "RED: INSIDE ITS RING, OR A LAUNCH",
        "MARK DRAWS THE LAUNCH'S BEARING ON YOUR MAP"
    ]]],
    ["airboard", ["AIR BOARD", [
        "EVERY AIRCRAFT ON YOUR SIDE",
        "PRESS ONE, THEN GIVE IT A MISSION, A MESSAGE OR A TASK"
    ]]],
    ["rangecard", ["RANGE CARD", [
        "YOUR WEAPON AND AMMO, ONE ROW EVERY 50 M",
        "ALL IN MILS"
    ]]],
    ["atragmx", ["ATRAGMX", [
        "TYPE RANGE, WIND AND TARGET SPEED",
        "SOLVE OR ENTER"
    ]]],
    ["weather", ["WEATHER", [
        "THE WEATHER WHERE YOU ARE"
    ]]],
    ["timer", ["TIMER", [
        "ALARMS AND A STOPWATCH, ONLY YOURS"
    ]]],
    ["settings", ["SETTINGS", [
        "SETUP: PICK YOUR UNIT AND ROLE",
        "KEYS: WHAT EACH KEY OPENS",
        "LAYERS AND BFT: WHAT THE MAP SHOWS"
    ]]],
    [VEHICLE_APP, ["VEHICLE STATUS", [
        "DAMAGE, FUEL, AMMO AND CREW"
    ]]],
    [TIP_SMALL_PREFIX + PAGE_MAP, ["YOUR DEVICE", [
        "F1-F4: THE PAGES BESIDE THEM, AGAIN: MAP",
        "HOLD LEFT, RIGHT OR DOWN: A QUICK LOOK AT YOUR APP",
        "UP: BACK TO THE BFT",
        "RADIO KEY HELD: YOUR NETS",
        "SET UP ON THE TABLET: SETTINGS"
    ]]],
    [TIP_SMALL_PREFIX + MSG_APP, ["MESSAGES", [
        "SHIFT + UP / DOWN: PICK ONE",
        "SHIFT + RIGHT: REPLIES ON THE KEYS"
    ]]],
    [TIP_SMALL_PREFIX + NAV_PAGE, ["NAV", [
        "THE ARROW TURNS TO YOUR TARGET"
    ]]]
]
