#define COMPONENT app_rangecard
#define COMPONENT_BEAUTIFIED Range Card
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_RANGECARD
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_RANGECARD
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_RANGECARD
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// The app, the card's figures (ACE's range card: ace_rangecard_fnc_updateRangeCard
// and its script_component.hpp), ACE's variables, the layout and the words.
#define APP_ID "rangecard"
#define APP_TITLE "RANGE CARD"
#define APP_W 0.5
#define APP_H 0.66
#define CARD_START 100
#define CARD_STEP 50
#define CARD_END (CARD_START + 49 * CARD_STEP)
#define CARD_TEMPERATURE 15
#define CARD_SIM_STEPS 200
#define CARD_WIND 4
#define CARD_TARGET_SPEED 1
#define ZERO_FALLBACK 100
#define STD_TEMPERATURE 15
#define STD_PRESSURE 1013.25
#define STD_HUMIDITY 0.5
#define ACE_AB_ENABLED "ace_advanced_ballistics_enabled"
#define ACE_AB_BARREL "ace_advanced_ballistics_barrelLengthInfluenceEnabled"
#define ACE_ZERO_TEMPERATURE "ace_scopes_zeroReferenceTemperature"
#define ACE_ZERO_PRESSURE "ace_scopes_zeroReferenceBarometricPressure"
#define ACE_ZERO_HUMIDITY "ace_scopes_zeroReferenceHumidity"
#define COLUMNS ["RANGE M", "ELEV MIL", "WIND 4 M/S", "LEAD 1 M/S"]
#define INFO_FORMAT "%1   ZERO %2 M   MV %3 M/S   %4 C"
#define NO_WEAPON "NO RIFLE - A PRIMARY WEAPON WITH A BULLET MAGAZINE LOADED"
#define NO_ROWS "THE BULLET DOES NOT REACH 100 M"
