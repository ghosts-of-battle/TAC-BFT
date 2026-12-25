#include "script_component.hpp"
/*
 * Author: YonV
 * The radio set-up for the loaded radio mod (user, 2026-12-20: "basic channel
 * set up with extra info, with some presaves a player can apply"; "default
 * which is what folks get at start, the presaves they can apply in game via the
 * tablet"; "the save plans are a complete channel layout"; no groups, no radios
 * given): the PAC's when it gave some (FUNC(radioPlanSet)), else a TAC-Web
 * set-up's (tacbft_db_web "tfar" / "acre"), else the mission's tac\bft\radio.hpp
 * (description.ext CfgTacbftRadio; user, 2026-12-20: "ok lets move back to
 * having config files"):
 *
 *     class Default     tfarSr, tfarLr, acre343, acre152, acre117: a line each
 *     class Presaves    any number of classes, each a name and the same lines
 *
 * A line is the channels in order, "PLT 100, SQD 1 111" (FUNC(radioLine)).
 * Only the loaded radio mod's lines are read (RADIO_LINES_TFAR,
 * RADIO_LINES_ACRE). The acre152 line sets the PRC-152 and the PRC-148.
 *
 * The mod's own CfgTacbftRadio (common CfgTacbftRadio.hpp) fills what the
 * mission leaves out: a Default line the mission does not give is the mod's,
 * and a mission with no class Presaves has the mod's presaves.
 *
 * The first entry is the default (RADIO_BASE_ID): what every player gets at
 * start, every radio. The rest are the presaves, by their name (empty: the
 * class name), each a completely new channel set-up (channels only: no power,
 * ear, volume or start channel), that the player applies on the RADIO app
 * (FUNC(radioLayoutPick)) or the mission maker gives (FUNC(radioPresaveSet)).
 * A presave with no channels for the loaded mod is left out.
 *
 * The mission's set-up is read once and kept: it does not change in game.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Entries, each [id, name, radios]; a radio [kind, channel (0 keeps),
 * additional, ear ("" keeps), volume (0-10, -1 keeps), channels]; a channel
 * [number, name, tx MHz, rx MHz, power mW]. [] with none or no radio mod <ARRAY>
 *
 * Example:
 * private _layouts = [] call tacbft_common_fnc_radioPlan
 *
 * Public: Yes
 */

private _pac = missionNamespace getVariable [QGVAR(radioPlanPac), []];
if (_pac isNotEqualTo []) exitWith {_pac};
private _system = [] call FUNC(netSystem);
if !(_system in [NET_SYSTEM_TFAR, NET_SYSTEM_ACRE]) exitWith {[]};
private _web = (createHashMapFromArray (missionNamespace getVariable [QEGVAR(db,web), []])) getOrDefault [_system, []];
if (_web isNotEqualTo []) exitWith {_web};

if (isNil QGVAR(radioPlanMission)) then {GVAR(radioPlanMission) = createHashMap};
if (_system in GVAR(radioPlanMission)) exitWith {GVAR(radioPlanMission) get _system};

private _lines = [RADIO_LINES_ACRE, RADIO_LINES_TFAR] select (_system isEqualTo NET_SYSTEM_TFAR);
private _mod = configFile >> CFG_TACBFT_RADIO;
private _mission = missionConfigFile >> CFG_TACBFT_RADIO;

// One whole channel set-up from a class's lines: [kind, 0, 0, "", -1,
// channels] per radio. A line the class does not give is the fallback's
// (configNull: none). Channels only (user, 2026-12-20: "why are you setting
// ears", "don't do that").
private _fnc_setup = {
    params ["_class", "_fallback"];
    private _radios = [];
    {
        _x params ["_key", "_kinds", "_isChannel"];
        private _entry = _class >> _key;
        if (!isText _entry) then {_entry = _fallback >> _key};
        private _channels = [getText _entry, _isChannel] call FUNC(radioLine);
        if (_channels isEqualTo []) then {continue};
        {_radios pushBack [_x, 0, 0, "", -1, +_channels]} forEach _kinds;
    } forEach _lines;
    _radios
};

private _layouts = [];
private _default = [_mission >> RADIO_CFG_DEFAULT, _mod >> RADIO_CFG_DEFAULT] call _fnc_setup;
if (_default isNotEqualTo []) then {
    // First the default, what every player gets at start. Then the presaves:
    // the mission's when it has a class Presaves, else the mod's.
    _layouts pushBack [RADIO_BASE_ID, RADIO_BASE_NAME, _default];
    private _presaves = [_mod, _mission] select (isClass (_mission >> RADIO_CFG_PRESAVES));
    {
        private _name = trim getText (_x >> RADIO_CFG_NAME);
        if (_name isEqualTo "") then {_name = configName _x};
        // == is not case sensitive: "Default" is the default's too.
        if (_layouts findIf {(_x # 0) == _name} >= 0) then {
            WARNING_1(RADIO_PRESAVE_TAKEN,_name);
            continue;
        };
        private _radios = [_x, configNull] call _fnc_setup;
        if (_radios isEqualTo []) then {continue};
        _layouts pushBack [_name, toUpper _name, _radios];
    } forEach ("true" configClasses (_presaves >> RADIO_CFG_PRESAVES));
};

GVAR(radioPlanMission) set [_system, _layouts];
_layouts
