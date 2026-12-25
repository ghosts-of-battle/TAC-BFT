# Medic

`tacbft_app_medic`

MEDIC (its own addon, O29). Ported from ghost's `medic` addon and widened to read one of three medical systems (user, 2026-12-08: "need the medic app for ace, kat, and acm. it will only be one of the 3").

## Which system

`fnc_system` picks one at preInit into `tacbft_app_medic_system`: `"acm"` (CfgPatches `ACM_circulation`), else `"kat"` (`kat_circulation`), else `"ace"` (`ace_medical`), else `""`. KAT and ACM run on ACE medical, so ACE is the floor. If ACM and KAT are both loaded, ACM is read and the RPT says so. `tacbft_app_medic_ace` is true for any of the three.

| Line | ACE alone | KAT | ACM |
|---|---|---|---|
| HR | `ace_medical_heartRate` | same; source names the pulse oximeter / AED X when on | pulse oximeter display on an arm, else ACE |
| BP | `ace_medical_bloodPressure` | same (not checked that KAT keeps it current) | pressure cuff, AED NIBP, else ACE |
| SpO2 | `ace_medical_spo2` | `kat_circulation_bloodGas` [2] x 100 | pulse oximeter, AED lead, else ACE |
| RR | none (hand check only) | `kat_breathing_breathRate` | AED capnograph, else `ACM_breathing_RespirationRate` |
| Blood type | ACE dog tags, else `tacbft_common_fnc_bloodType` | `kat_circulation_bloodtype` ("A_N" = A-) | `ACM_circulation_BloodType` |
| Blood volume | `ace_medical_bloodVolume` | `kat_circulation_bodyFluid` [4] ml for a local man (not published), else ACE | ACE |
| Airway | NOT IN ACE MEDICAL | `kat_airway_obstruction`, `_occluded`, `_airway_item`, `_overstretch`, `_recovery` | vomit / blood / collapse, adjuncts, cric |
| Chest | NOT IN ACE MEDICAL | `kat_breathing_pneumothorax` (0-4), `_tensionpneumothorax`, `_hemopneumothorax`, `_activeChestSeal` | ACM PTX / TPTX / HTX / chest seal |
| Rhythm | NOT IN ACE MEDICAL | `kat_circulation_cardiacArrestType` (0 none, 1 asystole, 2 PEA, 3 VF, 4 VT) | `ACM_circulation_Cardiac_RhythmState` |
| Temp | - | `kat_hypothermia_unitTemperature`, hot under 35 C | - |

Bleeding, wounds, tourniquets, fractures, pain, hemorrhage class, cardiac arrest, unconscious and triage are ACE's under all three. ACM's SAM splints and IV bags are read when present; ACE's IV bags always.

Sources: KAT names read 2026-12-08 off `KAT-Advanced-Medical/KAM`, branch `dev-Tomcat` (its `fullHealLocal`, `init`, `script_macros.hpp`, `handleCardiacArrest`, `bloodType`, `AEDX_ConnectVitalsMonitor`, `handleOxygenFunction`, `handleTemperatureFunction`). Not read: KAT's pulse oximeter variable type (read as a flag or a list of flags), its splints, IV placement, and whether its breathing check's class is `CheckBreathing`. ACM names are ghost's, which its README says were read from ACM 1.4.8; not re-read here.

## What it does

- Tile (`fnc_tile`, through `tacbft_tacpad_apps_tileProviders`): squad hurt count; alert on cardiac arrest or heavy bleeding. Medics only (`fnc_isMedic`: PAC skill tags when the host has PAC, else ACE medic class or the Medic trait).
- App: SQUAD / NEARBY patient list, worst first; patient page with the four vitals and their source, status lines, body table, SHOW ON MAP.
- Hand checks: `ace_treatmentSucceded` -> server (`fnc_srvMeasure`, reach check) -> patient's machine (`fnc_measureLocal`), published on the patient.
- The host mod's watch HUD medical profile and MIST report (`fnc_watch*`, `fnc_aitrOn`) register only when a `tacbft_watch` addon exists; TAC-BFT has none.
- Read by `tacbft_app_squad`'s MEMBER page (`patientState`, `readBody`, `readStatus`, `showOnMap`, `ace`).

App id `medic`. Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_medic_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no MEDIC app. Tab 2 Apps. Needs a restart. |
