#include "script_component.hpp"
/*
 * Author: YonV
 * SQUAD STATUS, full size: the section's strength in one line, then the section
 * as a table the whole width of the pane. Your own ACE report is MY STATUS
 * (FUNC(status); user, 2026-12-13: "add a button for personal status and remove
 * it from this screen").
 *
 * The rail on the map answers "is anyone hurt". This answers "where is everyone,
 * what have they got left" - questions that need a table.
 *
 * A LEADER GETS THE PLATOON. A group's leader sees every squad
 * on his side - the declared squads first, in the order the mission declares
 * them, then any other group with a player in it. Each squad is one header row
 * until it is opened; his own opens itself. Everyone else gets the section view
 * this app has always been, untouched - a rifleman has no platoon to read.
 *
 * THE ACE COLUMN IS REPORTED, NOT MEASURED. Ammunition can be counted off a
 * man's kit; casualties and equipment cannot - "my optic is out" is not
 * something the engine knows. So the column shows what each man last SENT, and
 * MY STATUS is how you send yours.
 *
 * A MAN WHO HAS NOT REPORTED READS GREEN. It read as a dim nothing, which meant
 * a section that had not touched the screen showed no state at all and the first
 * job of every leader was to ask eight men to press three buttons to say that
 * nothing had happened. The report is for the exceptions.
 *
 * THERE IS NO REPORT TO SEND. A man's letters are published onto his unit the
 * moment he presses them, every roster in the suite draws off that variable,
 * and the platoon view is how a leader reads the lot at once - so the old
 * SEND TEAM ACE REPORT button, and the ace template behind it, were a second
 * copy of a state the screen already carries live. Both are gone.
 *
 * A MAN SELECTED OPENS HIS MEMBER PAGE down the right (FUNC(member),
 * DESIGN_TABLET_APPS.md SQUAD): state, wounds, blood, ammo, radio, link and
 * distance, SHOW ON MAP and CALL; the table keeps the columns COLS_PICKED names
 * meanwhile. Each row starts with his BFT mark and number
 * (FUNC(icon)) and carries his LINK on DATA (FUNC(link)).
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};

// A group's leader gets PLATOON STATUS (TAC-BFT has no roles).
private _platoon = leader group player isEqualTo player;

([_display, ["SQUAD STATUS", "PLATOON STATUS"] select _platoon, 0.84, 0.78] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "_accent", "_line"];

private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pos = ctrlPosition _body;
private _w = _pos # 2;
private _h = _pos # 3;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _mute = [_ink # 0, _ink # 1, _ink # 2, 0.62];
private _dim = [_ink # 0, _ink # 1, _ink # 2, 0.42];

// ------------------------------------------------------------ the roster ----
// One section for a section leader; every squad for a platoon leader. The
// declared squads come off the mission config - the same list the messaging
// nets are built from, so the screen and the radio agree about what a squad is
// called - and any other group with a player in it follows, so an ad-hoc
// detachment does not vanish off the platoon picture for not being declared.
private _sections = [];
if (_platoon) then {
    private _own = group player;
    private _live = allGroups select {
        side _x == side _own && {(units _x) findIf {isPlayer _x} > -1}
    };

    private _ordered = [];
    {
        private _name = _x;
        private _i = _live findIf {groupId _x == _name};
        if (_i > -1) then {_ordered pushBack (_live deleteAt _i)};
    } forEach ([] call EFUNC(messaging,squadNets));
    _ordered append _live;

    // Open state is the player's, per squad, and survives the app closing -
    // because toggling a header IS the app closing and reopening. A squad with
    // no saved state answers the default: your own open, the rest folded.
    _sections = _ordered apply {
        [_x, GVAR(platoonOpen) getOrDefault [groupId _x, _x isEqualTo _own]]
    };
} else {
    _sections = [[group player, true]];
};

// ------------------------------------------------------- measure the men ----
// Every man is measured HERE, before anything is drawn, so a folded squad still
// counts in the rail totals, still feeds the ammunition average and can still
// put its casualty on the CASEVAC button. Drawing is what a header toggles;
// counting is not. Each section grows its rows - [unit, out, status words, state] -
// and a one-line summary for its header.
private _alive = 0;
private _wia = 0;
private _uncon = 0;
private _kia = 0;
private _ammoSum = 0;
private _ammoCount = 0;
private _worst = objNull;
private _worstUrgent = false;
private _units = [];
// The selected man's [status, trouble, down] for the MEMBER page; [] when the
// selection is nobody on this screen.
private _selectedRow = [];

// EACH MAN'S SKILLS, ONCE PER REDRAW. Off the roster TAC//PAC publishes -
// uid -> "MED JFO" - so a leader sees who the medic is without asking. An AI
// has no uid and no row; a mission without pac shows nothing here.
private _skillsOf = createHashMap;
if (!isNil QEFUNC(pac,lookup)) then {
    {
        _x params ["_uid", "", "", "", "", "", "_skillIds"];
        // [abbrev, id] pairs - the id is what the colour is looked up by
        _skillsOf set [_uid, _skillIds apply {
            private _ab = ["skills", _x, "abbrev"] call OPTFUNC(pac,lookup);
            [[toUpper _x, _ab] select (_ab isNotEqualTo "" && {_ab isNotEqualTo "(" + _x + "?)"}), _x]
        }];
    } forEach (missionNamespace getVariable ["tacbft_pac_roster", []]);
};

{
    _x params ["_grp", "_open"];
    private _members = (units _grp) select {!isNull _x};
    private _rows = [];
    private _gWia = 0;
    private _gUncon = 0;
    private _gKia = 0;

    {
        private _unit = _x;

        private _out = if (isNil QEFUNC(common,isUnconscious)) then {
            lifeState _unit == "INCAPACITATED"
        } else {
            [_unit] call EFUNC(common,isUnconscious)
        };

        private _health = round ((1 - damage _unit) * 100);
        private _hurt = alive _unit && {!_out} && _health < SQUAD_HURT_BELOW;

        switch (true) do {
            case (!alive _unit): {_kia = _kia + 1; _gKia = _gKia + 1};
            case (_out): {_uncon = _uncon + 1; _gUncon = _gUncon + 1; _alive = _alive + 1};
            case (_hurt): {_wia = _wia + 1; _gWia = _gWia + 1; _alive = _alive + 1};
            default {_alive = _alive + 1};
        };

        // The worst man is who the CASEVAC button is for. Unconscious outranks
        // wounded whatever order the roster happens to be listed in, and a man
        // already dead does not need an aircraft.
        if (_out && {!_worstUrgent}) then {_worst = _unit; _worstUrgent = true};
        if (_hurt && {isNull _worst}) then {_worst = _unit};

        // Still counted, still shown in the STRENGTH block as the average - it
        // is a useful number about the force. It is not a column about a man.
        ([_unit] call FUNC(ammoState)) params ["_ammoPct"];
        if (_ammoPct >= 0) then {
            _ammoSum = _ammoSum + _ammoPct;
            _ammoCount = _ammoCount + 1;
        };

        // The words are worked out here, not in the draw, so the MEMBER page
        // says exactly what the man's row says - a folded or scrolled-off row
        // included.
        (switch (true) do {
            case (!alive _unit): {["KIA", "dead"]};
            case (_out): {["UNRESPONSIVE - no vitals", "out"]};
            case (_hurt): {[format ["WIA - %1%2 remaining", _health, "%"], "hurt"]};
            default {["Effective", "ok"]};
        }) params ["_status", "_state"];

        if (_unit isEqualTo EGVAR(tacpad_apps,squadSelected)) then {
            _selectedRow = [_status, _state in ["out", "hurt", "dead"], _state in ["out", "dead"]];
        };

        _rows pushBack [_unit, _out, _status, _state];
    } forEach _members;

    _units append _members;

    // The flags are what a folded header owes the leader: trouble he can see
    // without opening the squad. A squad with none flies no flags.
    private _flags = [];
    if (_gUncon > 0) then {_flags pushBack format ["%1 DOWN", _gUncon]};
    if (_gWia > 0) then {_flags pushBack format ["%1 WIA", _gWia]};
    if (_gKia > 0) then {_flags pushBack format ["%1 KIA", _gKia]};

    _x set [2, _rows];
    _x set [3, format ["%1 EFFECTIVE / %2", (count _members) - _gWia - _gUncon - _gKia, count _members]];
    _x set [4, _flags joinString "  "];
} forEach _sections;

// ---------------------------------------------------------- the strength ----
// The table has the pane to itself until a man is selected.
private _picked = _selectedRow isNotEqualTo [];
private _tw = [_w, _w * (1 - MEMBER_W)] select _picked;

// Who is furthest from the middle: "640 M" alone tells a leader there is a
// problem, naming the man tells him what to do about it.
private _centre = [0, 0, 0];
{_centre = _centre vectorAdd getPosATL _x} forEach _units;
if (_units isNotEqualTo []) then {_centre = _centre vectorMultiply (1 / count _units)};
private _far = objNull;
private _farDist = 0;
{
    private _d = _x distance _centre;
    if (_d > _farDist) then {_farDist = _d; _far = _x};
} forEach _units;

private _ammo = round (_ammoSum / (1 max _ammoCount));
private _strength = [
    [format ["%1 / %2 EFFECTIVE", _alive - _wia - _uncon, count _units], false],
    [format ["WIA %1", _wia], _wia > 0],
    [format ["DOWN %1", _uncon], _uncon > 0],
    [format ["KIA %1", _kia], _kia > 0],
    [format ["AMMO %1", [format ["%1%2", _ammo, "%"], "--"] select (_ammoCount isEqualTo 0)], _ammoCount > 0 && _ammo < SQUAD_AMMO_LOW]
];
if (!_picked && {!isNull _far}) then {
    _strength pushBack [format ["WIDEST %1 M %2", round _farDist, toUpper name _far], false];
};
private _cellX = _pad;
{
    _x params ["_text", "_hot"];
    private _ctrl = [_body, [_cellX, 0, (_tw - _pad - _cellX) max 0, _rowH], _text, [_ink, _accent] select _hot, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    _cellX = _cellX + ctrlTextWidth _ctrl + STRENGTH_GAP * _pad;
} forEach _strength;
[_body, [0, _rowH - RULE_THIN * pixelH, _tw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

// ------------------------------------------------------------- the table ----
// Column edges as fractions of the table, so the header and every row are laid
// out from one list and cannot disagree about where a column starts.
//
// RADIO is each man's own published channel - see tacbft_app_voip_fnc_radioState (TAC-VOIP) for why it
// has to arrive that way. PING is the design's and is not here: there is no
// scripting command for it, and a column of invented latencies is worse than a
// column that is missing. RANGE takes that space, and is the thing a leader
// actually reads off a roster on a map screen.
//
// NO AMMO COLUMN. It is a magazine count dressed as a readiness state, and the
// section already reports its ammunition properly - the A of the ACE column two
// places to its left, which is a man's own claim rather than a number counted
// off his vest. Two answers to one question, and the worse one took a column.
//
// The seven that are left get the width it was using: a table that has to be
// read at a glance off a map screen wants air between its columns more than it
// wants another of them.
// SKILLS IS THE WIDE ONE (user, 2026-09-05: "make wider so all these skills
// show") - nine three-letter codes on one line. ROLE is two letters and gives
// up the width; STATUS keeps enough for "WIA - 85% remaining".
//
// THE BFT MARK AND LINK (DESIGN_TABLET_APPS.md SQUAD: "BFT member icon and
// number ... link"). The mark is the map's member icon with his number in it
// (FUNC(icon)), so "3" on the roster is "3" on the map; LINK is his reach
// on DATA (FUNC(link)), a swatch and a figure. SKILLS is there only with a
// mod that has them (TAC-PAC).
private _cols = switch (true) do {
    case (_picked): {COLS_PICKED};
    case (count _skillsOf > 0): {COLS_SKILLS};
    default {COLS_ALL};
};

{
    _x params ["_label", "_at", "_align"];
    private _next = (_cols param [_forEachIndex + 1, ["", 1]]) # 1;
    [
        _body, [_pad + _at * _tw, _rowH, (_next - _at) * _tw - _pad, _rowH],
        _label, _mute, TEXT_BODY, true, _align, true
    ] call EFUNC(tacpad,drawText);
} forEach _cols;

[_body, [0, 2 * _rowH, _tw, RULE_THICK * pixelH], _ink] call EFUNC(tacpad,drawFill);

// A medic, with the MEDIC app there: a press on a name opens his medical page.
private _medic = MEDIC_APP in EGVAR(tacpad,appHandlers) && {[player] call OPTFUNC(app_medic,isMedic)};

// A column's [left, width, alignment], [] for one the table does not have now.
private _fnc_col = {
    params ["_name"];
    private _index = _cols findIf {(_x # 0) isEqualTo _name};
    if (_index < 0) exitWith {[]};
    (_cols # _index) params ["", "_at", "_align"];
    private _next = (_cols param [_index + 1, ["", 1]]) # 1;
    [_pad + _at * _tw, (_next - _at) * _tw - _pad, _align]
};
private _fnc_cell = {
    params ["_name", "_text", "_colour", "_y", "_size"];
    ([_name] call _fnc_col) params [["_left", 0], ["_width", 0], ["_align", "left"]];
    if (_width <= 0) exitWith {};
    [_body, [_left, _y, _width, _rowH], _text, _colour, _size, false, _align] call EFUNC(tacpad,drawText);
};

// The foot is measured before the rows so the rows know where they must stop.
// A platoon with everything opened is taller than the window; rows past the
// line are counted rather than drawn over the buttons, and the count replaces
// the hint in the foot.
private _footH = ([TEXT_TITLE] call EFUNC(tacpad,textH)) + 2 * _padY;
private _footY = _h - _footH - _padY;
private _limitY = _footY - _padY;

// Under the strength and the column names.
private _row = 2;
private _hidden = 0;
{
    _x params ["_grp", "_open", "_rows", "_gSummary", "_gFlags"];

    // The header row, platoon view only. A band rather than a fill so it reads
    // as furniture next to the state fills the rows use, the accent edge marks
    // your own section the way the accent edge marks a selected row, and the
    // whole row is the button - see drawHit for why the labels do not eat it.
    if (_platoon) then {
        private _y = _row * _rowH + RULE_THICK * pixelH;
        if (_y + _rowH > _limitY) then {
            _hidden = _hidden + 1 + ([0, count _rows] select _open);
            continue;
        };

        [_body, [0, _y, _tw, _rowH], [_ink # 0, _ink # 1, _ink # 2, 0.08]] call EFUNC(tacpad,drawFill);
        if (_grp isEqualTo group player) then {
            [_body, [0, _y, 4 * pixelW, _rowH], _accent] call EFUNC(tacpad,drawFill);
        };

        [
            _body, [_pad, _y, _tw * 0.4 - _pad, _rowH],
            format ["%1  %2", ["+", "-"] select _open, groupId _grp], _ink, TEXT_TITLE, true
        ] call EFUNC(tacpad,drawText);
        [
            _body, [_pad + _tw * 0.4, _y, _tw * 0.3 - _pad, _rowH],
            _gSummary, _mute, TEXT_BODY, true
        ] call EFUNC(tacpad,drawText);
        if (_gFlags isNotEqualTo "") then {
            [
                _body, [_tw * 0.7, _y, _tw * 0.3 - _pad, _rowH],
                _gFlags, _accent, TEXT_BODY, true, "right"
            ] call EFUNC(tacpad,drawText);
        };

        [_body, [0, _y + _rowH - RULE_THIN * pixelH, _tw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

        private _hit = [_body, [0, _y, _tw, _rowH], {
            params ["_ctrl"];
            private _gid = _ctrl getVariable [QGVAR(gid), ""];
            if (_gid isEqualTo "") exitWith {};

            GVAR(platoonOpen) set [_gid, !(_ctrl getVariable [QGVAR(open), false])];
            {["squad"] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(gid), groupId _grp];
        _hit setVariable [QGVAR(open), _open];

        _row = _row + 1;
    };

    if (!_open) then {continue};

    {
        _x params ["_unit", "_out", "_status", "_state"];
        private _y = _row * _rowH + RULE_THICK * pixelH;
        if (_y + _rowH > _limitY) then {
            _hidden = _hidden + 1;
            _row = _row + 1;
            continue;
        };

        // A row that needs answering is filled, a row that is merely wounded is
        // washed, and a man off the net is dropped back. The design spends its one
        // loud colour on exactly one of the three.
        private _rowInk = _ink;
        private _statusInk = _mute;

        switch (_state) do {
            case "out": {
                [_body, [0, _y, _tw, _rowH], _accent] call EFUNC(tacpad,drawFill);
                _rowInk = _ground;
                _statusInk = _ground;
            };
            case "hurt": {
                [_body, [0, _y, _tw, _rowH], [_accent # 0, _accent # 1, _accent # 2, 0.12]] call EFUNC(tacpad,drawFill);
                _statusInk = _accent;
            };
            case "dead": {
                _rowInk = _dim;
                _statusInk = _dim;
            };
        };

        // The selected row keeps a 4px accent edge - the same mark the reader puts
        // on a selected thread. It is an edge rather than a fill because a fill
        // would argue with the three state fills above it.
        if (_unit isEqualTo EGVAR(tacpad_apps,squadSelected)) then {
            [_body, [0, _y, 4 * pixelW, _rowH], _accent] call EFUNC(tacpad,drawFill);
        };

        private _self = _unit isEqualTo player;

        // The BFT mark, centred in its column - faded for a man down or dead,
        // as the map fades him.
        private _markH = _rowH * SQUAD_ICON_ROW_K;
        private _markW = _markH * pixelW / pixelH;
        [
            _body,
            [_pad + ((_cols # 1 # 1) * _tw - _pad - _markW) * 0.5, _y + (_rowH - _markH) * 0.5, _markH],
            _unit, _state in ["out", "dead"]
        ] call FUNC(icon);

        ["CALLSIGN", format ["%1 %2", [rank _unit] call EFUNC(tacpad,rankShort), name _unit], _rowInk, _y, TEXT_TITLE] call _fnc_cell;
        ["ROLE", [_unit] call EFUNC(tacpad,roleShort), ([_mute, _ground] select (_state == "out")), _y, TEXT_BODY] call _fnc_cell;
        // SKILLS, EACH IN ITS OWN COLOUR - medical green, leadership yellow,
        // the rest as the unit's skills config says (user, 2026-09-05). Drawn
        // one code at a time, stepping by the measured width, stopping at the
        // column's edge. On an accent-filled row the colours would not read,
        // so those stay ground.
        (["SKILLS"] call _fnc_col) params [["_skillX", 0], ["_skillW", 0]];
        private _skillEnd = _skillX + _skillW;
        private _skillInk = [_mute, _ground] select (_state == "out");
        {
            _x params ["_ab", "_sid"];
            if (_skillX >= _skillEnd) exitWith {};
            private _c = if (_state == "out" || {isNil QEFUNC(pac,skillColor)}) then {_skillInk} else {[_sid, _skillInk] call OPTFUNC(pac,skillColor)};
            private _t = [_body, [_skillX, _y, _skillEnd - _skillX, _rowH], _ab, _c, TEXT_LABEL, false] call EFUNC(tacpad,drawText);
            _skillX = _skillX + (ctrlTextWidth _t) + _pad * 0.5;
        } forEach (_skillsOf getOrDefault [getPlayerUID _unit, []]);
        ["STATUS", _status, _statusInk, _y, TEXT_TITLE] call _fnc_cell;

        // ACE, three letters each with the swatch that man last reported. Drawn
        // rather than written out, because three colours read in one glance and
        // "GREEN GREEN AMBER" does not.
        //
        // A MAN ONLY REPORTS HIS OWN, AND NOT THE TWO THE ENGINE ALREADY KNOWS.
        // Ammunition and equipment are his to claim; being dead or unconscious is
        // not a claim, it is a fact, and a KIA whose last report said NONE would sit
        // in the table showing green. So C is overwritten from the engine for those
        // two states and left alone for the rest.
        private _reported = _unit getVariable [QEGVAR(tacpad_apps,ace), []];
        private _casualty = switch (true) do {
            case (!alive _unit): {3};
            case (_out): {2};
            default {_reported param [1, -1]};
        };

        (["ACE"] call _fnc_col) params ["_aceX", "_aceW"];
        private _aceStep = _aceW / 3;
        private _swatchH = _rowH * 0.42;
        {
            private _idx = [_reported param [0, -1], _casualty, _reported param [2, -1]] # _forEachIndex;
            // GREEN UNTIL SOMEBODY SAYS OTHERWISE. An unreported letter used to draw
            // as a dim nothing, so a section that had not touched the screen looked
            // like a section with no state at all - and the first thing a leader did
            // was ask eight men to press three buttons to tell him nothing had
            // happened. The report is for the exceptions.
            private _colour = [
                HEALTH_OK,
                HEALTH_OK, HEALTH_WIA, HEALTH_RED, HEALTH_KIA
            ] select (_idx + 1);

            private _cx = _aceX + _forEachIndex * _aceStep;
            [_body, [_cx, _y + (_rowH - _swatchH) * 0.5, _swatchH * pixelW / pixelH, _swatchH], _colour] call EFUNC(tacpad,drawFill);
            private _letterX = _swatchH * pixelW / pixelH + _pad * 0.4;
            [_body, [_cx + _letterX, _y, _aceStep - _letterX, _rowH], _x, _rowInk, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
        } forEach ["A", "C", "E"];

        ["GRID", [mapGridPosition _unit, "-"] select (!alive _unit), _rowInk, _y, TEXT_TITLE] call _fnc_cell;

        private _radio = _unit getVariable [QEGVAR(tacpad_apps,radio), ""];
        [
            "RADIO",
            [_radio, "NO SET"] select (_radio == ""),
            ([_mute, _ground] select (_state == "out")),
            _y, TEXT_BODY
        ] call _fnc_cell;

        // LINK - his reach on DATA as a swatch in the RADIO app's quality bands
        // and the figure beside it; NONE is no route, "-" is not known (an AI,
        // yourself, no RF) and gets no swatch.
        private _quality = [_unit] call FUNC(link);
        (["LINK"] call _fnc_col) params [["_lx", 0], ["_linkW", 0]];
        if (_quality >= 0 && _linkW > 0) then {
            private _swatchH = _rowH * 0.42;
            private _swatch = switch (true) do {
                case (_quality >= QUALITY_GOOD): {["swatchGreen"] call EFUNC(tacpad,theme)};
                case (_quality >= QUALITY_FAIR): {["swatchYellow"] call EFUNC(tacpad,theme)};
                default {_accent};
            };
            [_body, [_lx, _y + (_rowH - _swatchH) * 0.5, _swatchH * pixelW / pixelH, _swatchH], _swatch] call EFUNC(tacpad,drawFill);
            [
                _body, [_lx + _swatchH * pixelW / pixelH + _pad * 0.4, _y, _linkW - _swatchH * pixelW / pixelH - _pad * 0.4, _rowH],
                [format ["%1%2", round (_quality * PERCENT), "%"], "NONE"] select (_quality isEqualTo 0),
                ([_mute, _ground] select (_state == "out")), TEXT_BODY
            ] call EFUNC(tacpad,drawText);
        } else {
            ["LINK", "-", ([_mute, _ground] select (_state == "out")), _y, TEXT_BODY] call _fnc_cell;
        };

        ["RANGE", [format ["%1 M", round (player distance _unit)], "-"] select _self, ([_mute, _ground] select (_state == "out")), _y, TEXT_TITLE] call _fnc_cell;

        [_body, [0, _y + _rowH - RULE_THIN * pixelH, _tw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

        // Pressing a man SELECTS him - for MESSAGE in the foot, and his MEMBER
        // page on the right (FUNC(member)), which carries CALL. It used
        // to try to centre the map on him as well, which never worked under the
        // app frame and was never wanted (user, 2026-09-05: "does not centre
        // the map, had never planned for it to centre, so remove").
        private _hit = [_body, [0, _y, _tw, _rowH], {
            params ["_ctrl"];
            private _unit = _ctrl getVariable [QGVAR(unit), objNull];
            if (isNull _unit) exitWith {};

            EGVAR(tacpad_apps,squadSelected) = _unit;

            {["squad"] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(unit), _unit];

        // A MEDIC PRESSING A NAME gets his medical page (user, 2026-12-22: "if
        // you're a medic, click in somebody's name. Should bring up their medical
        // information"): the MEDIC app's patient page on him. The rest of the
        // row still selects him.
        if (_medic) then {
            (["CALLSIGN"] call _fnc_col) params [["_nameX", 0], ["_nameW", 0]];
            ([_body, [_nameX, _y, _nameW, _rowH], {
                params ["_ctrl"];
                private _unit = _ctrl getVariable [QGVAR(unit), objNull];
                if (isNull _unit) exitWith {};
                EGVAR(app_medic,patient) = _unit;
                EGVAR(app_medic,keepPatient) = true;
                {[MEDIC_APP, [], true] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
            }] call EFUNC(tacpad,drawHit)) setVariable [QGVAR(unit), _unit];
        };

        _row = _row + 1;
    } forEach _rows;
} forEach _sections;

// -------------------------------------------------------- the table foot ----
[_body, [0, _footY - _padY, _tw, RULE_THICK * pixelH], _ink] call EFUNC(tacpad,drawFill);

if (!isNull _worst) then {
    private _btnW = _tw * 0.48;
    [_body, [_pad, _footY, _btnW, _footH], _accent] call EFUNC(tacpad,drawFill);
    [_body, [_pad * 2, _footY, _btnW - 2 * _pad, _footH], format ["FILE CASEVAC FOR %1", name _worst], _ground, TEXT_BODY, true] call EFUNC(tacpad,drawText);

    // It opens the CASEVAC card with the pick-up site set to where the casualty
    // is - the one place in the suite a location is filled in for you, because
    // the button names the man it is filling it in for. The field is the
    // template's own anchor, so nothing here has to know which line that is, and
    // it can be typed over like any other.
    private _hit = [_body, [_pad, _footY, _btnW, _footH], {
        params ["_ctrl"];
        private _casualty = _ctrl getVariable [QGVAR(casualty), objNull];
        private _anchor = (["casevac"] call EFUNC(messaging,template)) getOrDefault ["anchor", ""];

        private _values = [];
        if (_anchor isNotEqualTo "" && {!isNull _casualty}) then {
            _values pushBack [_anchor, getPosATL _casualty];
        };

        ["", "casevac", false, "", _values] call EFUNC(tacpad,composeOpen);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(casualty), _worst];
};

// A THREAD WITH THE SELECTED MAN. Addressed to him by uid, so it reaches him
// and nobody else - which is the difference between a message and a broadcast.
private _selected = EGVAR(tacpad_apps,squadSelected);
if (!isNull _selected && {_selected in _units} && {isPlayer _selected}) then {
    private _msgW = _tw * 0.48 - _pad;
    private _msgX = _tw * 0.5;

    [_body, [_msgX, _footY, _msgW, _footH], _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
    [_body, [_msgX + _pad, _footY, _msgW - 2 * _pad, _footH], format ["MESSAGE %1", name _selected], _ink, TEXT_BODY, true] call EFUNC(tacpad,drawText);

    [_body, [_msgX, _footY, _msgW, _footH], {
        private _to = EGVAR(tacpad_apps,squadSelected);
        if (isNull _to) exitWith {};

        ["", "", false, format ["P:%1", getPlayerUID _to]] call EFUNC(tacpad,composeOpen);
    }] call EFUNC(tacpad,drawHit);

    // CALL HIM (user, 2026-10-21: "change tune to a call function") is on his
    // MEMBER page now (DESIGN_TABLET_APPS.md SQUAD), beside SHOW ON MAP - one
    // CALL on the screen, not two.
};

// The hint gives its slot to the overflow count when there is one - a screen
// that has run out of room should say so, and what to do about it, rather than
// leaving the leader to notice a squad is short a man. With a man selected the
// slot is MESSAGE's.
if (!_picked) exitWith {
    private _hint = ["TAP A ROW TO SELECT A PLAYER", format ["%1 ROWS OFF SCREEN - FOLD A SQUAD", _hidden]] select (_hidden > 0);
    [
        _body, [_tw * 0.5, _footY, _tw * 0.5 - _pad, _footH],
        _hint, _mute, TEXT_LABEL, true, "right", true
    ] call EFUNC(tacpad,drawText);
};

// ------------------------------------------------------ the MEMBER page -----
// Down the right while a man is selected (DESIGN_TABLET_APPS.md SQUAD); its BACK
// clears the selection and the table has the pane again.
[_body, [_tw, 0, RULE_THICK * pixelW, _h], _ink] call EFUNC(tacpad,drawFill);
_selectedRow params ["_selStatus", "_selHot", "_selDown"];
private _memberX = _tw + RULE_THICK * pixelW + _pad;
[_body, [_memberX, 0, _w - _memberX - _pad, _h], _selected, _selStatus, _selHot, _selDown] call FUNC(member);
