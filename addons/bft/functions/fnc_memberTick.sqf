#include "script_component.hpp"
/*
 * Author: YonV
 * Who gets a mark of his own on the map, and who of them is talking. Read on
 * the slow tick (FUNC(groupTick)); FUNC(drawMembers) draws them every frame.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_memberTick
 *
 * Public: No
 */

private _playerGroup = group ACE_player;

// THE MEN, NOT ONLY THE GROUP - but as the vanilla unit icon, not as
// markers: the rotating iconman circle with its baked-in facing wedge and
// the name beside it, drawn live by FUNC(drawMembers) on the map's own
// Draw event. This pass only decides WHO that is; markers cannot rotate
// with a man's facing and a marker per man per second was churn for a
// worse picture.
GVAR(memberUnits) = [];
if (GVAR(memberMarkers) > 0) then {
    // YOUR OWN GROUP ONLY (another group's men had numbers - their places in
    // their own group).
    // Other groups are their group's mark.
    GVAR(memberUnits) append (units _playerGroup select {alive _x});
    // YOU ARE NOT ALWAYS THE MARK THE MAP ALREADY SHOWS, AND THIS ASSUMED
    // YOU WERE. The line was `- [ACE_player]`, unconditionally, on the
    // reasoning that the engine draws your own icon so a second one would be
    // a duplicate. That is true on a preset with extended map content ON.
    // A milsim preset turns it OFF (`mapContent = 0`) - which is the whole
    // point of one: you navigate by compass and GPS, not by watching yourself
    // move. DIVINER no longer ships such a preset - the `difficulty` addon was
    // dropped as out of scope, and `tacbft` still has it - and a server may be
    // running one anyway. With map content off the engine draws nothing, BFT
    // then removed the only other source, and the man looking at the map could
    // see his squad, his group marker and every tracked group on the island
    // EXCEPT HIMSELF.
    //
    // So it is asked rather than assumed. The no-duplicate intent is intact on
    // any preset that does draw you, and a mission that turns map content back
    // on needs no setting changed here.
    if (difficultyOption "mapContent" > 0) then {
        GVAR(memberUnits) = GVAR(memberUnits) - [ACE_player];
    };
};

// WHO IS TALKING, for the member rings - read here, on the slow tick, so the
// per-frame draw only looks it up. Game voice (tacbft_voice_fnc_talking) names
// every man the local player hears and the net; a net of kind "direct" is
// direct voice, any other a radio net. The local player's own speech is the
// engine's getPlayerChannel (the Direct channel = direct voice). Radio wins
// over direct. No tacbft_voice, or the rings off: an empty table, every man
// silent.
// KEYED BY hashValue, NOT BY THE UNIT. An object cannot be a hashmap key: every
// lookup threw "Type Object" - over five thousand errors in one session's RPT
// (2026-10-20), from the map draw and the walking view. Each entry is
// [unit, state] so a reader that walks the table still has the man.
GVAR(memberVoice) = createHashMap;
if (GVAR(memberVoiceRings) && {!isNil QEFUNC(voice,talking)}) then {
    private _kinds = createHashMap;
    {_kinds set [_x param [0, ""], _x param [2, ""]]} forEach ([ACE_player] call OPTFUNC(voice,nets));
    {
        _x params [["_unit", objNull, [objNull]], ["_net", "", [""]]];
        if (isNull _unit) then {continue};
        private _state = [VOICE_RADIO, VOICE_DIRECT] select ((_kinds getOrDefault [_net, ""]) isEqualTo VOICE_KIND_DIRECT);
        private _had = (GVAR(memberVoice) getOrDefault [hashValue _unit, [objNull, VOICE_NONE]]) select 1;
        GVAR(memberVoice) set [hashValue _unit, [_unit, _state max _had]];
    } forEach ([] call OPTFUNC(voice,talking));
    private _own = getPlayerChannel ACE_player;
    if (_own >= 0) then {
        GVAR(memberVoice) set [hashValue ACE_player, [ACE_player, [VOICE_RADIO, VOICE_DIRECT] select (_own isEqualTo VON_CHANNEL_DIRECT)]];
    };
};
// ACRE or TFAR: who is heard is theirs to say (tacbft_common_fnc_netTalkers),
// the player included.
if (GVAR(memberVoiceRings) && {isNil QEFUNC(voice,talking)}) then {
    {
        _x params ["_unit", "", "_kind"];
        GVAR(memberVoice) set [hashValue _unit, [_unit, [VOICE_RADIO, VOICE_DIRECT] select (_kind isEqualTo VOICE_KIND_DIRECT)]];
    } forEach ([] call EFUNC(common,netTalkers));
};
