#define COMPONENT radio_tfar
#define COMPONENT_BEAUTIFIED Radio TFAR
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_RADIO_TFAR
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_RADIO_TFAR
    #define DEBUG_SETTINGS DEBUG_SETTINGS_RADIO_TFAR
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// The app's id - the RADIO app's, as one voice mod is ever loaded - its title,
// the radio kinds, TFAR's long-range radio [object, id], TFAR's bands and
// rounding (its core defines.hpp: TFAR_MIN/MAX_SW_FREQ, _ASIP_FREQ,
// TFAR_FREQ_ROUND_POWER), and the words.
#define RADIO_APP "radio"
#define APP_TITLE "TFAR"
#define KIND_SR "SR"
#define KIND_LR "LR"
#define LR_RADIO_PARTS 2
#define SR_FREQ_MIN 30
#define SR_FREQ_MAX 512
#define LR_FREQ_MIN 30
#define LR_FREQ_MAX 87
#define FREQ_ROUND 10
#define FREQ_SET_DECIMALS 1
// The unit variables TFAR reads first for a new radio's frequencies (FUNC(defaults)).
#define DEFAULT_SR_VAR "TFAR_freq_sr"
#define DEFAULT_LR_VAR "TFAR_freq_lr"
#define FREQ_DECIMALS 3
#define FREQ_FORMAT "%1 MHz"
#define CHANNEL_FORMAT "CH %1"
// A channel the radio layout names: its number, then the name.
#define CHANNEL_NAMED "%1 %2"
#define NO_RADIO "NO TFAR RADIO CARRIED"
#define NOT_A_CHANNEL "Not a channel: %1. This radio has 1 to %2."
// What TFAR's radios have (its core defines.hpp): channels, volume steps, the
// ear by number (0 both, 1 left, 2 right), the second (additional) channel -
// the property that says a short-range radio has one, and none set.
#define SR_CHANNELS 8
#define LR_CHANNELS 9
#define VOLUME_STEPS 10
#define EARS [RADIO_EAR_BOTH, RADIO_EAR_LEFT, RADIO_EAR_RIGHT]
#define SECOND_CFG "tf_additional_channel"
#define SECOND_NONE -1
#define SECOND_OFF "OFF"
// The places in TFAR's settings array a saved setup keeps (its core
// defines.hpp *_OFFSET): channel, volume, frequencies, ear, second channel, its
// ear, speaker, the second channel's volume. Not the encryption code (4) nor
// the power (9).
#define OFFSET_FREQS 2
#define OFFSET_SECOND 5
#define OFFSET_SPEAKER 8
#define KEPT_OFFSETS [0, 1, 2, 3, OFFSET_SECOND, 6, OFFSET_SPEAKER, 10]
#define KEPT_NONE ""
// What the board's buttons do, past the shell's own (tacpad shared.inc.hpp).
#define ACT_ACTIVE "active"
#define ACT_SPEAKER "speaker"
#define ACT_POWER "power"
#define ACT_MIC "mic"
#define ACT_SOUND "sound"
// Task Force Radio Standalone's extension: the mutes and their state, as its
// own keys and HUD use them (fnc_initKeybinds, fnc_updateMuteIndicatorUI).
#define TFAR_EXTENSION "task_force_radio_pipe"
#define MUTE_STATE "MUTE_STATE"
#define MUTE_MIC "MICMUTE~"
#define MUTE_SOUND "SPEAKERMUTE~"
#define NOT_A_FREQ "Not a frequency: %1. This radio takes %2 to %3 MHz."
// THE REACH (FUNC(reach), FUNC(reachRange)): TFAR's unit variables for the
// sending and receiving range, its terrain coefficient's default (core
// XEH_preInit, TF_terrain_interception_coefficient) and the distance its voice
// code scales the terrain by (TeamSpeak plugin clientData.cpp, the
// standalone's State.cpp: d / 2000); TFAR's range factor is never taken as 0.
#define SEND_MULT_VAR "tf_sendingDistanceMultiplicator"
#define RECV_MULT_VAR "tf_receivingDistanceMultiplicator"
#define TERRAIN_COEF 7
#define TERRAIN_SPAN 2000
#define GLOBAL_COEF_MIN 0.01
