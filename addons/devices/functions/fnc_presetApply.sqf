#include "script_component.hpp"
/*
 * Author: YonV
 * Sets a unit preset and a role on top of it (user, 2026-12-12; the first
 * boot setup, FUNC(setup), SETTINGS > SETUP, and a mission with another unit,
 * FUNC(presetUnit)): the player's own choices, each of which he changes after.
 * The unit is the mission's (tacbft_devices_unit), the role the player's pick -
 * TAC-BFT has no roles.
 *
 *     app keys 1-4    the phone's, CBA settings through
 *                     tacbft_tacpad_apps_fnc_setSetting (a setting the server
 *                     forces is left); the role's app on key 4 when the unit
 *                     has it on no key. The flight panels get their own
 *                     defaults (SIDE_KEY_DEFAULTS); the tablet's are left alone
 *     layers          on / off on every device (PRESET_LAYER_CLASSES)
 *     DROP MARK       the unit's mark on its first button
 *     quick look      the role's app, else the unit's, on the LEFT arrow of the
 *                     phone and the side devices (FUNC(lookValues))
 *
 * The answer is saved ([unit, role], PRESET_PROFILE): the setup does not ask
 * again until RESET DEVICE (FUNC(presetReset)).
 *
 * Arguments:
 * 0: Unit id, from PRESET_UNITS <STRING>
 * 1: Role id, from PRESET_ROLES <STRING>
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * ["sf", "leader"] call tacbft_devices_fnc_presetApply
 *
 * Public: No
 */

params [["_unitId", "", [""]], ["_roleId", "", [""]]];

private _unitAt = PRESET_UNITS findIf {(_x # 0) isEqualTo _unitId};
private _roleAt = PRESET_ROLES findIf {(_x # 0) isEqualTo _roleId};
if (_unitAt < 0 || _roleAt < 0) exitWith {false};
(PRESET_UNITS # _unitAt) params ["", "_unitName", "_keys", "_on", "_off", "_quick", "_look"];
(PRESET_ROLES # _roleAt) params ["", "_roleName", "_roleKey", "_roleOn", "_roleLook"];

_keys = +_keys;
if (_roleKey isNotEqualTo "" && {!(_roleKey in _keys)}) then {_keys set [PRESET_ROLE_KEY, _roleKey]};
_on = _on + _roleOn;
_off = _off - _roleOn;
if (_roleLook isNotEqualTo "") then {_look = _roleLook};

profileNamespace setVariable [PRESET_PROFILE, [_unitId, _roleId]];
saveProfileNamespace;

private _drawOn = (missionNamespace getVariable [QEGVAR(draw,on), false]) && {!isNil QEFUNC(draw,quickState)};
if (_drawOn) then {["mark", 1] call EFUNC(draw,quickState)};
if (!isNil QEFUNC(bft,setLayer)) then {
    {
        private _class = _x;
        {[_class, _x, true] call EFUNC(bft,setLayer)} forEach _on;
        {[_class, _x, false] call EFUNC(bft,setLayer)} forEach _off;
    } forEach PRESET_LAYER_CLASSES;
};
if (!isNil QEFUNC(tacpad_apps,setSetting)) then {
    if (_drawOn) then {[QEGVAR(draw,mark1), _quick, false] call EFUNC(tacpad_apps,setSetting)};
    {
        [format ["%1%2", QGVAR(keyF), _forEachIndex + 1], _x, false] call EFUNC(tacpad_apps,setSetting);
    } forEach _keys;
    // THE FLIGHT PANELS KEEP THEIR OWN KEYS (user, 2026-12-24: "F2 is still
    // not the vehicle status ... It shows me my squad"): the phone's keys put
    // SQUAD on them; here they get the flight panels' defaults.
    {
        [format ["%1%2", QGVAR(sideF), _forEachIndex + 1], _x, false] call EFUNC(tacpad_apps,setSetting);
    } forEach SIDE_KEY_DEFAULTS;
    {[_x, _look, false] call EFUNC(tacpad_apps,setSetting)} forEach [QGVAR(lookLeft), QGVAR(sideLookLeft)];
};
INFO_2("preset: %1, %2",_unitName,_roleName);
true
