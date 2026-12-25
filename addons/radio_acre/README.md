# Radio ACRE

`tacbft_radio_acre`

The ACRE app (DESIGN_OS.md 7.0b). There only when ACRE is loaded. It is the RADIO app: the RADIO key, tile and hints open it. The screen itself is `tacpad`'s radio board (`tacbft_tacpad_fnc_radioRegister`); this addon reads and sets the radios.

- Every radio carried, the active one first: SR or LR, name, ON or OFF, channel with its name, frequency.
- Frequency: type MHz, then SET or Enter. It sets the channel the radio is on.
- Channels: a button for each one the radio layout names, the one it is on lit. Under them - and +; the PRC-152, PRC-117F and BF-888S also take a typed number.
- Volume in steps of 10%. Ear: left, both, right.
- KEY 1-3: ACRE's three push-to-talk keys. A key another radio has is swapped with it.
- ACTIVE makes it the current radio. SPEAKER on the PRC-148, PRC-152, SEM 70 and SEM 52 SL.
- SETUP: one drop-down with DEFAULT, the mission's presaves and the player's own setups. Picking one changes nothing; LOAD puts it on the radios. Every player names his own and SAVEs it; DELETE takes one of his own away. Radios are matched by type. LAST is kept by itself when the board closes after a change. Setups are only here, not in the ACE self menu.

How it sets a frequency, checked against ACRE2's source (D:\Git\acre2):

| Radio | Set by |
|---|---|
| PRC-152, PRC-117F | the channel in the radio's `channels` state, as their PGM menus save it |
| PRC-148, SEM 52 SL | `setChannelData`, as the PRC-148's channel menu saves it |
| PRC-77, SEM 70 | `acre_api_fnc_setupRadios` with [MHz, kHz] (the first carried set of that type) |
| PRC-343, BF-888S | nothing: fixed channels |

Everything else is ACRE's public API, but the frequency and the channel's name: those use `acre_sys_data_fnc_dataEvent`, which ACRE marks Public: No.

Limits: the band is checked per radio, the step (5 or 6.25 kHz) is not. ACRE gives no range, so SR or LR is our own list: PRC-343, BF-888S and SEM 52 SL are SR. ACRE has no way to turn a radio on or off from outside it.

Not checked in game.

## Reach

The bars beside each man on MSG's ON NET (`tacbft_tacpad_fnc_reachBars`): `fnc_reach`, every 3 seconds, only for the men drawn. It is ACRE's own signal, the one ACRE works out on this machine when he talks (`sys_modes` `fnc_sc_speaking`): `acre_sys_signal_fnc_getSignal` [MHz, mW, this player's active radio, his radio], for each radio he carries on the channel it is on; the best counts. A mission's custom signal function (`acre_api_fnc_setCustomSignalFunc`) is used if it has one. `getSignal` and `acre_sys_data_fnc_dataEvent` are marked Public: No.

- The bars: the dBm on the receiving radio's scale, `sensitivityMin` to `sensitivityMax` (its `CfgAcreComponents`), in thirds. Red below `sensitivityMin`, with no active radio, or when he carries none.
- ACRE answers late (`fnc_getSignalCore`, `fnc_handleSignalReturn`): the first ask shows nothing (grey), the next one the reading. While he talks (`acre_api_fnc_isBroadcasting`) it is not asked, not to mix into the real signal; the last bars stay.
- Not read: each radio's squelch (in its own code), antennas changed in game beyond what ACRE itself finds.

Not checked in game.

## The radio set-up

The mission's `tac\bft\radio.hpp` (`CfgTacbftRadio`; `tacbft_common_fnc_radioPlan`, the common README), when the PAC gives none. ACRE reads three lines, in `Default` and in each presave:

- `acre343`, PRC-343: a name and its channel each, `PLT 1, SQD 1 2, SQD 2 3` (its frequencies are fixed, so the channel is the net). Number them 1, 2, 3 in chip order. The mod's default names nothing: channels 1-8, the chips B1 CH1 to B1 CH8. Another ACRE radio's unnamed chip shows its preset's name, else its frequency.
- `acre152`, PRC-152 / 148: one line for both, the channels in order, a name and the frequency in MHz each, `COY 50, FIRES 60`.
- `acre117`, PRC-117F: the same.

It gives no radios. No power, start channel, ear or volume. Once the settings are in, the default is ACRE's own preset on every machine (`fnc_presets`: `copyPreset` from `default`, `setPresetChannelField`, `setPreset`), so new radios are made with it. Not checked: whether the settings are in before ACRE gives the radios carried at start their ids; those are set by `fnc_planSet` anyway.

A presave is a complete channel layout a player picks in SETUP and LOADs, or a mission maker gives by its name in the player's init field: `[this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet`; set on the radios carried. The device chips: a row per radio, its short name first (`tacbft_common_fnc_radioShort`), Ctrl + F1-F8 the first row. Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). Marked "restart": read once at start, so a change waits for the next mission. The variable is `tacbft_radio_acre_<name>`.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Devices and radios | on | Read ACRE radios. Off: TAC-BFT does not read ACRE - no RADIO app, no radio chips from ACRE. Restart. |

