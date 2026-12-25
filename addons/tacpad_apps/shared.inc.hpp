// What tacbft_tacpad_apps shares with the app addons (tacbft_app_weather,
// _timer, _arty, _squad;
// DESIGN_OS.md 7.4 step 11, O29). Included from this addon's
// script_component.hpp and from theirs, after tacbft_tacpad's shared.inc.hpp.
// Defines only: no COMPONENT, no paths relative to an addon.

// TILE STATE COLOURS (user, 2026-10-30, the TAC//APP mockup: "I like the
// colours around the tiles based on status"): the outline, a tint over the
// ground, the value and the qualifier's badge all in the state's colour -
// amber warn, green ok. Fixed, never themed, like the squad swatches. The
// tint's and the badge's alpha. ALERT IS THE ACCENT, not a fixed red (review
// 2026-11-01, R4): the inverted accent block, FUNC(tileLive).
#define TILE_AMBER [0.85, 0.65, 0.15, 1]
#define TILE_GREEN [0.25, 0.75, 0.45, 1]
// A fixed red for a value that is bad whatever the scheme (a tile's 8th element).
#define TILE_RED [0.85, 0.2, 0.1, 1]
#define TILE_TINT_ALPHA 0.12
#define TILE_BADGE_ALPHA 0.9
// The band's dim ink: stale text and a dead page arrow.
#define TILE_DIM_ALPHA 0.45

// THE LIVE APPS' QUIETER INK (tacbft_app_timer and the
// band): the ink at these alphas for labels and for an empty line.
#define LIVE_MUTE_ALPHA 0.62
#define LIVE_DIM_ALPHA 0.42

// THE KEY/VALUE LIST (FUNC(kvRow); review 2026-11-01, DESIGN_TABLET_REVIEW 2.4,
// decisions R1 and R2). KV_TEXT is the tile band's detail size - values and
// body text are never drawn smaller (R1). A row is that line plus KV_AIR_PX,
// never less than the list row. The label column is its longest label plus
// KV_GAP_PX and at most KV_LABEL_MAX of a column; columns are KV_GUTTER_PX
// apart, and an area left to choose gets one per KV_COLUMN_W of the host, up
// to KV_COLUMNS_MAX.
#define KV_TEXT TEXT_BODY
#define KV_AIR_PX 8
#define KV_ROW_H ((([KV_TEXT] call EFUNC(tacpad,textH)) + KV_AIR_PX * pixelH) max ROW_H_SCREEN)
#define KV_GAP_PX 10
#define KV_LABEL_MAX 0.6
#define KV_GUTTER_PX 24
#define KV_COLUMN_W 0.3
#define KV_COLUMNS_MAX 3

// ============================================================ page kit ===
// The panel vocabulary this addon keeps for boards (FUNC(appPagePanel),
// FUNC(appPageTabs), FUNC(appPageButton), FUNC(appPageBar)); a board keeps
// its own numbers in its own script_component.hpp.
// The RADIO board - the TAC//VOIP app - is TAC-VOIP's (tacbft_app_voip,
// DESIGN_OS.md 7.0b, O27 / O28) and keeps its numbers in its own
// script_component.hpp; PAGE_W, PAGE_H, PAGE_SPLIT_RIGHT and PERCENT are
// copied there - keep them in step.

// The board: nearly the whole map area, as the design draws it - panels side
// by side over the map, not a dialog in the middle of it. Fractions of the host.
#define PAGE_W 0.94
#define PAGE_H 0.86
// The top-right panel's share of the right column's height (RADIO SET, ACTION).
#define PAGE_SPLIT_RIGHT 0.56

// Quality bars: green at or above GOOD, yellow at or above FAIR, accent below.
// A link-quality number is RF's 0..1 (tacbft_rf_fnc_quality); -1 is RF's
// "does not know", drawn as an empty bar with a dash.
#define QUALITY_GOOD 0.7
#define QUALITY_FAIR 0.4
#define QUALITY_UNKNOWN -1
#define PERCENT 100

// RF's own data net, which every set holds (FUNC(radioRfQuality)) - DRONES
// reads it too. Calling - ringing, group adds, the call's picture, the MANAGE
// role - is TAC-VOIP's tacbft_app_voip (DESIGN_OS.md O27).
#define RADIO_NET_DATA "DATA"
