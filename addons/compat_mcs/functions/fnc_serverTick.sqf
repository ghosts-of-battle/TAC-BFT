#include "script_component.hpp"
/*
 * Author: YonV
 * Server, every SERVER_TICK_S: the three things the server keeps in step with
 * MCS -
 *
 *   FUNC(emitters)  every transmitting MCS workstation is an EW emitter
 *   FUNC(freqSync)  a drone our ES hears on the video band carries that
 *                   frequency for MCS too
 *   FUNC(acmFill)   a medical container set to "ACE + ACM" gets ACM's crates
 *
 * Arguments:
 * 0: PFH arguments (unused) <ARRAY>
 * 1: PFH handle <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [LINKFUNC(serverTick), SERVER_TICK_S, []] call CBA_fnc_addPerFrameHandler
 *
 * Public: No
 */

if (!isServer) exitWith {};

[] call FUNC(emitters);
[] call FUNC(freqSync);
[] call FUNC(acmFill);
