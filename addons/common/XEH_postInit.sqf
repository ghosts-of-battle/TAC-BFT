#include "script_component.hpp"

// THE ADMIN FLAG IS THE SERVER'S (review S1, 2026-10-31). Each client used to
// set QGVAR(isAdmin) on itself after #login, and server checks trusted it, so
// any client could make itself admin. Now the client only asks - at start,
// after #login and #logout, on a change of unit - and the server sets the flag
// from its own records (FUNC(adminClaim), FUNC(adminCheck)). The host is the
// server's own machine, so it is an admin without logging in, as before.

// The admins of the CBA setting Admins (2026-12-13).
if (isServer) then {
    ["CBA_settingsInitialized", {[] call FUNC(adminsLoad)}] call CBA_fnc_addEventHandler;
    // ZEUS IS AN ADMIN (user, 2026-12-20: "zeus always has access to admin"),
    // and Zeus comes and goes, so the flags are set again every few seconds.
    [{[] call FUNC(adminFlags)}, ADMIN_FLAGS_PERIOD] call CBA_fnc_addPerFrameHandler;
};

// The tick timings' minute (FUNC(perfAdd), FUNC(perfReport); review R9).
[{[] call FUNC(perfReport)}, PERF_REPORT_S] call CBA_fnc_addPerFrameHandler;

if (hasInterface) then {
    private _fnc_claim = {[] remoteExecCall [QFUNC(adminClaim), SERVER_OWNER]};
    [{!isNull player}, _fnc_claim] call CBA_fnc_waitUntilAndExecute;

    ["login", {
        [{IS_ADMIN}, {
            [] remoteExecCall [QFUNC(adminClaim), SERVER_OWNER];
        }, nil, ADMIN_LOGIN_WAIT] call CBA_fnc_waitUntilAndExecute;
    }, "all"] call CBA_fnc_registerChatCommand;

    ["logout", {
        [{!IS_ADMIN}, {
            [] remoteExecCall [QFUNC(adminClaim), SERVER_OWNER];
        }, nil, ADMIN_LOGIN_WAIT] call CBA_fnc_waitUntilAndExecute;
    }, "all"] call CBA_fnc_registerChatCommand;

    ["unit", _fnc_claim] call CBA_fnc_addPlayerEventHandler;

    // TFAR NAMES NO TRANSMITTER, so the net row keeps its own off TFAR's tangent
    // event: [unit, radio, type (0 SW, 1 LR, 2 underwater), additional, down].
    // Checked against TFAR's source (fnc_doSRTransmit and the rest fire it
    // this way; objNull = every unit); not checked in game. Only with
    // radio_tfar on (the mission's settings), once the settings are in.
    [{
        if (isNil "TFAR_fnc_addEventHandler" || {!(missionNamespace getVariable [QEGVAR(radio_tfar,on), true])}) exitWith {};
        [QGVAR(netTx), "OnTangent", {
            params [["_unit", objNull, [objNull]], "", ["_type", -1, [0]], "", ["_down", false, [false]]];
            if (_unit isNotEqualTo (call CBA_fnc_currentUnit)) exitWith {};
            GVAR(netTx) = switch (true) do {
                case (!_down): {""};
                case (_type isEqualTo TFAR_TANGENT_SW): {NET_TFAR_SW};
                case (_type isEqualTo TFAR_TANGENT_LR): {NET_TFAR_LR};
                default {""};
            };
        }, objNull] call TFAR_fnc_addEventHandler;
    }] call FUNC(runAfterSettingsInit);
};

// Always-available commands. Everything else is registered by the addon that
// owns it, so this list stays the baseline the harness is proven with.
["state", "list placed tacbft modules and their armed state", {
    private _out = [];
    {
        private _cls = typeOf _x;
        if (_cls select [0, count "tacbft_module"] isEqualTo "tacbft_module") then {
            _out pushBack format ["%1 @ %2", _cls, mapGridPosition _x];
        };
    } forEach (entities "Logic");
    if (_out isEqualTo []) then { "no tacbft modules placed" } else { _out joinString " | " }
}] call FUNC(addDebugCommand);

["markers", "delete every intel marker on my machine", {
    private _n = 0;
    {
        if (_x select [0, count "tacbft_"] isEqualTo "tacbft_") then { deleteMarkerLocal _x; _n = _n + 1 };
    } forEach allMapMarkers;
    format ["%1 markers cleared locally", _n]
}, true] call FUNC(addDebugCommand);

// The alert bus: every tacbft system that does something TO the players posts
// here, and the devices draw from one place. See FUNC(alert). The server
// reaches FUNC(onAlert) by remoteExec, not the "alert" CBA event any client
// could raise (review S7).
GVAR(alerts) = [];

// ONE VOICE MOD (owner, 2026-12-06, DESIGN_OS.md 7.0b): two loaded is a broken
// setup, a hard error - logged, and told to the player once - not a case the
// radio apps try to serve.
if (hasInterface) then {
    private _loaded = [
        [NET_SYSTEM_VOICE, !isNil QEFUNC(voice,netState)],
        [NET_SYSTEM_ACRE, !isNil "acre_api_fnc_getCurrentRadioList"],
        [NET_SYSTEM_TFAR, !isNil "TFAR_fnc_activeSwRadio"]
    ] select {_x # 1};
    if (count _loaded > 1) then {
        private _names = (_loaded apply {toUpper (_x # 0)}) joinString ", ";
        ERROR_1("more than one voice mod loaded (%1): load one",_names);
        if (!isNil QEFUNC(notify,notify)) then {
            [VOICE_CLASH_TITLE, format [VOICE_CLASH_TEXT, _names]] call EFUNC(notify,notify);
        };
    };
};

// --- A player's radio presave stays with him through a respawn --------------
// The mission maker sets it in the unit's init field
// (FUNC(radioPresaveSet), user, 2026-12-20: "player init field"), and the
// editor does not run that field again for the new body. So it is carried
// over from the corpse, where the unit is local.
["CAManBase", "Respawn", {
    params ["_unit", "_corpse"];
    private _id = _corpse getVariable [QGVAR(radioPresave), ""];
    if (_id isNotEqualTo "") then {_unit setVariable [QGVAR(radioPresave), _id]};
}] call CBA_fnc_addClassEventHandler;
