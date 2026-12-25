#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a unit may place a shape of a type (TAC-BFT docs/DESIGN_C2_APP.md,
 * decisions 1 and 2, 2026-12-05):
 *
 *   a plain drawing (type "")  anyone
 *   a typed measure            the leaders (FUNC(canEdit)), air types too
 *                              (TAC-BFT has no roles, user 2026-12-20)
 *   on a phone or side device  only a point or a label, whatever the type
 *
 * The server asks it with no device - it cannot know which device a request
 * came from - so the device rule is the drawing tool's to keep.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Type id, "" for a plain drawing <STRING>
 * 2: Shape <STRING>
 * 3: Device class, "" for none (tacbft_devices_fnc_deviceClass) <STRING> (optional, default "")
 *
 * Return Value:
 * May place it <BOOL>
 *
 * Example:
 * [player, "phase_line", "line", "full"] call tacbft_c2_fnc_canPlace
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_type", "", [""]], ["_shape", "", [""]], ["_deviceClass", "", [""]]];

if (isNull _unit) exitWith {false};
if (_deviceClass in DEVICE_CLASSES_SMALL && {!(_shape in SHAPES_SMALL)}) exitWith {false};
if (_type isEqualTo "") exitWith {true};
[_unit] call FUNC(canEdit)
