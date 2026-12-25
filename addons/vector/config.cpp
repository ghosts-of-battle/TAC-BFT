#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {
            QGVAR(Item_Vector_Designator),
            QGVAR(Item_Vector_Designator_NVG)
        };
        weapons[] = {
            QGVAR(Vector_Designator),
            QGVAR(Vector_Designator_NVG)
        };
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"tacbft_main", "tacbft_common", "tacbft_notify", "ace_vector", "A3_Ui_F", "A3_Weapons_F"};
        author = QAUTHOR;
        authors[] = {"YonV"};
        url = URL;
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
#include "RscInGameUI.hpp"
#include "XtdGear.hpp"
