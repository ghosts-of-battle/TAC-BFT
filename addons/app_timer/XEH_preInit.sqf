#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// THE TIMER, as three numbers and nothing else. Seconds banked while it was
// stopped, the mission time it was last started at (-1 for stopped), and the
// mark it counts down to (0 for a stopwatch). Held here rather than in a running
// handler so the clock is right whether or not anything has been ticking - see
// FUNC(state).
GVAR(timerAccum) = 0;
GVAR(timerSince) = -1;
GVAR(timerTarget) = 0;

// THE TWO VALUES THE ALARM PAGE HOLDS BETWEEN OPENINGS. A custom delay in
// seconds, and a time of day in seconds past midnight. Kept here rather than in
// the app because setting forty-seven minutes and losing it to a map close is
// how a player decides a screen is not worth using.
GVAR(alarmCustom) = 900;
GVAR(alarmAt) = 4 * 3600 + 30 * 60;

// THE ALARMS, THE PLAYER'S OWN (user, 2026-12-07: "it should be stand alone").
// Each [id, mission time it rings, who set it]; the next id; when the ring
// stops; the beep loop (FUNC(alarmAdd), FUNC(alarmRing), FUNC(alarmSilence)).
GVAR(alarms) = [];
GVAR(alarmNextId) = 0;
GVAR(alarmRingUntil) = -1;
GVAR(alarmBeepPFH) = -1;

// Bumped by every change, so a ring armed for a countdown that has since been
// stopped, reset or moved knows it is stale when it fires.
GVAR(timerToken) = 0;

ADDON = true;
