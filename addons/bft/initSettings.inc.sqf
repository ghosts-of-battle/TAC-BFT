// CBA Settings [ADDON: tacbft_bft]
// The server's values first (global: the server's value goes to every player;
// docs/new/SETTINGS_CONFIG.md), then the player's own.

// --- Server: the part ---------------------------------------------------------
// Read once the settings are in (XEH_postInit), so a change waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["Map tracks (BFT)", "Friendly tracks and group marks on every map. Off: nothing on the map from BFT."],
    [CAT_PARTS, "Map and messages"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// --- Server: who shows --------------------------------------------------------
[
    QGVAR(aiCarry), "CHECKBOX",
    ["AI show as carrying a device", "AI soldiers show on the map as if they carry a device. Crewed vehicles always show."],
    [CAT_SRV_MAP, "Who shows"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(fuzzOtherSides), "CHECKBOX",
    ["Other sides show as unknown", "Another side's groups show only as unknown, with their side's name and colour."],
    [CAT_SRV_MAP, "Who shows"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(adminGodView), "CHECKBOX",
    ["Admins see every group", "An admin sees every group on the map. Each admin can turn it off for himself with #tacbft bft.view."],
    [CAT_SRV_MAP, "Who shows"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(memberMarkers), "LIST",
    ["Men drawn one by one", "Which men get their own mark on the map."],
    [CAT_SRV_MAP, "Who shows"],
    [[0, 1], ["None", "Own squad"], 1],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(nearbyRadius), "SLIDER",
    ["NEAR range (m)", "The NEAR choice of HOW FAR on the tablet's SETTINGS > BFT: only marks this close show."],
    [CAT_SRV_MAP, "Who shows"],
    [NEARBY_RADIUS_MIN, NEARBY_RADIUS_MAX, NEARBY_RADIUS_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

// --- Server: group marks ------------------------------------------------------
[
    QGVAR(groupMarkers), "CHECKBOX",
    ["One mark per group", "On: one mark per group (the older map). Off: one mark per device or crewed vehicle."],
    [CAT_SRV_MAP, "Group marks"],
    false,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(autoEnable), "LIST",
    ["Groups shown at start", "Groups nobody has turned on or off: which of them show."],
    [CAT_SRV_MAP, "Group marks"],
    [[0, 1, 2], ["None", "Player groups", "All"], 2],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(markerShape), "LIST",
    ["Group mark shape", "By side, or one shape for every group. Anything but By side changes enemy groups too."],
    [CAT_SRV_MAP, "Group marks"],
    [["a", "b", "o", "n"], ["By side", "BLUFOR", "OPFOR", "Independent"], 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(trackingMode), "LIST",
    ["Group mark sits on", "On the group's leader, or in the middle of its men."],
    [CAT_SRV_MAP, "Group marks"],
    [["leader", "weightedAverage"], ["The leader", "The middle of the men"], 1],
    true
] call CBA_fnc_addSetting;

// --- Server: the leader's menu (ACE self interaction on the map) --------------
[
    QGVAR(mapSettings), "CHECKBOX",
    ["Leaders edit their mark", "Group leaders change their group's mark (name, icon, colour) with ACE self interaction on the map."],
    [CAT_SRV_MAP, "Leader's menu"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(nameOptions), "EDITBOX",
    ["Names to pick", "Names a leader can pick for his group, a comma between."],
    [CAT_SRV_MAP, "Leader's menu"],
    "Zulu,Lima,Uniform,Echo,Whiskey,Tango",
    true
] call CBA_fnc_addSetting;

[
    QGVAR(preferredIcons), "EDITBOX",
    ["Icons shown first", "Icons at the top of the leader's menu, a comma between."],
    [CAT_SRV_MAP, "Leader's menu"],
    "inf, motor_inf, mech_inf, air, armor, recon",
    true
] call CBA_fnc_addSetting;

[
    QGVAR(iconsBlacklist), "EDITBOX",
    ["Icons not allowed", "Icons a leader cannot pick, a comma between."],
    [CAT_SRV_MAP, "Leader's menu"],
    "unknown, uav",
    true
] call CBA_fnc_addSetting;

[
    QGVAR(preferredColors), "EDITBOX",
    ["Colours shown first", "Marker colours at the top of the leader's menu, by class name, a comma between."],
    [CAT_SRV_MAP, "Leader's menu"],
    "ColorBLUFOR, ColorOPFOR, ColorIndependent, ColorCivilian, ColorUNKNOWN",
    true
] call CBA_fnc_addSetting;

[
    QGVAR(colorsBlacklist), "EDITBOX",
    ["Colours not allowed", "Marker colours a leader cannot pick, by class name, a comma between."],
    [CAT_SRV_MAP, "Leader's menu"],
    "Default, ColorWEST, ColorEAST, ColorGUER, ColorCIV, Color1_FD_F, Color2_FD_F, Color3_FD_F, Color4_FD_F, Color5_FD_F, Color6_FD_F",
    true
] call CBA_fnc_addSetting;

// --- Server: helipads, read when the map is scanned at start -----------------
[
    QGVAR(helipadsInvisible), "CHECKBOX",
    ["Show invisible helipads", "Invisible helipads show on the map too."],
    [CAT_SRV_MAP, "Helipads"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

[
    QGVAR(helipadClusterSize), "SLIDER",
    ["Join helipads within (m)", "Helipads this close show as one mark until you zoom in. 0: never joined."],
    [CAT_SRV_MAP, "Helipads"],
    [HELIPAD_CLUSTER_MIN, HELIPAD_CLUSTER_MAX, HELIPAD_CLUSTER_DEFAULT, 0],
    true,
    {},
    true
] call CBA_fnc_addSetting;

// --- Server: tuning, rarely changed --------------------------------------------
[
    QGVAR(tickSquad), "SLIDER",
    ["Own squad update (s)", "Seconds between updates of your own squad's marks."],
    [CAT_SRV_TUNE, "Track updates"],
    [TICK_SQUAD_MIN, TICK_SQUAD_MAX, TICK_SQUAD_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(tickOther), "SLIDER",
    ["Others update (s)", "Seconds between updates of everyone else's marks."],
    [CAT_SRV_TUNE, "Track updates"],
    [TICK_OTHER_MIN, TICK_OTHER_MAX, TICK_OTHER_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(staleAfter), "SLIDER",
    ["Mark shows old after (s)", "Seconds without an update before a mark shows as old."],
    [CAT_SRV_TUNE, "Track updates"],
    [STALE_AFTER_MIN, STALE_AFTER_MAX, STALE_AFTER_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(dropAfter), "SLIDER",
    ["Mark removed after (min)", "Minutes without an update before a mark leaves the map. 0: never."],
    [CAT_SRV_TUNE, "Track updates"],
    [DROP_AFTER_MIN, DROP_AFTER_MAX, DROP_AFTER_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(targetNumberLife), "SLIDER",
    ["Target number lasts (min)", "Minutes a target number stays on a reported enemy."],
    [CAT_SRV_TUNE, "Track updates"],
    [TARGET_NUMBER_LIFE_MIN, TARGET_NUMBER_LIFE_MAX, TARGET_NUMBER_LIFE_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(maxTracksDrawn), "SLIDER",
    ["Most marks drawn", "Above this, the farthest marks outside your squad are not drawn. Lower helps the frame rate."],
    [CAT_SRV_TUNE, "Track updates"],
    [TRACKS_DRAWN_MIN, TRACKS_DRAWN_MAX, TRACKS_DRAWN_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(updateDelay), "SLIDER",
    ["Group mark update (s)", "Seconds between group mark updates."],
    [CAT_SRV_TUNE, "Group mark motion"],
    [GROUP_UPDATE_MIN, GROUP_UPDATE_MAX, GROUP_UPDATE_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(trailingMode), "LIST",
    ["Group mark lag", "How a group's mark follows the group: at once, smoothed, or delayed."],
    [CAT_SRV_TUNE, "Group mark motion"],
    [["none", "weightedAverage", "delayed"], ["At once", "Smoothed", "Delayed"], 1],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(trailingCount), "SLIDER",
    ["Lag positions", "How many recent positions the lag uses."],
    [CAT_SRV_TUNE, "Group mark motion"],
    [TRAIL_COUNT_MIN, TRAIL_COUNT_MAX, TRAIL_COUNT_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(trailingWeight), "SLIDER",
    ["Lag weight", "How fast older positions count less. Lower: the mark follows faster."],
    [CAT_SRV_TUNE, "Group mark motion"],
    [TRAIL_WEIGHT_MIN, TRAIL_WEIGHT_MAX, TRAIL_WEIGHT_DEFAULT, 2],
    true
] call CBA_fnc_addSetting;

// --- Squad ------------------------------------------------------------------
[
    QGVAR(memberVoiceRings),
    "CHECKBOX",
    ["Member voice rings", "A ring round a member's mark while he talks: red on a radio net, magenta in direct voice. Needs game voice (tacbft_voice)."],
    [CAT_BFT, "Squad"],
    true,
    0
] call CBA_fnc_addSetting;

[
    QGVAR(hideOwnGroup),
    "CHECKBOX",
    ["Hide own group marker", "Your own group's marker is not drawn on your map - it sits on top of you and hides the ground. Everyone else on the net still sees it, and your own men keep their member marks."],
    [CAT_BFT, "Squad"],
    true,
    0
] call CBA_fnc_addSetting;

// THE SQUAD'S LABELS (FUNC(drawMembers); user, 2026-12-20): each squad mate
// is drawn as his label - his number and name, or his number only.
[
    QGVAR(memberLabel),
    "LIST",
    ["Squad labels", "How each man of your squad is written on the map: his number and name, or his number only."],
    [CAT_BFT, "Squad"],
    // Number only by default (user, 2026-12-24: names hidden, "really hard to see").
    [MEMBER_LABEL_CHOICES, ["Number and name", "Number only"], 1],
    0
] call CBA_fnc_addSetting;

// --- Tracks -----------------------------------------------------------------
[
    QGVAR(trackLabels),
    "LIST",
    ["Track labels", "What is written beside a track. A stale track always shows its age unless labels are off."],
    [CAT_BFT, "Tracks"],
    [[LABEL_CALLSIGN, LABEL_CALLSIGN_AGE, LABEL_OFF], ["Call sign", "Call sign and age", "Off"], 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(staleFade),
    "SLIDER",
    ["Stale fade", "How strong a stale track is drawn, in percent of full strength."],
    [CAT_BFT, "Tracks"],
    [STALE_FADE_MIN, STALE_FADE_MAX, STALE_FADE_DEFAULT, SLIDER_WHOLE],
    0
] call CBA_fnc_addSetting;

// --- Colours ----------------------------------------------------------------
[
    QGVAR(colourFriendly),
    "COLOR",
    ["Friendly colour", "Friendly tracks outside your squad."],
    [CAT_BFT, "Colours"],
    [0.290, 0.565, 0.851],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(colourHostile),
    "COLOR",
    ["Hostile colour", "Reported enemy tracks."],
    [CAT_BFT, "Colours"],
    [0.851, 0.325, 0.310],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(colourNeutral),
    "COLOR",
    ["Neutral colour", "Reported neutral tracks."],
    [CAT_BFT, "Colours"],
    [0.361, 0.722, 0.361],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(colourUnknown),
    "COLOR",
    ["Unknown colour", "Reported tracks nobody has identified."],
    [CAT_BFT, "Colours"],
    [0.910, 0.773, 0.278],
    0
] call CBA_fnc_addSetting;

// The runways' box and numbers (user, 2026-12-24: "the runway color that's
// better, purple ... Make sure there's a setting in there for players to
// change that").
[
    QGVAR(colourRunway),
    "COLOR",
    ["Runway colour", "The box drawn over a runway and its numbers."],
    [CAT_BFT, "Colours"],
    [0.85, 0.35, 0.95],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(colourTargetNumber),
    "COLOR",
    ["Target number colour", "The target number label beside an enemy track."],
    [CAT_BFT, "Colours"],
    [0.910, 0.773, 0.278],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(colourSelected),
    "COLOR",
    ["Selected colour", "The icon menu's outline, and the path and range lines."],
    [CAT_BFT, "Colours"],
    [0.612, 0.780, 0.949],
    0
] call CBA_fnc_addSetting;

// --- Runways and helipads (DESIGN_VIEWS.md sections 6, 7) -------------------
[
    QGVAR(showRunways),
    "CHECKBOX",
    ["Show runways", "Runways from the terrain's airfield data and placed airports. The RUNWAYS layer turns them on and off."],
    [CAT_BFT, "Runways and helipads"],
    true,
    0
] call CBA_fnc_addSetting;

[
    QGVAR(showApproachCones),
    "CHECKBOX",
    ["Show approach cones", "A thin cone off each runway's landing end."],
    [CAT_BFT, "Runways and helipads"],
    true,
    0
] call CBA_fnc_addSetting;

[
    QGVAR(showHelipads),
    "CHECKBOX",
    ["Show helipads", "Placed helipads as H markers. The HELIPADS layer turns them on and off."],
    [CAT_BFT, "Runways and helipads"],
    true,
    0
] call CBA_fnc_addSetting;
