// The Vector designators, brought over from ghost_equipment (user, 2026-12-06:
// "the ghost version of the ace vector needs brought in to tac-bft"). ACE's
// Vector with a laser and night / thermal vision.
class CfgWeapons {
    class ACE_Vector;
    class GVAR(Vector_Designator): ACE_Vector {
        author = "NemesisRE";
        displayName = "[TAC] ACE Vector Designator (NVG/TI)";
        descriptionShort = "Rangefinder/Designator";
        simulation = "weapon";
        magazines[] = {"Laserbatteries"};
        cursor = "laserDesignator";
        cursorAim = "EmptyCursor";
        cursorAimOn = "CursorAimOn";
        showSwitchAction = 1;
        weaponInfoType = QGVAR(RscOptics_vector);
        class WeaponSlotsInfo {
            mass = 18;
        };
        Laser = 1;
        visionMode[] = {"Normal", "NVG", "TI"};
        thermalMode[] = {0};
        opticsZoomMin = 0.0099999998;
        opticsZoomMax = 0.050000001;
        opticsZoomInit = 0.050000001;
        distanceZoomMin = 100;
        distanceZoomMax = 2300;
        minRange = 150;
        midRange = 500;
        maxRange = 5000;
    };
    class GVAR(Vector_Designator_NVG): GVAR(Vector_Designator) {
        displayName = "[TAC] ACE Vector Designator (NVG)";
        visionMode[] = {"Normal", "NVG"};
        thermalMode[] = {};
    };
};
