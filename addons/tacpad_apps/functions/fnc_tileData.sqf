#include "script_component.hpp"
/*
 * Author: YonV
 * What the tiles currently say. One function so the band has one source and
 * the tile drawing stays about drawing.
 *
 * Built here: RADIO, LOG, MSG and PAC. Every other tile comes from its own
 * addon through GVAR(tileProviders) (DESIGN_OS.md 7.4 step 11, O29): WEATHER,
 * TIMER and ARTY from the tacbft_app_* addons, BFT, C2 and VEHICLE from
 * tacbft_bft, tacbft_c2 and tacbft_devices, and any other mod's. TILE_CHOICES
 * decides the order of the built-ins; a provider's tiles follow.
 *
 * THE STATE IS THE TILE'S WHOLE VOCABULARY. The design draws five and they are
 * not decoration: "alert" is the inverted accent block and means answer this
 * now, "warn" is the accent outline and means degraded but working, "stale"
 * means the feed is gone and the number on it cannot be trusted. A tile with no
 * source says "stale" rather than a confident zero, which is the difference
 * between no drones and no scanner.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * One entry per tile: [appId, kicker, qualifier, value, detail, state, icon] <ARRAY>
 * State is "rest", "ok" (green), "warn" (amber), "alert" (the inverted accent block) or "stale" <STRING>
 * Icon is a texture path, "" for none <STRING>
 *
 * Public: No
 */

private _out = [];

// --- RADIO, off game voice ------------------------------------------------------
// The active net and its state, as the suite voice, ACRE or TFAR report them
// (EFUNC(common,netState): [net, name, kind, active, muted, ear, reachable,
// talkers]; docs/PORT.md P6). With none of them the tile has no source and is
// drawn stale so it reads as one. An active net that reaches nobody is "warn":
// degraded, not gone.
if (([] call EFUNC(common,netSystem)) isEqualTo "") then {
    _out pushBack ["radio", "RADIO", "NO SRC", "----", "NO VOICE", "stale"];
} else {
    private _nets = [] call EFUNC(common,netState);
    private _i = _nets findIf {_x param [3, false]};
    if (_i < 0) then {
        // Plural only when the count is not one (review 2026-11-01, item 2.7).
        _out pushBack ["radio", "RADIO", "NO NET", "----", format ["%1 NET%2", count _nets, ["S", ""] select (count _nets isEqualTo 1)], "warn"];
    } else {
        (_nets select _i) params [["_netId", ""], ["_name", ""], ["_kind", ""], "", ["_muted", false], "", ["_reach", false], ["_talkers", []]];
        private _detail = switch (true) do {
            case (!_reach): {"NO LINK"};
            case (_muted): {"MUTED"};
            case (_talkers isNotEqualTo []): {format ["%1 TALKING", count _talkers]};
            default {"QUIET"};
        };
        // Reachable is "ok" - the green outline (user, 2026-10-30, the mockup).
        _out pushBack ["radio", "RADIO", toUpper _kind, [_name, _netId] select (_name isEqualTo ""), _detail, ["warn", "ok"] select _reach];
    };
};

// --- tiles other addons add ---------------------------------------------------
// Each provider answers its own tiles, or none - tacbft_devices' VEHICLE tile
// answers only while the vehicle tablet is up, tacbft_app_arty's ARTY tile
// only on an artillery team.
{
    _out append ([] call _y);
} forEach (missionNamespace getVariable [QGVAR(tileProviders), createHashMap]);

// --- LOG, off the notices kept (user, 2026-11-09: "add back in the logs app")
// How many notices, how many in the last LOG_RECENT_S s, and the newest one.
// Pressing it opens the reader's LOG view (FUNC(panelTiles)).
private _history = missionNamespace getVariable [QEGVAR(notify,history), []];
if !(_history isEqualType []) then {_history = []};
private _recent = {(_x param [3, -1e10]) > (time - LOG_RECENT_S)} count _history;
private _newest = _history param [count _history - 1, []];
_out pushBack [
    LOG_APP,
    "LOG",
    ["NO NEW", format ["%1 NEW", _recent]] select (_recent > 0),
    str (count _history),
    [LOG_NONE, toUpper format [LOG_DETAIL_FORMAT, _newest param [0, ""], _newest param [1, ""]]] select (_newest isNotEqualTo []),
    ["rest", "ok"] select (_recent > 0)
];

// --- MSG, off the player's own message index -------------------------------
// Unread across every box he can read, FLASH or IMMEDIATE unread making it an
// alert, and the newest thread's subject as the detail (user, 2026-10-24:
// "need a msg live tile"). Pressing it opens the reader (FUNC(panelTiles)).
// THE VALUE IS UNREAD BY PRECEDENCE, F·I·P·R, when the BFT is loaded
// (TAC-BFT docs/DESIGN_BFT_UI.md section 5, FBCB2's FIPR button): FLASH,
// IMMEDIATE, PRIORITY, ROUTINE. Without the BFT it stays the one total.
if (isNil QEGVAR(messaging,index)) then {
    _out pushBack ["msg", "MSG", "NO SRC", "-", "MESSAGING NOT LOADED", "stale"];
} else {
    private _unread = 0;
    private _urgent = false;
    private _raised = false;
    // F, I, P, R
    private _fipr = [0, 0, 0, 0];
    private _latest = createHashMap;
    private _seen = [];
    {
        if !(_x isEqualType createHashMap) then {continue};
        private _tid = _x getOrDefault ["threadId", ""];
        if (_tid in _seen) then {continue};
        _seen pushBack _tid;
        private _n = _x getOrDefault ["unread", 0];
        _unread = _unread + _n;
        private _pri = toUpper (_x getOrDefault ["priority", ""]);
        if (_n > 0 && {_pri in MSG_URGENT_PRIORITIES}) then {_urgent = true};
        if (_n > 0 && {_pri in MSG_RAISED_PRIORITIES}) then {_raised = true};
        private _slot = switch (true) do {
            case (_pri in MSG_FLASH_PRIORITIES): {FIPR_FLASH};
            case (_pri in MSG_IMMEDIATE_PRIORITIES): {FIPR_IMMEDIATE};
            case (_pri in MSG_RAISED_PRIORITIES): {FIPR_PRIORITY};
            default {FIPR_ROUTINE};
        };
        _fipr set [_slot, (_fipr select _slot) + _n];
        if ((_x getOrDefault ["lastActivity", 0]) > (_latest getOrDefault ["lastActivity", -1])) then {_latest = _x};
    } forEach EGVAR(messaging,index);
    private _subject = toUpper (_latest getOrDefault ["subject", ""]);
    // Plain words (user, 2026-12-24: "message quiet, which I don't know what
    // that means. No traffic").
    if (_subject isEqualTo "") then {_subject = "NO MESSAGES"};
    // The qualifier is the highest unread precedence (notes, 2026-10-30).
    _out pushBack [
        "msg",
        "MSG",
        switch (true) do {
            case _urgent: {"FLASH"};
            case _raised: {"PRI"};
            case (_unread > 0): {"UNREAD"};
            default {"NO NEW"};
        },
        [str _unread, _fipr joinString FIPR_SEPARATOR] select (!isNil QEFUNC(bft,getCounts)),
        _subject,
        switch (true) do {
            case _urgent: {"alert"};
            case (_unread > 0): {"warn"};
            default {"rest"};
        }
    ];
};

// NO ROLE GATE (user, 2026-12-20: "there are no roles in bft"): every tile
// built above is shown; a provider's own gate (the vehicle tablet, the
// artillery team) decides whether it answers one.

// --- band order --------------------------------------------------------------
// LEFT TO RIGHT, DECLARED HERE RATHER THAN LEFT TO THE PUSH ORDER ABOVE. The
// tiles are built in branches - a stub when the scanner is absent, the real
// reading when it is there, nothing at all when a suite is not loaded - so the
// order they happen to be pushed in is not a decision anybody made. This is.
//
// THE ONE THAT ACTS RATHER THAN REPORTS SITS ON THE RIGHT: HACK does something
// to something, while the others only tell you what is true. Reading tiles
// stay left where the eye starts.
//
// A tile not named here sorts to the end rather than to the front, so adding one
// and forgetting this list puts it in the wrong place instead of at the head of
// the band where it would push everything else along.
// NO SUPPORT TILE (user, 2026-11-01: "thought we were removing this"):
// support is called from TAC//MSG, by a message to the asset - there is no
// support app (docs/DESIGN_SUPPORT_MESSAGING.md step 9).

// --- PAC, the unit ------------------------------------------------------------
// Structure hash, current OPORD, players on, op window - the handoff's own list
// for the tile. Read off the summary the server publishes rather than the
// roster, so the band never walks a player list. Guarded on the addon: a mod
// built without tacbft_pac has no tile, the same rule as the map tools strip.
if (!isNil "tacbft_pac_summary") then {
    private _pac = tacbft_pac_summary;
    private _opord = _pac getOrDefault ["opord", ""];
    // window is the id of the op window that is on ("" for none) since the
    // attendance work; it was a bool before. Read it as "is one on".
    private _window = _pac getOrDefault ["window", ""];
    private _open = _window isEqualType "" && _window isNotEqualTo "";
    private _hash = _pac getOrDefault ["hash", 0];
    // THE HASH ONLY WHEN THERE IS ONE (review 2026-11-01, item 2.7): an empty
    // hash left the detail reading "NO OPORD -".
    private _pacDetail = [["NO OPORD", toUpper _opord] select (_opord isNotEqualTo "")];
    if !(_hash in [0, ""]) then {_pacDetail pushBack format ["%1", _hash]};

    // An open op window is the unit at work, not a fault: green, never amber
    // (user, 2026-10-30: "why or how would pac be yellow?").
    _out pushBack [
        "pac",
        "PAC",
        ["NO OP", "OP OPEN"] select _open,
        str (_pac getOrDefault ["players", 0]),
        _pacDetail joinString " - ",
        ["rest", "ok"] select _open
    ];
};

// THE TABLET'S ROW CARRIES NO PAC TILE (TILES_NATIVE_ONLY; user, 2026-11-01:
// "make pac a button between menu and esc closes"): the device bar's PAC
// button opens the app. The map's band keeps it - that host has no bar.
if (HOST_DEVICE) then {
    _out = _out select {!((_x # 0) in TILES_NATIVE_ONLY)};
};

// THE PLAYER'S OWN LAYOUT FIRST (user, 2026-10-24: "turn on and off live
// tiles in settings and assign a slot"; 2026-10-25: "it needs to be slot or
// position"): a tile he placed stands at its position, a tile he switched off
// is dropped, and the AUTO tiles fill the rest in the default order - the
// declared list first, then whatever the providers added, in their order.
// One algorithm, FUNC(tileOrder), shared with SETTINGS > LIVE TILES.
private _byId = createHashMap;
{
    _byId set [_x # 0, _x];
} forEach _out;
private _ids = TILE_CHOICES apply {_x # 0};
{
    _ids pushBackUnique (_x # 0);
} forEach _out;
([_ids] call FUNC(tileOrder)) select {_x in _byId} apply {_byId get _x}
