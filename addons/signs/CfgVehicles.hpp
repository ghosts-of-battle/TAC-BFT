class CfgEditorCategories {
    class GVAR(category) {
        displayName = TACBFT_CATEGORY;
    };
};

class CfgEditorSubcategories {
    class GVAR(billboards) {
        displayName = "Billboards";
    };
};

// The game's own billboard with one of the boards from tools/gen_signs.py on it.
// The picture is the board's editor preview as well.
#define SIGN_FACE(FILE) \
        author = QAUTHOR; \
        scope = 2; \
        scopeCurator = 2; \
        editorCategory = QGVAR(category); \
        editorSubcategory = QGVAR(billboards); \
        editorPreview = QPATHTOF(data\FILE.paa); \
        hiddenSelectionsTextures[] = {QPATHTOF(data\FILE.paa)}

class CfgVehicles {
    class Land_Billboard_F;

    class GVAR(fKeys): Land_Billboard_F {
        SIGN_FACE(f_keys);
        displayName = "TAC-BMS - F Keys: One Device";
    };

    class GVAR(fKeysDual): Land_Billboard_F {
        SIGN_FACE(f_keys_dual);
        displayName = "TAC-BMS - F Keys: Two Flight Panels";
    };

    class GVAR(fKeysAtak): Land_Billboard_F {
        SIGN_FACE(f_keys_atak);
        displayName = "TAC-BMS - F Keys: ATAK";
    };

    class GVAR(numpad): Land_Billboard_F {
        SIGN_FACE(numpad);
        displayName = "TAC-BMS - Numpad";
    };

    class GVAR(smallDevices): Land_Billboard_F {
        SIGN_FACE(small_devices);
        displayName = "TAC-BMS - Phone and Flight Panel";
    };

    class GVAR(tablet): Land_Billboard_F {
        SIGN_FACE(tablet);
        displayName = "TAC-BMS - Tablet";
    };

    class GVAR(flightTablet): Land_Billboard_F {
        SIGN_FACE(flight_tablet);
        displayName = "TAC-BMS - Flight Tablet";
    };

    class GVAR(flyingDevices): Land_Billboard_F {
        SIGN_FACE(flying_devices);
        displayName = "TAC-BMS - Flying Devices";
    };

    class GVAR(flightPanels): Land_Billboard_F {
        SIGN_FACE(flight_panels);
        displayName = "TAC-BMS - Two Flight Panels";
    };

    class GVAR(apps): Land_Billboard_F {
        SIGN_FACE(apps);
        displayName = "TAC-BMS - Your Apps";
    };

    class GVAR(mapTools): Land_Billboard_F {
        SIGN_FACE(map_tools);
        displayName = "TAC-BMS - Marks and Lines";
    };

    class GVAR(messages): Land_Billboard_F {
        SIGN_FACE(messages);
        displayName = "TAC-BMS - Messages";
    };
};
