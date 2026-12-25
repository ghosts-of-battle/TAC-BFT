// AIRSPACE in the tablet's MENU and on the app keys (tacbft_tacpad CfgTacbftApps.hpp).
class CfgTacbftApps {
    class airspace {
        displayName = "AIRSPACE";
        menu = 1;
        key = 1;
        pane = "side";
        // Only for the crew of an aircraft, while they are in it.
        condition = QUOTE(!isNull ([] call EFUNC(flight,aircraft)));
    };
};
