// CBA Settings [ADDON: tacbft_devices]
//
// THE KIND OF UNIT, the server's for everyone (docs/new/SETTINGS_CONFIG.md):
// PRESET_UNITS. Read when a player's set-up is applied at start
// (FUNC(presetUnit)), so a change waits for a restart.
private _unitIds = PRESET_UNITS apply {_x # 0};
// THE DIARY (FUNC(diary); user, 2026-12-24: "add a CBA setting to enable
// disabled diary entry"): the TAC-BMS how-to and settings pages in the map
// screen's diary.
[
    QGVAR(diary), "CHECKBOX",
    ["TAC-BMS diary", "The TAC-BMS pages in the map screen's diary: how to use the devices and every setting. Off: no TAC-BMS diary. Restart."],
    [CAT_PARTS, "Devices and radios"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

[
    QGVAR(unit), "LIST",
    ["Kind of unit", "With the role each player picks, it sets his first device keys, map layers and quick mark. He changes them after as he likes."],
    [CAT_PARTS, "Unit"],
    [_unitIds, PRESET_UNITS apply {_x # 1}, _unitIds find PRESET_UNIT_DEFAULT],
    true,
    {},
    true
] call CBA_fnc_addSetting;

// Which host the suite draws on - map or device - is the shell's setting
// (tacbft_tacpad_displayMode), because the shell has to read it before anything
// is built. What is here is how the device is drawn once it is the host.

// HOW MUCH OF THE MONITOR THE TABLET TAKES. 1 is as large as the screen allows
// - the device body touching the top and bottom of a 16:9 monitor. Smaller
// leaves the world visible round it, for anyone who reads it as a window.
// THE APP KEYS: what each device's F keys open is the player's to say, here or on
// the tablet (SETTINGS > KEYS), a set per kind of device (user, 2026-12-12: "a
// place to configure the fkeys in the tablet and side and phone devices"): the
// tablets' F1-F8, an app or a map tool each, the phone's F1-F4 and the side
// devices' F1-F4. The choices are FUNC(appKeyChoices)'s, so the tablet's settings
// page offers the same list.
//
// One declaration each rather than a loop: the plumbing check reads QGVAR(name)
// off this file to prove every setting has a reader, and a name built with
// format is invisible to it.
#define TABLET_KEY_HELP "What this key opens on the tablets: an app or a map tool. Again closes it. The key is the one of that number on the frame; the UAV tablet and the RDC print F1-F4 only, 5-8 are pressed on their labels."
#define LOOK_KEY_HELP "The app this arrow shows on the device while you hold it; let go and the map is back. Up and Down zoom the map."
#define SMALL_KEY_HELP "Which app's page this key shows. Again shows the map."

// The apps a key may open: the built-ins, then CfgTacbftApps (FUNC(appKeyChoices)).
([] call FUNC(appKeyChoices)) params ["_keyIds", "_keyNames"];

[
    QGVAR(keyF1), "LIST",
    ["Phone key 1 opens", SMALL_KEY_HELP],
    [CAT_KEYS, "Phone keys"],
    [_keyIds, _keyNames, 1],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(keyF2), "LIST",
    ["Phone key 2 opens", SMALL_KEY_HELP],
    [CAT_KEYS, "Phone keys"],
    [_keyIds, _keyNames, 2],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(keyF3), "LIST",
    ["Phone key 3 opens", SMALL_KEY_HELP],
    [CAT_KEYS, "Phone keys"],
    [_keyIds, _keyNames, 3],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(keyF4), "LIST",
    ["Phone key 4 opens", SMALL_KEY_HELP],
    [CAT_KEYS, "Phone keys"],
    [_keyIds, _keyNames, 6],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(sideF1), "LIST",
    ["Flight panel key 1 opens", SMALL_KEY_HELP],
    [CAT_KEYS, "Flight panel keys"],
    [_keyIds, _keyNames, (_keyIds find (SIDE_KEY_DEFAULTS # 0)) max 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(sideF2), "LIST",
    ["Flight panel key 2 opens", SMALL_KEY_HELP],
    [CAT_KEYS, "Flight panel keys"],
    // FLYING NEEDS MESSAGES, NOT THE SQUAD OR THE RADIO PAGE (user, 2026-12-24,
    // two flight panels: "Tell me where my squad is. I don't need that. The
    // radio ... I don't need that"; "Next one should be like flight status
    // info"): key 2 FLIGHT. Key 3 RADIO, 4 JUMP (user, 2026-12-24: "F1 should
    // be messages, F2 should be the vehicle status, F3 radio, there's nothing
    // on F4 yet").
    [_keyIds, _keyNames, (_keyIds find (SIDE_KEY_DEFAULTS # 1)) max 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(sideF3), "LIST",
    ["Flight panel key 3 opens", SMALL_KEY_HELP],
    [CAT_KEYS, "Flight panel keys"],
    [_keyIds, _keyNames, (_keyIds find (SIDE_KEY_DEFAULTS # 2)) max 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(sideF4), "LIST",
    ["Flight panel key 4 opens", SMALL_KEY_HELP],
    [CAT_KEYS, "Flight panel keys"],
    [_keyIds, _keyNames, (_keyIds find (SIDE_KEY_DEFAULTS # 3)) max 0],
    false
] call CBA_fnc_addSetting;

// THE MAP PANEL'S LAST TWO KEYS on two flight panels (user, 2026-12-24: "F7
// customizable but default height layer on, F8 extra app to be customized";
// FUNC(sideKey)): a map layer turned on / off (MAP_KEY_LAYERS), and an app
// shown on the panel with the F keys. Its first two zoom the map.
[
    QGVAR(mapKey3), "LIST",
    ["Map panel key 3 turns", "Two flight panels: the map layer the map panel's third key (Alt + F3) turns on and off."],
    [CAT_KEYS, "Flight panel keys"],
    [[""] + (MAP_KEY_LAYERS apply {_x # 0}), ["None"] + (MAP_KEY_LAYERS apply {_x # 2}), MAP_KEY_LAYER_DEFAULT],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(mapKey4), "LIST",
    ["Map panel key 4 opens", "Two flight panels: the app the map panel's fourth key (Alt + F4) shows on the panel with the F keys."],
    [CAT_KEYS, "Flight panel keys"],
    [_keyIds, _keyNames, 0],
    false
] call CBA_fnc_addSetting;

// THE QUICK LOOKS (user, 2026-12-13: "the arros keys to be quick look to apps the
// players defins in settings hold key to see release to go back to bft"): the app
// LEFT and RIGHT show while held; UP / DOWN zoom the map (user, 2026-12-20).
([false, true] call FUNC(appKeyChoices)) params ["_lookIds", "_lookNames"];

[
    QGVAR(lookLeft), "LIST",
    ["Phone Left arrow shows", LOOK_KEY_HELP],
    [CAT_KEYS, "Phone keys"],
    [_lookIds, _lookNames, _lookIds find NAV_PAGE],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(lookRight), "LIST",
    ["Phone Right arrow shows", LOOK_KEY_HELP],
    [CAT_KEYS, "Phone keys"],
    [_lookIds, _lookNames, _lookIds find "c2"],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(sideLookLeft), "LIST",
    ["Flight panel Left arrow shows", LOOK_KEY_HELP],
    [CAT_KEYS, "Flight panel keys"],
    [_lookIds, _lookNames, _lookIds find NAV_PAGE],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(sideLookRight), "LIST",
    ["Flight panel Right arrow shows", LOOK_KEY_HELP],
    [CAT_KEYS, "Flight panel keys"],
    [_lookIds, _lookNames, _lookIds find "c2"],
    false
] call CBA_fnc_addSetting;

// The tablets' eight, with the map tools among the choices.
([true] call FUNC(appKeyChoices)) params ["_tabletIds", "_tabletNames"];

[
    QGVAR(tabF1), "LIST",
    ["Tablet key 1 opens", TABLET_KEY_HELP],
    [CAT_KEYS, "Tablet keys"],
    [_tabletIds, _tabletNames, _tabletIds find MSG_APP],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(tabF2), "LIST",
    ["Tablet key 2 opens", TABLET_KEY_HELP],
    [CAT_KEYS, "Tablet keys"],
    [_tabletIds, _tabletNames, _tabletIds find "tool:drop"],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(tabF3), "LIST",
    ["Tablet key 3 opens", TABLET_KEY_HELP],
    [CAT_KEYS, "Tablet keys"],
    [_tabletIds, _tabletNames, _tabletIds find "tool:draw"],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(tabF4), "LIST",
    ["Tablet key 4 opens", TABLET_KEY_HELP],
    [CAT_KEYS, "Tablet keys"],
    [_tabletIds, _tabletNames, _tabletIds find "tool:rb"],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(tabF5), "LIST",
    ["Tablet key 5 opens", TABLET_KEY_HELP],
    [CAT_KEYS, "Tablet keys"],
    [_tabletIds, _tabletNames, _tabletIds find "tool:nav"],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(tabF6), "LIST",
    ["Tablet key 6 opens", TABLET_KEY_HELP],
    [CAT_KEYS, "Tablet keys"],
    [_tabletIds, _tabletNames, _tabletIds find "tool:contacts"],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(tabF7), "LIST",
    ["Tablet key 7 opens", TABLET_KEY_HELP],
    [CAT_KEYS, "Tablet keys"],
    [_tabletIds, _tabletNames, _tabletIds find "tool:layers"],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(tabF8), "LIST",
    ["Tablet key 8 opens", TABLET_KEY_HELP],
    [CAT_KEYS, "Tablet keys"],
    [_tabletIds, _tabletNames, _tabletIds find "tool:more"],
    false
] call CBA_fnc_addSetting;

// THE KEY LABELS (DESIGN_OS O11 and section 5): what each key does, beside it.
// Answers a screen offers, and the nets while a radio key is held, always show.
[
    QGVAR(hintsBasic), "CHECKBOX",
    ["Tablet key labels", "Shows what each tablet key does beside it: the app or tool it opens, where Left and Right go, zoom or scroll on Up and Down. A question's answers, and your nets while you hold a radio key, show whatever this is. Off gives the tablet's map the room."],
    [CAT_KEYS, "Key labels"],
    true,
    false,
    {[true] call FUNC(tabletReopen)}
] call CBA_fnc_addSetting;

// The phone's and the side devices' (user, 2026-12-13: "make sure there is a
// setting to turn them off"): off.
[
    QGVAR(hintsSmall), "CHECKBOX",
    ["Phone and flight panel key labels", "Shows what each key of the phone and the flight panels does beside it, over their map. Off: nothing over the map, not a question's answers, not your channels."],
    [CAT_KEYS, "Key labels"],
    false,
    false
] call CBA_fnc_addSetting;

// THE LABEL STYLE (user, 2026-12-24: "words, words and icon, icon. With icon
// being the default"; FUNC(hintDraw)).
[
    QGVAR(keyLabels), "LIST",
    ["Key label style", "How a key label shows what the key does: words, words and an icon, or an icon. An answer, a net or an app with no icon is always words."],
    [CAT_KEYS, "Key labels"],
    [[KEY_STYLE_WORDS, KEY_STYLE_BOTH, KEY_STYLE_ICON], ["Words", "Words and icon", "Icon"], 2],
    false
] call CBA_fnc_addSetting;

// THE POP-UP HINTS (user, 2026-12-12: "hints that pop up on screen till
// disabled"; FUNC(tipShow), FUNC(tipSmall)).
[
    QGVAR(tipsOn), "CHECKBOX",
    ["Pop-up hints", "Shows a card the first time you open the map, a map tool, an app or a page of the phone: what it is and which keys do what. GOT IT closes a card for good. SETTINGS > SETUP on the tablet shows them all again."],
    [CAT_LOOK, "Screen"],
    true,
    false
] call CBA_fnc_addSetting;

// THE SQUAD LIST over the phone's and the side devices' map (FUNC(overlaySquad)).
[
    QGVAR(squadList), "CHECKBOX",
    ["Squad list", "Shows your squad's other men in a list over the map of the phone and side devices: number, name, talking, wounded, no link."],
    [CAT_LOOK, "Screen"],
    // Off by default (user, 2026-12-24: the names are "really hard to see").
    false,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(tabletFill), "SLIDER",
    ["Tablet size", "How much of the monitor the tablet fills when it is open. 1 is as large as the screen allows; smaller leaves the world visible around it."],
    [CAT_LOOK, "Size and place"],
    [0.5, 1, 1, 2, true],
    false,
    {[QGVAR(tabletFill_changed), []] call CBA_fnc_localEvent}
] call CBA_fnc_addSetting;

// HOW TALL A SIDE DEVICE IS, as a fraction of the monitor's height. The phone
// is fixed at a fifth by the design; a side device sits against the edge of
// the screen the player chose and can be as tall as they like it. Read by
// FUNC(overlayLayout) on every placement, so a change lands on the next tick.
// THE PHONE'S SIZE. A fifth of the screen was the spec's number and read as a
// postage stamp on a 1440p monitor (user screenshot, 2026-10-19: "make the
// phone a bit wider, do not stretch") - so it is a slider, default three
// tenths less 15 % (PHONE_FILL_DEFAULT; user, 2026-10-31: "make the phone
// 15% smaller"), and the frame keeps its aspect whatever the number. A
// profile that set its own size keeps it.
[
    QGVAR(phoneFill), "SLIDER",
    ["Phone size", "How tall the phone's walking view is, as a fraction of the screen's height. The frame keeps its shape; this only scales it."],
    [CAT_LOOK, "Size and place"],
    [PHONE_FILL_MIN, PHONE_FILL_MAX, PHONE_FILL_DEFAULT, 2, true],
    false
] call CBA_fnc_addSetting;

// WHERE THE PHONE SITS along the bottom (docs/DESIGN_PHONE_WALKING.md:
// "centre (default) / left / right"). Read by FUNC(overlayLayout).
[
    QGVAR(phonePosition), "LIST",
    ["Phone position", "Where the phone's walking view sits along the bottom of the screen."],
    [CAT_LOOK, "Size and place"],
    [PHONE_POSITIONS, PHONE_POSITION_NAMES, 0],
    false
] call CBA_fnc_addSetting;

// HOW CLOSE THE PHONE'S MAP IS. Map scale: smaller is closer. The default
// shows a few hundred metres round the man - his own icon and his squad's,
// not the province.
[
    QGVAR(phoneZoom), "SLIDER",
    ["Phone map zoom", "How far the phone and side devices' map is zoomed in. Smaller is closer. The map always stays centred on you."],
    [CAT_LOOK, "Size and place"],
    [ZOOM_MIN, ZOOM_MAX, 0.015, ZOOM_DECIMALS, false],
    false
] call CBA_fnc_addSetting;

// THE SQUAD NAMES on the handhelds' walking view (FUNC(overlayPlace); user,
// 2026-12-24: "is there a setting to make that bigger or smaller? ... Add a
// setting to change it"; "make them 25% bigger"): a share of the size they
// first had, half the view's text.
[
    QGVAR(squadNamesSize), "SLIDER",
    ["Squad names size", "How big your squad's names are on the handheld's walking view."],
    [CAT_LOOK, "Size and place"],
    [SQUAD_NAMES_SIZE_MIN, SQUAD_NAMES_SIZE_MAX, SQUAD_NAMES_SIZE_DEFAULT, 0, true],
    false
] call CBA_fnc_addSetting;

// THE FLIGHT PANELS' SIZE. Default 0.44, up from the first 0.35 (user,
// 2026-10-21: "the side devices default needs to be 20% larger").
[
    QGVAR(sideFill), "SLIDER",
    ["Flight panel size", "How tall a flight panel is, as a fraction of the screen's height."],
    [CAT_LOOK, "Size and place"],
    [0.33, 0.56, 0.44, 2, true],
    false
] call CBA_fnc_addSetting;

// WHICH LOWER CORNER THE ONE BMS FLIGHT PANEL SITS IN. Read by
// FUNC(overlayEdge); changed here, on the tablet, or by FUNC(overlaySetEdge).
// Two flight panels take both corners, the F keys on the side their item says
// (FUNC(overlayKeysEdge)).
[
    QGVAR(sideEdge), "LIST",
    ["Flight panel edge", "Which lower corner of the screen the BMS Flight Panel sits in. BMS Flight Panels (Left) and (Right) take both corners."],
    [CAT_LOOK, "Size and place"],
    [EDGES, EDGE_NAMES, EDGE_INDEX_SIDE],
    false
] call CBA_fnc_addSetting;

// HOW SOLID THE WALKING VIEW IS (docs/DESIGN_PHONE_WALKING.md: "Opacity
// setting 0.4 - 1"). Phone and side devices alike, frame and screen together.
// Read by FUNC(overlayPlace); a change lands on the next tick.
[
    QGVAR(overlayOpacity), "SLIDER",
    ["Device opacity", "How solid the phone or side device is on screen while walking. 1 is fully opaque."],
    [CAT_LOOK, "Size and place"],
    [0.4, 1, 1, 2, true],
    false
] call CBA_fnc_addSetting;

// THE PLAYER'S OWN ORDERS (user, 2026-12-13: "needs to be player defined"; "define
// the order of all apps, also include a none"). FUNC(appOrder) reads both.
[
    QGVAR(cycleOrder), "EDITBOX",
    ["Two flight panels: Shift + F3 / F4 apps", "On BMS Flight Panels (Left) or (Right), the apps Shift + F3 / F4 step through on the panel with the F keys, in order, comma separated app ids (SETTINGS > KEYS sets them one by one). Empty: every app."],
    [CAT_KEYS, "Two flight panels"],
    "",
    false
] call CBA_fnc_addSetting;
[
    QGVAR(moreOrder), "EDITBOX",
    ["Tablet: MORE pages", "What the F keys open on the pages MORE turns to, in order, comma separated app and tool ids, none for an empty key (SETTINGS > KEYS sets them one by one). Empty: every app and tool that is on no key."],
    [CAT_KEYS, "Tablet keys"],
    "",
    false
] call CBA_fnc_addSetting;

// THE TABLET'S FRAME (FUNC(open)): Auto gives the UAV tablet to a player with
// the UAV skill and the large one to everyone else; Large or UAV forces one.
// Changed with the tablet open, it reopens in the new frame (FUNC(tabletReframe)).
[
    QGVAR(tabletFrame), "LIST",
    ["Tablet frame", "Which frame the tablet wears on foot: Auto (the UAV tablet with grips for the UAV skill, the large tablet otherwise), or always the large, the UAV tablet or the RDC. In an aircraft it is always the flight tablet. The large and UAV screens are the same size; the RDC's is 16:9."],
    [CAT_LOOK, "Look"],
    [TABLET_FRAME_IDS, TABLET_FRAME_NAMES, 0],
    false,
    {[] call FUNC(tabletReframe)}
] call CBA_fnc_addSetting;

// THE NIGHT FRAME (FUNC(frameTexture)): every device's dark copy with its keys
// lit. Auto wears it while the sun is down; it changes on an open device.
[
    QGVAR(frameLight), "LIST",
    ["Device frame light", "Which frame every device wears: Auto (the night frame, dark with the keys lit, while the sun is down; the day frame otherwise), always the day frame or always the night frame."],
    [CAT_LOOK, "Look"],
    [FRAME_LIGHT_IDS, FRAME_LIGHT_NAMES, 0],
    false
] call CBA_fnc_addSetting;

// MAP FIRST's accent (the plan's rules): white by default, amber the choice.
[
    QGVAR(mfAccent), "LIST",
    ["Map first accent", "The colour of your own range and bearing and nav lines on the map. White by default; amber is close to the unknown-affiliation yellow."],
    [CAT_LOOK, "Look"],
    [[0, 1], MF_ACCENT_NAMES, 0],
    false
] call CBA_fnc_addSetting;

// THE GRID READOUT on the phone and side devices (FUNC(overlayGrid)): an 8 or
// 10 figure grid, the player's own choice (user, 2026-10-21: "8 or 10 player
// choice") - 8 by default.
[
    QGVAR(gridDigits), "LIST",
    ["Device grid digits", "How many figures the GPS grid on the phone, side devices and tablet bar shows: 8 (10 m square, the default) or 10 (1 m)."],
    [CAT_LOOK, "Look"],
    [GRID_DIGIT_CHOICES, GRID_DIGIT_NAMES, 0],
    false
] call CBA_fnc_addSetting;

// PICTURES (user, 2026-12-24: "I would like pictures to be able to save to
// disk"): the player's own choice, on by default (FUNC(picture)).
[
    QGVAR(savePictures), "CHECKBOX",
    ["Save pictures", "Take Picture saves what you see to your disk, with a phone or ATAK carried. Off: the key does nothing."],
    [CAT_LOOK, "Look"],
    true,
    false
] call CBA_fnc_addSetting;

// THE VEHICLE'S FUEL LIMITS (SETTINGS > VEHICLE, on the vehicle tablet in a
// ground vehicle or a boat; user, 2026-12-24: "I should have a vehicle
// settings ... not flight settings"): where VEHICLE STATUS and its tile turn
// the fuel amber, then red.
[
    QGVAR(vehicleFuelLow), "SLIDER",
    ["Fuel low", "At or under this the word FUEL is yellow, on VEHICLE STATUS and its tile."],
    [CAT_VEHICLE, "Fuel"],
    [VEHICLE_FUEL_MIN, VEHICLE_FUEL_MAX, VEHICLE_FUEL_LOW_DEFAULT, 0, true],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(vehicleFuelCritical), "SLIDER",
    ["Fuel critical", "Under this the word FUEL is red, on VEHICLE STATUS and its tile."],
    [CAT_VEHICLE, "Fuel"],
    [VEHICLE_FUEL_MIN, VEHICLE_FUEL_MAX, VEHICLE_FUEL_CRITICAL_DEFAULT, 0, true],
    false
] call CBA_fnc_addSetting;
