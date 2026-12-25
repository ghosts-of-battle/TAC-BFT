// The mod's radio set-up (FUNC(radioPlan)): what a mission gets when its
// tac\bft\radio.hpp (description.ext CfgTacbftRadio) leaves something out.
// Default: a line the mission does not give is this one. Presaves: the
// mission's own (class Presaves); the mod has none.
//
// A line per radio: the channels in order, a comma between, a name and the
// number each (FUNC(radioLine)). The number is the frequency in MHz, on the
// PRC-343 its channel (its frequencies are fixed): the chips in channel order,
// 1, 2, 3 (user, 2026-12-24: "my chip 1 should be channel 1, chip 2 should be
// channel 2").
// NO NAMES IN THE MOD'S OWN (user, 2026-12-24: "I don't want names there
// unless somebody actually fills out the card"): numbers only, so the chips
// say CH 1, CH 2 ...; a mission's tac\bft\radio.hpp names its nets.
// Eight nets a radio (user, 2026-12-24: "at least eight chips"): a tablet
// shows nine chips a row; TFAR's short range radios hold eight channels.
// Empty: nothing set on it.
//   tfarSr   TFAR short range (30-512 MHz, up to 8 channels)
//   tfarLr   TFAR long range (30-87 MHz, up to 9 channels)
//   acre343  ACRE PRC-343
//   acre152  ACRE PRC-152 and PRC-148, one line for both
//   acre117  ACRE PRC-117F
// A presave's name is shown on the RADIO app (PRESAVE) and used by the init
// line [this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet. Empty: the
// class name. Not "default".
class CfgTacbftRadio {
    class Default {
        tfarSr = "100, 101, 102, 103, 104, 105, 106, 107";
        tfarLr = "50, 51, 52, 53, 54, 55, 56, 57";
        acre343 = "1, 2, 3, 4, 5, 6, 7, 8";
        acre152 = "50, 51, 52, 53, 54, 55, 56, 57";
        acre117 = "50, 51, 52, 53, 54, 55, 56, 57";
    };
};
