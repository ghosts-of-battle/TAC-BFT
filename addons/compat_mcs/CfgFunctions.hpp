// THE COMMAND POST'S OWN-FORCES LAYER IS OUR BFT. MCS draws every group of the
// viewer's side on the command post map (mcs_fnc_cpDrawMap, "own forces").
// This points that one function at FUNC(cpDrawMap), which runs MCS's own file
// with the own-forces layer held off for the frame and draws BFT's member dots
// in its place; BFT's group markers are map markers and show on that map by
// themselves. The EW layer is MCS's, unchanged.
class CfgFunctions {
    class mcs {
        class cp {
            class cpDrawMap {
                file = QPATHTOF(functions\fnc_cpDrawMap.sqf);
            };
        };
    };
};
