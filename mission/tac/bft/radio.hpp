// TAC-BFT radio set-up (class CfgTacbftRadio). Channels only: a name and a
// number each, a comma between. The number is the frequency in MHz; on the
// ACRE PRC-343 it is the channel. Empty "": nothing on that radio. Only the
// loaded radio mod's lines are read.
//   tfarSr   TFAR short range        acre343  ACRE PRC-343
//   tfarLr   TFAR long range         acre152  ACRE PRC-152 and PRC-148
//                                    acre117  ACRE PRC-117F
// Leave this file empty to keep the mod's set-up.
// Remove the // in front of a line to use it.
class CfgTacbftRadio {
    // What every player has at start. A line left out keeps the mod's.
    // class Default {
    //     tfarSr = "PLT 100, SQD 1 111, SQD 2 121, SQD 3 131";
    //     tfarLr = "COY 50, FIRES 60";
    //     acre343 = "PLT 1, SQD 1 2, SQD 2 3, SQD 3 4";
    //     acre152 = "COY 50, FIRES 60";
    //     acre117 = "COY 50, FIRES 60";
    // };

    // Whole set-ups a player picks on the RADIO app (PRESAVE), as many as you
    // like. With this class the mod's presaves are gone. To give one at start,
    // in a unit's init: [this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet;
    // class Presaves {
    //     class Squad1 {
    //         name = "SQUAD 1";
    //         tfarSr = "SQD 1 111, FT A 112, FT B 113, PLT 100";
    //         acre343 = "PLT 1, SQD 1 2, SQD 2 3, SQD 3 4";
    //     };
    // };
};
