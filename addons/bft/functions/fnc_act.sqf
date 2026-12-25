#include "script_component.hpp"
/*
 * Author: YonV
 * Runs an icon menu action on a track (DESIGN_BFT_UI.md section 8,
 * DESIGN_BFT_FUNCTIONS.md section 7, actMessage .. actFires).
 *
 *   MESSAGE        the composer, addressed to the track's squad
 *   TUNE RADIO     the active net to the track's squad net (suite voice)
 *   SET WAYPOINT   a map marker on the last reported position, and the ACE
 *                  MicroDAGR waypoint list when it has one (not checked)
 *   SET PATH       a straight line from you to the track (again: off)
 *   RANGE LINE     bearing and distance pinned to the track (again: off)
 *   LOCK           the map follows the track (again: off)
 *   TARGET NUMBER  the next free number (FUNC(assignTargetNumber))
 *   CALL FOR FIRE  the CFF card, grid and target number filled in
 *   CAS            the CAS card, the same
 *   CLEAR          the reported track off every map
 *   SEND AS LZ     the INSERTION (HLZ) card with the helipad's grid as the LZ
 *
 * Arguments:
 * 0: Action <STRING>
 * 1: Hit [id, kind, object, pos] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["lock", _hit] call tacbft_bft_fnc_act
 *
 * Public: No
 */

params [["_act", "", [""]], ["_hit", [], [[]]]];
_hit params [["_id", ""], ["_kind", ""], ["_object", objNull], ["_pos", []]];

private _rec = [_id] call FUNC(trackById);
if (_rec isNotEqualTo []) then {_pos = _rec select TRACK_POS};
private _unit = _object;
if (!isNull _object && {!(_object isKindOf "CAManBase")}) then {_unit = effectiveCommander _object};
private _squad = [groupId group _unit, ""] select (isNull _unit);
private _fnc_toggle = {
    params ["_var"];
    missionNamespace setVariable [_var, ["", _id] select ((missionNamespace getVariable [_var, ""]) isNotEqualTo _id)];
};

switch (_act) do {
    case ACT_MESSAGE: {
        ["", "", false, ["", format ["G:%1", _squad]] select (_squad isNotEqualTo "")] call EFUNC(tacpad,composeOpen);
    };
    case ACT_TUNE: {
        private _nets = [] call EFUNC(common,netState);
        private _want = toUpper _squad;
        private _i = _nets findIf {toUpper (_x select 0) isEqualTo _want || {toUpper (_x select 1) isEqualTo _want}};
        if (_i < 0) exitWith {
            ["BFT", format ["No net for %1", [_squad, "that unit"] select (_squad isEqualTo "")]] call EFUNC(notify,notify);
        };
        [(_nets select _i) select 0] call OPTFUNC(voice,setActive);
    };
    case ACT_WAYPOINT: {
        deleteMarkerLocal QGVAR(waypoint);
        private _marker = createMarkerLocal [QGVAR(waypoint), _pos];
        _marker setMarkerTypeLocal MARKER_WAYPOINT;
        _marker setMarkerColorLocal "ColorWEST";
        _marker setMarkerTextLocal format ["WP %1", _rec param [TRACK_CALLSIGN, ""]];
        if (!isNil "ace_microdagr_fnc_deviceAddWaypoint") then {
            [_rec param [TRACK_CALLSIGN, "BFT"], AGLToASL _pos] call ace_microdagr_fnc_deviceAddWaypoint;
        };
    };
    case ACT_PATH: {[QGVAR(path)] call _fnc_toggle};
    case ACT_RANGE: {[QGVAR(rangeLine)] call _fnc_toggle};
    case ACT_LOCK: {[QGVAR(locked)] call _fnc_toggle};
    case ACT_NUMBER: {[_id] call FUNC(assignTargetNumber)};
    case ACT_CLEAR: {[_id] call FUNC(clearTrack)};
    case ACT_LZ: {
        ["", TEMPLATE_HLZ, false, "", [[FIELD_HLZ_GRID, _pos]]] call EFUNC(tacpad,composeOpen);
    };
    case ACT_CFF;
    case ACT_CAS: {
        // A target number first: CFF or CAS on an unnumbered target assigns
        // one (section 9). It comes back with the server's broadcast, so a
        // new number is not in this card yet.
        private _numbers = missionNamespace getVariable [QGVAR(targetNumbers), []];
        private _tn = _numbers param [_numbers findIf {(_x select 0) isEqualTo _id}, []];
        if (_tn isEqualTo []) then {[_id] call FUNC(assignTargetNumber)};
        private _cff = _act isEqualTo ACT_CFF;
        private _desc = format ["%1 %2", _tn param [1, ""], toUpper (_rec param [TRACK_TYPE, ""])];
        [
            "",
            [TEMPLATE_CAS, TEMPLATE_CFF] select _cff,
            false,
            "",
            [
                [[FIELD_CAS_GRID, FIELD_CFF_GRID] select _cff, _pos],
                [[FIELD_CAS_DESC, FIELD_CFF_DESC] select _cff, trim _desc]
            ]
        ] call EFUNC(tacpad,composeOpen);
    };
};
