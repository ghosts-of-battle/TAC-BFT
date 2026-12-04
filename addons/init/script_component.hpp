#define COMPONENT init
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#include "\z\tacbft\addons\main\script_macros.hpp"

// The two-argument INFO/WARNING/ERROR/LOG the Roomba scripts were written
// against, plus the notification colours and the logistics shorthand. Included
// AFTER tacbft's macros so the #undef in there lands on the right definitions.
#include "\z\tacbft\addons\diag\roomba_macros.hpp"

// remoteExec target of the server (review S7: attendance is asked for by
// remoteExec so the server knows who sent it).
#define SERVER_OWNER 2
