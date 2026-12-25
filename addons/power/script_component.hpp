#define COMPONENT power
#define COMPONENT_BEAUTIFIED Power
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#include "\z\tacbft\addons\main\script_macros.hpp"

// THE DEVICES WITH A BATTERY (user, 2026-12-24): every item an addon lists in
// its CfgPatches weapons[] - the devices' phone, side devices, RDC, flight
// items and tablet, and the ATAK phones and tablet when that addon is loaded.
// Read from config at preInit (FUNC(classes)), so a new device item needs no
// edit here.
#define DEVICES_PATCH QUOTE(DOUBLES(PREFIX,devices))
#define ATAK_PATCH QUOTE(DOUBLES(PREFIX,atak))
#define TABLET_CLASS QUOTE(DOUBLES(DOUBLES(PREFIX,devices),tablet))
// The vehicle tablet runs on the vehicle: no battery.
#define VEHICLE_FRAME "vehicle"

// A battery's level, 0 (flat) to 1 (full), on the unit, one variable a device
// class. Unset reads full.
#define LEVEL_VAR(class) (QGVAR(level) + "_" + (class))
#define LEVEL_FULL 1
#define LEVEL_FLAT 0
#define LEVEL_NONE -1
#define PERCENT 100
// One notice as a battery goes under this share (the devices' BATT_WARN_K).
#define LEVEL_LOW 0.2

// The drain: every DRAIN_TICK seconds, by the mission time gone since the
// last tick, over Battery time minutes.
#define DRAIN_TICK 2
#define SECONDS_PER_MINUTE 60

// THE CHARGING PACK. Each pack holds PACK_CHARGES charges (its magazine
// count); one charge fills every device carried.
#define PACK_CLASS QGVAR(pack)
#define PACK_CHARGES 3
#define PACK_MASS 10
#define MAGAZINE_TYPE_ITEM 256
#define PACK_ICON QPATHTOEF(devices,data\status_batt_ca.paa)

// Without ACE the charge runs on a timer: it stops on the key again, on
// death, with no pack left, or a move of more than CHARGE_MOVE_M from where
// it started.
#define CHARGE_TICK 0.5
#define CHARGE_MOVE_M 3
// ACE's progress bar: charging allowed in a vehicle, sitting and swimming.
#define CHARGE_ACE_EXCEPTIONS ["isNotInside", "isNotSitting", "isNotSwimming"]

// Settings' ranges.
#define BATTERY_MIN_MAX 600
#define BATTERY_MIN_DEFAULT 120
#define CHARGE_S_MIN 5
#define CHARGE_S_MAX 300
#define CHARGE_S_DEFAULT 30

// The notices. Short and plain.
#define NOTE_TITLE "BATTERY"
#define BRAND_PREFIX "[TAC-BMS] "
#define NOTE_FLAT "%1 is flat. Connect a charging pack."
#define NOTE_LOW "%1 battery low: %2%3."
#define NOTE_START "Charging, %1 s. Stand still. Key again to stop."
#define NOTE_DONE "Charged: %1. Charges left: %2."
#define NOTE_STOPPED "Charging stopped. No charge used."
#define NOTE_OFF "Batteries are off."
#define NOTE_NO_DEVICE "No device carried."
#define NOTE_FULL "Devices full."
#define NOTE_NO_PACK "No charging pack."
#define NOTE_BUSY "Already charging."
#define ACTION_TEXT "Connect charging pack"
#define BAR_TEXT "Charging devices"
// The key has no default: each player binds his own.
#define KEY_NONE -1
