#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // Hatchet itself is not required: the bridge looks for it (FUNC(detect)).
        requiredAddons[] = {"tacbft_main", "tacbft_common", "tacbft_notify", "tacbft_messaging", "tacbft_bft", "tacbft_draw", "tacbft_tacpad", "tacbft_devices", "tacbft_flight", "cba_settings"};
        author = QAUTHOR;
        authors[] = {"YonV"};
        url = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
