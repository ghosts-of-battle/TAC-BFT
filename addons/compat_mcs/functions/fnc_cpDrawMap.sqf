#include "script_component.hpp"
/*
 * Author: YonV
 * mcs_fnc_cpDrawMap, pointed here by CfgFunctions.hpp: the Draw handler of the
 * MCS command post's maps (its big screen, its desk and its operator dialog),
 * with the own-forces layer from our BFT.
 *
 * MCS's own draw (its file, FILE_CP_DRAW, compiled once and run unchanged)
 * draws the post, the EW picture and, when the post's own-forces layer is on
 * (mcs_cpLayers select 0), every group of the viewer's side. For the length
 * of that call the post's layers are set, on this machine only, to own forces
 * off and EW as the post has it; then they are put back. With own forces on,
 * BFT draws its member dots on the map (tacbft_bft_fnc_drawMembers). BFT's
 * group markers are local map markers, which the map draws by itself - so the
 * post shows exactly the groups BFT lets this player see (nets, tracker on,
 * trailing), and not every group of the side.
 *
 * Arguments:
 * 0: Map control (its mcs_c: the command post) <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call mcs_fnc_cpDrawMap}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if (isNull _map) exitWith {};
private _c = _map getVariable ["mcs_c", objNull];
if (isNull _c) exitWith {};

if (isNil QGVAR(cpDrawOrig)) then {
    GVAR(cpDrawOrig) = compile preprocessFileLineNumbers FILE_CP_DRAW;
};

private _layers = _c getVariable ["mcs_cpLayers", [true, true]];
_layers params [["_own", true, [true]], ["_ew", true, [true]]];

_c setVariable ["mcs_cpLayers", [false, _ew]];
[_map] call GVAR(cpDrawOrig);
_c setVariable ["mcs_cpLayers", _layers];

if (_own && {!isNil QEFUNC(bft,drawMembers)}) then {
    [_map] call EFUNC(bft,drawMembers);
};
