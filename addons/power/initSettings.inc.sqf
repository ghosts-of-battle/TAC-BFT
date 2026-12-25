// CBA Settings [ADDON: tacbft_power]
// Single values are CBA settings, the server's included (user, 2026-12-24);
// the tac\ config files are for larger data like MSG cards. Both are global:
// the server or the mission sets them for everyone.

[
    QGVAR(batteryTime), "SLIDER",
    ["Battery time (min)", "Minutes a device runs on a full battery while its screen is up. 0: batteries never run down."],
    [CAT_POWER, "Batteries"],
    [0, BATTERY_MIN_MAX, BATTERY_MIN_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(chargeTime), "SLIDER",
    ["Charge time (s)", "Seconds a charging pack takes to fill your devices."],
    [CAT_POWER, "Batteries"],
    [CHARGE_S_MIN, CHARGE_S_MAX, CHARGE_S_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;
