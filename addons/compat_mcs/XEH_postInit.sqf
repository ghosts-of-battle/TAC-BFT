#include "script_component.hpp"

// Server: EW emitters, one frequency per drone, ACM shelves - FUNC(serverTick).
if (isServer) then {
    [LINKFUNC(serverTick), SERVER_TICK_S, []] call CBA_fnc_addPerFrameHandler;
};

// Clients: MCS's command posts, masts and radar tracks on our maps.
if (hasInterface) then {
    [LINKFUNC(mapHook), CLIENT_TICK_S, []] call CBA_fnc_addPerFrameHandler;
};

INFO("Military Container Systems loaded - compat on");
