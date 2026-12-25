#include "script_component.hpp"

// ARTILLERY TABLES is there when ACE's artillery tables are (DESIGN_OS.md
// 7.0, O35): our own workspace on ACE's solver.
if (!hasInterface || {isNil "ace_artillerytables_fnc_calculateSolution"}) exitWith {};
[APP_ID, FUNC(app)] call EFUNC(tacpad,registerApp);
