#include "script_component.hpp"

if (!hasInterface) exitWith {};

// How to use the devices, in the map screen's diary, on every unit you are,
// while the server's setting has it (tacbft_devices_diary; user, 2026-12-24:
// "add a CBA setting to enable disabled diary entry").
[{
    if (!GVAR(diary)) exitWith {INFO("devices: no diary (setting tacbft_devices_diary)")};
    ["unit", {[_this # 0] call FUNC(diary)}, true] call CBA_fnc_addPlayerEventHandler;
}] call EFUNC(common,runAfterSettingsInit);

// THE UNIT'S PRESET (FUNC(presetUnit)): the unit is the server's CBA setting
// (tacbft_devices_unit), the role the player's. Once the settings are in,
// a player whose saved unit is another gets this unit's keys and layers.
["CBA_settingsInitialized", {
    [{[] call FUNC(presetUnit)}] call CBA_fnc_execNextFrame;
    // ONCE A PROFILE: the preset used to copy the phone's keys onto the flight
    // panels' (SQUAD on F2; user, 2026-12-24: "It shows me my squad"); they get
    // their own defaults back (SIDE_KEY_DEFAULTS).
    if (hasInterface && {!(profileNamespace getVariable [SIDE_KEYS_FIXED, false])} && {!isNil QEFUNC(tacpad_apps,setSetting)}) then {
        {
            [format ["%1%2", QGVAR(sideF), _forEachIndex + 1], _x, false] call EFUNC(tacpad_apps,setSetting);
        } forEach SIDE_KEY_DEFAULTS;
        profileNamespace setVariable [SIDE_KEYS_FIXED, true];
        saveProfileNamespace;
    };
}] call CBA_fnc_addEventHandler;

// The profile's old defaults moved to today's in XEH_preInit (the key layout,
// KEYBIND_MIGRATIONS), before any addon registered a keybind.

// THE F-ROW LAYOUT'S BACKSTOP (user, 2026-11-08: no AI, all players): the
// command bar hidden and the AI's radio sentences off - F1-F10 are the
// device's, and the keybinds answer true so the engine never selects a man.
if ([] call FUNC(keyOwned)) then {
    private _hud = shownHUD;
    _hud set [HUD_GROUP_BAR, false];
    showHUD _hud;
    enableSentences false;
};

// THE MAP TOOLS (docs/new/PLAN_ATAK_STYLE.md step 5), on the tablet's F keys and
// in MORE: DRAW opens the draw bar the map's height, its own width, and takes it down on close.
// Each only when that part is on (the mission's tacbft_draw_on,
// tacbft_maptools_on), so once the settings are in.
[{
    private _drawOn = missionNamespace getVariable [QEGVAR(draw,on), false];
    private _toolsOn = missionNamespace getVariable [QEGVAR(maptools,on), false];
    if (_drawOn && {!isNil QEFUNC(draw,bar)}) then {
        ["draw", "DRAW", 50, {}, {
            params ["_body", "_w", "_h", ["_two", false]];
            // The card's height: taller than the map, drawn again in two
            // columns (FUNC(mfFlyout)).
            [_body, _w, _h, [1, 0, _two]] call EFUNC(draw,bar)
        }, MF_WIDE_FLY_W_U, {
            params ["_display"];
            [] call EFUNC(draw,barCancel);
            _display setVariable [QEGVAR(draw,barUp), false];
        }, 2 * MF_WIDE_FLY_W_U] call FUNC(mfRegisterTool);
    };

    // MAP TOOLS (user, 2026-12-13: "move tools to its own app"): tacbft_maptools'
    // tools; closing the pane stops the running one, its drawings stay.
    if (_toolsOn && {!isNil QEFUNC(draw,toolsPanel)} && {!isNil QEFUNC(maptools,start)}) then {
        ["tools", "MAP TOOLS", 55, {}, {
            params ["_body", "_w", "_h"];
            [_body, _w, _h] call EFUNC(draw,toolsPanel)
        }, MF_WIDE_FLY_W_U, {[] call EFUNC(maptools,stop)}] call FUNC(mfRegisterTool);
    };

    // DROP (step 6): quick drop's flyout; closing it disarms a drop that waited
    // for the map.
    if (_drawOn && {!isNil QEFUNC(draw,quickPanel)}) then {
        ["drop", "DROP MARK", 20, {}, {
            params ["_body", "_w", "_h"];
            [_body, _w, _h] call EFUNC(draw,quickPanel)
        }, MF_WIDE_FLY_W_U, {
            uiNamespace setVariable [QEGVAR(draw,quickArmed), 0];
            // DROP HERE's point on a list host (tacbft_draw_fnc_radialItems).
            uiNamespace setVariable [QEGVAR(draw,quickAt), []];
        }] call FUNC(mfRegisterTool);
    };

    // RANGE LINE (step 7; it was R&B - user, 2026-12-13): the range and bearing lines' flyout; closing it disarms a
    // line waiting for its ends.
    if (_drawOn && {!isNil QEFUNC(draw,rbPanel)}) then {
        ["rb", "RANGE LINE", 30, {}, {
            params ["_body", "_w", "_h"];
            [_body, _w, _h] call EFUNC(draw,rbPanel)
        }, MF_WIDE_FLY_W_U, {
            uiNamespace setVariable [QEGVAR(draw,rbArm), false];
        }] call FUNC(mfRegisterTool);
    };

    // NAV (step 8): the nav route's flyout; closing it stops taking points and the
    // route can no longer be dragged.
    if (_drawOn && {!isNil QEFUNC(draw,navPanel)}) then {
        ["nav", "NAV", 40, {}, {
            params ["_body", "_w", "_h"];
            [_body, _w, _h] call EFUNC(draw,navPanel)
        }, MF_WIDE_FLY_W_U, {
            params ["_display"];
            uiNamespace setVariable [QEGVAR(draw,navArm), false];
            _display setVariable [QEGVAR(draw,navUp), false];
        }] call FUNC(mfRegisterTool);
    };
}] call EFUNC(common,runAfterSettingsInit);

// LAYERS (step 10): this device's layers, on or off.
if (!isNil QEFUNC(bft,layersPanel)) then {
    ["layers", "LAYERS", 60, {}, {
        params ["_body", "_w", "_h"];
        [_body, _w, _h] call EFUNC(bft,layersPanel)
    }, MF_FLY_W_U] call FUNC(mfRegisterTool);
};

// The radial's EDIT, CONTROL and ADD MEASURE HERE want the draw bar
// (tacbft_draw_fnc_barOpenWith): MAP FIRST opens its DRAW flyout for them.
[QEGVAR(draw,barWanted), {
    private _display = uiNamespace getVariable [QGVAR(display), displayNull];
    if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])}) exitWith {};
    if ((_display getVariable [QGVAR(mfFlyout), ""]) isNotEqualTo "draw") then {[_display, "draw"] call FUNC(mfFlyout)};
}] call CBA_fnc_addEventHandler;

// APPS ON THE MAP (step 15): RADIO marks who is talking (the voice API's
// talkers, FUNC(voiceTalkers) - TFAR, ACRE and TAC-VOIP all open as "radio");
// VEHICLE rings your vehicle with its crew.
[RADIO_PANE_APP, {
    (values ([] call FUNC(voiceTalkers))) apply {["mark", _x # 0, format ["%1 %2", name (_x # 0), MF_PANE_TALKING]]}
}] call EFUNC(tacpad,registerPaneLayer);
[VEHICLE_APP, {
    private _vehicle = vehicle (call CBA_fnc_currentUnit);
    if (_vehicle isKindOf "CAManBase") exitWith {[]};
    private _name = getText (configOf _vehicle >> "displayName");
    [["pick", _vehicle, format ["%1 - %2", _name, (crew _vehicle) apply {name _x} joinString ", "]]]
}] call EFUNC(tacpad,registerPaneLayer);

// CONTACTS (step 11): your group, then the other groups' players; a press
// centres the map on him and opens his details.
["contacts", "CONTACTS", 70, {}, {
    params ["_body", "_w", "_h"];
    [_body, _w, _h] call FUNC(mfContacts)
}, MF_FLY_W_U] call FUNC(mfRegisterTool);

// THE KEY. No default (user, 2026-11-01: "numpad enter can not be a tablet
// button or any button we use"; it was Numpad Enter from 2026-10-30, 8 from
// the 2026-10-25 standard, 5 before that, and Ctrl+Home, cTab's chord, until
// 2026-10-20). Each player binds his own; a stored Numpad Enter is cleared by
// the migration (KEYBIND_MIGRATIONS). Configure Addons > 1st Joint
// Multi-Functional Strike Battalion. While the tablet is open the dialog has
// the keyboard, so FUNC(keyDown) closes it on the same binding.
[
    TACBFT_CATEGORY,
    QGVAR(tabletKey),
    ["Open Tablet", "Opens the tablet if you carry one, else makes your phone or side device big; again to close or shrink it. In an aircraft it opens the aircraft's vehicle tablet. Also at the top of the ACE self-interaction menu. No default key - bind your own."],
    {
        // THE FOCUSED VIEW (user, 2026-12-06): in an aircraft's crew the
        // key opens the aircraft's vehicle tablet; the flying view (the side
        // devices) comes back when it closes.
        // A tablet if carried, else the walking device enlarged (FUNC(fullScreen)).
        [] call FUNC(fullScreen);
        true
    },
    {false},
    [KEY_TABLET, [false, false, false]]
] call CBA_fnc_addKeybind;

// ACE self-interaction > Tablet, at the top level (user: "needs to be top layer"). On the class, not the player
// object, so it survives a respawn. Shown only in tablet mode: in native mode
// the suite is on the map screen and there is no device to open.
//
// ACE is not required - the suite is assembled from whatever a mission has -
// so this is guarded rather than assumed, and the key is the way in without it.
if (!isNil "ace_interact_menu_fnc_createAction") then {
    // YOUR OWN TABLET, in a vehicle or an aircraft too (user, 2026-12-24:
    // "somebody in an aircraft or a vehicle can still open up their personal
    // tablet"): the Open Tablet key gives an aircraft's crew its system first
    // (FUNC(fullScreen)), so the action opens a tablet carried before that.
    private _action = [
        QGVAR(tablet), ACTION_TABLET, TABLET_ACTION_ICON,
        {
            if ([TABLET_ITEM] call FUNC(carries) && {!POWER_FLAT(TABLET_ITEM,true)}) exitWith {["large"] call FUNC(toggle)};
            [] call FUNC(fullScreen)
        },
        // ONLY WITH YOUR OWN TABLET CARRIED, on foot too (user, 2026-12-24:
        // "clean up the Ace menu ... choices that don't belong"): without one it
        // opened the ATAK or a handheld under the tablet's name, beside Open
        // ATAK. VEHICLE SYSTEM or AIRCRAFT SYSTEM is the vehicle's; a handheld
        // comes up big on the Open Tablet key.
        {HOST_DEVICE && {[TABLET_ITEM] call FUNC(carries)}}
    ] call ace_interact_menu_fnc_createAction;
    // WITH INHERITANCE, or only a bare CAManBase gets it and no player is
    // one - every slot is a faction class. ACE defaults that argument to false.
    ["CAManBase", 1, ["ACE_SelfActions"], _action, true] call ace_interact_menu_fnc_addActionToClass;

    // BMS HANDHELD: the carried handheld or panel up as its big screen, or back
    // (user, 2026-12-24: "I do not have an Ace Interact to take the handheld
    // device full screen"). Shown while one is carried (FUNC(handheldFull)).
    private _handheld = [
        QGVAR(handheld), ACTION_HANDHELD, TABLET_ACTION_ICON,
        {[] call FUNC(handheldFull)},
        {HOST_DEVICE && {([] call FUNC(overlayItem)) isNotEqualTo ""}}
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 1, ["ACE_SelfActions"], _handheld, true] call ace_interact_menu_fnc_addActionToClass;

    // VEHICLE TABLET, from the front section of a vehicle with a system -
    // cTab's lists and seat rules (FUNC(crewSeat)), no item carried (user,
    // 2026-12-24: "the flight screen and the vehicle device are for the vehicle.
    // I don't have to carry an inventory item to get them"). On the MAN's self
    // menu, beside TABLET, so it shows whatever ACE does with a vehicle's own
    // self actions (user, 2026-12-24: "I never got a choice for vehicle
    // tablet"). A static weapon is a LandVehicle and a parachute an Air to the
    // engine, and neither is a vehicle with a tablet in it.
    // Named by what it is in (user, 2026-12-24): AIRCRAFT SYSTEM in an
    // aircraft, BOAT SYSTEM in a boat or a sub, VEHICLE SYSTEM on land. Which vehicles and seats:
    // CfgTacbftVehicles (FUNC(crewSeat)).
    {
        _x params ["_id", "_label", "_classes"];
        private _vehicleTablet = [
            _id, _label, TABLET_ACTION_ICON,
            {[VEHICLE_DEVICE, objectParent _player] call FUNC(open)},
            {
                params ["", "_player", "_classes"];
                HOST_DEVICE
                && {[_player] call FUNC(crewSeat)}
                && {(_classes findIf {objectParent _player isKindOf _x}) >= 0}
            },
            {},
            _classes
        ] call ace_interact_menu_fnc_createAction;
        ["CAManBase", 1, ["ACE_SelfActions"], _vehicleTablet, true] call ace_interact_menu_fnc_addActionToClass;
    } forEach [
        [QGVAR(vehicleSystem), ACTION_VEHICLE_SYSTEM, ["LandVehicle"]],
        [QGVAR(aircraftSystem), ACTION_AIRCRAFT_SYSTEM, ["Air"]],
        [QGVAR(boatSystem), ACTION_BOAT_SYSTEM, ["Ship"]]
    ];
};

// THE WALKING VIEW - the phone and the side devices. One loop decides whether
// it should be up and keeps it drawn; see FUNC(overlayTick). The key hides and
// shows it; everything else about it - shown, a side device's edge, sizes,
// zoom, opacity - is set on the tablet, SETTINGS > PHONE (FUNC(settingsRows)),
// not in the ACE menu. Cut at mission end because a title layer does not go
// down on its own.
[{[] call FUNC(overlayTick)}, OVERLAY_TICK, []] call CBA_fnc_addPerFrameHandler;

addMissionEventHandler ["Ended", {[] call FUNC(overlayClose)}];

// RF raises this on a client as each new slice of his links lands - before it
// has finished indexing that slice, so only a flag is set here and the tick
// reads RF afterwards (FUNC(overlayRf)).
[QEGVAR(rf,linkChanged), {GVAR(overlayRfDirty) = true}] call CBA_fnc_addEventHandler;

// A cell pressed in the map tools or the C2 draw cells
// (tacbft_tacpad_apps_fnc_toolsRefresh), a pick in the draw bar
// (tacbft_draw_fnc_barRedraw) or a layer switched: the open flyout is drawn
// again (the DRAW tool's bar, the layers drawer).
{
    [_x, {
        private _display = uiNamespace getVariable [QGVAR(display), displayNull];
        if (!isNull _display && {(_display getVariable [QGVAR(mfFlyout), ""]) isNotEqualTo ""}) then {
            [_display, _display getVariable [QGVAR(mfFlyout), ""]] call FUNC(mfFlyout);
        };
    }] call CBA_fnc_addEventHandler;
} forEach [QEGVAR(tacpad_apps,toolsChanged), QEGVAR(draw,barChanged), QEGVAR(bft,layersChanged)];
// An app opened on the tablet closes the open tool's pane - one window at a time
// (user, 2026-12-13) - and an app opened for the first time has its hint
// (FUNC(tipShow)).
{
    [_x, {
        [{
            params ["_app"];
            private _display = uiNamespace getVariable [QGVAR(display), displayNull];
            if (isNull _display) exitWith {};
            if ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isNotEqualTo "" && {(_display getVariable [QGVAR(mfFlyout), ""]) isNotEqualTo ""}) then {
                [_display, ""] call FUNC(mfFlyout);
            };
            [_display, _app] call FUNC(tipShow);
        }, [uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]]] call CBA_fnc_execNextFrame;
    }] call CBA_fnc_addEventHandler;
} forEach [QEGVAR(tacpad,appOpened), QEGVAR(tacpad,appClosed)];

// THE PLAYER'S OWN TRANSMISSION, for the squad list's TX and the talking box:
// the voice API's talking list is who he HEARS, so his own comes off its talk
// event (FUNC(voiceTalkers)).
[QEGVAR(voice,talk), {
    params [["_unit", objNull, [objNull]], ["_netId", "", [""]], ["_on", false, [false]]];
    if (_unit isEqualTo (call CBA_fnc_currentUnit)) then {
        GVAR(talkSelf) = ["", _netId] select _on;
    };
}] call CBA_fnc_addEventHandler;

// YOUR OWN TRANSMISSION shows at once (user, 2026-10-21: "need feedback that
// you're talking on a net"): the net chip you key goes red with TX
// (FUNC(overlayNets)), redrawn on the key, not on the next tick.
[QEGVAR(voice,talk), {
    params [["_unit", objNull, [objNull]]];
    if (_unit isEqualTo (call CBA_fnc_currentUnit)) then {[] call FUNC(overlayTick)};
}] call CBA_fnc_addEventHandler;

// A QUESTION ARRIVING, ANSWERED OR PAGED redraws the quick-answer strip at
// once (user, 2026-11-06), not on the next tick.
[QEGVAR(tacpad,askChanged), {[] call FUNC(overlayTick)}] call CBA_fnc_addEventHandler;

// RAISING A SIGHT takes the walking view down at once, not on the next tick
// (FUNC(overlayHidden)); lowering it puts it back the same way.
["cameraView", {[] call FUNC(overlayTick)}] call CBA_fnc_addPlayerEventHandler;
// A new life boots every device again (FUNC(boot)).
["unit", {GVAR(booted) = []}] call CBA_fnc_addPlayerEventHandler;

// THE NETS CHANGING redraws the walking view at once - the net row, the RADIO
// app - rather than on the next tick. Calls are TAC-VOIP's (DESIGN_OS.md O27):
// it redraws on its own ring and call events.
{
    [_x, {[] call FUNC(overlayTick)}] call CBA_fnc_addEventHandler;
} forEach [QEGVAR(voice,netsChanged), QEGVAR(adapter_livekit,roomChanged)];

[
    TACBFT_CATEGORY,
    QGVAR(overlayKey),
    ["Toggle Device", "Hides the phone or side device in the GPS slot, and shows it again. Ctrl+End by default."],
    {
        [] call FUNC(overlayToggle);
        true
    },
    {false},
    [DIK_END, [false, true, false]]
] call CBA_fnc_addKeybind;

// PICTURES, saved to the player's disk (user, 2026-12-24). No default key.
[
    TACBFT_CATEGORY,
    QGVAR(pictureKey),
    ["Take Picture", "Takes a picture with your phone or ATAK and saves it to your disk. Needs Save pictures on. No default key - bind your own."],
    {
        [] call FUNC(picture);
        true
    },
    {false}
] call CBA_fnc_addKeybind;

// THE DEVICE KEYS (user, 2026-12-06; DESIGN_OS.md section 3; by state
// 2026-12-24, FUNC(sideKey), FUNC(softKey)): F1-F4 the app keys, F5 / F6 up /
// down, F7 / F8 left / right; the large devices' printed
// F5-F8, app keys 5-8, on Shift + F1-F4. The walking view is a title
// layer and takes no mouse, so each is a keybind (FUNC(overlayButton)); on the
// tablet the same bindings press the tablet frame's keys (FUNC(keyDown)).
{
    _x params ["_label", "_index", "_title", "_tip"];
    [
        TACBFT_CATEGORY,
        format ["%1_%2", QGVAR(button), _label],
        [_title, _tip],
        compile format ["[%1] call %2; [] call %3", _index, QFUNC(overlayButton), QFUNC(keyOwned)],
        compile format ["[%1] call %2; false", _index, QFUNC(lookEnd)],
        [format ["%1_%2", QGVAR(button), _label]] call FUNC(keyDefault)
    ] call CBA_fnc_addKeybind;
} forEach [
    ["F1", 0, "Device app key 1", "Opens what is set for key 1 (SETTINGS > KEYS on the tablet). Walking view: shows that app's page; again for MAP. Two flight panels: the panel with the F keys shows that app. A question on the device takes this key for its answer. F1 by default."],
    ["F2", 1, "Device app key 2", "Opens the app set for device key 2. Walking view: shows that app's page; again for MAP. Two flight panels: the panel with the F keys shows that app. A question on the device takes this key for its answer. F2 by default."],
    ["F3", 2, "Device app key 3", "Opens the app set for device key 3. Walking view: shows that app's page; again for MAP. Two flight panels: the panel with the F keys shows that app. A question on the device takes this key for its answer. F3 by default."],
    ["F4", 3, "Device app key 4", "Opens the app set for device key 4. Walking view: shows that app's page; again for MAP. Two flight panels: the panel with the F keys shows that app. A question on the device takes this key for its answer. F4 by default."],
    ["F5", KEY_INDEX_F5, "Device app key 5", "Tablet, vehicle and flight tablets (F5-F8 printed on the frame): opens the app or map tool set for tablet key 5 (SETTINGS > KEYS). Two flight panels: zooms the map panel's map in. Shift + F1 by default."],
    ["F6", KEY_INDEX_F5 + 1, "Device app key 6", "Tablet, vehicle and flight tablets: opens the app or map tool set for tablet key 6 (SETTINGS > KEYS). Two flight panels: zooms the map panel's map out. Shift + F2 by default."],
    ["F7", KEY_INDEX_F5 + 2, "Device app key 7", "Tablet, vehicle and flight tablets: opens the app or map tool set for tablet key 7 (SETTINGS > KEYS). Two flight panels: the app before on the panel with the F keys. Shift + F3 by default."],
    ["F8", KEY_INDEX_F5 + 3, "Device app key 8", "Tablet, vehicle and flight tablets: opens the app or map tool set for tablet key 8 (SETTINGS > KEYS). Two flight panels: the app after on the panel with the F keys. Shift + F4 by default."],
    ["up", KEY_INDEX_UP, "Device up", "Handhelds and one flight panel: zooms the map in. Two flight panels: the panel with the F keys - moves its pick up, or scrolls it. Tablet: zooms the map in, or scrolls the open app up. F5 by default."],
    ["down", KEY_INDEX_DOWN, "Device down", "Handhelds and one flight panel: zooms the map out. Two flight panels: the panel with the F keys - moves its pick down, or scrolls it. Tablet: zooms the map out, or scrolls the open app down. F6 by default."],
    ["left", KEY_INDEX_LEFT, "Device left", "Handhelds and one flight panel: hold it for a quick look at the app set for it (SETTINGS > KEYS), let go for the map. Two flight panels: the panel with the F keys - back from a message or pick read in full. Tablet: the app before. With a yes / no on the device: yes. F7 by default."],
    ["right", KEY_INDEX_RIGHT, "Device right", "Handhelds and one flight panel: hold it for a quick look at the app set for it (SETTINGS > KEYS), let go for the map. Two flight panels: the panel with the F keys - opens the pick (a message) in full. Tablet: the app after. With a yes / no on the device: no. F8 by default."]
];

// MAP ZOOM KEYBINDS, ONE PAIR. On two panels the map panel's UP / DOWN zoom its
// map (FUNC(mapPanelZoom)); with a large tablet open its map zooms as its UP /
// DOWN keys do (FUNC(mfKey)), by the tablet's own key handler (FUNC(keyDown)):
// CBA keys do not reach the mission display under a dialog. No default key. No
// on-screen zoom (user, 2026-12-24: "It does not need an on-screen zoom. It
// needs its zoom and zoom out buttons to actually work").
{
    _x params ["_action", "_index", "_title"];
    [
        TACBFT_CATEGORY,
        _action,
        [_title, "Large tablets (BMS Tablet, vehicle and flight tablets): zooms the map. Two flight panels (BMS Flight Panels (Left) / (Right)): zooms the map panel's map; Shift + F1 / F2 zoom it too. No key by default."],
        compile format ["[%1] call %2; [] call %3", _index, QFUNC(mapPanelZoom), QFUNC(keyOwned)],
        {false},
        [_action] call FUNC(keyDefault)
    ] call CBA_fnc_addKeybind;
} forEach [
    [QGVAR(mapZoomIn), KEY_INDEX_UP, "Map zoom in"],
    [QGVAR(mapZoomOut), KEY_INDEX_DOWN, "Map zoom out"]
];

// THE MAP PANEL'S KEYS ON TWO FLIGHT PANELS (FUNC(sideKey)): zoom out, zoom
// in, the map layer set for it, the app set for it. The arrow keys are the
// F-key panel's (user, 2026-12-24: "the message reader with the arrow keys").
// Alt + F1-F4 by default. Only while two
// flight panels are up.
{
    _x params ["_label", "_index", "_title"];
    private _action = format ["%1_%2", QGVAR(button), _label];
    [
        TACBFT_CATEGORY,
        _action,
        [_title, "Two flight panels (BMS Flight Panels (Left) / (Right)): the map panel's four keys - zoom out, zoom in, the map layer set for it (height shading by default), the app set for it. Alt + F1 / F2 / F3 / F4 by default."],
        compile format ["[%1, true] call %2; [] call %3", _index, QFUNC(sideKey), QFUNC(keyOwned)],
        {false},
        [_action] call FUNC(keyDefault)
    ] call CBA_fnc_addKeybind;
} forEach KEY_PANEL_ARROWS;

// SHIFT + UP / DOWN page the quick replies (user, 2026-12-06: "key bind and up
// down to page the quick replies"), when there are more than four.
{
    _x params ["_action", "_step", "_title"];
    [
        TACBFT_CATEGORY,
        _action,
        [_title, "Moves the pick on the device's MSG page, SQUAD's filter, TIMER's start and stop. While a question waits, pages its quick replies when there are more than fit the keys. Shift + F5 / F6 by default."],
        compile format ["[%1] call %2; [] call %3", _step, QFUNC(replyPage), QFUNC(keyOwned)],
        {false},
        [_action] call FUNC(keyDefault)
    ] call CBA_fnc_addKeybind;
} forEach [
    [QGVAR(replyUp), -1, "Device page up"],
    [QGVAR(replyDown), 1, "Device page down"]
];
// SHIFT + RIGHT / LEFT on the MSG page: the picked thread's quick replies on
// the keys, or down again (DESIGN_OS.md 9a, FUNC(msgReply)).
{
    _x params ["_action", "_up", "_title", "_tip"];
    [
        TACBFT_CATEGORY,
        _action,
        [_title, _tip],
        compile format ["[%1] call %2; [] call %3", _up, QFUNC(msgReply), QFUNC(keyOwned)],
        {false},
        [_action] call FUNC(keyDefault)
    ] call CBA_fnc_addKeybind;
} forEach [
    [QGVAR(replyOpen), true, "Quick replies: reply to the picked message", "On the device's MSG page: puts the picked thread's quick replies on the app keys. Shift + F8 by default."],
    [QGVAR(replyClose), false, "Quick replies: take them down", "On the device's MSG page: takes the quick replies off the app keys. Shift + F7 by default."]
];

// ALT + THE MOUSE WHEEL scrolls the open workspace (user, 2026-12-06: "key +
// scroll wheel to move in the app up and down"; FUNC(wheelScroll)). Not run in
// game: whether the wheel also steps the action menu meanwhile is not checked.
[{!isNull findDisplay 46}, {
    private _display = findDisplay 46;
    _display displayAddEventHandler ["KeyDown", {[_this, true] call FUNC(altTrack); false}];
    _display displayAddEventHandler ["KeyUp", {[_this, false] call FUNC(altTrack); false}];
    _display displayAddEventHandler ["MouseZChanged", {_this call FUNC(wheelScroll)}];
    // ESC PUTS AN ENLARGED WALKING DEVICE BACK (user, 2026-12-24: "a tablet that
    // I cannot close or resize ... I now have to log out of the game"), before
    // the pause menu.
    _display displayAddEventHandler ["KeyDown", {
        params ["", "_key"];
        if (_key isNotEqualTo DEVICE_KEY_ESC || {!GVAR(overlayFull)}) exitWith {false};
        GVAR(overlayFull) = false;
        [] call FUNC(overlayTick);
        true
    }];
}] call CBA_fnc_waitUntilAndExecute;

// The arrow keys are the device's: other addons' default binds on them come
// off once every addon has registered (FUNC(keybindFree)).
[FUNC(keybindFree), [], KEYBIND_FREE_DELAY] call CBA_fnc_waitAndExecute;

// SELECT NET 1-8 (user, 2026-12-06: "ctrl and fk change to a radio net so nets
// 1-8"): the number on a net chip is its key. Ctrl + Shift + the same key mutes
// or unmutes that net (MUTE NET 1-8 below).
for "_i" from 1 to NET_SELECT_KEYS do {
    [
        TACBFT_CATEGORY,
        format ["%1_%2", QGVAR(netSelect), _i],
        [format ["Select net %1", _i], format ["Makes net button %1 your active net (the chip numbered %1); with TFAR, the SR radio's channel %1; with ACRE, radio 1's. The device's key labels show it while the modifier is held. Ctrl + F%1 by default.", _i]],
        compile format ["[%1, true] call %2; [] call %3", _i, QFUNC(netSelect), QFUNC(keyOwned)],
        {false},
        [format ["%1_%2", QGVAR(netSelect), _i]] call FUNC(keyDefault)
    ] call CBA_fnc_addKeybind;
    [
        TACBFT_CATEGORY,
        format ["%1_%2", QGVAR(netMute), _i],
        [format ["Mute net %1", _i], format ["Mutes or unmutes net button %1. Your active net does not change. With TFAR, sets the LR radio to channel %1; with ACRE, radio 2. Ctrl + Shift + F%1 by default.", _i]],
        compile format ["[%1] call %2; [] call %3", _i, QFUNC(netMute), QFUNC(keyOwned)],
        {false},
        [format ["%1_%2", QGVAR(netMute), _i]] call FUNC(keyDefault)
    ] call CBA_fnc_addKeybind;
};

// THE RADIO APP on the carried phone or side device, and its tabs - no
// default keys since the numpad standard (user, 2026-10-25). On the tablet
// FUNC(keyDown) answers the same bindings for the tablet's RADIO app.
[
    TACBFT_CATEGORY,
    QGVAR(radioAppKey),
    ["Device RADIO app", "Opens or closes the RADIO app on the phone or side device in the GPS slot (on the tablet while it is open: its RADIO app). No default key - bind one in Configure Addons."],
    {
        if (isNull (uiNamespace getVariable [QGVAR(overlayDisplay), displayNull])) exitWith {false};
        [] call FUNC(radioApp);
        true
    },
    {false},
    [KEY_RADIO_APP, [false, false, false]]
] call CBA_fnc_addKeybind;

{
    _x params ["_action", "_title", "_code", "_key"];
    [
        TACBFT_CATEGORY,
        _action,
        [_title, "Steps the RADIO app's tabs - NETS, CALLS, MANAGE - on the phone or side device while it is open, and on the tablet."],
        compile format ["[%1] call %2", _code, QFUNC(radioKey)],
        {false},
        [_key, TAB_MODS]
    ] call CBA_fnc_addKeybind;
} forEach [
    [QGVAR(tabPrev), "Device previous tab", RADIO_TAB_PREV, KEY_TAB_PREV],
    [QGVAR(tabNext), "Device next tab", RADIO_TAB_NEXT, KEY_TAB_NEXT]
];

// ANSWER / HANG UP, DECLINE and the CALL CAMERA are TAC-VOIP's keybinds
// (DESIGN_OS.md O27: the base BFT has no calling); it registers them under
// their old ids, so a player's binds survive, and answers them on the tablet
// through GVAR(tabletKeys). The echo test's row is on its CALLS tab, and it
// redraws on the echo test's event itself.

// A size change relays the device out. The map and the frame are placed by
// FUNC(layout) at open and nothing already on screen can grow by being
// repainted - so the dialog is closed and opened again at the new size.
[QGVAR(tabletFill_changed), {
    if (isNull (uiNamespace getVariable [QGVAR(display), displayNull])) exitWith {};
    private _device = GVAR(device);
    private _vehicle = GVAR(vehicle);
    [] call FUNC(close);
    [{_this call FUNC(open)}, [_device, _vehicle]] call CBA_fnc_execNextFrame;
}] call CBA_fnc_addEventHandler;

// A DISPLAY MODE CHANGE CLOSES THE TABLET. The shell's own handler has already
// taken the suite down and given the host back, so whatever the new mode is,
// the dialog is a frame round a map with nothing hosted in it. Closed here, its
// onUnload stops the row tick; the next open builds for the new mode.
[QEGVAR(tacpad,displayMode_changed), {[] call FUNC(close)}] call CBA_fnc_addEventHandler;

