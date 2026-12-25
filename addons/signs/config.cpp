#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {
            QGVAR(fKeys),
            QGVAR(fKeysDual),
            QGVAR(fKeysAtak),
            QGVAR(numpad),
            QGVAR(smallDevices),
            QGVAR(tablet),
            QGVAR(flightTablet),
            QGVAR(flyingDevices),
            QGVAR(flightPanels),
            QGVAR(apps),
            QGVAR(mapTools),
            QGVAR(messages)
        };
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"tacbft_main", "A3_Structures_F_Civ_InfoBoards"};
        author = QAUTHOR;
        authors[] = {"YonV"};
        url = URL;
        VERSION_CONFIG;
    };
};

#include "CfgVehicles.hpp"
