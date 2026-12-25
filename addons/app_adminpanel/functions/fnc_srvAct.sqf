#include "script_component.hpp"
/*
 * Author: YonV
 * Server: one admin action from the panel. The sender must be an admin by the
 * server's own records (tacbft_common_fnc_senderIsAdmin); TEMP ADMIN needs the
 * logged-in admin or the host. What must run where the unit lives goes there
 * (FUNC(cltLocal)); the rest is done here. The admin hears how it went
 * (FUNC(cltNote)).
 *
 * Arguments:
 * 0: The action <STRING>
 * 1: Who or what it is done to <OBJECT>
 * 2: Its arguments <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["heal", _man, []] remoteExecCall ["tacbft_app_adminpanel_fnc_srvAct", 2]
 *
 * Public: No
 */

params [["_verb", "", [""]], ["_target", objNull, [objNull]], ["_args", [], [[]]]];

if (!isServer || {!([] call EFUNC(common,senderIsAdmin))}) exitWith {};
([] call EFUNC(common,sender)) params ["_owner", "_admin"];

private _fnc_note = {
    params ["_text", ["_bad", false]];
    [_text, _bad] remoteExecCall [QFUNC(cltNote), _owner];
};
private _fnc_there = {
    params ["_verb", "_unit", ["_args", []], ["_answer", true]];
    // Its answer comes back through the server (FUNC(srvAnswer)).
    if (_answer) then {
        GVAR(answers) set [format ["%1:%2", owner _unit, _owner], diag_tickTime + ANSWER_WAIT];
    };
    [_verb, _unit, _args, _owner] remoteExecCall [QFUNC(cltLocal), _unit];
};
private _name = [toUpper name _target, ""] select (isNull _target);

switch (_verb) do {
    // ---------------------------------------------------------- the man --
    case "god";
    case "ammo";
    case "invisible": {
        if (isNull _target) exitWith {};
        private _var = format ["%1_%2", QUOTE(ADDON), _verb];
        private _on = !(_target getVariable [_var, false]);
        _target setVariable [_var, _on, true];
        if (_verb isEqualTo "invisible") then {_target hideObjectGlobal _on};
        [_verb, _target, [_on]] call _fnc_there;
        [format ["%1 %2 for %3.", toUpper _verb, ["off", "on"] select _on, _name]] call _fnc_note;
    };
    case "skill";
    case "arsenal";
    case "heal";
    case "wake";
    case "stabilize": {
        if (isNull _target) exitWith {};
        [_verb, _target, _args] call _fnc_there;
    };
    case "fps": {
        if (!isPlayer _target) exitWith {};
        ["fps", _target] call _fnc_there;
    };
    case "tempAdmin": {
        if (_owner isNotEqualTo SERVER_ID && {(admin _owner) isNotEqualTo ADMIN_LOGGED_IN}) exitWith {
            ["TEMP ADMIN needs #login or the host.", true] call _fnc_note;
        };
        private _uid = getPlayerUID _target;
        if (_uid isEqualTo "") exitWith {};
        private _on = !(_uid in GVAR(grants));
        if (_on) then {GVAR(grants) pushBackUnique _uid} else {GVAR(grants) = GVAR(grants) - [_uid]};
        ["grants", GVAR(grants)] call EFUNC(common,adminSource);
        [format ["%1 is %2 an admin for this mission.", _name, ["no longer", "now"] select _on]] call _fnc_note;
    };
    // ------------------------------------------------------ moving him --
    case "send": {
        // GO TO and BRING name who he goes to (argument 1); a map send does not.
        _args params [["_pos", [], [[]]], ["_to", objNull, [objNull]]];
        if (isNull _target || {count _pos < 2}) exitWith {};
        private _what = vehicle _target;
        private _driver = _what isEqualTo _target || {(driver _what) isEqualTo _target};
        // WHO HE GOES TO IS IN THE AIR (getPos: height above what is under it):
        // not his height, or he falls from it. A man alone gets a free seat in
        // that aircraft (FUNC(cltLocal) "seat", the ground below if the seat
        // fails); a vehicle, or no free seat, the ground (deck, sea) below.
        private _ride = vehicle _to;
        if (!isNull _to && {((getPos _ride) # 2) > GROUND_ABOVE_M}) then {
            _pos = (getPosATL _ride) select [0, 2];
            private _alone = _what isEqualTo _target || {(driver _what) isNotEqualTo _target};
            if (_alone && _ride isNotEqualTo _to && _ride isNotEqualTo _what && {(fullCrew [_ride, "", true]) findIf {isNull (_x # 0)} >= 0}) then {
                _ride = [_ride, [_pos, _target] call FUNC(safePos)];
            };
        };
        if (_ride isEqualType []) exitWith {["seat", _target, _ride] call _fnc_there};
        if (!_driver) then {
            ["dismount", _target] call _fnc_there;
            _what = _target;
        };
        private _at = [_pos, _what] call FUNC(safePos);
        [{(_this # 0) setPosASL (_this # 1)}, [_what, _at], parseNumber !_driver] call CBA_fnc_waitAndExecute;
        [format ["Moved %1.", _name]] call _fnc_note;
    };
    case "sendGroup": {
        _args params [["_pos", [], [[]]]];
        if (isNull _target || {count _pos < 2}) exitWith {};
        {
            private _what = vehicle _x;
            if (_what isEqualTo _x || {(driver _what) isEqualTo _x}) then {
                _what setPosASL ([_pos, _what] call FUNC(safePos));
            };
        } forEach units group _target;
        [format ["Moved %1's group.", _name]] call _fnc_note;
    };
    case "nudge": {
        _args params [["_east", 0, [0]], ["_north", 0, [0]]];
        if (isNull _target) exitWith {};
        private _what = vehicle _target;
        _what setPosASL ((getPosASL _what) vectorAdd [_east * NUDGE_M, _north * NUDGE_M, 0]);
    };
    case "unstuck": {
        if (isNull _target) exitWith {};
        private _what = vehicle _target;
        private _at = [getPosATL _what, _what] call FUNC(safePos);
        _what setPosASL _at;
        // On the ground its slope, off it (a deck, the sea) straight up. Set
        // where the vehicle is local - a driven one is the driver's - as
        // setVectorUp takes effect only there (FUNC(cltLocal)).
        private _onGround = !surfaceIsWater _at && {(_at # 2) - getTerrainHeightASL _at < GROUND_ABOVE_M};
        ["upright", _what, [[VECTOR_UP, surfaceNormal _at] select _onGround]] call _fnc_there;
        [format ["Unstuck %1.", toUpper getText (configOf _what >> "displayName")]] call _fnc_note;
    };
    case "mark": {
        _args params [["_kind", "smoke", [""]], ["_colour", "", [""]]];
        if (isNull _target) exitWith {};
        private _row = ([_kind] call FUNC(markColours)) select {(_x # 0) isEqualTo _colour};
        private _classes = (_row param [0, ["", "", []]]) # 2;
        private _class = _classes param [_classes findIf {isClass (configFile >> "CfgAmmo" >> _x)}, ""];
        if (_class isEqualTo "") exitWith {["That mark is not in this modset.", true] call _fnc_note};
        private _at = (getPosATL vehicle _target) vectorAdd [0, -MARK_SOUTH, 0];
        createVehicle [_class, _at, [], 0, "CAN_COLLIDE"];
        [format ["Marked %1.", _name]] call _fnc_note;
    };
    // --------------------------------------------------- his vehicle --
    case "repair": {
        if (isNull _target) exitWith {};
        _target setDamage 0;
        ["Repaired."] call _fnc_note;
    };
    case "refuel";
    case "rearm": {
        if (isNull _target) exitWith {};
        [_verb, _target] call _fnc_there;
    };
    case "dismount": {
        if (isNull _target) exitWith {};
        {["dismount", _x] call _fnc_there} forEach crew _target;
        ["Everyone out."] call _fnc_note;
    };
    // ------------------------------------------------------ the server --
    case "healAll": {
        // Quiet: one note here, not one from every machine.
        {["heal", _x, [true], false] call _fnc_there} forEach allPlayers;
        ["Healed everyone."] call _fnc_note;
    };
    case "zeus": {
        private _logic = getAssignedCuratorLogic _admin;
        if (!isNull _logic) exitWith {
            unassignCurator _logic;
            if (_logic getVariable [QGVAR(own), false]) then {deleteVehicle _logic};
            ["Zeus off."] call _fnc_note;
        };
        private _logic = (createGroup sideLogic) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        _logic setVariable [QGVAR(own), true];
        _admin assignCurator _logic;
        _logic addCuratorAddons activatedAddons;
        _logic addCuratorEditableObjects [allMissionObjects "All", true];
        ["Zeus on: press your Zeus key."] call _fnc_note;
    };
    case "lockState": {
        _args params [["_locked", false, [false]]];
        GVAR(locked) = _locked;
    };
    case "time": {
        _args params [["_id", "", [""]]];
        private _hour = switch (_id) do {
            case "dawn": {(([date] call BIS_fnc_sunriseSunsetTime) param [0, TIME_DAWN_ELSE]) max 0};
            case "dusk": {(([date] call BIS_fnc_sunriseSunsetTime) param [1, TIME_DUSK_ELSE]) - TIME_DUSK_EARLY};
            case "midnight": {0};
            default {TIME_NOON};
        };
        private _date = +date;
        _date set [3, floor _hour];
        _date set [4, round ((_hour % 1) * 60)];
        [_date] remoteExecCall ["setDate", 0];
        [format ["Time set: %1.", toUpper _id]] call _fnc_note;
    };
    case "weather": {
        _args params [["_id", "", [""]]];
        private _row = (WEATHER_PRESETS select {(_x # 0) isEqualTo _id}) param [0, []];
        if (_row isEqualTo []) exitWith {};
        (_row # 2) params ["_overcast", "_rain", "_fog"];
        0 setOvercast _overcast;
        0 setFog _fog;
        forceWeatherChange;
        0 setRain _rain;
        [format ["Weather set: %1.", toUpper _id]] call _fnc_note;
    };
    case "end": {
        _args params [["_ending", "end1", [""]]];
        INFO_2("mission ended by %1: %2",name _admin,_ending);
        [_ending, _ending isNotEqualTo "loser"] call BIS_fnc_endMissionServer;
    };
    case "shots": {
        GVAR(shotLog) = !GVAR(shotLog);
        publicVariable QGVAR(shotLog);
        [format ["Shot log %1.", ["off", "on"] select GVAR(shotLog)]] call _fnc_note;
    };
};
