#include "script_component.hpp"

if (!hasInterface) exitWith {};

// The admin list changed: the ADMINS page again.
QEGVAR(common,adminList) addPublicVariableEventHandler {[] call FUNC(redraw)};
