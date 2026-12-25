#define COMPONENT app_admin
#define COMPONENT_BEAUTIFIED Admin
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_ADMIN
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_ADMIN
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_ADMIN
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"

// The page's id in SETTINGS (tacbft_tacpad_apps_settingsSections), under the
// rail's ADMIN heading (user, 2026-12-20).
#define PAGE_ID_ADMINS "admins"

// A row against the list row, and the text size.
#define ADMIN_ROW_K 1.35
#define ADMIN_TEXT TEXT_BODY

// The ADMINS page: where they are set, and the name's and the Steam id's share
// of a row.
#define ADMINS_HOW ["SET IN ADDON OPTIONS: TAC-BMS SERVER: ADMINS", "COPY A STEAM ID FROM HERE. A CHANGE NEEDS A MISSION RESTART"]
#define ADMINS_NAME_W 0.4
#define ADMINS_ID_W 0.36
