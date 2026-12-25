// CBA Settings [ADDON: tacbft_draw]
// The server's values first (global: the server's value goes to every player;
// docs/new/SETTINGS_CONFIG.md), then the player's own.

// THE PART'S SWITCH. Read once the settings are in (XEH_postInit), so a change
// waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["Drawing on the map", "DRAW, DROP MARK, RANGE LINE and NAV. Off: none of them, and no drawings kept or shown."],
    [CAT_PARTS, "Map and messages"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// THE MAP LAYERS' NAMES (FUNC(channels)), one per built-in layer: the name
// players see. Who is on a layer stays the built-in one's (CHANNELS_DEFAULT).
// Empty: no such layer. The layers are set up once the settings are in
// (XEH_postInit, FUNC(channelLayers)), so a change waits for a restart.
{
    _x params ["_name", "_label", "_tooltip", "_default"];
    [
        _name, "EDITBOX",
        [_label, _tooltip + " Empty: no such layer."],
        [CAT_SRV_TOOLS, "Layer names"],
        _default,
        true,
        {},
        true
    ] call CBA_fnc_addSetting;
} forEach [
    [QGVAR(layerSquad), "Squad layer", "The layer only his own squad sees.", "SQUAD"],
    [QGVAR(layerPlatoon), "Platoon layer", "The layer only his own platoon sees.", "PLATOON"],
    [QGVAR(layerC2), "Command layer", "A layer everyone on the side may follow.", "COMMAND"],
    [QGVAR(layerFires), "Fires layer", "A layer everyone on the side may follow.", "FIRES"],
    [QGVAR(layerAir), "Air layer", "A layer everyone on the side may follow.", "AIR"],
    [QGVAR(layerIntel), "Intel layer", "A layer everyone on the side may follow.", "INTEL"]
];

// The bar's side colours (DESIGN_BFT_UI.md section 14, "A CBA setting picks
// APP-6 colours or the game's own colours, as Metis does").
[
    QGVAR(app6), "CHECKBOX",
    ["Draw bar: APP-6 side colours", "The first row of colours: the APP-6 standard identity colours (on), or the game's own side colours (off)."],
    [CAT_DRAW, "Draw bar"], true, 0, {GVAR(catalogCache) = nil}
] call CBA_fnc_addSetting;

// NAV's line (user, 2026-12-13: "nav line need to be brighter make it ghost orange
// for now, and add a setting for player to define active leg and remain legs
// color"). On the tablet: SETTINGS > MARKS.
([] call FUNC(navColours)) params ["_navValues", "_navNames"];
[
    QGVAR(navActive), "LIST",
    ["Active leg", "The colour of the line from you to the next point."],
    [CAT_DRAW, "Nav route"],
    [_navValues, _navNames, 0],
    0
] call CBA_fnc_addSetting;
[
    QGVAR(navRest), "LIST",
    ["Remaining legs", "The colour of the legs after the next point."],
    [CAT_DRAW, "Nav route"],
    [_navValues, _navNames, 0],
    0
] call CBA_fnc_addSetting;

// DROP MARK's eight buttons (user, 2026-12-13: "need to be player defined in
// settings give them 8 choices"). On the tablet: SETTINGS > MARKS.
([] call FUNC(quickChoices)) params ["_markValues", "_markNames"];
[
    QGVAR(mark1), "LIST",
    ["Mark 1", "What DROP MARK's button 1 drops."],
    [CAT_DRAW, "Drop marks"],
    [_markValues, _markNames, (_markValues find QUICK_MARK_1) max 0],
    0
] call CBA_fnc_addSetting;
[
    QGVAR(mark2), "LIST",
    ["Mark 2", "What DROP MARK's button 2 drops."],
    [CAT_DRAW, "Drop marks"],
    [_markValues, _markNames, (_markValues find QUICK_MARK_2) max 0],
    0
] call CBA_fnc_addSetting;
[
    QGVAR(mark3), "LIST",
    ["Mark 3", "What DROP MARK's button 3 drops."],
    [CAT_DRAW, "Drop marks"],
    [_markValues, _markNames, (_markValues find QUICK_MARK_3) max 0],
    0
] call CBA_fnc_addSetting;
[
    QGVAR(mark4), "LIST",
    ["Mark 4", "What DROP MARK's button 4 drops."],
    [CAT_DRAW, "Drop marks"],
    [_markValues, _markNames, (_markValues find QUICK_MARK_4) max 0],
    0
] call CBA_fnc_addSetting;
[
    QGVAR(mark5), "LIST",
    ["Mark 5", "What DROP MARK's button 5 drops."],
    [CAT_DRAW, "Drop marks"],
    [_markValues, _markNames, (_markValues find QUICK_MARK_5) max 0],
    0
] call CBA_fnc_addSetting;
[
    QGVAR(mark6), "LIST",
    ["Mark 6", "What DROP MARK's button 6 drops."],
    [CAT_DRAW, "Drop marks"],
    [_markValues, _markNames, (_markValues find QUICK_MARK_6) max 0],
    0
] call CBA_fnc_addSetting;
[
    QGVAR(mark7), "LIST",
    ["Mark 7", "What DROP MARK's button 7 drops."],
    [CAT_DRAW, "Drop marks"],
    [_markValues, _markNames, (_markValues find QUICK_MARK_7) max 0],
    0
] call CBA_fnc_addSetting;
[
    QGVAR(mark8), "LIST",
    ["Mark 8", "What DROP MARK's button 8 drops."],
    [CAT_DRAW, "Drop marks"],
    [_markValues, _markNames, (_markValues find QUICK_MARK_8) max 0],
    0
] call CBA_fnc_addSetting;
