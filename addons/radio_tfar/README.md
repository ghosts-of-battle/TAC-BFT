# Radio TFAR

`tacbft_radio_tfar`

The TFAR app (DESIGN_OS.md 7.0b). There only when TFAR is loaded - the TeamSpeak one or Task Force Radio Standalone. It is the RADIO app: the RADIO key, tile and hints open it. The screen itself is `tacpad`'s radio board (`tacbft_tacpad_fnc_radioRegister`); this addon reads and sets the radios.

- Every short-range radio carried, and the long-range radios of the backpack and the seat, the active one of each first.
- Frequency: type MHz, then SET or Enter. It sets the channel the radio is on. As TFAR's own screens do: a comma reads as the decimal point; short range takes 30-512 MHz, long range 30-87 MHz; rounded to one decimal.
- Channels: a button each across the top of the radio, named from the radio layout (2 SQD 1), the one it is on lit.
- Volume in steps of 10%. Ear: left, both, right.
- 2ND CH: TFAR's additional channel, where the radio has one.
- ACTIVE, SPEAKER and POWER.
- SETUP: one drop-down with DEFAULT, the mission's presaves and the player's own setups. Picking one changes nothing; LOAD puts it on the radios. Every player names his own and SAVEs it; DELETE takes one of his own away. They keep channel, every frequency, volume, ear, second channel and speaker; the encryption code stays the radio's own. LAST is kept by itself when the board closes after a change. Setups are only here, not in the ACE self menu.

With Task Force Radio Standalone the board also has MUTE MIC and MUTE SOUND. Its microphone, volume and server settings are its own CBA settings.

Checked against the source of both (D:\Git\task-force-arma-3-radio, D:\Git\task-force-radio-standalone): every TFAR call's arguments, the bands, the rounding and the settings array. Not checked in game.

## Reach

The bars beside each man on MSG's ON NET (`tacbft_tacpad_fnc_reachBars`): `fnc_reach`, every 3 seconds, only for the men drawn. TFAR's own reach rule, from its voice code (TeamSpeak plugin `clientData.cpp` `effectiveDistanceTo`, the standalone's `State.cpp` `effectiveDistance`; the same in both):

- distance + terrain x coefficient + terrain x coefficient x distance / 2000, times the receiver's `tf_receivingDistanceMultiplicator`, over `TFAR_globalRadioRangeCoef`;
- terrain is `TFAR_fnc_calcTerrainInterception` (Public: No), the coefficient `TF_terrain_interception_coefficient` (TFAR's setting, 7);
- it reaches when that is no more than the sender's range: `tf_range` of his best radio carried (`fnc_reachRange`: short range, backpack, vehicle seat) times his `tf_sendingDistanceMultiplicator`.

Both ways must reach; the worse way sets the bars: 3 within a third of the range, 2 within two thirds, 1 within it, red past it or with no radio on either side. Not counted: antennas, water, vehicle isolation, whether a radio is on, the frequency. Not checked in game.

## The radio set-up

The mission's `tac\bft\radio.hpp` (`CfgTacbftRadio`; `tacbft_common_fnc_radioPlan`, the common README), when the PAC gives none. TFAR reads two lines: `tfarSr` (short range) and `tfarLr` (long range), in `Default` and in each presave. A line is the channels in order, a name and the frequency in MHz each: `PLT 100, SQD 1 111, SQD 2 121`. A channel the line does not name shows its frequency on its chip; the mod's own default names nothing. It gives no radios. No start channel, ear or volume: the player sets those.

The default is what every player gets at start. A presave is a complete channel layout a player picks in SETUP and LOADs, or a mission maker gives by its name in the player's init field: `[this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet`. The layout goes on the radios carried (not a vehicle's, `fnc_planSet`) and is TFAR's default for new ones (`fnc_defaults`: `TFAR_freq_sr`, `TFAR_freq_lr` on the unit). The device chips: a row per radio, its short name first (`tacbft_common_fnc_radioShort`), Ctrl + F1-F8 the first row. Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). Marked "restart": read once at start, so a change waits for the next mission. The variable is `tacbft_radio_tfar_<name>`.

| Name | Tab, heading | Default | What |
|---|---|---|---|
| `on` | 1 Parts, Devices and radios | on | Read TFAR radios. Off: TAC-BFT does not read TFAR - no RADIO app, no radio chips from TFAR. Restart. |

