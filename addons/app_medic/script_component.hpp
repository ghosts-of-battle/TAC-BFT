#define COMPONENT app_medic
#define COMPONENT_BEAUTIFIED Medic
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_MEDIC
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_MEDIC
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_MEDIC
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

// The tacpad's drawing grammar - host rectangle, row height, padding, rule
// weights - so the MEDIC app is drawn in the same hand as every other app.
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// ---------------------------------------------------------------------------
// THE APP
// ---------------------------------------------------------------------------
#define APP_ID "medic"
// The radial menu's item (FUNC(radialItems), docs/new/PLAN_ATAK_STYLE.md step 17).
#define RADIAL_KIND_TRACK "track"
#define RADIAL_MEDIC "MEDIC"
#define APP_W 0.66
#define APP_H 0.74

// Seconds between redraws while the app is open.
#define MEDIC_REFRESH 1

// The state block down a list row's left edge: screen pixels wide, and the gap
// between it and the row's first column.
#define STATE_BLOCK_PX 16
#define STATE_BLOCK_GAP_PX 6

// The map control on the host display, and the control type to look for when a
// device host puts its map somewhere else (CT_MAP_MAIN).
#define MAP_IDC 51
#define MAP_CTRL_TYPE 101
#define MAP_ANIM_TIME 0.3

// ---------------------------------------------------------------------------
// THE MEDICAL SYSTEM - ONE OF THREE (user, 2026-12-08: "need the medic app for
// ace, kat, and acm. it will only be one of the 3"). KAT and ACM both run on
// top of ACE medical, so ACE is the floor and the other two add to it. Read
// once in XEH_preInit (FUNC(system)).
// ---------------------------------------------------------------------------
#define SYS_NONE ""
#define SYS_ACE "ace"
#define SYS_KAT "kat"
#define SYS_ACM "acm"
#define SYS_WORDS [[SYS_ACE, "ACE MEDICAL"], [SYS_KAT, "KAT"], [SYS_ACM, "ACM"]]
// A line the loaded system does not model (ACE alone has no airway, chest or
// rhythm).
#define NOTE_NOT_MODELLED "NOT IN ACE MEDICAL"

// ---------------------------------------------------------------------------
// WHO IS A MEDIC. The PAC skill abbreviations a CLS or a medic carries
// (tacbft_pac_skillTags, when the host mod has PAC). ACE's medic class and the
// engine's Medic trait are the answer without PAC.
// ---------------------------------------------------------------------------
#define MEDIC_TAGS ["CLS", "MED", "MEDIC"]

// ---------------------------------------------------------------------------
// PATIENT STATES, worst first - the order the list is sorted in. DEAD is last.
// ---------------------------------------------------------------------------
#define STATE_ARREST 0
#define STATE_UNCON 1
#define STATE_WOUNDED 2
#define STATE_OK 3
#define STATE_DEAD 4
#define STATE_WORDS ["ARREST", "UNCONSCIOUS", "WOUNDED", "OK", "DEAD"]

// ---------------------------------------------------------------------------
// BLEEDING, the way ACE's medical menu grades it: the blood loss rate against
// the knock-out rate (half the cardiac output), stepped at a tenth, a half and
// the whole of it. SEVERE and MASSIVE are "bleeding heavily".
// ---------------------------------------------------------------------------
#define BLEED_KNOCKOUT 0.5
#define BLEED_STEPS [0.1, 0.5, 1]
#define BLEED_WORDS ["SLOW", "MODERATE", "SEVERE", "MASSIVE"]
#define BLEED_HEAVY 2
#define CARDIAC_OUTPUT_FLOOR 0.05
#define CARDIAC_OUTPUT_NOMINAL 0.0875

// Pain (ace_medical_pain, 0-1) in words. The level is local to the patient's
// machine; a remote patient shows only ACE's published in-pain flag.
#define PAIN_STEPS [0.1, 0.4, 0.7]
#define PAIN_WORDS ["NONE", "MILD", "MODERATE", "SEVERE"]
#define PAIN_REMOTE_WORDS ["NONE", "IN PAIN"]

// Hemorrhage class (ace_medical_hemorrhage, 0-4) at which blood volume is hot.
#define HEMORRHAGE_HOT 2
#define BLOOD_VOLUME_FULL 6
#define ML_PER_L 1000

// ---------------------------------------------------------------------------
// BODY PARTS, in ACE's order. ACM's device arrays hold the two arms only, so
// their index is the part index minus ARM_OFFSET.
// ---------------------------------------------------------------------------
#define BODY_PARTS ["head", "body", "leftarm", "rightarm", "leftleg", "rightleg"]
#define BODY_LABELS ["HEAD", "TORSO", "L ARM", "R ARM", "L LEG", "R LEG"]
#define ARM_OFFSET 2

// The rhythms this app names, and the watch HUD's trace per rhythm.
#define BLOOD_TYPES ["O+", "O-", "A+", "A-", "B+", "B-", "AB+", "AB-"]
#define RHYTHM_SINUS 0
#define RHYTHMS ["SINUS", "ASYSTOLE", "VF", "PULSELESS VT", "VT", "PEA"]
#define TRACE_KINDS ["sinus", "flat", "vf", "vt", "vt", "pea"]
#define PEA_TRACE_RATE 40
#define TRACE_PULSE_FULL 40
// ACM_disability_SplintStatus per part: none, SAM splint on, SAM splint wrapped.
#define SPLINT_NONE 0
#define SPLINT_WRAPPED 2
// ace_medical_fractures per part: an unset fracture, and one set / splinted.
#define FRACTURE_UNSET 1
#define FRACTURE_SET -1

// The treatments a hand measurement is taken from (ace_treatmentSucceded).
// With ACM, CheckBloodPressure is its capillary refill and records nothing.
#define CHECK_PULSE "CheckPulse"
#define CHECK_BP_ACE "CheckBloodPressure"
#define CHECK_BREATHING "CheckBreathing"
#define CHECK_KINDS ["hr", "bp", "rr"]
#define CHECK_VARS [QGVAR(checkHR), QGVAR(checkBP), QGVAR(checkRR)]
// The server takes a hand check only from a medic this close to the patient.
#define CHECK_RANGE 10
// The NEARBY tab: men within this many metres, not in the medic's squad.
#define NEARBY_RANGE 10
#define TAB_SQUAD "squad"
#define TAB_NEARBY "nearby"
#define MEDIC_TABS [[TAB_SQUAD, "SQUAD"], [TAB_NEARBY, "NEARBY"]]

// The host mod's watch HUD medical profile, when it has one (tacbft_watch).
#define WATCH_PROFILE "medical"
#define WATCH_REACH 5
#define WATCH_ORDER 10
#define WATCH_SLOTS 6
#define AITR_ICON "\a3\ui_f\data\igui\cfg\actions\heal_ca.paa"
// ACE's triage card: 1 immediate, 2 delayed, 3 minimal, 4 expectant.
#define ACEV_TRIAGE "ace_medical_triageLevel"
#define TRIAGE_LEVELS [1, 2, 3, 4]
#define TRIAGE_COLOURS [[0.9, 0.2, 0.15, 1], [0.95, 0.8, 0.1, 1], [0.3, 0.75, 0.3, 1], [0.55, 0.55, 0.55, 1]]
// MAP FIRST's MEDIC layer (FUNC(paneLayer)): each state's TRIAGE_COLOURS index,
// in STATE_ARREST .. STATE_DEAD order.
#define PANE_STATE_TRIAGE [0, 0, 1, 2, 3]
// Alerts: a tourniquet on this many seconds, SpO2 under this, a MIST older
// than this many seconds.
#define TQ_ALERT 600
#define SPO2_ALERT 90
#define SPO2_FULL 99
#define PERCENT 100
#define MIST_STALE 300
#define MIST_TEMPLATE "mist"
#define MIST_NET "MEDICAL.mist"
#define SERVER_OWNER 2

// ---------------------------------------------------------------------------
// THE NAMES READ OFF OTHER MODS, in one place. See README for where each was
// read from.
// ---------------------------------------------------------------------------
// ACE medical
#define ACE_PATCH "ace_medical"
#define ACEV_HEART_RATE "ace_medical_heartRate"
#define ACEV_SPO2 "ace_medical_spo2"
#define ACEV_BLOOD_PRESSURE "ace_medical_bloodPressure"
#define ACEV_BLOOD_VOLUME "ace_medical_bloodVolume"
#define ACEV_HEMORRHAGE "ace_medical_hemorrhage"
#define ACEV_PAIN "ace_medical_pain"
#define ACEV_IN_PAIN "ace_medical_inPain"
#define ACEV_BLEEDING_COEF "ace_medical_bleedingCoefficient"
#define ACEV_WOUND_BLEEDING "ace_medical_woundBleeding"
#define ACEV_OPEN_WOUNDS "ace_medical_openWounds"
#define ACEV_BANDAGED_WOUNDS "ace_medical_bandagedWounds"
#define ACEV_TOURNIQUETS "ace_medical_tourniquets"
#define ACEV_FRACTURES "ace_medical_fractures"
#define ACEV_IV_BAGS "ace_medical_ivBags"
#define ACEV_CARDIAC_ARREST "ace_medical_inCardiacArrest"
#define ACEV_UNCONSCIOUS "ACE_isUnconscious"
#define ACEV_MEDIC_CLASS "ace_medical_medicClass"
#define ACEV_DOGTAG_DATA "ace_dogtags_dogtagData"

// KAT - Advanced Medical (KAT-Advanced-Medical/KAM, read 2026-12-08 off branch
// dev-Tomcat). The blood gas is [PaCO2, PaO2, O2 sat 0-1, HCO3, pH, ETCO2];
// the body fluid is not published, so its blood volume (ml, index 4) is read
// only for a local patient. Blood type strings: "A", "A_N" (Rh negative)...
#define KAT_PATCH "kat_circulation"
#define KATV_BLOOD_GAS "kat_circulation_bloodGas"
#define KAT_GAS_SAT 2
#define KATV_BODY_FLUID "kat_circulation_bodyFluid"
#define KAT_FLUID_BLOOD 4
#define KATV_BREATH_RATE "kat_breathing_breathRate"
#define KATV_BLOOD_TYPE "kat_circulation_bloodtype"
#define KAT_BLOOD_TYPES [["A", "A+"], ["A_N", "A-"], ["B", "B+"], ["B_N", "B-"], ["AB", "AB+"], ["AB_N", "AB-"], ["O", "O+"], ["O_N", "O-"]]
// kat_circulation_cardiacArrestType: 0 none, 1 asystole, 2 PEA, 3 VF, 4 VT
// (shockable, so pulseless) - as indexes into RHYTHMS.
#define KATV_ARREST_TYPE "kat_circulation_cardiacArrestType"
#define KAT_RHYTHMS [0, 1, 5, 2, 3]
#define KATV_PULSEOX "kat_breathing_pulseoximeter"
#define KATV_MONITOR "kat_circulation_AED_X_VitalsMonitor_Connected"
#define KATV_AIRWAY_ITEM "kat_airway_airway_item"
#define KATV_OBSTRUCTION "kat_airway_obstruction"
#define KATV_OCCLUDED "kat_airway_occluded"
#define KATV_OVERSTRETCH "kat_airway_overstretch"
#define KATV_RECOVERY "kat_airway_recovery"
#define KATV_PTX "kat_breathing_pneumothorax"
#define KATV_TPTX "kat_breathing_tensionpneumothorax"
#define KATV_HTX "kat_breathing_hemopneumothorax"
#define KATV_CHEST_SEAL "kat_breathing_activeChestSeal"
#define KATV_TEMPERATURE "kat_hypothermia_unitTemperature"
// Core temperature (C) under which the TEMP line is hot.
#define KAT_TEMP_COLD 35

// Advanced Combat Medicine (names from ghost's medic addon, which read them
// out of ACM 1.4.8).
#define ACM_PATCH "ACM_circulation"
#define ACMV_BLOOD_TYPE "ACM_circulation_BloodType"
#define ACMV_RESP_RATE "ACM_breathing_RespirationRate"
#define ACMV_PULSEOX "ACM_breathing_PulseOximeter_Placement"
#define ACMV_PULSEOX_DISPLAY "ACM_breathing_PulseOximeter_Display"
#define ACMV_CUFF "ACM_circulation_PressureCuff_Placement"
#define ACMV_AED_PADS "ACM_circulation_AED_Placement_Pads"
#define ACMV_AED_PULSEOX "ACM_circulation_AED_Placement_PulseOximeter"
#define ACMV_AED_SPO2 "ACM_circulation_AED_PulseOximeter_Display"
#define ACMV_AED_CUFF "ACM_circulation_AED_Placement_PressureCuff"
#define ACMV_AED_NIBP "ACM_circulation_AED_NIBP_Display"
#define ACMV_AED_CAPNO "ACM_circulation_AED_Placement_Capnograph"
#define ACMV_AED_RR "ACM_circulation_AED_RR_Display"
#define ACMV_RHYTHM "ACM_circulation_Cardiac_RhythmState"
#define ACMV_IV_BAGS "ACM_circulation_IV_Bags"
#define ACMV_SPLINTS "ACM_disability_SplintStatus"
#define ACMV_VOMIT "ACM_airway_AirwayObstructionVomit_State"
#define ACMV_BLOOD_AIRWAY "ACM_airway_AirwayObstructionBlood_State"
#define ACMV_COLLAPSE "ACM_airway_AirwayCollapse_State"
#define ACMV_ORAL "ACM_airway_AirwayItem_Oral"
#define ACMV_NASAL "ACM_airway_AirwayItem_Nasal"
#define ACMV_SURGICAL "ACM_airway_SurgicalAirway_State"
#define ACMV_PTX "ACM_breathing_Pneumothorax_State"
#define ACMV_TPTX "ACM_breathing_TensionPneumothorax_State"
#define ACMV_HTX "ACM_breathing_Hemothorax_State"
#define ACMV_CHEST_SEAL "ACM_breathing_ChestSeal_State"
