#include "script_component.hpp"
/*
 * Author: YonV
 * Each channel is a layer of the BFT (DESIGN_BFT_UI.md section 14): at start,
 * and again when a TAC-Web set-up brings its own channels
 * (tacbft_db_fnc_webApply). Registering one twice changes nothing. MY MAP is
 * one too (ME, user, 2026-12-20), and each is named by FUNC(channelName) when
 * the pane is drawn.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_draw_fnc_channelLayers
 *
 * Public: Yes
 */

{
    [format [CHANNEL_LAYER, _x # 0], {_this call FUNC(channelName)}] call EFUNC(bft,registerChannelLayer);
} forEach ([] call FUNC(channels));
