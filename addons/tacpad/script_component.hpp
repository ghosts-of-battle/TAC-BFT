#define COMPONENT tacpad
#define COMPONENT_BEAUTIFIED Tacpad
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// The DIK code that closes an open app (FUNC(appExits)).
#define KEY_ESCAPE 1

// THE READER AS THE OPEN APP. In tablet mode the reader draws inside the device
// dialog and is adopted as the open app under this id (FUNC(openReader),
// FUNC(appHost)); it is not a registered app, so no tile or soft key reaches
// it except through FUNC(openReader).
#define READER_APP "reader"
// TAC-BFT's own apps that open as a SIDE pane in MAP FIRST (the plan's app
// table); every other app is WIDE unless its CfgTacbftApps class says pane.
// VEHICLE STATUS is WIDE (user, 2026-12-24: "still squinched up. It needs to
// be wider").
#define PANE_SIDE_APPS ["medic", "radio", "c2", "arty", "log"]

// THE SCHEME IDS A PROFILE MAY STILL HOLD (XEH_postInit): the one renamed on
// 2026-10-08, and the default it became. The store is CBA's own client
// settings hash in the profile.
#define SCHEME_LEGACY       "nightBrass"
#define SCHEME_DEFAULT      "nightJmsb"
#define CBA_PROFILE_STORE   "cba_settings_hash"

// A text box's style: left, no inner rectangle (ST_NO_RECT 0x200); the second
// over more than one line (ST_MULTI 0x10).
#define EDIT_STYLE 512
#define EDIT_STYLE_MULTI 528

// THE NEW MESSAGE FORM (FUNC(composePane); user, 2026-12-13: "mashed together",
// "make the message box a bit smaller"): the air between two rows, in pads, and
// the share of what is left that the message box takes.
#define COMPOSE_GAP_K 2
#define COMPOSE_BOX_K 0.75
// THE FORM ON A LIST HOST (HOST_LIST, the ATAK's pane; user, 2026-12-24: "All
// apps on the ATAK need a redesign to fit on the ATAK"): one column, the whole
// pane scrolling under a fixed one-line header - BACK while a picker is up,
// the card's name, X. A choice's buttons and the tags at most this many to a
// row; the message box this many text lines; the preview under the form at
// least this many. The header's words.
#define COMPOSE_LIST_PER_ROW 3
#define COMPOSE_LIST_BOX_LINES 4
#define COMPOSE_LIST_PREVIEW_LINES 2
#define COMPOSE_LIST_BACK "BACK"
#define COMPOSE_LIST_CLOSE "X"
#define COMPOSE_LIST_TITLE_PICK "REPORTS"
#define COMPOSE_LIST_TITLE_TO "SEND TO"
#define COMPOSE_LIST_TITLE_NEW "NEW MESSAGE"
#define COMPOSE_LIST_TITLE_REPLY "REPLY"
// THE TEMPLATE LIST (FUNC(composePicker)) under its headings; a template in none
// of them stands under the last word.
#define PICK_GROUPS [ \
    ["REPORTS", ["contactrep", "tic", "sitrep", "mist", "defrep", "uxo9", "bda", "checkin"]], \
    ["REQUESTS", ["casevac", "resupply", "qrf", "pickup", "hlz", "extract", "airdrop", "jump"]], \
    ["FIRES AND AIR SUPPORT", ["cas", "onstation", "callforfire", "cffpolar", "cffshift"]], \
    ["ORDERS", ["opord", "mettc", "frago", "c2moveto", "c2holdat"]] \
]
#define PICK_OTHER "OTHER"
// The cards across the template list (one on a list host).
#define PICK_COLS 2

// THE REPORT CARD (FUNC(composeCard), FUNC(composeCardHead), FUNC(composePicker)),
// docs/PLAN_MESSAGING_UI.md phase 2. Sizes are text sizes for FUNC(drawText);
// widths are fractions of the card column.
// The composer card's form column, a share of the width; the preview has the
// rest (user, 2026-11-10: "make the template area just a bit wider"; was 0.5;
// 2026-12-24, with MSG across the whole screen: "You still have not adjusted
// the size of the message preview").
#define CARD_FORM_SHARE 0.55
#define CARD_TAG_SIZE TEXT_LABEL
#define CARD_TITLE_SIZE TEXT_TITLE
#define CARD_BADGE_SIZE TEXT_LABEL
#define CARD_META_SIZE TEXT_LABEL
// A field's REQ / range / AUTO words get this much more than measured
// (FUNC(composeCard)), so they never wrap.
#define CARD_META_SLACK 1.4
#define CARD_CELL_SIZE TEXT_LABEL
// One attached grid cell (CUR LOC, MARKER) as a fraction of the column.
#define CARD_CELL_W 0.19
// The header tag box never takes more of the card than this.
#define CARD_TAG_MAX_W 0.3
// The least a box leaves for the answer, as the words it must take: a number's
// and a text's. Fields that cannot have it side by side go on more rows
// (user, 2026-12-13: "text not fitting in the box").
// A label keeps at most this share of its cell.
#define CARD_BOX_NUMBER "0000"
#define CARD_BOX_TEXT "0000000000"
#define CARD_LABEL_MAX_W 0.7
// The template priority that paints the header tag in the accent.
#define CARD_PRIORITY_HIGH "high"
// A line whose title or label names one of these is never where the sender
// stands, so its grid carries MARKER only - no CUR LOC.
#define CARD_NO_CUR_WORDS ["INGRESS", "EGRESS"]
// The field-meta word on a field a map marker answers.
#define CARD_META_MARKER "MARKER"

// A CHOICE FILLED AT RUNTIME (user, 2026-11-02: "we have pre made crates so the
// requested items should be a drop down of them"; FUNC(composeChoices)): a
// field's choicesFrom names one of these, [source, the function that answers
// it with [addressees] - the picks, strings]. An addon not loaded answers
// nothing, and the field is typed.
#define CHOICE_SOURCES [["logiCatalog", QEFUNC(support_logistics,catalogNames)]]
// The drop-down (FUNC(composeDrop)): what its cell reads with nothing picked,
// the row that clears an optional one, the most picks it lists, and a pick
// row's height in rows.
#define DROP_EMPTY "PICK ONE"
#define DROP_NONE "NONE"
#define DROP_MAX 12
#define DROP_ROW_K 0.9
// The share of the cell its text may take - REQ sits in the rest.
#define DROP_TEXT_W 0.8

// A REQUIRED EXCLUSIVE TICK GROUP is "tick one" (EFUNC(messaging,validate),
// 2026-11-02): one REQ for the line, on its first tick, and one accent frame
// round the group while SEND found none ticked - not a mark on every tick.
#define GROUP_REQ_TEXT "REQ - TICK ONE"

// THE COMPOSER'S AUTOFILLS (report-card review, user 2026-11-02, decision 5;
// FUNC(composeAutoFill), FUNC(autoValue)). A field's autoFill names a source;
// one with an argument carries it after AUTO_SEP ("squadAce:A"). ownCallsign,
// missionTime and pac: stay with FUNC(composeCard), which shows them in their
// box. The CAS 9-line's heading, distance and elevation went with the card
// (user, 2026-11-02: "CAS REQUEST and CAS 9-line do not need both").
#define AUTO_SEP ":"
#define AUTO_VEHICLE "vehicle"
#define AUTO_DAMAGE "vehicleDamage"
#define AUTO_FUEL "vehicleFuel"
#define AUTO_WIND "wind"
#define AUTO_SQUAD_ACE "squadAce"
#define AUTO_ANCHOR "threadAnchor"
// THE CAS 9-LINE (2026-11-09, FUNC(autoCas)): lines 2-4 from the IP and the
// target, line 8 from the target to the sender.
#define AUTO_IP_HEADING "ipHeading"
#define AUTO_IP_DISTANCE "ipDistance"
#define AUTO_TARGET_ELEVATION "targetElevation"
#define AUTO_FRIENDLIES "friendlies"
#define AUTO_CAS [AUTO_IP_HEADING, AUTO_IP_DISTANCE, AUTO_TARGET_ELEVATION, AUTO_FRIENDLIES]
#define AUTO_SOURCES [AUTO_VEHICLE, AUTO_DAMAGE, AUTO_FUEL, AUTO_WIND, AUTO_SQUAD_ACE, AUTO_ANCHOR, AUTO_IP_HEADING, AUTO_IP_DISTANCE, AUTO_TARGET_ELEVATION, AUTO_FRIENDLIES]
// What was filled, kept INSIDE the answer map under this key (no card has a
// field called that), so every place that starts a new card with an empty map
// starts its autofills again: [card id, {field key: the value it was given}].
// An answer still holding what it was given follows its source; one the player
// changed is his.
#define AUTO_STATE_KEY "#autofill"
#define AUTO_STATE_CARD "#card"
// The state words, best first - DEFREP's ticks (GREEN / YELLOW / RED /
// BLACK) and SITREP's STATUS picks (GREEN / AMBER / RED / BLACK) - and the one
// word that differs between them.
#define AUTO_GREEN "GREEN"
#define AUTO_YELLOW "YELLOW"
#define AUTO_RED "RED"
#define AUTO_BLACK "BLACK"
#define AUTO_STATES [AUTO_GREEN, AUTO_YELLOW, AUTO_RED, AUTO_BLACK]
// The field types a state word is turned into a tick or a pick for.
#define AUTO_WORD_TYPES ["bool", "choice"]
#define AUTO_COLOUR_ALIASES [["YELLOW", "AMBER"], ["AMBER", "YELLOW"]]
// Vehicle damage: under AUTO_DAMAGE_SLIGHT and able to move GREEN; under
// AUTO_DAMAGE_HEAVY and able to move YELLOW; worse, or it cannot move, RED;
// destroyed BLACK. Fuel: at least half GREEN, at least a quarter YELLOW, any
// RED, none BLACK.
#define AUTO_DAMAGE_SLIGHT 0.1
#define AUTO_DAMAGE_HEAVY 0.5
#define AUTO_FUEL_HALF 0.5
#define AUTO_FUEL_QUARTER 0.25
// The wind as it is said: from where (deg, three figures) and how hard (m/s);
// under AUTO_WIND_CALM m/s it is CALM.
#define AUTO_WIND_TEXT "FROM %1 - %2 M/S"
#define AUTO_WIND_CALM 0.5
#define AUTO_WIND_CALM_TEXT "CALM"
#define AUTO_HALF_TURN 180
#define AUTO_FULL_TURN 360
#define AUTO_BEARING_DIGITS 3
// The squad's ACE letters (tacbft_tacpad_apps' Squad app publishes each man's
// as [A, C, E], 0 best to 3 worst, on him): the letter's place, the C letter's
// place, and what the engine says over a man's own C - unconscious 2, dead 3.
#define AUTO_ACE_LETTERS ["A", "C", "E"]
#define AUTO_ACE_C 1
#define AUTO_ACE_DOWN 2
#define AUTO_ACE_DEAD 3

// THE READER (FUNC(readerDraw) and the functions it calls), docs/PLAN_MESSAGING_UI.md
// phase 3, handoff 1a. Pane widths are fractions of the reader's own width, taken
// off the 1280 px canvas (206 / 346 / the rest); sizes are text sizes for
// FUNC(drawText); _PX values are real screen pixels, like the rules.
#define READER_RAIL_W 0.161
#define READER_LIST_W 0.27
// The list on the tablet's MSG pane, of the WIDE pane's width (user, 2026-12-20:
// "make wider" - to the line he drew, 0.27 before).
#define READER_PANE_LIST_W 0.365
// The nets column on the tablet's MSG pane, a share of the room MSG has left of
// the WIDE pane (user, 2026-12-22: "can be a little bit narrower"); the message
// gets the rest.
#define READER_PANE_RAIL_K 0.75
// MAP FIRST's pane header: NEW's width as a part of the list's (FUNC(readerDraw)).
#define READER_PANE_NEW_K 0.4
// The traffic's part of its column, the contacts under it (FUNC(readerDraw)).
#define READER_LIST_SHARE 0.55
// MSG's layer on the map (FUNC(readerPaneLayer)): the sender's label, a thread
// with no subject.
#define READER_PANE_FROM "FROM"
#define READER_PANE_THREAD "THREAD"
// MSG's radial item (FUNC(readerRadialItems)).
#define READER_MSG_ABOUT "MSG ABOUT"
#define READER_KIND_TRACK "track"
// Block insets, in PAD steps: the design's 12-18 px.
#define READER_INSET 3
#define READER_K_SIZE TEXT_LABEL
#define READER_BRAND_SIZE TEXT_TITLE
#define READER_NET_SIZE TEXT_BODY
#define READER_ROSTER_SIZE TEXT_BODY
#define READER_SUBJECT_SIZE TEXT_TITLE
#define READER_PREVIEW_SIZE TEXT_BODY
#define READER_TITLE_SIZE TEXT_TITLE
#define READER_AUTHOR_SIZE TEXT_BODY
#define READER_BODY_SIZE TEXT_BODY
#define READER_TILE_SIZE TEXT_BODY
#define READER_BTN_SIZE TEXT_BODY
// The roster's online square and the selected row's left bar.
#define READER_MARK_PX 7
#define READER_BAR_PX 4
// THE REACH BARS beside a man (FUNC(reachBars), user 2026-12-24): a bar's
// width and the gap, in screen pixels; the whole as a share of the row's
// height; how often it is asked again (seconds); the red for out of reach,
// the one red there is (red means bad).
#define REACH_BAR_PX 3
#define REACH_GAP_PX 2
#define REACH_W_PX (REACH_BARS * REACH_BAR_PX + (REACH_BARS - 1) * REACH_GAP_PX)
#define REACH_H_SHARE 0.5
#define REACH_EVERY_S 3
#define REACH_OUT_RGBA [0.85, 0.2, 0.1, 1]
// A chip's padding either side of its word (the word is measured, 2026-11-06).
#define READER_CHIP_PAD_PX 12
// How much of a preview line a list row or the banner carries.
#define READER_PREVIEW_CHARS 72
// The quick-reply row: six tiles, the last one VOICE MSG.
#define READER_TILES 6
// A tile is this many button heights tall (the design's 44 px).
#define READER_TILE_H 1.3
// QUICK REPLIES FOR SUPPORT (docs/DESIGN_SUPPORT_MESSAGING.md 6.2 and 7, user
// 2026-11-01: "per the doc i want to use the messaging system to call ai
// support"). A support card's thread offers its own row: [root card,
// [[reply card, the word on its tile - "" for the card's short name], ...]].
// The row may run onto READER_TILE_ROWS rows of tiles; the first keeps the
// VOICE MSG slot. See FUNC(readerQuickTiles).
// 2026-11-02 (user): the three calls for fire answer alike, and the
// EXTRACTION as the LIFT REQUEST. The JUMP REQUEST (user, 2026-11-02): ABORT
// and RTB stand the jump aircraft down; GO comes with its hold prompt.
// 2026-11-02: EVERY SUPPORT CARD HAS ITS SENDER'S ROW. REQUEST ON STATION,
// RESUPPLY and QRF had none, so the issuer got the general row and its ON
// TASK - his own request moved to IN_PROGRESS. RESUPPLY's RECEIVED / NOT
// FOUND come with its prompt. A BDA is a report (ROGER), not a request.
// 2026-11-02 (user: "troop load, all in" ... "1) on station 2) extraction"):
// the LIFT REQUEST and the EXTRACTION offer ALL IN, the EXTRACTION also
// EXTRACT - the server takes each only at its step. The JUMP REQUEST offers
// BOARD (user, 2026-11-02: "have team leader send a board message then move
// the team to cargo") - taken while the aircraft waits on station for it.
// ALL ATTACK beside CLEARED HOT on the CAS REQUEST (user, 2026-11-02: "add an
// all attack for the fixed flight where the drones also attack the target or
// targets in the area") - a fixed-wing flight with escorts takes it; any other
// CAS asset answers NO ESCORTS - USE CLEARED HOT.
// THE MESSAGE TEMPLATES (docs/DESIGN_MESSAGE_TEMPLATES.md, 2026-11-09): every
// asset thread carries FRAGO, STATUS, HOLD, ABORT, RTB; EXECUTE replaced
// CONFIRM; the landing's GO AROUND, the drop's NO DROP, the CAS flight's
// CLEARED TO ENGAGE and CONTINUE; MOVE where the asset moves; ESCORT in every
// transport's (user, 2026-11-09: "no mater the phase or tasking"). A tile
// whose card the thread does not take now is not drawn (FUNC(threadLegal)).
#define QUICK_SUPPORT [ \
    ["cas", [["clearedhot", ""], ["clearedengage", "ENGAGE"], ["continue", ""], ["allattack", ""], ["abort", ""], ["move", ""], ["status", ""], ["hold", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["onstation", [["move", ""], ["status", ""], ["hold", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["resupply", [["escort", ""], ["status", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["qrf", [["move", ""], ["escort", ""], ["status", ""], ["hold", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["callforfire", [["adjust", ""], ["ffe", ""], ["repeat", ""], ["checkfire", ""], ["record", ""], ["frago", ""], ["close", "EOM"]]], \
    ["cffpolar", [["adjust", ""], ["ffe", ""], ["repeat", ""], ["checkfire", ""], ["record", ""], ["frago", ""], ["close", "EOM"]]], \
    ["cffshift", [["adjust", ""], ["ffe", ""], ["repeat", ""], ["checkfire", ""], ["record", ""], ["frago", ""], ["close", "EOM"]]], \
    ["pickup", [["execute", ""], ["allin", ""], ["escort", ""], ["move", ""], ["status", ""], ["hold", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["hlz", [["execute", ""], ["allin", ""], ["goaround", ""], ["escort", ""], ["move", ""], ["status", ""], ["hold", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["extract", [["execute", ""], ["extractnow", ""], ["allin", ""], ["goaround", ""], ["escort", ""], ["status", ""], ["hold", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["casevac", [["execute", ""], ["goaround", ""], ["escort", ""], ["move", ""], ["status", ""], ["hold", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["airdrop", [["execute", ""], ["nodrop", ""], ["escort", ""], ["move", ""], ["status", ""], ["hold", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]], \
    ["jump", [["board", ""], ["go", ""], ["nodrop", ""], ["escort", ""], ["status", ""], ["abort", ""], ["frago", ""], ["rtb", ""], ["close", ""]]] \
]
#define READER_TILE_ROWS 2
// The template kind a one-tap reply is (FUNC(readerQuickTiles)).
#define QUICK_KIND_REPLY "reply"
// A NEW TASK IN THE THREAD (2026-11-02): a ROOT card the thread's asset takes
// there (tacbft_support_fnc_threadCards - a CAS REQUEST answering FURTHER
// TASKING?, a LIFT REQUEST answering HOLD, RTB OR NEXT LIFT?) is a tile that
// opens the composer on that card, filed into the thread (FUNC(taskInThread)),
// and a card on + TEMPLATE - to the thread's issuer, whose job it is.
#define QUICK_KIND_ROOT "root"
#define QUICK_TASK "task"
#define TASK_IN_THREAD_NOTE "IN THREAD %1 - A NEW TASK FOR %2"
#define TASK_NOT_TAKEN "%1 cannot go into this thread."
// THE ASSET'S WORDS ARE THE ASSET'S (2026-11-02, FUNC(threadLegal),
// FUNC(readerQuickTiles)): ROGER, WILCO, ON TASK, CANTCO
// (tacbft_support_fnc_assetCard) are never offered to the man who asked for
// the support, nor to anyone in a thread an AI asset answers (the asset files
// them; the server refuses them from a player - tacbft_support_fnc_srvThreadCard).
// A thread in one of these is over: nothing is offered in it.
#define THREAD_OVER_STATES ["CLOSED", "ABORTED"]
// What a tile does when pressed: files its card, opens it in the composer (a
// required line is left), opens the distance pick, closes it, or sends its
// words as free text.
#define QUICK_FILE "file"
#define QUICK_OPEN "open"
#define QUICK_PICK "pick"
#define QUICK_BACK "back"
#define QUICK_PHRASE "phrase"
// MY GRID (user, 2026-12-24): the first quick reply, and its words (FUNC(myGrid)).
#define QUICK_GRID "grid"
#define QUICK_GRID_WORD "MY GRID"
#define MY_GRID_TEXT "MY GRID %1"
// ADJUST is four tiles, one per correction; each opens the distance pick and
// a distance files the `adjust` card in that one press. Line titles are the
// field keys' stems (tacbft_support_fnc_builtinReplies).
#define QUICK_ADJUST "adjust"
#define QUICK_ADJUST_DIR_LINE "Direction"
#define QUICK_ADJUST_DIST_LINE "Distance"
#define QUICK_ADJUST_DIRS ["ADD", "DROP", "LEFT", "RIGHT"]
#define QUICK_ADJUST_METRES [25, 50, 100, 200, 400]
#define QUICK_BACK_WORD "BACK"
// The asset's `prompt` card (doc 7): what it asks, and the reply ids it
// offers as the answers, comma-separated.
#define QUICK_PROMPT "prompt"
#define QUICK_PROMPT_TEXT "Text"
#define QUICK_PROMPT_ANSWERS "Answers"
#define QUICK_ANSWER_SEP ","
// QUICK ANSWERS ON THE PHONE (user, 2026-11-06: "the 6-9 are for fast replys
// with out opening the tablet, the choice should be displayed on the phone till
// answered"). A support question waiting for this player - an asset's `prompt`
// (FUNC(askTraffic), FUNC(askLocal)) - is put on the walking view with its
// answers on the device keys F1-F4 (numpad 1-4), ASK_KEYS a page, Shift + up /
// down paging (2026-12-06). FLASH first, then the newest; answering shows the
// next. It stays until an answer comes back into the thread, a newer question
// replaces it, or the thread is over (ASK_OVER_STATES).
#define ASK_KEYS 4
// The page keys' indices, as tacbft_devices passes them (its KEY_INDEX_UP /
// KEY_INDEX_DOWN): Shift + up / down.
#define ASK_KEY_PAGE_UP 6
#define ASK_KEY_PAGE_DOWN 7
// A YES / NO QUESTION (user, 2026-12-06: "any yes no questions has a pop up
// saying < f9 yes, > f10 no"): one with two answers, on the device arrows -
// LEFT the first, RIGHT the second - and a popup that names the keys as bound
// (FUNC(askChanged)). The marks are the arrows' when the devices are absent.
#define ASK_YES_NO 2
#define ASK_YES_NO_TITLE "QUESTION"
#define ASK_YES_NO_FORMAT "%1   < %2 %3   > %4 %5"
#define ASK_LEFT_MARK "LEFT"
#define ASK_RIGHT_MARK "RIGHT"
#define ASK_OVER_STATES ["CLOSED", "ABORTED", "DECLINED"]
// How long a press reads SENT on the strip when nothing comes back to clear it
// (a crew's question, which nobody answers on this machine).
#define ASK_SENT_S 4
// A HUMAN CREW ASKS THE SAME QUESTIONS (user, 2026-11-06: "quick replays for
// human units to ask the same questions"; chose the step list by type). A
// player crew a support card was addressed to (its P:<uid> box) gets, while no
// question waits for him, the questions of the card's type on the keys, in flow
// order: [root cards, [[word on the key, text, answers, card], ...]]. Card ""
// files the `prompt` card with the text and the answers - the requester's
// phone then puts them on his keys; a card id files that card (SHOT, IN).
// The texts are the AI assets' own (support, support_air, support_fires).
// ALL IN? (user, 2026-12-24): a crew's question to every passenger aboard, the
// first answer settles it for all and pops on the crew's devices
// (FUNC(srvAllIn), FUNC(allInShow), FUNC(allInRadial)). Only in a vehicle with
// more than ALL_IN_SEATS_OVER passenger seats (FUNC(allInSeats)). The answers
// are the support cards' ids; the words go on F7 / F8; the colours are the
// popup's - ALL IN done, ABORT bad. Unanswered, it goes after ALL_IN_WAIT s.
#define ALL_IN_WORD "ALL IN?"
#define ALL_IN_TEXT "TROOP LOAD - ALL IN?"
#define ALL_IN_ID "allin"
#define ALL_IN_ANSWERS ["allin", "abort"]
#define ALL_IN_WORDS ["ALL IN", "ABORT"]
#define ALL_IN_SEATS_OVER 3
#define ALL_IN_WAIT 120
#define ALL_IN_RADIAL_ORDER 40
// The server's machine, for remoteExecCall (FUNC(srvAllIn)).
#define SERVER_OWNER 2
#define ALL_IN_GOOD SWATCH_GREEN
#define ALL_IN_BAD RADIAL_BAD
#define ASK_CREW_ALLIN [ALL_IN_WORD, ALL_IN_TEXT, "allin,abort", ""]
#define ASK_CREW_SMOKE ["POP SMOKE", "1 MIN OUT - POP SMOKE", "", ""]
#define ASK_CREW_SEEN ["SMOKE OK?", "I SEE SMOKE - CORRECT?", "correct,wrong", ""]
#define ASK_CREW_CLEARED ["CLEARED?", "READY TO LAND - CLEARED?", "clearedland,continueapp,goaround,abort", ""]
// STATE INTENTIONS (2026-11-09): after an ABORT, the asset asks what next.
#define ASK_CREW_INTENTIONS ["INTENTIONS?", "STATE INTENTIONS", "move,hold,frago,rtb", ""]
#define ASK_CREW_QUESTIONS [ \
    [["pickup"], [["INSERTION?", "ON DECK AT PICKUP, SHUT DOWN - SEND THE INSERTION", "hlz,rtb", ""], ASK_CREW_ALLIN]], \
    [["hlz"], [ASK_CREW_SMOKE,["LZ STATUS?", "LZ STATUS?", "cold,hot", ""], ASK_CREW_SEEN, ASK_CREW_CLEARED, ASK_CREW_ALLIN, ["PAX OFF?", "WHEELS DOWN - PAX OFF?", "paxoff,hold", ""], ASK_CREW_INTENTIONS]], \
    [["extract"], [["READY?", "ON STATION - READY FOR EXTRACTION", "extractnow,abort", ""], ASK_CREW_SMOKE, ["LZ STATUS?", "LZ STATUS?", "cold,hot", ""], ASK_CREW_SEEN, ASK_CREW_CLEARED, ["ALL IN?", "TROOP LOAD - ALL IN?", "allin,goaround,abort", ""], ASK_CREW_INTENTIONS]], \
    [["casevac"], [ASK_CREW_SMOKE, ASK_CREW_SEEN, ASK_CREW_CLEARED, ["DEST?", "PATIENTS ABOARD - DESTINATION?", "move", ""], ASK_CREW_INTENTIONS]], \
    [["airdrop", "resupply"], [ASK_CREW_SMOKE, ["RECEIPT?", "PACKAGE AWAY - CONFIRM RECEIPT", "received,notfound", ""]]], \
    [["callforfire", "cffpolar", "cffshift"], [["SHOT", "", "", "shot"], ["SPLASH", "", "", "splash"], ["ADJUST?", "ADJUST?", "adjust,ffe,close", ""], ["COMPLETE", "ROUNDS COMPLETE - REQUEST BDA", "bda,record,repeat,close", ""], ["EOM?", "END OF MISSION?", "close,record,repeat", ""]]], \
    [["cas", "onstation"], [["IN", "", "", "in"], ["CLEARED?", "AWAITING CLEARED HOT", "clearedhot,continue,abort", ""], ["OFF / BDA", "OFF - REQUEST BDA", "bda,cas", ""], ["TASKING?", "FURTHER TASKING?", "cas,move,rtb,close", ""], ["BINGO", "BINGO IN 2 MIN", "rtb,close", ""], ASK_CREW_INTENTIONS]], \
    [["jump"], [["BOARD?", "ON STATION - SEND BOARD WHEN READY", "board,abort", ""], ["GO?", "MEN STILL ABOARD - HOLDING OVER THE DZ", "go,nodrop", ""], ["RED LIGHT", "", "", "redlight"], ["GREEN LIGHT", "", "", "greenlight"]]], \
    [["qrf"], [["LINKED UP?", "SQUAD DOWN - LINKED UP?", "received,close", ""]]] \
]
// What the strip says - FUNC(askView) hands these to the walking view.
#define ASK_MODE_ANSWER "answer"
#define ASK_MODE_CREW "crew"
#define ASK_CREW_ACT "crew"
// A choice of this machine's own on the same strip (FUNC(askChoice)): the
// ECOTI building mark's colour. Its key in GVAR(asks) never looks like a
// thread id.
#define ASK_MODE_LOCAL "local"
// The picked thread's replies, put on the keys from the walking MSG page
// (FUNC(askThread), DESIGN_OS.md 9a): the tablet's quick tiles for that
// thread (FUNC(readerQuickTiles)), the acts the keys can do. One reply, then
// the strip comes down.
#define ASK_MODE_THREAD "thread"
#define ASK_THREAD_WHO "REPLY"
// A thread's quick replies on the keys: the cards, MY GRID and the player's
// own phrases (WAIT ONE, SMOKE OUT; user, 2026-12-24: "the only quick
// response you gave me for medevac was close").
// A card's quick replies per side (CfgTacbftReplies.hpp, FUNC(replyList)).
#define REPLY_CONFIG "CfgTacbftReplies"
#define REPLY_SENDER "sender"
#define REPLY_RECEIVER "receiver"
#define ASK_THREAD_ACTS [QUICK_GRID, QUICK_FILE, QUICK_OPEN, QUICK_TASK, QUICK_PHRASE]
#define ASK_LOCAL_ACT "local"
#define ASK_LOCAL_PREFIX "local:"
// AFTER CONTACT, A SITREP (user, 2026-11-02: "after contact a sitrep should be
// sent"). A TIC thread - its root card carries the template's `broadcast` flag
// CONTACT_BROADCAST - offers SEND SITREP first on its row to the TIC's sender
// and his squad leader (FUNC(readerQuickTiles)); the tile opens the deck's
// SITREP card in the composer, in the thread (FUNC(sitrepAfterTic)). Line
// titles are the field keys' stems. A deck whose SITREP is still a root card
// cannot file it in a thread: a new SITREP thread goes to the TIC's net, the
// TIC named in its REMARKS and on the line beside SEND.
#define QUICK_SITREP "sitrep"
#define SITREP_CARD "sitrep"
#define SITREP_TILE_WORD "SEND SITREP"
#define SITREP_LOCATION_LINE "Location"
#define SITREP_REMARKS_LINE "Remarks"
#define SITREP_NO_CARD "The deck has no SITREP card."
#define SITREP_AFTER_TIC "SITREP AFTER TIC %1 - THREAD %2"
#define SITREP_OWN_THREAD "THE DECK'S SITREP OPENS ITS OWN THREAD - THE TIC IS IN REMARKS"
// The sender's watch for the contact ending (FUNC(contactArm)): no new TIC from
// his group (one anchored within CONTACT_NEAR_M of one of his men) and none of
// CONTACT_EVENTS on his group's units for CONTACT_QUIET_S seconds, then
// CONTACT_PROMPT upper right and as the kicker of the TIC thread's row. A
// thread in a CONTACT_CLOSED state ends the watch.
#define CONTACT_BROADCAST "tic"
#define CONTACT_QUIET_S 180
#define CONTACT_NEAR_M 300
#define CONTACT_EVENTS ["FiredMan", "FiredNear", "Hit", "Suppressed"]
#define CONTACT_CLOSED ["CLOSED", "ABORTED"]
#define CONTACT_PROMPT "CONTACT OVER? SEND SITREP"
#define CONTACT_PROMPT_TEXT "TIC %1 - TAC//MSG, the TIC thread: SEND SITREP"
// A FILED CARD READS IN ONE COLUMN (FUNC(readerKv), FUNC(readerKvRows); user,
// 2026-11-02: "the 2 column view in the message history is hard to read").
// tacbft_tacpad_apps_fnc_kvRow's layout, which this addon cannot call: the label
// column is its longest label plus READER_KV_GAP_PX, at most READER_KV_LABEL_MAX
// of the width; values at the tile detail size, never smaller (review
// 2026-11-01, R1). A value taller than READER_KV_WRAP_K of its line wraps
// beside its label and is drawn under it across the width instead, the label
// READER_KV_UNDER_PX over it; READER_KV_AIR_PX between rows.
#define READER_KV_VALUE_SIZE READER_BODY_SIZE
#define READER_KV_GAP_PX 10
#define READER_KV_LABEL_MAX 0.4
#define READER_KV_WRAP_K 1.5
#define READER_KV_UNDER_PX 2
#define READER_KV_AIR_PX 10
// How a line's answers are joined, the word a ticked box with no prefix reads
// as, and the strings a box filled as text counts as ticked by (as
// tacbft_messaging_fnc_render reads them). A root card's line is numbered
// unless its label carries its own number - a digit first ("1. SITUATION") or
// the word READER_KV_LINE_WORD ("LINE 1 - PICK-UP SITE").
#define READER_KV_JOIN ", "
#define READER_KV_YES "YES"
#define READER_KV_TICKED ["true", "yes", "x", "1"]
#define READER_KV_DIGITS ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
#define READER_KV_LINE_WORD "LINE"
// The close button and each header button, as a fraction of the detail pane.
#define READER_HEAD_BTN_W 0.13
// The FLASH banner: its width as a fraction of the view it covers, and the snooze.
#define READER_FLASH_W 0.62
#define READER_FLASH_SNOOZE 60
// Enter on the main keyboard and on the keypad, which apply the filter.
#define READER_KEY_ENTER 28
#define READER_KEY_NUM_ENTER 156
// A sub-net on the rail (FIRES.cas) is drawn under its parent, its own name
// indented this many PAD steps (tablet review 2026-11-01, 3.1).
#define READER_SUBNET_INDENT 4
// The subscribe box beside a named net (FUNC(readerRail), 2026-12-24): its
// height of the row, and the tick's inset of the box on each side.
#define READER_SUB_BOX_K 0.45
#define READER_SUB_TICK_K 0.25
#define READER_SUBNET_SEP "."

// THE TO PICKER'S SUPPORT GROUP (docs/DESIGN_SUPPORT_MESSAGING.md 6.1, build
// step 2, 2026-11-01). The assets' rows are asked when the picker opens and
// again every TO_SUPPORT_POLL seconds while it is up - the board's own poll -
// and never per frame; a redraw inside that time reuses them. Values are
// never drawn smaller than the tile band's detail size (review 2026-11-01,
// R1); the call sign takes this share of a row, its state and ETA the rest.
#define TO_SUPPORT_POLL 2
// A support card's footprint on the map is checked this often (s) while it
// stands, and taken off once the composer is gone (FUNC(composeFireTick),
// 2026-11-02).
#define COMPOSE_FIRE_POLL 1
#define TO_SUPPORT_SEP " - "
#define TO_SUPPORT_NAME_W 0.4
#define TO_SECS_PER_MIN 60
#define TO_VALUE_SIZE TEXT_BODY

// @ MENTIONS OF SUPPORT ASSETS (user, 2026-11-01: "want to use an @[unit] to
// enable ai support units"). The CC line's @ list offers the assets as well
// (FUNC(composeCcDrop)), CC_DROP_ROWS deep, assets first; the name column
// takes CC_DROP_NAME_K of a target row and TO_SUPPORT_NAME_W of an asset's.
// A mention addresses the asset and opens its card (FUNC(composeMention)).
#define CC_DROP_ROWS 6
#define CC_DROP_NAME_K 0.68
#define CC_DROP_GAP_K 0.02
// Typed text the new card has no line for: the first text value with no home
// moves into the card's empty REMARKS line (line titles are field keys);
// anything else asks first (FUNC(composeMentionAsk)), SWITCH and KEEP a share
// of the pane each.
#define MENTION_NOTE_LINE "REMARKS"
#define MENTION_TEXT_TYPES ["text", "textarea"]
#define MENTION_ASK_BTN_K 0.15
// The status line beside SEND, when the deck has no card for the asset's type.
#define MENTION_NO_CARD "THE DECK HAS NO %1 CARD - CARD KEPT"
// A card the asset's type takes is kept on a mention (user, 2026-11-02: "on
// station is not a fire mission"): a mentioned row's field 10 lists them.
#define MENTION_ROW_CARDS 10

// WHY A SEND WENT NOWHERE (user, 2026-11-02: "arty never replied"). A refused
// SEND reads this beside SEND (EFUNC(messaging,submit) says it upper right and
// in the RPT); a support card sent with no asset on TO is filed on a net that
// no AI answers - said upper right and in the RPT (FUNC(composeSend)).
#define NOT_SENT_LINE "NOT SENT - %1"
#define NO_ASSET_TITLE "NO ASSET ADDRESSED"
#define NO_ASSET_TEXT "%1 sent - no support asset on TO, no AI answers it. @ the asset."

// LETTER TRACKING IS FOR SHORT LABELS ONLY (tablet review 2026-11-01, 2.3):
// column heads and section titles of this many characters or fewer. A longer
// line asked to be tracked is drawn untracked - FUNC(retext) and
// FUNC(chipWidth) both hold to it, so a chip is sized as it is drawn.
#define TRACK_MAX_CHARS 12
// A fitted line (FUNC(retext)): the words may fill their box less the control's
// own side margins (TEXT_SIDES), in a box too small for that this share of it;
// the smallest a label of up to
// TEXT_FIT_LABEL_CHARS letters is set against the one size, and how a line that
// is still too wide ends. TEXT_FIT_ROUND allows for the ratio's rounding.
// TEXT_FIT_SPARE: the engine draws a line a little wider than it measures it, and
// a line that only just fits wraps (user, 2026-12-13: "text wrapping issues").
#define TEXT_FIT_BOX_K 0.5
#define TEXT_FIT_SPARE 0.95
#define TEXT_FIT_MIN_K 0.6
#define TEXT_FIT_LABEL_CHARS 28
#define TEXT_FIT_CUT ".."
#define TEXT_FIT_ROUND 1.001
// Air in a box measured for its words (FUNC(textWidth)).
#define TEXT_WIDTH_SLACK 1.02

// AN APP ON A DEVICE TAKES THE WHOLE MAP AREA (user, 2026-10-21: "apps should
// be more full screen"). The device's own rows - bar, tiles, nets - stay, and
// the app fills everything between them, edge to edge. On the vanilla map the
// app keeps the size it asked for.
#define APP_DEVICE_FILL 1
// The TAC//MSG reader's share of the vanilla map's screen, where it is a dialog.
#define READER_FILL_W 0.97
#define READER_FILL_H 0.90

// A GRID PICKED FROM A MAP MARKER keeps the marker's name (user, 2026-11-05: "if
// a marker was used keep the name of the marker in the message along with the
// grid"): the position stays the field's value - every reader of a position
// is untouched - and the name rides beside it under the field's key + this
// suffix. Written by tacpad's composer, read by messaging's render / subject /
// srvForward and tacpad's readerKvRows. The same word in both addons.
#define MARKER_NAME_SUFFIX "#marker"

// --- The message templates (docs/DESIGN_MESSAGE_TEMPLATES.md, 2026-11-09) ----
// An AI asset's mailbox (the support core's SUPPORT_BOX_PREFIX): a thread with
// one among its boxes is an asset's thread (FUNC(threadLegal)).
#define SUPPORT_BOX_PREFIX "B:SUPPORT:"
// A TIC, SALUTE or MIST thread hosts a support request (rule 3, decision 4):
// the starters offered in one, filed into it with the asset on the TO line
// (FUNC(starterInReport)). The support core's REPORT_HOSTS and PIN_CARDS.
#define REPORT_HOSTS ["tic", "contactrep", "mist"]
#define REPORT_STARTERS ["cas", "onstation", "callforfire", "cffpolar", "cffshift", "pickup", "hlz", "extract", "casevac", "airdrop", "resupply", "qrf", "jump"]
// What is filled in from the report: a TIC's LOCATION and a SALUTE's L into
// the request's own anchor field; a MIST, into a CASEVAC's REMARKS.
#define REPORT_POINT_KEYS [["tic", "Location.A"], ["contactrep", "L.A"]]
#define REPORT_MIST "mist"
#define REPORT_MIST_CARD "casevac"
#define REPORT_MIST_REMARKS "Remarks.A"
#define REPORT_MIST_SEP " / "
#define REPORT_NOTE "IN THREAD %1 - %2 TO THE ASSET ON THE TO LINE"
#define REPORT_NO_ASSET "PICK THE SUPPORT ASSET ON THE TO LINE"
// REAL WORLD / SIMPLE (2026-11-09): the composer's switch over a card with a
// short form - the template's shortKeys (EFUNC(messaging,registerTemplate)) -
// worded as TAC//PAC words the unit's option. Seeded each time a card opens
// (FUNC(composeShortDefault)) from the setting Message templates
// (EGVAR(messaging,templateSet)), or the unit's TAC//PAC option where a PAC sets
// one (PAC_TEMPLATE_FORM_VAR, "simple" or "real").
#define SHORT_WORD "SIMPLE"
#define STD_WORD "REAL WORLD"
#define SHORT_SWITCH_W 0.3
#define FORM_SIMPLE "simple"
#define TEMPLATE_SET_SHORT "short"
#define PAC_TEMPLATE_FORM_VAR "tacbft_pac_templateForm"
// A line holding a required field says so on its head (2026-11-09).
#define CARD_REQ_WORD "REQ"
// FRAGO (2026-11-09): the order's card reopened with its last values (the
// messaging FRAGO_* keys), its title, the REASON box, and what marks a changed
// line.
#define FRAGO_ID "frago"
#define FRAGO_CARD_KEY "Card.A"
#define FRAGO_REASON_KEY "Reason.A"
#define FRAGO_WAS "#was"
#define FRAGO_TITLE "FRAGO: %1"
#define FRAGO_REASON_LABEL "REASON"
#define FRAGO_REASON_HINT "Why it changes - optional"
#define FRAGO_CHANGED "CHANGED"
#define FRAGO_NO_ORDER "THIS THREAD HAS NO ORDER TO CHANGE"
#define FRAGO_NOTHING "NOTHING CHANGED"
#define FRAGO_NOTE "FRAGO IN THREAD %1 - ONLY THE CHANGED LINES ARE SENT"
// A FRAGO on a thread not fetched yet waits this long for it (FUNC(composeFrago)).
#define FRAGO_FETCH_WAIT 5
// THE CAS 9-LINE'S GAME-FILLED LINES (2026-11-09, FUNC(autoCas)): the IP and
// the target keys they are worked out from, and the eight compass words.
#define CAS_IP_KEY "Line1.A"
#define CAS_TARGET_KEY "Line6.A"
#define CAS_COMPASS ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
#define CAS_COMPASS_STEP 45
#define CAS_DEGREES_FORMAT "%1 DEG"
#define CAS_METRES_FORMAT "%1 M"
#define CAS_FRIENDLIES_FORMAT "%1 %2 M"

// THE RADIO BOARD (FUNC(radioBoard), DESIGN_OS.md 7.0b): its size where it is
// not a pane, the share of the body its rows take (the rest is the scrollbar),
// its columns in design units, the box's type size against its height, how
// often it is read again, and how long after a press it is drawn again.
// Wider for the channel buttons (user, 2026-12-22: "make the window wider").
#define RADIO_APP_W 0.66
#define RADIO_APP_H 0.8
// The game's scroll bar (FUNC(scrollW)): its width when the config gives none, and
// the air beside it.
#define SCROLL_BAR_W 0.021
#define SCROLL_AIR_K 1.2
#define RADIO_DESIGN_W 1000
#define RADIO_KIND_U 70
#define RADIO_BOX_U 240
#define RADIO_SET_U 130
#define RADIO_WORD_U 170
#define RADIO_STEP_U 80
#define RADIO_VALUE_U 150
#define RADIO_LOAD_U 130
#define RADIO_DROP_U 170
#define RADIO_GAP_U 12
#define RADIO_REFRESH_S 1
#define RADIO_REDRAW_S 0.1
// The engine's control type of an edit box (CT_EDIT).
#define RADIO_CT_EDIT 2
// Its words.
#define RADIO_SET_WORD "SET"
#define RADIO_LOCKED_WORD "ADMINS SET THIS"
#define RADIO_LOCKED_NOTE "The radio plan is set. Only an admin may change a frequency."
#define RADIO_CHANNEL_WORD "CHANNEL"
#define RADIO_VOLUME_WORD "VOLUME"
#define RADIO_SECOND_WORD "2ND CH"
#define RADIO_SAVE_WORD "SAVE"
#define RADIO_DROP_WORD "DELETE"
#define RADIO_FREQ_TIP "A frequency in MHz, then SET or Enter."
#define RADIO_CHANNEL_TIP "A channel number, then Enter."
#define RADIO_SETUP_TIP "A name for this setup, then SAVE or Enter."
#define RADIO_EARS [["L", RADIO_EAR_LEFT], ["BOTH", RADIO_EAR_BOTH], ["R", RADIO_EAR_RIGHT]]
// The saved setups: how many, how long a name, the one the board keeps itself.
#define RADIO_SETUPS_MAX 12
#define RADIO_SETUP_NAME_MAX 20
#define RADIO_SETUP_LAST "LAST"
#define RADIO_SETUPS_FULL "%1 setups are saved already. Delete one first."
#define RADIO_SETUP_LOADED "Setup %1: %2 radio(s) set."
#define RADIO_SETUP_NO_MATCH "Setup %1: none of its radios are carried."
#define RADIO_ACT_SAVE "save"
#define RADIO_ACT_DROP "drop"
// THE SETUP LIST (user, 2026-12-22: a drop-down, LOAD to apply): the mission's
// DEFAULT and presaves (tacbft_common_fnc_radioLayoutPick), then the player's
// own setups. An item's key is its kind's mark and its id or name.
#define RADIO_ACT_LIST "list"
#define RADIO_ACT_PICK "pick"
#define RADIO_ACT_APPLY "apply"
#define RADIO_KEY_LAYOUT "L:"
#define RADIO_KEY_SETUP "S:"
#define RADIO_SETUP_WORD "SETUP"
#define RADIO_LOAD_WORD "LOAD"
#define RADIO_LIST_FORMAT "%1   %2"
#define RADIO_LIST_ARROW (toString [9660])
// The channel buttons across the top of a radio, at most this many a row.
#define RADIO_CHANNELS_ROW 9

// ---- THE RADIAL MENU (docs/new/PLAN_ATAK_STYLE.md, build step 2) ----------
// A ring of actions on a point of the map or on what lies there - a track, a
// drawing, a measure. Held left click opens it (A3: right-click too, once a
// test shows it is free with ACE and the host mods). Who fills it: target
// providers say what is under the press, item providers what can be done with
// it (FUNC(registerRadial)); other mods hook in the same way.
// The hold: this long, the mouse kept within this many pixels.
#define RADIAL_HOLD_S 0.45
#define RADIAL_MOVE_PX 6
// A tap is not a tap this soon after the radial opened or closed (the press
// that opened it is still being released).
#define RADIAL_SETTLE_S 0.35
// THE WHEEL (user, 2026-12-24: "get rid of that menu and replace it with a
// radial", the ATAK tap wheel): a dark ring round the press cut in one segment
// an item, one white icon a segment, no words. This many segments a page, the
// last becoming MORE when there are more. Its outer and inner radius, an
// icon's size, the slack round the ring a press still counts on it, and the
// mark on the press, in screen pixels at UI scale 1. tools/gen_radial_art.py
// reads the radii and the count to draw the ring: re-run it after a change.
#define RADIAL_RING_MAX 8
#define RADIAL_OUTER_PX 112
#define RADIAL_INNER_PX 52
#define RADIAL_ICON_PX 26
#define RADIAL_SLACK_PX 8
#define RADIAL_MARK_PX 10
// The art (tools/gen_radial_art.py): ring_<n> is the ring in n segments,
// segment 0 centred at the top and the rest clockwise; hi_<n>_<i> lights
// segment i of n under the mouse.
#define RADIAL_ART_DIR QPATHTOF(data\radial)
#define RADIAL_RING_FILE "%1\ring_%2_ca.paa"
#define RADIAL_LIT_FILE "%1\hi_%2_%3_ca.paa"
#define RADIAL_ICON_FILE "%1\%2_ca.paa"
// An item's icon by its label, when the item names none (its 5th element);
// with neither, RADIAL_ICON_GENERIC. The icons are the device keys' and the
// draw bar's drawings where one fits (art/key_icons, art/bar_icons), the rest
// the radial's own (art/radial/icons).
#define RADIAL_ICONS [["RANGE LINE FROM ME", "rb"], ["RANGE LINE", "rb"], ["NAV TO", "nav"], ["ADD TO NAV", "nav_add"], ["POINT HERE", "point"], ["DROP HERE", "drop"], ["ADD MEASURE HERE", "c2"], ["CONTROL", "c2"], ["EDIT", "draw"], ["DELETE", "clear"], ["CLEAR", "clear"], ["CALL FOR FIRE", "arty"], ["FIRE MISSION HERE", "arty"], ["MEDEVAC", "medic"], ["MEDIC", "medic"], ["TEMPLATE", "template"], [RADIAL_DETAILS, "details"], [RADIAL_MORE, "more"], [READER_MSG_ABOUT, "msg"], ["MESSAGE", "msg"], ["TUNE RADIO", "radio"], ["SET WAYPOINT", "waypoint"], ["SET PATH", "route"], ["LOCK", "lock"], ["MARKER", "marker"], ["TARGET NUMBER", "number"], ["CAS", "cas"], ["SEND AS LZ", "lz"], ["RANGE CARD FROM HERE", "rangecard"], ["SQUAD", "squad"], ["CAMERA HERE", "camera"], ["CALL", "call"]]
#define RADIAL_ICON_GENERIC "generic"
// The wheel's own colours, the same on every scheme, as ATAK's: white icons
// on the dark ring, a disabled one faded to this, a destructive one (DELETE)
// in the bad colour - the icon only, red means bad.
#define RADIAL_ICON_COLOUR [1, 1, 1, 1]
#define RADIAL_OFF_ALPHA 0.3
#define RADIAL_BAD [0.898, 0.224, 0.208, 1]
// THE TAPPED-POINT BOX, top right of the map (left when the ring is under
// it): what was pressed, its grid, height and range and bearing from me, the
// provider's own lines, then the name of the segment under the mouse; as wide
// as its longest line and a row one line high, at the one text size
// (FUNC(radialOpen)). The gap from the map's edge and inside it, screen pixels.
#define RADIAL_GAP_PX 12
#define RADIAL_BOX_COLOUR [0, 0, 0, 0.72]
#define RADIAL_BOX_INK [0.95, 0.95, 0.95, 1]
#define RADIAL_BOX_DIM [0.68, 0.68, 0.68, 1]
#define RADIAL_BOX_RULE [1, 1, 1, 0.25]
#define RADIAL_TEXT TEXT_BODY
#define RADIAL_POINT_NAME "POINT"
// The box of what the mouse is on is drawn again at most this often, seconds (FUNC(pointBox)).
#define POINT_BOX_S 0.15
// THE COMPASS (FUNC(compass), FUNC(compassTick); user, 2026-12-24: "just a
// simple arrow, no big box"; "a compass that always points north depending on
// where I turn"): a needle this many text lines tall (tools/gen_compass_art.py),
// turned to north from where you face; dark by day, white at night by default
// (tacbft_tacpad_compassDay / compassNight), night under this sunOrMoon.
#define COMPASS_TEXT_K 1.6
// What FUNC(textAt) measures a line's text height on.
#define TEXT_AT_SAMPLE "0"
#define COMPASS_ARROW QPATHTOF(data\compass_needle_ca.paa)
#define COMPASS_DEGREES 360
#define COMPASS_DAY_RGBA [0.08, 0.08, 0.08, 1]
#define COMPASS_NIGHT_RGBA [1, 1, 1, 1]
#define COMPASS_NIGHT_SUN 0.5
#define RADIAL_GRID_FORMAT "GRID %1"
#define RADIAL_MSL_FORMAT "%1 M MSL"
#define RADIAL_RB_FORMAT "%1 M   %2%3 FROM ME"
#define RADIAL_DEG (toString [176])
#define RADIAL_BEARING_DIGITS 3
// The name row with nothing under the mouse: how many actions, and the page.
#define RADIAL_COUNT_FORMAT "%1 ACTIONS"
#define RADIAL_PAGE_FORMAT "%1 ACTIONS   PAGE %2/%3"
#define RADIAL_LINE_GRID "GRID"
#define RADIAL_MORE "MORE"
// Pairs a page of the wheel never splits, by label: the second always next to
// the first (user, 2026-12-24: "Why isn't that button next to the nav too?").
#define RADIAL_TOGETHER [["NAV TO", "ADD TO NAV"]]
// AN ITEM'S CHOICES (FUNC(radialSub)): a row is the box's row this many times
// over; the list goes to the side of the segment when the segment's direction
// is more than this (its cosine or sine) to that side, else it is centred.
#define RADIAL_SUB_ROW_K 1.4
#define RADIAL_SUB_SIDE 0.3
// MSG ABOUT's choices (FUNC(readerRadialItems); user, 2026-12-24: "Call for
// Fire, CAS, LZ ... some kind of app that we can define what template is being
// sent"; "I'm in an aircraft. I should have radial menu choices that work for
// me"): by seat (FUNC(radialSeat)), these cards by id, each named by its own
// title and opened with its location line on the point (the card's anchor) -
// only those the deck has; then the plain message pinned there, then the card
// picker on the point. Aircrew report what they see (SALUTE), the strike's
// result (BDA) and themselves (CHECK-IN); the ground asks for fire, CAS, an LZ
// and a CASEVAC (user, 2026-12-24: "there should be a CASEVAC option too").
#define RADIAL_MSG_CARDS [ \
    [RADIAL_SEAT_FOOT, ["callforfire", "cas", "hlz", "casevac"]], \
    [RADIAL_SEAT_CREW, ["callforfire", "cas", "hlz", "casevac"]], \
    [RADIAL_SEAT_AIR, ["contactrep", "bda", "checkin"]] \
]
#define RADIAL_MSG_PLAIN "MESSAGE"
#define RADIAL_MSG_OTHER "OTHER CARD"
// What the press landed on when no target provider claimed it.
#define RADIAL_KIND_POINT "point"
// A provider's place in the order when it gives none; lower asks first.
#define RADIAL_ORDER_DEFAULT 50
// The radial item that opens a host's details drawer (FUNC(radialItems)).
#define RADIAL_DETAILS "DETAILS"
// HOVER HELP (user, 2026-12-24: "mouse over a button for 2 seconds ... pop up
// helper text"; icons the same): the wait, the line's look and place
// (FUNC(helpShow)), and the radial actions' help by label (FUNC(radialHover)).
#define HELP_WAIT 2
// The reader's every-net view (GVAR(readerNet)).
#define READER_NET_ALL "ALL"
// A reader row: its priority chip's share of a row, and the whole entry's in
// rows (FUNC(readerRow), FUNC(readerList)).
#define READER_CHIP_K 0.75
// The pane kind the radial's box asks a host for, to sit under its top row
// (FUNC(radialOpen)).
#define RADIAL_BOX_PANE "side"
#define READER_ENTRY_K 3.5
// RADIAL BY SITUATION (user, 2026-12-24; vehicle crew keep FIRE MISSION
// HERE): the actions each seat does not get (FUNC(radialSeat),
// FUNC(radialItems)). An action not named here - another mod's - shows in all.
#define RADIAL_SEAT_FOOT "foot"
#define RADIAL_SEAT_CREW "crew"
#define RADIAL_SEAT_AIR "air"
#define RADIAL_SEAT_HIDE [ \
    [RADIAL_SEAT_FOOT, ["CAMERA HERE"]], \
    [RADIAL_SEAT_CREW, ["CAMERA HERE", "MEDEVAC", "MEDIC", "SQUAD", "TEMPLATE", "CONTROL", "ADD MEASURE HERE"]], \
    [RADIAL_SEAT_AIR, ["DROP HERE", "ADD MEASURE HERE", "CONTROL", "CALL FOR FIRE", "CAS", "FIRE MISSION HERE", "MEDEVAC", "MEDIC", "TEMPLATE", "SQUAD"]] \
]
// RADIAL BY STATE: the actions left out for a seat and what was pressed -
// "point" (the map), "track" (a unit, a vehicle, a runway or helipad), "draw"
// (a drawing, a measure or a mark) - keyed "<seat>/<kind>" (FUNC(radialItems)),
// on top of RADIAL_SEAT_HIDE. Empty until the user's picks are in.
#define RADIAL_STATE_KEY "%1/%2"
#define RADIAL_STATE_HIDE [ \
    ["foot/point", []], ["foot/track", []], ["foot/draw", []], \
    ["crew/point", []], ["crew/track", []], ["crew/draw", []], \
    ["air/point", []], ["air/track", []], ["air/draw", []] \
]
#define HELP_PAD_PX 6
#define HELP_OFFSET_PX 18
#define HELP_MAX_W 0.4
#define HELP_GROUND [0, 0, 0, 0.85]
#define HELP_INK [0.95, 0.95, 0.95, 1]
#define RADIAL_HELP [ \
    ["NAV TO", "Route to here. NAV shows range, bearing and ETA."], \
    ["ADD TO NAV", "Adds this point to the end of your route."], \
    ["RANGE LINE FROM ME", "A line from you to here, with range and bearing."], \
    ["POINT HERE", "A pointer your squad sees here for a few seconds."], \
    ["DROP HERE", "Drops your quick mark here."], \
    ["ADD MEASURE HERE", "Puts a control measure here."], \
    ["EDIT", "Changes this drawing."], \
    ["CONTROL", "Makes this drawing a control measure."], \
    ["CALL FOR FIRE", "A call for fire card on this mark's grid."], \
    ["MEDEVAC", "A 9-line MEDEVAC card on this mark's grid."], \
    ["TEMPLATE", "Pick a message card; it takes this mark's grid."], \
    ["DELETE", "Removes this drawing."], \
    ["FIRE MISSION HERE", "Starts a fire mission on this point in ARTY."], \
    ["MEDIC", "Opens this man in MEDIC."], \
    ["RANGE CARD FROM HERE", "Makes a range card from this point."], \
    ["SQUAD", "Opens this man in SQUAD."], \
    ["CALL", "Calls this player."], \
    ["CAMERA HERE", "Points the aircraft's camera here."], \
    [ALL_IN_WORD, "Asks every passenger ALL IN? The first answer settles it."], \
    [READER_MSG_ABOUT, "A report or a message on this point."], \
    [RADIAL_DETAILS, "Everything about what you tapped."] \
]

// TAC//MSG ON A LIST HOST (HOST_LIST: the ATAK phones' 16:7 screen, the BMS
// handheld's big screen; user, 2026-12-24: "The messaging app should have chat
// channels, a message preview and a message column like it does on every
// device"): FUNC(readerPhone) lays the reader out for that shape at the one
// text size - a one-line header (NEW, CANCEL or BACK, the channel or the card,
// X), then three columns: CHANNELS (FUNC(readerChannels)) as wide as its
// longest name, MESSAGES (FUNC(readerThreads)) as wide as its tabs and at
// least PHONE_LIST_EM text heights, and the rest for the picked channel's
// conversation (FUNC(readerNetList)), the picked thread (FUNC(readerThreadList))
// or the composer. Each column scrolls on its own. Narrower than
// PHONE_STACK_EM text heights left for the third column (a panel stood up),
// one view at a time: the two lists, or the thread / composer with BACK.
// Keys (FUNC(chatKey)): up / down the thread before / after, left / right the
// channel before / after.
#define PHONE_LIST_EM 16
#define PHONE_STACK_EM 30
// The quick replies under a channel's conversation, at most (the tablet's five).
#define PHONE_QUICK_MAX 5
// Precedence in plain words, no colour (docs/new/PLAN_ATAK_STYLE.md: "red only
// for bad"): the index's priority -> its word; anything else is ROUTINE.
#define PHONE_PRECEDENCE [["high", "FLASH"], ["medium", "PRIORITY"]]
#define PHONE_ROUTINE "ROUTINE"
#define PHONE_WORD_NEW "NEW"
#define PHONE_WORD_CANCEL "CANCEL"
#define PHONE_WORD_ALL "ALL NETS"
#define PHONE_WORD_FILTER "FILTER"
#define PHONE_WORD_NO_SEND "PICK A CHANNEL TO SEND A MESSAGE"
#define PHONE_WORD_NO_QUICK "NO QUICK REPLY FITS THIS THREAD"
#define PHONE_WORD_REPLY_ON "REPLY ON %1"
#define PHONE_WORD_MESSAGES "%1 MESSAGE%2"
#define PHONE_WORD_MORE " - FETCHING %1 MORE"
#define PHONE_WORD_UNREAD "%1 UNREAD"
#define PHONE_WORD_NONE "NO TRAFFIC ON %1"
#define PHONE_WORD_NO_MATCH "NOTHING MATCHES THE FILTER"
// The words in the shared pieces of the phone's views.
#define CHAT_WORD_CHANNELS "CHANNELS"
#define CHAT_NOTE_TITLE "CHAT"
#define CHAT_WORD_FETCHING "FETCHING"
#define CHAT_WORD_NO_MSG "MESSAGING IS NOT LOADED"
#define CHAT_WORD_YOU "YOU"
#define CHAT_WORD_SEND "SEND"
// The share of the message line SEND takes, the free-text field when the
// template names none, a sub-net's indent in pad widths.
#define CHAT_SEND_K 0.2
#define CHAT_FREE_KEY "Text.A"
#define CHAT_INDENT 3
// What stands in the reply line's place when the thread takes none.
#define THREAD_LIST_CLOSED "THREAD CLOSED"
#define THREAD_LIST_NO_REPLY "NO REPLY ON THIS THREAD"

// A left drag this far on a map lets go of its FOLLOW (FUNC(mapDragBreak)).
#define MAP_DRAG_BREAK_PX 12
