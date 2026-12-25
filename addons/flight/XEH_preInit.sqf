#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// The report last sent and its aircraft, until the server has filed it
// (FUNC(filed)).
GVAR(sent) = [objNull, ""];
// Magazine class -> its name, "" for what is no weapon (FUNC(arms)).
GVAR(magazineNames) = createHashMap;
// The tasking the player picked, and when a thread's lines were last asked for.
GVAR(taskPick) = "";
GVAR(fetched) = createHashMap;
// The open flight page and the loop that keeps it live (FUNC(live)).
GVAR(liveApp) = "";
GVAR(livePFH) = -1;
GVAR(ticks) = 0;

// SETTINGS > FLIGHT (tacbft_tacpad_apps_fnc_appSettings).
// Not on the vehicle tablet in a ground vehicle or a boat: VEHICLE is its page
// there (user, 2026-12-24: "In the vehicle tablet, not flight settings").
EGVAR(tacpad_apps,settingsSections) pushBack [SECTION_ID, "FLIGHT", {[] call FUNC(settingsRows)}, {}, {
    private _vehicle = missionNamespace getVariable [QEGVAR(devices,vehicle), objNull];
    (missionNamespace getVariable [QEGVAR(devices,device), ""]) isNotEqualTo "vehicle" || {isNull _vehicle} || {_vehicle isKindOf "Air"}
}];

ADDON = true;
