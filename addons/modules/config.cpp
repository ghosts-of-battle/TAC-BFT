#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {"tacbft_modulesafestart", "tacbft_moduleHealArea", "tacbft_moduleAiSpawner", "tacbft_moduleAiHunter", QGVAR(holdAlive)};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // tacbft_common: the spawn-scale trim and the groupSpawned bus
        requiredAddons[] = {"tacbft_main", "tacbft_common"};
        author = "";
        authors[] = {""};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgVehicles.hpp"
#include "CfgFactionClasses.hpp"
