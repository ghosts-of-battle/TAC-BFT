#include "script_component.hpp"
#include "\a3\ui_f\hpp\defineResincl.inc"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {QGVAR(watch)};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"tacbft_main", "tacbft_common", "ace_common"};
        author = QAUTHOR;
        authors[] = {"YonV"};
        authorUrl = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgWeapons.hpp"
#include "RscTitles.hpp"
