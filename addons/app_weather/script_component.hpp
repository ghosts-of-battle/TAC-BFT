#define COMPONENT app_weather
#define COMPONENT_BEAUTIFIED Weather
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_WEATHER
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_WEATHER
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_WEATHER
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"

// The app's id: its registration, its tile and its walking page (unchanged
// from tacbft_tacpad_apps, so saved layouts and keys still find it).
#define APP_ID "weather"

// Weather glyphs. Alpha-only silhouettes, so they tint to whatever the scheme's
// ink is rather than carrying the source artwork's own blue and yellow onto a
// near-mono screen - see data\weather\NOTICE.md.
#define ICON_WX_CLEAR QPATHTOF(data\weather\clear.paa)
#define ICON_WX_CLEAR_NIGHT QPATHTOF(data\weather\clear_night.paa)
#define ICON_WX_FEW QPATHTOF(data\weather\few.paa)
#define ICON_WX_FEW_NIGHT QPATHTOF(data\weather\few_night.paa)
#define ICON_WX_CLOUD QPATHTOF(data\weather\cloud.paa)
#define ICON_WX_RAIN QPATHTOF(data\weather\rain.paa)
#define ICON_WX_STORM QPATHTOF(data\weather\storm.paa)
#define ICON_WX_SNOW QPATHTOF(data\weather\snow.paa)
#define ICON_WX_FOG QPATHTOF(data\weather\fog.paa)
#define ICON_WX_WIND QPATHTOF(data\weather\wind.paa)

// THE WEATHER PAGE (review 2026-11-01, DESIGN_TABLET_REVIEW 3.6): two columns
// of FUNC(kvRow) - conditions on the left, light on the right - in a frame
// this wide (safe-zone fractions; a device host gives it the whole app area).
// The value column that was WX_VALUE_AT is FUNC(kvRow)'s measured one now.
// The hero block is this many rows tall at the least, its word this share of
// it; the page shrinks by one factor when the screen runs out, never past the
// share of the host it may take.
#define WX_APP_W 0.6
#define WX_COLUMNS 2
#define WX_HERO_ROWS 3
#define WX_HERO_WORD 0.62
#define WX_HOST_MAX 0.92
// THE VERDICT THRESHOLDS, one set for NOW and FORECAST so the two cannot judge
// the same sky differently: rotary / CAS marginal over this overcast, fog or
// wind (m/s); thermal degraded over this rain or fog.
#define WX_AIR_OVERCAST 0.75
#define WX_AIR_FOG 0.4
#define WX_AIR_WIND 12
#define WX_THERMAL_RAIN 0.1
#define WX_THERMAL_FOG 0.3
// FORECAST (DESIGN_TABLET_APPS.md WEATHER): the window the design asks for,
// in hours. The engine only forecasts toward its next change, so a change
// further out than this is named as past the window, never tabled hourly.
#define WX_FORECAST_HOURS 8
#define WX_SECS_PER_HOUR 3600
#define WX_HOURS_PER_DAY 24
