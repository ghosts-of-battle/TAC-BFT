#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// THE F ROW, THE ONLY LAYOUT (KEY_LAYOUT_TABLE; the numpad layout dropped,
// user 2026-12-24): each device key's default (FUNC(keyDefault)); the numpad
// and the earlier standards' defaults, which a stored bind may still hold,
// move to it.
private _layout = 0;
GVAR(keyDefaults) = createHashMap;
private _oldDefaults = createHashMap;
private _fnc_layoutKey = {
    params ["_action", "_fBind", "_padBind", ["_was", [], [[]]]];
    private _binds = [_fBind, _padBind];
    private _mine = _binds select _layout;
    GVAR(keyDefaults) set [toLower _action, _mine];
    _oldDefaults set [toLower _action, (_binds - [_mine]) + _was];
};
{_x call _fnc_layoutKey} forEach KEY_LAYOUT_TABLE;
for "_i" from 1 to NET_SELECT_KEYS do {
    private _fKey = KEY_LAYOUT_NETS_F select (_i - 1);
    private _padKey = KEY_LAYOUT_NETS_PAD select (_i - 1);
    [
        format ["%1_%2", QGVAR(netSelect), _i],
        [_fKey, KEY_MODS_CTRL], [_padKey, KEY_MODS_CTRL],
        [[_fKey, KEY_NET_SELECT_OLD_F], [_padKey, KEY_NET_SELECT_OLD_PAD]]
    ] call _fnc_layoutKey;
    [
        format ["%1_%2", QGVAR(netMute), _i],
        [_fKey, KEY_MODS_CTRL_SHIFT], [_padKey, KEY_MODS_CTRL_SHIFT],
        [[_fKey, KEY_NET_MUTE_OLD], [_padKey, KEY_NET_MUTE_OLD]]
    ] call _fnc_layoutKey;
};

// THE PROFILE'S OLD DEFAULTS MOVE TO TODAY'S (KEYBIND_MIGRATIONS, and the
// other key layout's defaults): here, before any addon registers a keybind,
// since CBA reads the profile's registry as each one does. A bind that is
// empty or one of the old defaults was never the player's choice; a key the
// layout names moves to that layout's default.
if (hasInterface) then {
    private _registry = profileNamespace getVariable [CBA_KEYBIND_REGISTRY, []];
    if !([_registry] call CBA_fnc_isHash) exitWith {};
    private _moves = createHashMap;
    {
        _x params ["_action", "_olds", "_new"];
        _moves set [toLower _action, [_olds, _new]];
    } forEach KEYBIND_MIGRATIONS;
    {
        (_moves getOrDefault [_x, [[], _y]]) params ["_olds"];
        _moves set [_x, [_olds + (_oldDefaults get _x), _y]];
    } forEach GVAR(keyDefaults);
    private _moved = [];
    {
        _y params ["_olds", "_new"];
        private _key = toLower format ["%1$%2", TACBFT_CATEGORY, _x];
        private _stored = [_registry, _key] call CBA_fnc_hashGet;
        if (isNil "_stored" || {!(_stored isEqualType [])} || {_stored isEqualTo [_new]}) then {continue};
        private _live = _stored select {_x isEqualType [] && {(_x param [0, 0]) > DIK_ESCAPE}};
        if (_live isEqualTo [] || {(_olds findIf {_live isEqualTo [_x]}) >= 0}) then {
            [_registry, _key, [_new]] call CBA_fnc_hashSet;
            _moved pushBack _x;
        };
    } forEach _moves;
    if (_moved isNotEqualTo []) then {
        profileNamespace setVariable [CBA_KEYBIND_REGISTRY, _registry];
        saveProfileNamespace;
        INFO_1("keybinds moved to the F row: %1",_moved);
    };
};

// Which frame the dialog is wearing, and for the vehicle tablet which vehicle.
// Set by FUNC(open) before createDialog, because the dialog's onLoad has no
// arguments of its own to be told with.
GVAR(device) = "large";
GVAR(vehicle) = objNull;
// Seat words per vehicle class (FUNC(vehicleSystemSeats)).
GVAR(systemSeats) = createHashMap;

// THE TABLET SCREEN'S ROWS: the tick that redraws them (FUNC(tabletChrome)),
// and the time of the newest notification the player has seen - clicking the
// notification line opens the log and moves it (FUNC(tabletLog)).
GVAR(tabletPFH) = -1;
GVAR(notifySeen) = -1;

// The map tools (FUNC(mfRegisterTool), docs/new/PLAN_ATAK_STYLE.md step 5):
// id -> [label, order, press, flyout, flyout width, close]. Filled at postInit.
GVAR(mfTools) = createHashMap;
// The tablet's F keys a page at a time (FUNC(keyPage)): the page shown, 0 the
// player's own keys, and what is on the others (FUNC(mfLive)).
GVAR(keyPageNow) = 0;
GVAR(keyRest) = [];

// VEHICLE STATUS's refresh loop (FUNC(appVehicle)). In missionNamespace, not
// uiNamespace: CBA numbers its handlers afresh each mission, so a handle that
// outlived one would name - and remove - somebody else's loop in the next.
GVAR(vehiclePFH) = -1;

// VEHICLE STATUS's live tile, offered to tacpad_apps' band. It answers no
// tile unless the vehicle tablet is up (FUNC(vehicleTile)); the app behind it
// is registered with the shell only while it is (FUNC(onLoad)).
EGVAR(tacpad_apps,tileProviders) set [VEHICLE_APP, FUNC(vehicleTile)];

// THE WALKING VIEW'S STATE. Shown is the toggle key's answer, the player's,
// kept in his profile (FUNC(overlaySetShown)). Where a side device goes is a
// CBA setting per device (FUNC(overlayEdge)). The keys are what each slot's
// layer was last placed for (OVERLAY_SLOTS), so a tick only re-lays it out
// when the device, the edge, the size, the opacity or the scheme has changed.
// Up is the slots the last tick put up, [[device, edge], ...]
// (FUNC(overlayDevices)).
GVAR(overlayShown) = profileNamespace getVariable [QGVAR(overlayShown), true];
if !(GVAR(overlayShown) isEqualType true) then {GVAR(overlayShown) = true};
GVAR(overlayKeys) = ["", ""];
GVAR(overlayUp) = [];
// The walking device enlarged by the tablet key when no tablet is carried (FUNC(fullScreen)).
GVAR(overlayFull) = false;
// The walking device's screen, where notifications pop up ([] = none, FUNC(overlayTick)).
GVAR(notifyRect) = [];
// Other addons' reasons to hide the walking and flying views, code answering
// whether now (FUNC(overlayHidden)).
GVAR(overlayHiders) = [];
// A picture being taken hides the walking views for the shot (FUNC(picture)).
GVAR(pictureTaking) = false;
GVAR(overlayHiders) pushBack {GVAR(pictureTaking)};
// Each slot's page - MAP or an app id - and the apps' tiles it reads, with
// when they are read next (FUNC(overlayPage), FUNC(overlayPageSet)).
GVAR(pages) = [PAGE_MAP, PAGE_MAP];
// The quick look held: [key index, slot], [] for none (FUNC(lookStart)).
GVAR(look) = [];
// The apps' own small views (FUNC(overlayPage)): app id -> code. MSG's is
// here; other addons add theirs.
GVAR(pageViews) = createHashMapFromArray [[MSG_APP, {_this call FUNC(overlayMsg)}]];
// THE APP ADDONS' PART IN THE PAGES (DESIGN_OS.md 7.3, step 11), read by
// FUNC(pageTiles), FUNC(overlayButton) and FUNC(hintWords); filled at postInit:
// - pageProviders: app id -> code answering page entries, tile-shaped
//   [appId, kicker, qualifier, value, detail, state], for an app with a
//   walking page but no tile on the band (SQUAD)
// - pageNone: app ids whose tile stays on the band but has no walking page
//   (7.3 "no view": ARTY)
// - pageKeys: app id -> code called with [slot] answering the page's own keys,
//   [[key, hint word, code], ...]; key "UP" or "DOWN", the code called with
//   [slot] on Shift + up / down or Alt + the wheel (FUNC(overlayPageKey);
//   TIMER's stop / start, SQUAD's filter)
GVAR(pageProviders) = createHashMap;
GVAR(pageNone) = [];
GVAR(pageKeys) = createHashMap;
// - pageArrows: app id -> code answering the turn its page's arrow shows,
//   0-360 from where you face, or -1 for none (FUNC(overlayPage))
// THE NAV PAGE (docs/new/PLAN_ATAK_STYLE.md step 18): one more page, the
// small devices' readout - its entry, its lines and its arrow; and what MAP
// FIRST selected last, [title, end] (FUNC(mfDetails)), that it reads.
GVAR(pageArrows) = createHashMapFromArray [[NAV_PAGE, {_this call FUNC(navPageArrow)}]];
GVAR(pageProviders) set [NAV_PAGE, {_this call FUNC(navPageEntry)}];
GVAR(pageViews) set [NAV_PAGE, {_this call FUNC(navPageView)}];
// The RADIO page: every net in a table (user, 2026-12-20).
GVAR(pageViews) set [RADIO_PANE_APP, {_this call FUNC(radioPageView)}];
GVAR(navSelected) = [];
// Each slot's picked thread on the walking MSG page (FUNC(overlayMsg)).
GVAR(msgPick) = [0, 0];
// SIDE LAYOUT A and the two flight panels (FUNC(sidePage), FUNC(overlayPair)): the
// slot being drawn's part ("", PAIR_ROLE_MAIN the app panel, PAIR_ROLE_EXT the
// map), the pick of a page that is not MSG (page id -> index), each page's
// count of items with a pick, the app panel's scroll,
// whether it shows its pick in full
// (DEEPER, FUNC(sideKey)); set while a view is asked for a side list.
GVAR(overlayRole) = "";
// The slot being drawn is the left of two flight panels (FUNC(overlayRadioRows)).
GVAR(overlayLeft) = false;
GVAR(listPick) = createHashMap;
GVAR(sidePicks) = createHashMap;
GVAR(sideScroll) = 0;
GVAR(sideDeep) = false;
GVAR(pageAskList) = false;
// Transmit risk per net (FUNC(setNetRisk)), and a stamp the chips' change keys read.
GVAR(netRisk) = createHashMap;
GVAR(netRiskStamp) = 0;
// Shift, Ctrl and Alt held (FUNC(altTrack)): Alt + the mouse wheel
// (FUNC(wheelScroll)) and the radio modifiers' key labels (FUNC(keyNets)).
GVAR(modsHeld) = [false, false, false];
// The pop-up hints' words, and the one up on the walking view (FUNC(tipSmall)).
GVAR(tips) = [] call FUNC(tips);
GVAR(tipSmallId) = "";
// The boot screen (FUNC(boot)): the frames booted this life, and until when
// the device takes no key.
GVAR(booted) = [];
GVAR(bootUntil) = 0;
GVAR(pageTiles) = [];
GVAR(pageTilesNext) = 0;

// THE NET BUTTONS (user, 2026-11-07): which net sits on each of the eight
// (QUICK 1-4, page 2, page 3), the player's, kept in his profile and set on
// the tablet's RADIO app (FUNC(netAssign)); NET_BUTTON_AUTO for AUTO. A
// stored value of the wrong shape starts over all AUTO. The page the net rows
// show is this session's only (FUNC(netButtons), FUNC(netPageStep)).
GVAR(netButtons) = [];
for "_i" from 1 to NET_BUTTONS do {GVAR(netButtons) pushBack NET_BUTTON_AUTO};
private _stored = profileNamespace getVariable [QGVAR(netButtons), []];
// NET_BUTTONS strings, or it starts over; a longer list from when there were
// twelve buttons keeps its first eight (2026-11-08)
if (_stored isEqualType [] && {count _stored >= NET_BUTTONS}) then {
    _stored = _stored select [0, NET_BUTTONS];
    if (_stored isEqualTypeArray GVAR(netButtons)) then {GVAR(netButtons) = _stored};
};
GVAR(netPage) = 0;

// THE TABLET'S SETTINGS PAGE carries the phone and side devices' settings -
// they have no ACE menu of their own. Pages in its rail, rows from
// FUNC(settingsRows), drawn by tacbft_tacpad_apps_fnc_appSettings.
EGVAR(tacpad_apps,settingsSections) pushBack ["setup", "SETUP", {["setup"] call FUNC(settingsRows)}];
EGVAR(tacpad_apps,settingsSections) pushBack ["keys", "KEYS", {["keys"] call FUNC(settingsRows)}];
// Only on the vehicle tablet in a ground vehicle or a boat (FLIGHT in an aircraft).
EGVAR(tacpad_apps,settingsSections) pushBack ["vehicle", "VEHICLE", {["vehicle"] call FUNC(settingsRows)}, {}, {
    GVAR(device) isEqualTo VEHICLE_DEVICE && {!isNull GVAR(vehicle)} && {!(GVAR(vehicle) isKindOf FLY_KIND)}
}];
// Only when drawing is on (the mission's tacbft_draw_on), asked when the page
// is drawn.
EGVAR(tacpad_apps,settingsSections) pushBack ["marks", "MARKS", {["marks"] call FUNC(settingsRows)}, {}, {
    missionNamespace getVariable [QEGVAR(draw,on), false]
}];
EGVAR(tacpad_apps,settingsSections) pushBack ["phone", "PHONE", {["phone"] call FUNC(settingsRows)}];
// KEYS shows one device at a time (KEYS_PAGES).
GVAR(keysPage) = KEYS_PAGE_TABLET;

// THE STATUS ROW'S PROVIDERS: label -> code answering [text, value, state].
// Built here so another addon can add or replace one in its own postInit; the
// order is the row's, left to right.
GVAR(overlayProviders) = [] call FUNC(overlayProviders);
// BATT last (user, 2026-10-30: the battery % on the phone).
// NO NET CELL (user, 2026-10-31: "do we need net% any more" - no: it gauged
// the game VON's ten custom channels, and the voice server has no such
// count). The provider stays for a VON-fallback mission to add back.
// NO GPS CELL (user, 2026-11-01: "Drop GPS, space the rest"). The provider
// stays, like NET's, for a mission or addon to put back in the order.
// THE DESIGN'S SIX, THEN BATT (user, 2026-12-04: docs/DESIGN_PHONE_WALKING.md
// "is the design, just add new features"): NET, MESH, GPS grid, MSG, and the
// battery after them. JAM and DRONES went with EW (user, 2026-12-07).
// HDG after the grid (user, 2026-12-24: what you face, in the top bar).
GVAR(overlayOrder) = ["NET", "MESH", "GPS", "SPD", "HDG", "MSG", "BATT"];
// THE CELLS' ICONS (user, 2026-12-04; docs/DESIGN_PHONE_WALKING.md): provider
// key -> a white-on-clear texture, drawn in the cell's text colour in place
// of its word (STATUS_ICONS; FUNC(overlayStatus), FUNC(overlayDraw)). A key
// with none keeps its word; another addon can `set` its own beside its
// provider.
GVAR(overlayIcons) = createHashMapFromArray STATUS_ICONS;
// The shown device's class (FUNC(deviceClass)), set by FUNC(overlayPlace);
// the rows switch on it (FUNC(overlayRows)).
GVAR(overlayClass) = "";

// RF's summary for the walking view (FUNC(overlayRf)), rebuilt by the tick
// whenever tacbft_rf_linkChanged has marked it dirty; and the last man heard,
// [unit, voice, time], for the talking chip (FUNC(overlayTalker)).
GVAR(overlayRf) = createHashMap;
GVAR(overlayRfDirty) = true;
GVAR(overlayTalker) = [objNull, 0, 0, ""];
// Radio silence as the RF summary was last built with (FUNC(radioSilent)); a
// change marks the summary dirty (FUNC(overlayTick), FUNC(tabletTick)).
GVAR(silentSeen) = false;

// GAME VOICE ON THE DEVICES (docs/DESIGN_VOICE.md). The net the player is
// transmitting on, "" when he is not (off tacbft_voice_talk, XEH_postInit), and
// the talking table built once a frame from it and the voice API
// (FUNC(voiceTalkers)). The small devices' RADIO app - open, its tab, its
// cursor, whether the cursor is on a page's chips (FUNC(radioApp)). Calling
// is not here (DESIGN_OS.md O27): TAC-VOIP adds it through
// tacbft_tacpad_callHooks and the lists below.
GVAR(talkSelf) = "";
GVAR(talkersCache) = [-1, createHashMap];
GVAR(radioOpen) = false;
// Screens other addons put over the walking view's map, id -> draw code
// (FUNC(overlayDraw)) - the AiTR patient vitals set one.
GVAR(overlayScreens) = createHashMap;
// Addons that take the walking view's keys while they are on, id -> code
// (FUNC(overlayButton)) - the watch HUD sets one.
GVAR(buttonHooks) = createHashMap;
GVAR(radioTab) = RADIO_TAB_NETS;
GVAR(radioCursor) = 0;
GVAR(radioGroupMode) = false;
// Tabs other addons add to the small devices' RADIO app after NETS, in order:
// [id, rows code -> view fields (FUNC(radioRows)), key code [key, row, view]
// -> handled (FUNC(radioKey))]. TAC-VOIP adds CALLS and MANAGE.
GVAR(radioPages) = [];
// Other addons' keybinds the tablet answers - CBA's keys do not reach under
// its dialog (FUNC(keyDown)): [action, code -> handled, also while typing].
GVAR(tabletKeys) = [];
// Other addons' rows on SETTINGS > KEYS (FUNC(settingsRows)):
// [label, [action, ...]].
GVAR(keyRows) = [];

ADDON = true;
