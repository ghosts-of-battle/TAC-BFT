#include "script_component.hpp"

// "ACE + ACM" on the MCS medical container's Eden attribute "Medical
// Supplies" - only with MCS and ACM both loaded. MCS fills the value as its
// standard set (the ACE crates); tacbft_compat_mcs_fnc_acmFill adds ACM's
// crates on top. The value is tacbft_compat_mcs's ACM_SUPPLY_VALUE (3); MCS's
// own are 0 standard, 1 ACE + KAT (its mcs_kat patch), 2 empty.
class CfgPatches {
    class SUBADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "mcs_ew",
            "ACM_core"
        };
        skipWhenMissingDependencies = 1;
        author = QAUTHOR;
        authors[] = {"YonV"};
        VERSION_CONFIG;
    };
};

class CfgVehicles {
    class House_F;
    class Land_MCS_MedContainer_F: House_F {
        class Attributes {
            class mcs_attrSupply {
                class Values {
                    class tacbft_acm {
                        name = "ACE + ACM (Advanced Combat Medicine)";
                        value = 3;
                    };
                };
            };
        };
    };
};
