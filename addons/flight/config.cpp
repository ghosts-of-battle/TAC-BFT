#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"tacbft_main", "tacbft_common", "tacbft_notify", "tacbft_messaging", "tacbft_bft", "tacbft_c2", "tacbft_tacpad", "tacbft_tacpad_apps", "tacbft_devices", "cba_settings"};
        author = QAUTHOR;
        authors[] = {"YonV"};
        url = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
