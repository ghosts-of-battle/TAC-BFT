// Geometry and idcs the shell and its panels both need. Deliberately free of
// script_mod.hpp and script_macros.hpp: an addon that included the shell's
// whole script_component.hpp would have its own COMPONENT redefined out from
// under it, and every PREP in it would then look for its functions in the
// shell's folder.

// The config class any mod declares its apps in (CfgTacbftApps.hpp,
// FUNC(appConfig)).
#define CFG_APPS "CfgTacbftApps"

// THE MAP IS THE SHELL. Every panel is a controls group on the vanilla map
// display, not a dialog of its own - so the map stays a map, the player keeps
// panning and clicking it, and a panel is laid on top rather than replacing it.
#define IDD_MAP 12

// THE HOST. Where the suite draws, as [x, y, w, h] in screen units, and the
// display it draws on. In NATIVE mode that is the vanilla map's safe zone and
// display 12, as it always was. In TABLET mode tacbft_devices hands over its
// dialog and the screen rectangle inside the device frame, and every panel,
// app, row and reader lays itself out inside that instead - the same layout,
// rescaled. Set by EFUNC(tacpad,setHost); read through these and nothing else.
//
// NOTHING IN THE SUITE NAMES safeZone* ANY MORE. A panel that did would draw
// at monitor size inside a screen two thirds that wide. An app that picks on
// the map picks on the host's own - see IDC_HOST_MAP.
//
// THE HOST'S MAP. idc 51 on both hosts - the vanilla map's own control, and
// the device dialog's screen (tacbft_devices declares its map with the same
// idc on purpose). An app that needs map picks claims it through
// QGVAR(appMapClaim) so the click-outside-closes rule stands down while it
// holds it - see FUNC(appExits).
#define IDC_HOST_MAP 51
// An app frame docked as a full-height column on the host's right edge, the
// host's map left of it in view (FUNC(appFrame), argument 5).
#define APP_DOCK_RIGHT "right"
// A drop-down hung under the tablet bar's MENU word (user, 2026-12-03: "the menu
// need to be a smaller drop down not a full page"): its own width and measured
// height, top at the host's top, right edge at MENU_DROP_RIGHT of the host's
// width - under the word (devices TABLET_BAR_* widths; not measured in game).
#define APP_DOCK_MENU "menu"
// MAP FIRST's app panes (docs/new/PLAN_ATAK_STYLE.md step 13): a SIDE pane, a
// third of the map, or a WIDE pane that leaves a strip of live map on the
// left. Where each opens: FUNC(appPane); the rect: the host's paneHandler.
#define PANE_SIDE "side"
#define PANE_WIDE "wide"
// As wide as SIDE and only as tall as the app asks for (FUNC(appFrame)).
#define PANE_SMALL "small"
// MSG while a message is written: WIDE, stretched left over the map
// (FUNC(readerGround)).
#define PANE_COMPOSE "compose"
// MSG's own window: WIDE and, left of it, the nets kept open (user, 2026-12-20:
// "add the nets here"; FUNC(readerGround)).
#define PANE_MSG "msg"
// Where the apps' own radial items sit (step 17): after the BFT's and the
// draw addon's, before the default.
#define RADIAL_APP_ORDER 40
#define MENU_DROP_RIGHT 0.86
//
#define HOST_RECT (EGVAR(tacpad,host))
#define HOST_X (HOST_RECT select 0)
#define HOST_Y (HOST_RECT select 1)
#define HOST_W (HOST_RECT select 2)
#define HOST_H (HOST_RECT select 3)
#define HOST_DISPLAY (call EFUNC(tacpad,hostDisplay))
#define HOST_NATIVE (EGVAR(tacpad,displayMode) isEqualTo "native")
#define HOST_DEVICE (EGVAR(tacpad,displayMode) isNotEqualTo "native")
// THE LIST HOST (user, 2026-12-24, the ATAK: "All apps on the ATAK need a
// redesign to fit on the ATAK"): the host's pane is narrow and short, and
// every app in it is laid out as the approved narrow layout A, LIST - the
// whole pane, a one-line header (name and X), full-width rows, two lines a
// list item, one line a label and its value, the picked row outlined, a
// scroll when it runs past the pane. One column; no tables, no tile grids;
// the one text size. Set by the host (tacbft_atak onLoad), cleared on close.
#define HOST_LIST (EGVAR(tacpad,paneList))
// A list host's rows: a one-line row (a label and its value, a button) this
// many text lines high, a two-line item this many; the side pad and the gap
// between rows in screen px.
#define LIST_ONE_K 1.6
#define LIST_TWO_K 2.4
#define LIST_PAD_PX 8
#define LIST_GAP_PX 4
#define LIST_ROW_ONE (LIST_ONE_K * ([TEXT_BODY] call EFUNC(tacpad,textH)))
#define LIST_ROW_TWO (LIST_TWO_K * ([TEXT_BODY] call EFUNC(tacpad,textH)))
#define LIST_PAD_X (LIST_PAD_PX * pixelW)
#define LIST_GAP_Y (LIST_GAP_PX * pixelH)
// A list host's compact rows and section headers (tacbft_tacpad_fnc_listRow,
// fnc_listHead; user, 2026-12-24: "It is not space conscious"): the picked
// row's accent bar (screen px), the icon and the tick box as shares of the
// row's height, a header this many text lines high, the words a folding
// header shows shut and open, where a row keeps its value, and the event a
// fold raises so the host draws its pane again (tacbft_atak XEH_postInit).
#define LIST_MARK_PX 3
#define LIST_ICON_K 0.7
#define LIST_TICK_K 0.5
#define LIST_HEAD_K 1.3
#define LIST_SHUT_WORD "+"
#define LIST_OPEN_WORD "-"
#define LIST_ROW_VALUE QEGVAR(tacpad,rowValue)
#define LIST_REDRAW_EVENT QEGVAR(tacpad,listRedraw)
// An app's close word in its header: CLOSE, and X on a list host.
#define APP_CLOSE_WORD "CLOSE"
#define LIST_CLOSE_WORD "X"

// Panels get a block of idcs each, so a panel can own its children without
// asking anyone. 20 is more than any panel needs and keeps the ranges legible
// in a debug readout.
#define IDC_BASE 9200
#define IDC_STRIDE 20
#define IDC_PANEL(n) (IDC_BASE + (n) * IDC_STRIDE)
#define IDC_HEADER(n) (IDC_BASE + (n) * IDC_STRIDE + 1)
#define IDC_TITLE(n) (IDC_BASE + (n) * IDC_STRIDE + 2)
#define IDC_BODY(n) (IDC_BASE + (n) * IDC_STRIDE + 3)

// The header's right-aligned readout - "13 / 16", "3 NETS MONITORED". Part of
// the frame rather than of a panel's content, because it belongs to the title
// bar and a panel that redraws its body must not have to redraw it.
#define IDC_META(n) (IDC_BASE + (n) * IDC_STRIDE + 4)

// The ground, and the rule under a non-inverted header. Addressed by idc because
// the frame is now an outline of four edges, and "the first two children" - how
// fit and repaint used to find them - stopped meaning anything.
#define IDC_GROUND(n) (IDC_BASE + (n) * IDC_STRIDE + 5)
#define IDC_RULE(n) (IDC_BASE + (n) * IDC_STRIDE + 6)

// Eight was exactly the number registered, so the next panel anybody added was
// silently rejected at the bottom of FUNC(register). Ten leaves room; the idc
// blocks are 20 apart from 9200, so ten of them is 9200-9400 and collides with
// nothing.
// 12, not 10: with hide, settings, tools and the APS panel registered the
// eleventh was refused every start ("panel 'aps' rejected", rpt 2026-10-08).
#define PANEL_MAX 12

// RESERVED ZONES, in safe-zone fractions. The design names three regions a
// panel must never cover, and they are here rather than in the panels because a
// panel does not get an opinion about it: the vanilla game menu top-left, the
// chat overlay bottom-left (8 grid cells by 2.5), and the scale and contour
// legend bottom-right.
// The vanilla map's own top bar - mission name, player slot, the icon row and
// the clock - runs the FULL width, so it is not covered by the top-left menu
// zone. A panel dropped at the top of the screen lands on it, which is where
// the tiles and the reader both were.
#define ZONE_TOP [0, 0, 1, 0.028]

#define ZONE_MENU [0, 0, 0.13, 0.16]
#define ZONE_CHAT [0, 0.80, 0.36, 0.20]
#define ZONE_LEGEND [0.85, 0.92, 0.15, 0.08]

// Frame geometry. Exact dividers and zero corner radius everywhere is the whole
// look, so a border is a real control rather than a stretched texture.
//
// RULES ARE IN REAL SCREEN PIXELS and are not scaled by anything. The design
// separates a 1px row boundary from a 2px region boundary, and that difference
// is the grid being visible; multiply either by the UI scale and they converge.
// They were `pixelW * pixelGrid * 0.5 * BORDER_PX` once, which is about 4px on a
// default grid - every edge in the suite was drawn at twice its weight.
#define RULE_THIN 1
#define RULE_THICK 2

// A TITLE BAR IS A LABEL, NOT A REGION. It was 0.040 of the safe zone - taller
// than the rows underneath it - which made every panel look like a box with a
// lid. It is the same height on every panel and always will be: the whole point
// of the shell owning the frame is that they cannot drift.
#define HEADER_H 0.027

// A TILE'S SIDE PADDING, as a share of its width. Its three lines stand one
// text line apart (tacpad_apps fnc_panelTiles, 2026-12-24).
#define TILE_PAD_X_K 0.0625

// A ROW IS TYPE PLUS AIR, NOT A BAND WITH TYPE IN IT. This was 0.030, which at
// the default text scale is about three and a half times the height of the line
// standing in it - so every list in the suite read as widely spaced labels with
// nothing between them, and the squad rail needed half the screen to show four
// men. Tightened twice, to about one and a half times the line: the design's
// own density, and the point at which a twelve-row readout is a block of data
// rather than a page of it.
#define ROW_H 0.021
#define PAD 0.004

// THE ONE TEXT SIZE (user, 2026-12-13: "set one font size for the whole ui on all
// devices"): the share of the screen's height every word of the suite is set
// at with the Text size setting at its default, 15 px of 1080
// (tacbft_tacpad_fnc_fontH). It is the size rows and values had; the labels were
// 12, the titles 12, a tile's value 23, the key labels 18.
#define UI_FONT_K 0.0139
#define TEXT_SCALE_DEFAULT 1.2
// One line's height against its font height (tacbft_tacpad_fnc_textH).
#define TEXT_LEADING 1.25

// THE TYPE ROLES say what a line is; all are drawn at the one size
// (tacbft_tacpad_fnc_textSize). Emphasis is the bold cut.
//   LABEL    kickers, small-caps labels, notes and hints
//   BODY     rows, values, buttons, list and message text
//   TITLE    app titles, headers, subjects, the emphasised value in a row
//   DISPLAY  the read-outs: the timer, a tile's value, a state word
#define TEXT_ONE 1
#define TEXT_LABEL TEXT_ONE
#define TEXT_BODY TEXT_ONE
#define TEXT_TITLE TEXT_ONE
#define TEXT_DISPLAY TEXT_ONE

// THE TWO TYPE ROLES (TAC//APP UI notes, 2026-10-30): words in the condensed
// sans; numbers - values, grids, times, callsigns - in the monospace, so a
// value changing width never moves a neighbour. FUNC(drawText) takes the font
// as its ninth argument, "" being the label role; bold picks the bold cut.
#define FONT_LABEL "RobotoCondensed"
#define FONT_LABEL_BOLD "RobotoCondensedBold"
#define FONT_MONO "EtelkaMonospacePro"
#define FONT_MONO_BOLD "EtelkaMonospaceProBold"
#define TEXT_MONO FONT_MONO
// What a structured text control keeps clear at its two sides together, in
// screen units: words wider than the box less this wrap onto a line nobody sees.
// Read off the user's screenshot (2026-12-13), 0.008 a side.
#define TEXT_SIDES 0.016
// The compass on every handheld, this share of its size (user, 2026-12-24:
// "Make it 25% smaller on all the handheld devices").
#define HANDHELD_COMPASS_K 0.75

// THE ROW RHYTHM (notes, 2026-10-30): a row is this many screen pixels on a
// full-size host - the vanilla map, the tablets - and this many on the hand
// devices' own rows. ROW_H_SCREEN is what a list row measures: the class's
// pixels, grown by the text scale only when the type would overflow them
// (FUNC(row) holds its type to the row either way). Rules: 1 px between rows
// (RULE_THIN), 2 px between regions (RULE_THICK), 3 px under the tile band.
#define ROW_PX_FULL 28
#define ROW_PX_DEVICE 24
#define ROW_FIXED (ROW_PX_FULL * pixelH)
#define ROW_H_SCREEN ((ROW_H * EGVAR(tacpad,textScale) * HOST_H) max ROW_FIXED)
#define RULE_BAND 3
// A dashed outline (FUNC(drawFrame)): dash and gap, screen pixels. STALE is a
// dashed outline with dim text, never dim text alone.
#define DASH_PX 6
#define DASH_GAP_PX 4

// THE CHIP (FUNC(drawChip)), one primitive for the priority chips, the
// compose tags, the reader's net tabs and the RADIO board's ticks: this share
// of a row tall, this much air either side of its word, the word in the
// monospace at this share of the label size and tracked. CHIP_GLYPH is a
// tracked monospace glyph's advance against the line height (FUNC(chipWidth)).
#define CHIP_H_K 0.75
#define CHIP_PAD_PX 10
// (0.55 cut the third letter of ALL and the last of GHOST on the reader's
// tabs - the structured text keeps a margin each side; user, 2026-10-31:
// "overlapping text")
#define CHIP_GLYPH 0.68
#define CHIP_OUTLINE "outline"
#define CHIP_ACCENT_OUTLINE "accentOutline"
#define CHIP_ACCENT_FILL "accentFill"
#define CHIP_INK_FILL "inkFill"
#define CHIP_DIM "dim"

// Where a panel goes when it has never been placed, as [x, y, w, h] fractions.
// Taken off the mockup: tiles across the top band, squad down the left rail,
// the reader docked right, tools along the bottom centre.
// Y clears ZONE_TOP. They both sat at 0.02 and were drawn over the vanilla top
// bar - the panels were on the screen before the map screen's own furniture.
// ALIGNED TO ITS NEIGHBOURS. The band starts where the squad rail's right edge
// is (0.008 + 0.150) and ends where the reader column's left edge is (0.72), so
// the three panels read as one layout instead of three that happen to be near
// each other. What is left is 0.562 of the safe zone, and six tiles fit it -
// see TILE_W, which was trimmed by four thousandths to make them.
// Expanded LEFT over the free space above the squad rail (the rail starts at
// y 0.20; nothing lives left of the old band edge at tile height) to seat the
// SUPPORT tile - the user's call: compress a little, expand left if needed.
// 0.60, and the band ALSO self-clamps against the reader's placed edge in
// FUNC(panelTiles) - because placement multiplies width by the player's UI
// scale, and every constant that cleared the reader at scale 1 ran back
// under it at scale 1.1+. That is how this overlapped three times.
#define DEFAULT_TILES [0.008, 0.031, 0.60, 0.11]
#define DEFAULT_SQUAD [0.008, 0.20, 0.150, 0.60]
#define DEFAULT_READER [0.72, 0.031, 0.27, 0.66]
// The tools strip is three rows of four now that CENTRE has joined it, so it
// starts higher: at 0.875 the third row was being squeezed by FUNC(fit) against
// the bottom of the safe zone. Panels no longer move, so a default is the only
// position there is and it has to be right.
#define DEFAULT_TOOLS [0.40, 0.845, 0.30, 0.11]

// THE STRIP UNDER THE READER: three buttons, edge to edge across the reader's
// own width, with a four-thousandth gutter between them.
//
// NONE OF THE THREE HAS A TITLE BAR. They are buttons, not panels - a header
// reading SETTINGS over a cell reading SETTINGS is the same word twice, and on a
// control this short the bar was half its height. They are registered chromeless
// (see FUNC(register)), which is also what lets three of them fit in the space
// two of them used to need.
//
// The gear sits directly under the reader, which is what makes it findable:
// settings for the suite live where the suite is, not in a menu three layers
// down.
// THREE STRIPS IN THE SAME RUN, 0.72 to 0.99, four thousandths apart. A
// fourth - FORCE CLOSE - lived here briefly and was removed: a page closes
// on ESC or on a click on the map now, so there is nothing for a panic
// button to rescue.
// FOUR BUTTONS NOW, EDGE TO EDGE ACROSS THE READER'S OWN WIDTH. The reader runs
// 0.72 to 0.99, which is 0.27; three gutters of four thousandths leaves 0.258 for
// the buttons, so each is 0.0645. The left edge of the first and the right edge
// of the last land exactly on the reader's, which is the whole point of the row.
//
//   TOOLS 0.7200 | SETTINGS 0.7885 | ADMIN 0.8570 | HIDE 0.9255 -> 0.9900
//
// TOOLS hides the MAP TOOLS bar - three rows of four buttons is a lot of map to
// give up when nobody is measuring anything.
#define DEFAULT_TOOLSBTN [0.7200, 0.700, 0.0645, 0.032]
#define DEFAULT_SETTINGS [0.7885, 0.700, 0.0645, 0.032]

// ADMIN, between the two. It is only registered when tacbft_adminpanel is loaded
// and only drawn for an admin - see EFUNC(adminpanel,panelAdmin) - so for most
// players the strip is the two buttons it always was, with the gap closed up by
// their own saved positions.
#define DEFAULT_ADMIN [0.8570, 0.700, 0.0645, 0.032]

// TROOPS IN CONTACT, under the three strips: the loudest control in the suite,
// where the rail ends and a thumb lands without aiming. Chromeless like them -
// a title bar reading CONTACT over a cell reading TROOPS IN CONTACT was a label
// for a label, and this is the one control on the map that has to be pressed
// without being read first.
//
// THE SAME AIR ABOVE IT AS THE STRIPS HAVE UNDER THE READER. The reader ends at
// 0.691 and the strips sit at 0.700; a chromeless strip fits to about 0.044 at
// the default text size, so the strips end near 0.744 and this starts nine
// thousandths under them. It was 0.784, which was right when all three carried a
// title bar and left a hole once they stopped.
#define DEFAULT_TIC [0.72, 0.753, 0.27, 0.046]

// How long the TIC button holds after a press. A man under fire presses a big
// red button more than once; one contact is one report.
#define TIC_COOLDOWN 30

// HIDE / SHOW IS ITS OWN PANEL, and the only pinned one. It was a second cell
// inside the settings strip, which meant the master switch could not take the
// gear with it - hiding the suite left a settings button on the map with
// nothing to configure. Separated, HIDE ALL clears everything except the one
// control that undoes it.
#define DEFAULT_HIDE [0.9255, 0.700, 0.0645, 0.032]

// THE READER, as a real display. Not because the map display cannot take a
// click - it can, and every panel on it does - but because the composer has to
// be typed into, and an edit control wants a dialog with keyboard focus. The
// screen itself is drawn with the same vocabulary as the panels.
#define IDD_READER 8900
#define IDC_RD_BG 8901
#define IDC_RD_INPUT 8902
#define IDC_RD_ROOT 8903
#define IDC_RD_CONTENT 8904
// The thread list's filter box and the FLASH banner (FUNC(readerFlash)).
#define IDC_RD_FILTER 8905
#define IDC_RD_FLASH 8906
// The composer's card body, the one scrolled group a redraw must not reset
// (FUNC(readerDraw) keeps its scroll, FUNC(composeCard) puts it back).
#define IDC_RD_CARD_BODY 8907
// MAP FIRST's WIDE pane: the header band with NEW (FUNC(readerDraw)).
#define IDC_RD_PANE_HEAD 8908
// The ground and frame under the content (FUNC(readerGround)).
#define IDC_RD_GROUND 8912
// The ON NET roster, scrolled (FUNC(readerRoster)).
#define IDC_RD_ROSTER 8913
// A list host's CHANNELS and MESSAGES columns, left of the content (FUNC(readerPhone)).
#define IDC_RD_COLUMNS 8914

// COMPOSING IS A STATE OF THE RIGHT PANE, NOT A WINDOW. It was a second dialog
// over the top of the reader - so sending a report meant closing the traffic you
// were answering, and the thread you were replying to was behind the thing you
// were typing into. NEW and + TEMPLATE now switch the pane the thread was in.
//
// The message body is the default state. A template is something you INSERT
// with the TEMPLATE button, the way the design draws it, rather than something
// you must pick before the screen will let you type a word.

// THE DERIVED THEME STEPS (FUNC(theme)): how far each is mixed from the three
// tokens. Matched to the handoffs' ramps on Field Grey: accent-100 is ground
// with a sixteenth of accent, accent-700 is accent a quarter of the way to ink.
#define TINT_ACCENT 0.06
#define MIX_ACCENT_HOVER 0.12
#define MIX_ACCENT_TEXT 0.25
#define MIX_ACCENT_DEEP 0.5
#define TINT_SURFACE 0.05
#define MIX_MUTED 0.3
#define MIX_DIM 0.45
// A night scheme's bar and the cell that stands out on it: the ground moved
// this far towards the ink (FUNC(theme), "bar" and "barActive").
#define MIX_BAR_NIGHT 0.10
#define MIX_BAR_ACTIVE_NIGHT 0.28

// The two colour swatches the theme does not already carry - GREEN and YELLOW
// on a report card's GREEN / YELLOW / RED / BLACK lines (RED is the accent,
// BLACK the ink). The handoff's oklch(0.55 0.13 145) and oklch(0.78 0.14 85).
#define SWATCH_GREEN [0.29, 0.58, 0.31, 1]
#define SWATCH_YELLOW [0.85, 0.68, 0.28, 1]

// THE GRID LAYOUT HELPER (docs/new/DESIGN_OS.md O38, build step 4;
// tacbft_tacpad_fnc_grid, fnc_gridTracks): a workspace names its columns and
// rows and where each panel sits, as data. A track is GRID_FR (a share of the
// space the fixed tracks leave) or GRID_UNITS (that many design units).
#define GRID_FR "fr"
#define GRID_UNITS "u"

// THE RADIO BOARD'S WORDS BETWEEN THE SHELL AND THE VOICE MOD'S ADDON
// (tacbft_tacpad_fnc_radioRegister): what a press is for, the ears, and the
// part of a setup that is all of it.
#define RADIO_ACT_FREQ "freq"
#define RADIO_ACT_CHANNEL "channel"
#define RADIO_ACT_CHANNEL_STEP "channelStep"
#define RADIO_ACT_VOLUME_STEP "volumeStep"
#define RADIO_ACT_SECOND_STEP "secondStep"
#define RADIO_ACT_EAR "ear"
#define RADIO_EAR_LEFT "L"
#define RADIO_EAR_BOTH "B"
#define RADIO_EAR_RIGHT "R"
#define RADIO_PART_ALL "all"
// THE REACH BARS' LEVELS (tacbft_tacpad_fnc_reachBars; the voice mod's addon
// gives one per man, its spec's "reach"): not known yet, out of reach, keep
// the last one, and the most bars, strong.
#define REACH_UNKNOWN -1
#define REACH_OUT 0
#define REACH_KEEP -2
#define REACH_BARS 3

