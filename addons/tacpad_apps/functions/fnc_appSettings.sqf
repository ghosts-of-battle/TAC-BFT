#include "script_component.hpp"
/*
 * Author: YonV
 * The settings workspace (docs/new/DESIGN_OS.md section 8, build step 5).
 *
 * WHAT WAS WRONG (O44): a setting was hard to find, a value was hard to
 * change, and the screen was ugly or crowded. So:
 *
 * - FINDING. Short pages in one order (SETTINGS_SECTIONS): SETUP, KEYS, LAYERS,
 *   BFT, MARKS, RADIO, PHONE, SCREEN, THEME, ALERTS, for admins the ADMIN
 *   heading over ADMINS - and, only
 *   when the suite is on the game's own map, MAP PANELS and LIVE TILES
 *   (SETTINGS_NATIVE). One
 *   short line at the head of each says what it holds (user, 2026-12-13:
 *   "seem to have settings that no longer apply ... a wall of text").
 * - CHANGING. Every row is the same shape: its name on the left, its value
 *   and control on the right. A switch flips on a press anywhere on the row; a
 *   list steps < >; a number steps - +; a long list is a drop-down. A change
 *   keeps the pane where it was scrolled to.
 * - ROOM. The rows scroll (the Up / Down keys scroll them, FUNC(scrollScreen)
 *   finds the pane), so a long section never runs off its own foot. The frame
 *   is laid out with the grid helper (tacbft_tacpad_fnc_grid).
 *
 * It writes the same CBA settings Addon Options writes - one set of values. A
 * setting the server or mission forces is drawn read-only, LOCKED
 * (FUNC(settingLocked)). Another addon adds its sections' rows through
 * GVAR(settingsSections) [id, title, rows code, (drawing code, called with the
 * body and the room, in place of rows), (condition code, who it is listed for)].
 *
 * Arguments:
 * 0: Map display <DISPLAY>
 * 1: App id <STRING>
 * 2: Arguments - the section to open on <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_app", "", [""]], ["_args", [], [[]]]];

if (isNull _display) exitWith {};

// -------------------------------------------------------------- sections --
private _offered = GVAR(settingsSections) select {[] call (_x param [4, {true}])};
private _registered = createHashMapFromArray (_offered apply {[_x # 0, _x # 2]});
private _sections = SETTINGS_SECTIONS select {
    (_x # 0) isEqualTo SETTINGS_DIVIDER || {(_x # 0) in _registered} || {(_x # 0) in SETTINGS_OWN && {HOST_NATIVE || {!((_x # 0) in SETTINGS_NATIVE)}}}
};
// A section another addon registered that the order does not name goes last.
{
    _x params ["_id", "_title"];
    if ((_sections findIf {(_x # 0) isEqualTo _id}) < 0) then {_sections pushBack [_id, _title, ""]};
} forEach _offered;
// THE RAIL'S HEADINGS (SETTINGS_DIVIDER): one with no page under it goes.
private _rail = [];
{
    private _next = _sections param [_forEachIndex + 1, [SETTINGS_DIVIDER]];
    if ((_x # 0) isNotEqualTo SETTINGS_DIVIDER || {(_next # 0) isNotEqualTo SETTINGS_DIVIDER}) then {_rail pushBack _x};
} forEach _sections;
_sections = _rail select {(_x # 0) isNotEqualTo SETTINGS_DIVIDER};

private _section = _args param [0, GVAR(settingsSection)];
// ALONE: one section and no rail (the ATAK's SETTINGS > COLOUR). A reopen with
// no arguments - a setting's redraw (FUNC(setSetting)) - keeps it.
private _alone = [GVAR(settingsAlone), _args param [1, false]] select (_args isNotEqualTo []);
GVAR(settingsAlone) = _alone;
private _at = _sections findIf {(_x # 0) isEqualTo _section};
if (_at < 0) then {_at = 0};
(_sections # _at) params ["_section", "_sectionTitle", "_sectionNote"];
private _keepScroll = GVAR(settingsSection) isEqualTo _section;
GVAR(settingsSection) = _section;

// ADMIN's list wants more room than the rest.
EGVAR(tacpad,paneKinds) set ["settings", ["", PANE_COMPOSE] select (_section in SETTINGS_STRETCHED)];
([_display, "SETTINGS", 0.66, 0.80] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "_accent", "_line"];
private _mute = [_ink # 0, _ink # 1, _ink # 2, 0.62];

(ctrlPosition _body) params ["", "", "_w", "_h"];
private _designH = SETTINGS_DESIGN_W * ((_h / pixelH) / ((_w / pixelW) max 1));
private _cells = [[0, 0, _w, _h], createHashMapFromArray [
    ["design", [SETTINGS_DESIGN_W, _designH]],
    ["cols", [[GRID_UNITS, [SETTINGS_RAIL_U, 0] select _alone], [GRID_UNITS, [SETTINGS_RULE_U, 0] select _alone], [GRID_FR, 1]]],
    ["rows", [[GRID_UNITS, SETTINGS_HEAD_U], [GRID_FR, 1]]],
    ["cells", [["rail", 0, 0, 1, 2], ["rule", 1, 0, 1, 2], ["head", 2, 0], ["pane", 2, 1]]]
]] call EFUNC(tacpad,grid);

private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

// --------------------------------------------------------------- the rail --
(_cells get "rail") params ["_railX", "_railY", "_railW"];
private _navH = _rowH * 1.4;
{
    _x params ["_key", "_label"];
    private _on = _key isEqualTo _section;
    private _y = _railY + _forEachIndex * _navH;
    // A heading: muted, under a thick rule, nothing to press.
    if (_key isEqualTo SETTINGS_DIVIDER) then {
        [_body, [_railX, _y, _railW, RULE_THICK * pixelH], _ink] call EFUNC(tacpad,drawFill);
        [_body, [_railX + _pad * 2, _y, _railW - _pad * 3, _navH], _label, _mute, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
        [_body, [_railX, _y + _navH - RULE_THIN * pixelH, _railW, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
        continue;
    };
    if (_on) then {
        [_body, [_railX, _y, _railW, _navH], _accent] call EFUNC(tacpad,drawFill);
    };
    [_body, [_railX + _pad * 2, _y, _railW - _pad * 3, _navH], _label, ([_ink, _ground] select _on), TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
    [_body, [_railX, _y + _navH - RULE_THIN * pixelH, _railW, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
    // Next frame, because reopening the app deletes the button whose handler is
    // still running.
    private _hit = [_body, [_railX, _y, _railW, _navH], {
        params ["_ctrl"];
        [
            {["settings", [_this]] call EFUNC(tacpad,openApp)},
            _ctrl getVariable [QGVAR(section), ""]
        ] call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(section), _key];
} forEach ([_rail, []] select _alone);

// A 2px rule between the rail and the pane - a region boundary, not a row one.
if (!_alone) then {
    (_cells get "rule") params ["_ruleX", "_ruleY", "", "_ruleH"];
    [_body, [_ruleX, _ruleY, RULE_THICK * pixelW, _ruleH], _ink] call EFUNC(tacpad,drawFill);
};

// --------------------------------------------------------------- the head --
(_cells get "head") params ["_headX", "_headY", "_headW", "_headH"];
[_body, [_headX + _pad * 2, _headY, _headW - _pad * 4, _headH * 0.6], _sectionTitle, _ink, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
[_body, [_headX + _pad * 2, _headY + _headH * 0.55, _headW - _pad * 4, _headH * 0.45], _sectionNote, _mute, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
[_body, [_headX, _headY + _headH - RULE_THIN * pixelH, _headW, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

// A section that draws itself.
private _drawn = (_offered select {(_x # 0) isEqualTo _section}) param [0, []] param [3, {}];
if (_drawn isNotEqualTo {}) exitWith {[_body, _cells get "pane"] call _drawn};

// --------------------------------------------------------------- the pane --
// A scrolling group: the rows are drawn into it and Up / Down scroll it.
(_cells get "pane") params ["_paneX", "_paneY", "_paneW", "_paneH"];
private _pane = _display ctrlCreate [QEGVAR(tacpad,body), -1, _body];
_pane ctrlSetPosition [_paneX, _paneY, _paneW, _paneH];
_pane ctrlCommit 0;
private _px = _pad * 2;
private _pw = _paneW - _px - ([] call EFUNC(tacpad,scrollW));

// A press keeps where the pane was scrolled to across the rebuild it causes.
private _fnc_hitKeep = {
    params ["_rect", "_code"];
    private _hit = [_pane, _rect, {
        params ["_ctrl"];
        GVAR(settingsScroll) = ((ctrlScrollValues (ctrlParentControlsGroup _ctrl)) param [0, 0]) max 0;
        _ctrl call (_ctrl getVariable [QGVAR(settingAction), {}]);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(settingAction), _code];
    _hit
};

// ------------------------------------------------------------- the colour --
if (_section isEqualTo "colour") exitWith {
    private _y = _padY;

    // Each card is its own three tokens shown as three bands over a name plate:
    // the swatch IS the scheme. Three up - day grounds above their night ones.
    // The mission's presets use the same cards.
    private _fnc_cards = {
        params ["_cards", "_y"];
        private _perRow = 3;
        private _cardW = (_pw - (_perRow - 1) * _pad) / _perRow;
        private _bandH = _rowH * SCHEME_BAND_K;
        private _plateH = (_rowH * SCHEME_PLATE_K) max ([TEXT_BODY] call EFUNC(tacpad,textH));
        private _cardH = _bandH + _plateH;
        {
            _x params ["_label", "_g", "_i", "_a", "_on", "_press", "_vars"];
            private _cx = _px + (_forEachIndex % _perRow) * (_cardW + _pad);
            private _cy = _y + floor (_forEachIndex / _perRow) * (_cardH + _pad);
            [_pane, [_cx, _cy, _cardW * 0.5, _bandH], _g] call EFUNC(tacpad,drawFill);
            [_pane, [_cx + _cardW * 0.5, _cy, _cardW * 0.25, _bandH], _i] call EFUNC(tacpad,drawFill);
            [_pane, [_cx + _cardW * 0.75, _cy, _cardW * 0.25, _bandH], _a] call EFUNC(tacpad,drawFill);
            [_pane, [_cx, _cy, _cardW, _cardH], ([_ink, _accent] select _on), RULE_THICK] call EFUNC(tacpad,drawFrame);
            [_pane, [_cx + _pad, _cy + _bandH, _cardW * 0.62, _plateH], _label, _ink, TEXT_BODY, true, "left", true] call EFUNC(tacpad,drawText);
            if (_on) then {
                [_pane, [_cx + _cardW * 0.62, _cy + _bandH, _cardW * 0.38 - _pad, _plateH], "ACTIVE", _accent, TEXT_LABEL, true, "right", true] call EFUNC(tacpad,drawText);
            };
            private _hit = [[_cx, _cy, _cardW, _cardH], _press] call _fnc_hitKeep;
            {
                _hit setVariable [_x # 0, _x # 1];
            } forEach _vars;
        } forEach _cards;
        _y + ceil ((count _cards) / _perRow) * (_cardH + _pad)
    };

    [_pane, [_px, _y, _pw, _rowH], "THEMES", _mute, TEXT_BODY, true, "left", true] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;
    _y = [
        [
            ["jmsb", "TAC-BMS DAY", [0.914, 0.894, 0.831, 1], [0.125, 0.149, 0.110, 1], [0.541, 0.459, 0.314, 1]],
            ["light", "FIELD GREY", [0.953, 0.949, 0.949, 1], [0.125, 0.118, 0.114, 1], [0.925, 0.188, 0.075, 1]],
            ["olive", "OLIVE", [0.910, 0.906, 0.886, 1], [0.086, 0.157, 0.114, 1], [0.710, 0.800, 0.290, 1]],
            ["sand", "SAND", [0.937, 0.925, 0.894, 1], [0.169, 0.129, 0.098, 1], [0.851, 0.580, 0.153, 1]],
            ["nightJmsb", "TAC-BMS NIGHT", [0.125, 0.149, 0.110, 1], [0.914, 0.894, 0.831, 1], [0.761, 0.659, 0.471, 1]],
            ["dark", "NIGHT / RED", [0.078, 0.082, 0.078, 1], [0.902, 0.898, 0.886, 1], [1, 0.337, 0.235, 1]],
            ["nightOlive", "NIGHT OLIVE", [0.063, 0.078, 0.067, 1], [0.851, 0.878, 0.831, 1], [0.612, 0.706, 0.235, 1]],
            ["nightSand", "NIGHT SAND", [0.086, 0.075, 0.063, 1], [0.898, 0.878, 0.839, 1], [0.780, 0.510, 0.129, 1]]
        ] apply {
            _x params ["_key", "_label", "_g", "_i", "_a"];
            [
                _label, _g, _i, _a, _key == EGVAR(tacpad,scheme),
                {
                    [QEGVAR(tacpad,scheme), _this getVariable [QGVAR(preset), "light"]] call FUNC(setSetting);
                },
                [[QGVAR(preset), _key]]
            ]
        },
        _y
    ] call _fnc_cards;

    // A UNIT PALETTE IS THE SERVER'S (the mission's two themes,
    // FUNC(missionSchemes)): pressing one writes its colours and switches to
    // custom.
    private _mission = call FUNC(missionSchemes);
    if (_mission isNotEqualTo []) then {
        _y = _y + _rowH * 0.5;
        [_pane, [_px, _y, _pw, _rowH], "THIS MISSION'S", _mute, TEXT_BODY, true, "left", true] call EFUNC(tacpad,drawText);
        _y = _y + _rowH;
        private _fnc_bare = {toUpper (_this splitString " #" joinString "")};
        private _now = [QEGVAR(tacpad,customGround), QEGVAR(tacpad,customInk), QEGVAR(tacpad,customAccent)] apply {
            (missionNamespace getVariable [_x, ""]) call _fnc_bare
        };
        private _isCustom = EGVAR(tacpad,scheme) == "custom";
        _y = [
            _mission apply {
                _x params ["_label", "_g", "_i", "_a", "_button", "_buttonText"];
                // Its button colours, when it has them; without, the player's stay.
                private _tokens = [
                    [QEGVAR(tacpad,customGround), _g],
                    [QEGVAR(tacpad,customInk), _i],
                    [QEGVAR(tacpad,customAccent), _a]
                ];
                if (_button isNotEqualTo "") then {_tokens pushBack [QEGVAR(tacpad,buttonColour), _button]};
                if (_buttonText isNotEqualTo "") then {_tokens pushBack [QEGVAR(tacpad,buttonText), _buttonText]};
                [
                    _label,
                    [_g] call EFUNC(tacpad,rgbOf),
                    [_i] call EFUNC(tacpad,rgbOf),
                    [_a] call EFUNC(tacpad,rgbOf),
                    _isCustom && {_now isEqualTo ([_g, _i, _a] apply {_x call _fnc_bare})},
                    {
                        {
                            [_x # 0, _x # 1, false] call FUNC(setSetting);
                        } forEach (_this getVariable [QGVAR(tokens), []]);
                        [QEGVAR(tacpad,scheme), "custom"] call FUNC(setSetting);
                    },
                    [[QGVAR(tokens), _tokens]]
                ]
            },
            _y
        ] call _fnc_cards;
    };

    // Half a row clear of the cards and of the heading under it (user, 2026-12-13:
    // "puish down to make room for customs").
    _y = _y + _rowH * 0.5;
    [_pane, [_px, _y, _pw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
    _y = _y + _rowH * 0.5;

    // PICKED, NOT TYPED: a row of swatches per token, not a hex field taking
    // keyboard focus off the map.
    [_pane, [_px, _y, _pw, _rowH], "YOUR OWN", _mute, TEXT_BODY, true, "left", true] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;
    private _fnc_swatches = {
        params ["_label", "_setting", "_swatches", "_custom"];
        private _current = toUpper ((missionNamespace getVariable [_setting, ""]) splitString " #" joinString "");
        [_pane, [_px, _y, _pw * 0.18, _rowH * 1.1], _label, _mute, TEXT_BODY, true, "left", true] call EFUNC(tacpad,drawText);
        private _stripX = _px + _pw * 0.18;
        private _stripW = _pw - _pw * 0.18;
        private _perRow = 8;
        private _swW = _stripW / _perRow;
        private _swH = _rowH * 0.95;
        private _swRows = ceil ((count _swatches) / _perRow);
        {
            private _hex = _x;
            private _on = _current isEqualTo _hex;
            private _sx = _stripX + (_forEachIndex % _perRow) * _swW;
            private _sy = _y + floor (_forEachIndex / _perRow) * (_swH + _padY * 0.5);
            [_pane, [_sx, _sy, _swW - _pad, _swH], [_hex, _ground] call EFUNC(tacpad,rgbOf)] call EFUNC(tacpad,drawFill);
            // Empty is the scheme's own.
            if (_hex isEqualTo "") then {
                [_pane, [_sx, _sy, _swW - _pad, _swH], "SCHEME", _ink, TEXT_LABEL, true, "center", true, "", true] call EFUNC(tacpad,drawText);
            };
            [_pane, [_sx, _sy, _swW - _pad, _swH], ([_line, _accent] select _on), ([RULE_THIN, RULE_THICK] select _on)] call EFUNC(tacpad,drawFrame);
            private _hit = [[_sx, _sy, _swW - _pad, _swH], {
                // The token quietly, then the scheme switch applies both: one rebuild.
                private _toCustom = _this getVariable [QGVAR(tokenCustom), true];
                [_this getVariable [QGVAR(tokenSetting), ""], _this getVariable [QGVAR(tokenHex), ""], !_toCustom] call FUNC(setSetting);
                if (_toCustom) then {[QEGVAR(tacpad,scheme), "custom"] call FUNC(setSetting)};
            }] call _fnc_hitKeep;
            _hit setVariable [QGVAR(tokenSetting), _setting];
            _hit setVariable [QGVAR(tokenHex), ["", format ["#%1", _hex]] select (_hex isNotEqualTo "")];
            _hit setVariable [QGVAR(tokenCustom), _custom];
        } forEach _swatches;
        _y = _y + _swRows * (_swH + _padY * 0.5) + _padY * 0.5;
    };
    {
        (_x + [true]) call _fnc_swatches;
    } forEach [
        ["BACKGROUND", QEGVAR(tacpad,customGround), [
            "F3F2F2", "FAF9F6", "E8E7E2", "EFECE4", "E3E6E8", "EDE7F0",
            "141514", "0A0A0A", "1C1F21", "10180F", "241D16", "0E1620"
        ]],
        ["TEXT", QEGVAR(tacpad,customInk), [
            "201E1D", "0A0A0A", "16281D", "2B2119", "12243A", "3A1220",
            "E6E5E2", "FFFFFF", "CFCDC8", "D8E0D2", "E8DCC8", "9FC6E8",
            "7DE08A", "F2C14E", "FF9E80", "B8A6FF"
        ]],
        ["HIGHLIGHT", QEGVAR(tacpad,customAccent), [
            "EC3013", "FF563C", "C1121F", "D99427", "F2A93B", "B5CC4A",
            "9CB023", "4CAF50", "2FB8C6", "3D8BD8", "5C7CFA", "9B7BD4",
            "D6539B", "FF7AB6", "8C8C8C", "FFFFFF"
        ]]
    ];
    _y = _y + _padY;

    // BUTTONS (user, 2026-12-12), over whichever scheme.
    [_pane, [_px, _y, _pw, _rowH], "BUTTONS", _mute, TEXT_BODY, true, "left", true] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;
    {
        (_x + [false]) call _fnc_swatches;
    } forEach [
        ["BUTTON", QEGVAR(tacpad,buttonColour), [
            "", "201E1D", "3A3F36", "16281D", "12243A", "4C3B1E", "5A1F1F", "8C8C8C",
            "E8E7E2", "D99427", "B5CC4A", "4CAF50", "2FB8C6", "3D8BD8", "9B7BD4", "D6539B"
        ]],
        ["BUTTON TEXT", QEGVAR(tacpad,buttonText), [
            "", "FFFFFF", "E6E5E2", "F2C14E", "7DE08A", "9FC6E8", "201E1D", "0A0A0A"
        ]]
    ];

    _y = _y + _padY;

    // Back to the shipped scheme.
    private _btnH = _rowH * 1.3;
    private _btnW = _pw * 0.3;
    [_pane, [_px, _y, _btnW, _btnH], _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
    [_pane, [_px + _pad, _y, _btnW - 2 * _pad, _btnH], "RESET TO FIELD GREY", _ink, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
    [[_px, _y, _btnW, _btnH], {[QEGVAR(tacpad,scheme), "light"] call FUNC(setSetting)}] call _fnc_hitKeep;

    if (_keepScroll) then {_pane ctrlSetScrollValues [GVAR(settingsScroll), -1]};
};

// --------------------------------------------------------------- the rows --
// Each row is [label, value, press, (press down), (locked), (glyphs), (combo)]:
// a press alone is a switch or an action; with a press down it is a pair of
// steppers (glyphs, default - +); with a combo [items, selected, tag] a
// drop-down. A press of {} is a line to read.
private _fnc_onOff = {["OFF", "ON"] select _this};
private _fnc_step = {
    params ["_label", "_setting", "_min", "_max", "_step", "_percent"];
    private _now = missionNamespace getVariable [_setting, _min];
    private _code = {
        params ["_delta"];
        compile format ["[%1, %2 max (%3 min (round ((%4 + %5) * 100) / 100))] call %6", str _setting, _min, _max, _setting, _delta, QFUNC(setSetting)]
    };
    [
        _label,
        [str _now, format ["%1%2", round (_now * PERCENT), "%"]] select _percent,
        [_step] call _code,
        [-_step] call _code,
        [_setting] call FUNC(settingLocked)
    ]
};

private _rows = switch (_section) do {
    // SCREEN: the sizes, the HUD's switches, and where the suite shows. A row
    // whose addon is not loaded is not offered. Changing where it shows rebuilds
    // the suite on the other host, so this screen closes.
    case "screen": {
        private _list = [
            ["TEXT SIZE", QEGVAR(tacpad,textScale), TEXT_SCALE_MIN_APP, TEXT_SCALE_MAX_APP, TEXT_SCALE_STEP_APP, true] call _fnc_step,
            ["SIZE OF EVERYTHING", QEGVAR(tacpad,uiScale), UI_SCALE_MIN, UI_SCALE_MAX, UI_SCALE_STEP, true] call _fnc_step,
            ["OPACITY", QEGVAR(tacpad,opacity), PANEL_OPACITY_MIN, PANEL_OPACITY_MAX, PANEL_OPACITY_STEP, true] call _fnc_step,
            ["SIZES BACK TO 100%", "RESET", {
                [QEGVAR(tacpad,uiScale), 1, false] call FUNC(setSetting);
                [QEGVAR(tacpad,textScale), 1] call FUNC(setSetting);
            }]
        ];
        if (!isNil QEGVAR(hud,enabled)) then {
            _list pushBack ["HUD READOUTS", EGVAR(hud,enabled) call _fnc_onOff, {[QEGVAR(hud,enabled), !EGVAR(hud,enabled)] call FUNC(setSetting)}, {}, [QEGVAR(hud,enabled)] call FUNC(settingLocked)];
            _list pushBack ["HUD IN TABLET MODE", EGVAR(hud,showInTablet) call _fnc_onOff, {[QEGVAR(hud,showInTablet), !EGVAR(hud,showInTablet)] call FUNC(setSetting)}, {}, [QEGVAR(hud,showInTablet)] call FUNC(settingLocked)];
        };
        _list pushBack [
            "SHOW APPS ON",
            DISPLAY_MODE_NAMES param [(DISPLAY_MODE_IDS find EGVAR(tacpad,displayMode)) max 0, ""],
            {[QEGVAR(tacpad,displayMode), DISPLAY_MODE_IDS, 1] call FUNC(settingCycle)},
            {},
            [QEGVAR(tacpad,displayMode)] call FUNC(settingLocked)
        ];
        _list
    };
    // MAP PANELS: what shows over the game's map, the reader and the map tools
    // with it (a map tools row only with tacbft_maptools: a switch that does
    // nothing is worse than none).
    case "map": {
        private _list = [
            ["SQUAD LIST", GVAR(show_squad) call _fnc_onOff, {[QGVAR(show_squad), !GVAR(show_squad)] call FUNC(setSetting)}],
            ["TROOPS IN CONTACT BUTTON", GVAR(show_tic) call _fnc_onOff, {[QGVAR(show_tic), !GVAR(show_tic)] call FUNC(setSetting)}],
            ["MESSAGE READER", GVAR(show_reader) call _fnc_onOff, {[QGVAR(show_reader), !GVAR(show_reader)] call FUNC(setSetting)}],
            ["KEEP CLEAR OF RESERVED AREAS", EGVAR(tacpad,respectZones) call _fnc_onOff, {[QEGVAR(tacpad,respectZones), !EGVAR(tacpad,respectZones)] call FUNC(setSetting)}]
        ];
        if ((missionNamespace getVariable [QEGVAR(maptools,on), false]) && {!isNil QEFUNC(maptools,start)}) then {
            _list pushBack ["MAP TOOLS", GVAR(show_tools) call _fnc_onOff, {[QGVAR(show_tools), !GVAR(show_tools)] call FUNC(setSetting)}];
        };
        _list
    };
    case "tiles": {
        private _list = [
            ["SHOW LIVE TILES", GVAR(show_tiles) call _fnc_onOff, {[QGVAR(show_tiles), !GVAR(show_tiles)] call FUNC(setSetting)}],
            // Top or side: a press turns it to the other (user, 2026-12-24).
            ["LIVE TILES AT", ["TOP", "SIDE"] select (GVAR(tilePlace) isEqualTo "side"), {[QGVAR(tilePlace), ["side", "top"] select (GVAR(tilePlace) isEqualTo "side")] call FUNC(setSetting)}]
        ];
        // ONE ROW PER POSITION, each showing the tile standing there now (user,
        // 2026-10-25 / 2026-10-30); picking another moves it here and the one it
        // displaces goes back to the default order (FUNC(tileLayoutSet));
        // positions past TILE_SLOTS are the band's next pages.
        private _layout = [] call FUNC(tileLayout);
        private _choices = [] call FUNC(tileChoices);
        private _order = [_choices apply {_x # 0}] call FUNC(tileOrder);
        private _items = (_choices apply {_x # 1}) + ["-"];
        for "_pos" from 1 to count _choices do {
            private _here = _choices findIf {(_x # 0) isEqualTo (_order param [_pos - 1, ""])};
            if (_here < 0) then {_here = count _choices};
            _list pushBack [
                format ["POSITION %1%2", _pos, ["", format [" (PAGE %1)", ceil (_pos / TILE_SLOTS)]] select (_pos > TILE_SLOTS)], "",
                {
                    params ["_tag", "_index"];
                    private _choices = [] call FUNC(tileChoices);
                    if (_index < 0 || {_index >= count _choices}) exitWith {};
                    [(_choices # _index) # 0, 0, parseNumber _tag] call FUNC(tileLayoutSet);
                },
                {}, false, ["-", "+"], [_items, _here, str _pos]
            ];
        };
        _list pushBack ["RESET TO DEFAULT ORDER", "RESET", {
            private _layout = [] call FUNC(tileLayout);
            private _off = (keys _layout) select {(_layout get _x) isEqualTo TILE_SLOT_OFF};
            _off sort true;
            [QGVAR(tileLayout), (_off apply {format ["%1:off", _x]}) joinString ","] call FUNC(setSetting);
        }];
        // ...and each tile ON or OFF (user, 2026-10-24).
        {
            _x params ["_tileId", "_tileName"];
            private _off = (_layout getOrDefault [_tileId, TILE_SLOT_AUTO]) isEqualTo TILE_SLOT_OFF;
            private _toggle = compile format ["['%1', 0, %2] call %3", _tileId, [TILE_SLOT_OFF, TILE_SLOT_AUTO] select _off, QFUNC(tileLayoutSet)];
            _list pushBack [format ["TILE - %1", _tileName], (!_off) call _fnc_onOff, _toggle];
        } forEach _choices;
        _list
    };
    case "alerts": {
        private _list = [];
        if (!isNil QEGVAR(notify,corner)) then {
            _list pushBack [
                "POP-UPS SHOW AT",
                NOTIFY_CORNER_NAMES param [(NOTIFY_CORNER_IDS find EGVAR(notify,corner)) max 0, ""],
                {[QEGVAR(notify,corner), NOTIFY_CORNER_IDS, 1] call FUNC(settingCycle)},
                {[QEGVAR(notify,corner), NOTIFY_CORNER_IDS, -1] call FUNC(settingCycle)},
                [QEGVAR(notify,corner)] call FUNC(settingLocked),
                ["<", ">"]
            ];
        };
        if (!isNil QEGVAR(notify,duration)) then {
            _list pushBack [
                "POP-UPS STAY FOR",
                format ["%1 S", EGVAR(notify,duration)],
                {[QEGVAR(notify,duration), (EGVAR(notify,duration) + 1) min NOTIFY_DURATION_MAX] call FUNC(setSetting)},
                {[QEGVAR(notify,duration), (EGVAR(notify,duration) - 1) max NOTIFY_DURATION_MIN] call FUNC(setSetting)}
            ];
        };
        _list pushBack ["PAST POP-UPS", "OPEN", {[] call FUNC(openLog)}];
        // On demand, not only at join.
        _list pushBack ["SEND ME TEST MESSAGES", "SEND", {
            if (isNil QEFUNC(messaging,seedTest)) exitWith {};
            [] call EFUNC(messaging,seedTest);
        }];
        // One row per shared net: subscribed or not, on the player's profile
        // (user, 2026-12-24). Every net still badges; FLASH and being called by
        // name break through.
        if (!isNil QEFUNC(messaging,subscribe)) then {
            _list pushBack ["NETS YOU SUBSCRIBE TO", "", {}];
            _list pushBack ["YOUR SQUAD, AND MESSAGES TO YOU", "ALWAYS", {}];
            {
                private _net = _x;
                _list pushBack [
                    toUpper _net,
                    ["OFF", "ON"] select ((toUpper _net) in (missionNamespace getVariable [QEGVAR(messaging,netSubs), []])),
                    compile format ["['%1'] call %2", _net, QFUNC(toggleNet)]
                ];
            } forEach ((EGVAR(messaging,namedBoxes) splitString ",") apply {trim _x} select {_x != ""});
        };
        _list
    };
    default {[]};
};

// A section another addon registered answers its own rows.
if (_section in _registered) then {
    _rows = call (_registered get _section);
};

private _rowH = _rowH * SETTINGS_ROW_K;
{
    _x params ["_label", "_value", "_action", ["_down", {}], ["_locked", false], ["_glyphs", ["-", "+"]], ["_combo", [], [[]]]];
    private _y = _padY + _forEachIndex * _rowH;
    private _stepper = _down isNotEqualTo {};

    // A row with nothing to show or press is a heading.
    private _heading = _value isEqualTo "" && _action isEqualTo {} && _combo isEqualTo [];
    [_pane, [_px, _y, _pw * ([0.6, 1] select _heading), _rowH], _label, [_ink, _accent] select _heading, SETTINGS_TEXT, _heading] call EFUNC(tacpad,drawText);
    [_pane, [_px, _y + _rowH - RULE_THIN * pixelH, _pw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

    // FORCED BY THE SERVER OR MISSION: the value it is held at, muted, and
    // nothing to press.
    if (_locked) then {
        [_pane, [_px + _pw * 0.6, _y, _pw * 0.4, _rowH], format ["%1  %2", _value, SETTINGS_LOCKED], _mute, TEXT_TITLE, true, "right"] call EFUNC(tacpad,drawText);
        continue;
    };

    // A DROPDOWN (user, 2026-10-24): picking calls the row's press with
    // [tag, index] a frame later, because the write rebuilds the screen.
    if (_combo isNotEqualTo []) then {
        _combo params [["_items", [], [[]]], ["_sel", 0, [0]], ["_tag", "", [""]]];
        private _boxW = _pw * SETTINGS_COMBO_W;
        private _box = _display ctrlCreate ["RscCombo", -1, _pane];
        _box ctrlSetPosition [_px + _pw - _boxW, _y + _padY * 0.5, _boxW, _rowH - _padY];
        _box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
        _box ctrlCommit 0;
        {_box lbAdd _x} forEach _items;
        _box lbSetCurSel _sel;
        _box setVariable [QGVAR(settingAction), _action];
        _box setVariable [QGVAR(comboTag), _tag];
        _box ctrlAddEventHandler ["LBSelChanged", {
            params ["_ctrl", "_index"];
            GVAR(settingsScroll) = ((ctrlScrollValues (ctrlParentControlsGroup _ctrl)) param [0, 0]) max 0;
            [
                {(_this # 0) call (_this # 1)},
                [[_ctrl getVariable [QGVAR(comboTag), ""], _index], _ctrl getVariable [QGVAR(settingAction), {}]]
            ] call CBA_fnc_execNextFrame;
        }];
        continue;
    };

    if (!_stepper) then {
        [_pane, [_px + _pw * 0.6, _y, _pw * 0.4, _rowH], _value, ([_mute, _accent] select (_action isNotEqualTo {})), SETTINGS_TEXT, true, "right"] call EFUNC(tacpad,drawText);
        if (_action isNotEqualTo {}) then {
            [[_px, _y, _pw, _rowH], _action] call _fnc_hitKeep;
        };
        continue;
    };

    // MINUS, VALUE, PLUS: the value between the two reads as the thing changed.
    private _stepW = _rowH * 1.1;
    private _minusX = _px + _pw - 2 * _stepW - _pad;
    private _plusX = _px + _pw - _stepW;
    private _valueW = _pw * SETTINGS_STEP_VALUE_W;
    [_pane, [_minusX - _valueW - _pad, _y, _valueW, _rowH], _value, _accent, SETTINGS_TEXT, true, "right"] call EFUNC(tacpad,drawText);
    {
        _x params ["_sx", "_glyph", "_code"];
        [_pane, [_sx, _y + _padY * 0.5, _stepW, _rowH - _padY], _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
        [_pane, [_sx, _y, _stepW, _rowH], _glyph, _ink, SETTINGS_TEXT, true, "center"] call EFUNC(tacpad,drawText);
        [[_sx, _y + _padY * 0.5, _stepW, _rowH - _padY], _code] call _fnc_hitKeep;
    } forEach [
        [_minusX, _glyphs # 0, _down],
        [_plusX, _glyphs # 1, _action]
    ];
} forEach _rows;

if (_keepScroll) then {_pane ctrlSetScrollValues [GVAR(settingsScroll), -1]};
