class CfgVehicles {
    class ACE_Item_Vector;
    class GVAR(Item_Vector_Designator): ACE_Item_Vector {
        author = "NemesisRE";
        displayName = "[TAC] ACE Vector Designator (NVG/TI)";
        class TransportItems {
            class GVAR(Vector_Designator) {
                name = QGVAR(Vector_Designator);
                count = 1;
            };
        };
    };
    class GVAR(Item_Vector_Designator_NVG): GVAR(Item_Vector_Designator) {
        displayName = "[TAC] ACE Vector Designator (NVG)";
        class TransportItems {
            class GVAR(Vector_Designator_NVG) {
                name = QGVAR(Vector_Designator_NVG);
                count = 1;
            };
        };
    };
    class Box_NATO_Support_F;
    class ACE_Box_Misc: Box_NATO_Support_F {
        class TransportItems {
            class GVAR(Vector_Designator) {
                name = QGVAR(Vector_Designator);
                count = 3;
            };
        };
    };
};
