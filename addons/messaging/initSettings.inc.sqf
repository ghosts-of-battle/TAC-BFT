// CBA Settings [ADDON: tacbft_messaging]
// The server's values first (global: the server's value goes to every player;
// docs/new/SETTINGS_CONFIG.md), then the player's own. The mission's cards
// stay in its tac\bft\cards.hpp (FUNC(loadTemplates)).

// --- Server -----------------------------------------------------------------

// THE PART'S SWITCH. Read each time a message is sent (FUNC(submit),
// FUNC(srvSubmit)), so a change works at once.
[
    QGVAR(on), "CHECKBOX",
    ["Messages (TAC//MSG)", "Messages, reports and nets. Off: nobody can send a message."],
    [CAT_PARTS, "Map and messages"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(templateSet), "LIST",
    ["Message templates", "Which templates the MSG app uses: NATO standard, their short form, or the mission's own (its tac\bft\cards.hpp) over the built-in ones."],
    [CAT_SRV_MSG, "Messages"],
    [[TEMPLATE_SET_NATO, TEMPLATE_SET_SHORT, TEMPLATE_SET_CUSTOM], ["NATO", "Short", "Mission's own"], 0],
    true
] call CBA_fnc_addSetting;

// The server opens the nets' mailboxes once the settings are in, so a change
// waits for a restart.
[
    QGVAR(namedBoxes), "EDITBOX",
    ["Nets", "The nets every player has, in the order the MSG app lists them, a comma between. A dot puts a net under another: FIRES.cas shows as CAS under FIRES. Do not list squads: each player has his own squad's net."],
    [CAT_SRV_MSG, "Messages"],
    "C2, C2.reports, AIR, FIRES, FIRES.cas, FIRES.arty, FIRES.trans, MEDICAL, MEDICAL.mist, MEDICAL.medevac",
    true,
    {},
    true
] call CBA_fnc_addSetting;

[
    QGVAR(commandGroup), "EDITBOX",
    ["Command group", "The group a report's ROUTING tick also goes to, by its name in the roster. Empty: no ROUTING tick."],
    [CAT_SRV_MSG, "Messages"],
    "",
    true
] call CBA_fnc_addSetting;

[
    QGVAR(idleClose), "SLIDER",
    ["Close quiet threads (min)", "Minutes with nothing new before a thread closes itself. 0: never."],
    [CAT_SRV_MSG, "Messages"],
    [IDLE_CLOSE_MIN, IDLE_CLOSE_MAX, IDLE_CLOSE_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(ticBroadcast), "CHECKBOX",
    ["TIC to the whole side", "A TIC (troops in contact) goes to everyone on the sender's side and raises the alert."],
    [CAT_SRV_MSG, "TIC"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(ticMarker), "CHECKBOX",
    ["TIC map mark", "A TIC puts a mark on the contact's grid for the sender's side."],
    [CAT_SRV_MSG, "TIC"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(ticMarkerType), "EDITBOX",
    ["TIC mark shape", "The map marker a TIC puts down, by its class name."],
    [CAT_SRV_MSG, "TIC"],
    "loc_Attack",
    true
] call CBA_fnc_addSetting;

[
    QGVAR(ticMarkerColor), "EDITBOX",
    ["TIC mark colour", "The TIC mark's colour, by its class name."],
    [CAT_SRV_MSG, "TIC"],
    "ColorRed",
    true
] call CBA_fnc_addSetting;

// --- Player -----------------------------------------------------------------

// TEST TRAFFIC. Off by default and client-side: an empty reader looks the same
// whether the engine works or the client never asked, so there has to be a way
// to put three known threads in it without writing them by hand every time.
[
    QGVAR(seedTest), "CHECKBOX",
    ["Seed test traffic", "Posts three sample threads - a FLASH CASEVAC, a SITREP and a CONTACTREP - shortly after you join, so the reader has something in it. For testing the UI; leave off on an operation."],
    [CAT_PAD, "Messages"],
    false,
    false
] call CBA_fnc_addSetting;
