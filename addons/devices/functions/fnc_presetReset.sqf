#include "script_component.hpp"
/*
 * Author: YonV
 * SETTINGS > SETUP > RESET DEVICE (user, 2026-12-12: "in settings have a
 * reset device option to rerun it"): forgets the saved preset answer, so the
 * tablet boots again and the setup (FUNC(setup)) asks again. The choices the
 * last preset set stay until the new answer sets them.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_devices_fnc_presetReset
 *
 * Public: No
 */

profileNamespace setVariable [PRESET_PROFILE, nil];
saveProfileNamespace;
GVAR(booted) = [];
[] call FUNC(tabletReopen);
