#define MAINPREFIX z
#define PREFIX tacbft
#define QPREFIX "tacbft"

#define AUTHOR TAC-BFT
#define QAUTHOR QUOTE(AUTHOR)
#define URL "https://github.com/ghosts-of-battle/TAC-BFT"

#include "script_version.hpp"

#define VERSION     MAJOR.MINOR
#define VERSION_STR MAJOR.MINOR.PATCH
#define VERSION_AR  MAJOR,MINOR,PATCH

#define REQUIRED_VERSION 2.14

#ifdef COMPONENT_BEAUTIFIED
    #define COMPONENT_NAME QUOTE(TAC-BFT - COMPONENT_BEAUTIFIED)
#else
    #define COMPONENT_NAME QUOTE(TAC-BFT - COMPONENT)
#endif
