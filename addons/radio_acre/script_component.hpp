#define COMPONENT radio_acre
#define COMPONENT_BEAUTIFIED Radio ACRE
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_RADIO_ACRE
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_RADIO_ACRE
    #define DEBUG_SETTINGS DEBUG_SETTINGS_RADIO_ACRE
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// The app's id - the RADIO app's, as one voice mod is ever loaded - its title,
// the radio kinds and which base classes are short range (the mod's own: ACRE
// gives no range), the channel field the frequency is read from (ACRE2 source:
// every radio sets frequencyTX), how each radio's frequency is set
// (FUNC(setFrequency), from ACRE2's source), and the words.
#define RADIO_APP "radio"
#define APP_TITLE "ACRE"
#define KIND_SR "SR"
#define KIND_LR "LR"
#define SR_BASES ["ACRE_PRC343", "ACRE_BF888S", "ACRE_SEM52SL"]
// Before a vehicle rack radio's name on the board (FUNC(read)).
#define RACK_WORD "VEH"
#define FREQ_FIELD "frequencyTX"
#define BASES_TUNED ["ACRE_PRC77", "ACRE_SEM70"]
#define BASES_STATE ["ACRE_PRC152", "ACRE_PRC117F"]
#define BASES_CHANNEL_DATA ["ACRE_PRC148", "ACRE_SEM52SL"]
// The field that holds a channel's name (ACRE2: api mapChannelFieldName).
#define CHANNEL_LABELS (createHashMapFromArray [["ACRE_PRC148", "label"], ["ACRE_PRC152", "description"], ["ACRE_PRC117F", "name"]])
// The first layout as ACRE's preset (FUNC(presets)): copied from ACRE's own.
#define PRESET_FROM "default"
#define PRESET_NAME "tacbft"
#define KHZ_PER_MHZ 1000
#define FREQ_DECIMALS 3
#define FREQ_FORMAT "%1 MHz"
#define FREQ_UNKNOWN "-"
#define FREQ_NONE -1
#define CHANNEL_UNKNOWN "-"
// A channel button: its number, then the name the radio layout gives it.
#define CHANNEL_NAMED "%1 %2"
// Which radios change channel with - and + (the PRC-77, SEM 52 SL and SEM 70
// are tuned, not stepped), which take a channel number (the PRC-148 and
// PRC-343 count by group and block), and which have a speaker (ACRE's
// acre_api_fnc_setRadioSpeaker).
#define BASES_STEPPED ["ACRE_PRC152", "ACRE_PRC117F", "ACRE_PRC148", "ACRE_PRC343", "ACRE_BF888S"]
#define BASES_TYPED ["ACRE_PRC152", "ACRE_PRC117F", "ACRE_BF888S"]
#define BASES_SPEAKER ["ACRE_PRC148", "ACRE_PRC152", "ACRE_SEM70", "ACRE_SEM52SL"]
// ACRE's push-to-talk keys, its volume (0 to 1) in steps, its ears by name.
#define PTT_KEYS 3
#define PTT_FORMAT "KEY %1"
#define VOLUME_STEPS 10
#define EARS_FROM_ACRE (createHashMapFromArray [["LEFT", RADIO_EAR_LEFT], ["RIGHT", RADIO_EAR_RIGHT], ["CENTER", RADIO_EAR_BOTH]])
#define EARS_TO_ACRE (createHashMapFromArray [[RADIO_EAR_LEFT, "LEFT"], [RADIO_EAR_RIGHT, "RIGHT"], [RADIO_EAR_BOTH, "CENTER"]])
// A saved frequency within this of the channel's own is the same (MHz), and
// the decimals one is set back with.
#define FREQ_SAME 0.0005
#define FREQ_SET_DECIMALS 4
// What the board's buttons do, past the shell's own (tacpad shared.inc.hpp).
#define ACT_ACTIVE "active"
#define ACT_SPEAKER "speaker"
#define ACT_PTT "ptt"
#define NOT_A_CHANNEL "Not a channel: %1"
#define NO_RADIO "NO ACRE RADIO CARRIED"
#define NOT_A_FREQ "Not a frequency: %1"
// Each radio's band, as ACRE gives it on the radio's CfgWeapons class (Hz; its
// arsenal stats). A radio without them is not band-checked.
#define BAND_MIN_CFG "acre_arsenalStats_frequencyMin"
#define BAND_MAX_CFG "acre_arsenalStats_frequencyMax"
#define HZ_PER_MHZ 1e6
#define NOT_IN_BAND "Not a frequency: %1. This radio takes %2 to %3 MHz."
// THE REACH (FUNC(reach)): the channel field with the sending power (mW; every
// radio's preset sets it), ACRE's dBm for "no reading yet" (sys_signal
// fnc_getSignalCore) and the least it counts as a reading (fnc_handleSignalReturn).
#define POWER_FIELD "power"
#define SIGNAL_NONE -992
#define SIGNAL_READ -500
