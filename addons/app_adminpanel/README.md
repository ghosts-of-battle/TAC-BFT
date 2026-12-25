# Admin Panel

`tacbft_app_adminpanel`

ADMIN PANEL: the old mods' admin console, written new for the BFT (user, 2026-12-20). The old console is GPL-3; this addon copies none of it and is APL-SA like the rest of TAC-BFT. Layout E with D's top bar (canvas boards AdminPanelE / E2).

Admins only: the app's `condition` is `fnc_allowed`, the server's own admin flag, and the mission's switch (`tacbft_app_adminpanel_on`, Mission settings below). Every action is checked again on the server (`tacbft_common_fnc_senderIsAdmin`).

How to open it (user, 2026-12-20: "a button on the top bar and not an app"): the ADMIN button on the tablet's top bar, beside MY STATUS, drawn only for admins (`tacbft_devices_fnc_tabletBar`). It is not in MENU, MORE, the Left / Right order or a key list. Also: the Pause key, and the ADMIN strip on the vanilla map.

## Layout

Over the live BFT map (`fnc_app`, `fnc_area`):

- Top bar (`fnc_header`): TAC//ADMIN, server FPS (green over 40, yellow over 30, orange over 20, red under), AI, players, the mission. TIME / WEATHER, MISSION, MESSAGES, SERVER open in the right pane; CLOSE.
- Left (`fnc_left`, `fnc_list`): tabs PLAYERS (by group, WIA / DEAD), VEHICLES, AI (groups), MARKERS; a filter; the count. A row picks it and moves the map to it. The map marks what the tab lists (`fnc_drawListUpdate`, `fnc_mapDraw`).
- Right (`fnc_right`): the man picked, tabs:
  - ACTIONS (`fnc_tabActions`): MOVE (GO TO, BRING, UNSTUCK 2 M N / S / E / W); WATCH AND TALK (SPECTATE, MESSAGE); TOOLS (GOD MODE, INF AMMO, INVISIBLE, ARSENAL); ADMIN (TEMP ADMIN, KICK, BAN).
  - FIND (`fnc_tabFind`, `fnc_camera`): the camera at 16:9 in pixels (the render target is 16:9 and the picture's height comes from its width in pixels), 1ST / 3RD PERSON, NVG; grid, height, heading, side, FPS; SHOW ON MAP, GO TO, BRING; MARK HIM 1 M SOUTH: SMOKE (7 colours), HAND FLARE (ACE's, else the 40 mm flare), IR STROBE, then POP.
  - MEDICAL (`fnc_tabMedical`): state; with ACE heart rate, blood pressure, blood, SpO2, pain; STABILIZE (ACE: bandages until the bleeding stops), WAKE UP, HEAL FULL.
  - VEHICLE (`fnc_tabVehicle`): what he is in, damage, fuel; REPAIR, REFUEL, REARM, UNSTUCK, DISMOUNT.
  - SKILLS (`fnc_tabSkills`, `fnc_skillsOf`, `fnc_skillsSet`): his skills for this mission (user, 2026-12-22: "a way in TAC BFT to give people skills for that mission"). MEDIC / DOCTOR (ACE medic class 1 / 2, game Medic trait), ENGINEER / ADV ENG (ACE engineer 1 / 2, game Engineer trait), EOD (ACE EOD, Explosive Specialist), UAV (UAV Hacker). A press gives it or takes it; lit while he has it. Kept on his machine and given again after a respawn; gone with the mission.
  - Tabs from other mods (`CfgTacbftAdminTabs`), three tabs a row. TAC//UNIT adds QUALS: lasting skills by Steam ID and by slot are TAC//UNIT's.
- Top bar pages: TIME / WEATHER (`fnc_pageWorld`), MISSION (`fnc_pageMission`: endings, END MISSION on two presses, shot log), MESSAGES (`fnc_messages`), SERVER (`fnc_pageServer`: ZEUS, SPECTATOR, HEAL ALL, LOCK, readings, admins).
- Code box under the map (`fnc_code`, `fnc_codeRun`): SERVER / LOCAL / REMOTE, RUN, PREV / NEXT, COPY, CLEAR, the last answers.

Map presses while the panel is open (`fnc_mapClick`): press picks; SHIFT sends the man picked there; SHIFT + CTRL his group (two presses); ALT takes you there. The panel holds the map (`tacbft_tacpad_appMapClaim`), so the BFT's own tap menus stay shut.

## Keys

- Pause: opens the panel (`fnc_openPanel`), the tablet first.
- Shift + Pause: the message box for any player (`fnc_msgOpen`, `fnc_msgBox`); an admin with the panel open gets MESSAGES.

The vanilla map also gets an ADMIN strip between SETTINGS and HIDE (`fnc_panelAdmin`).

## Server

- `fnc_srvAct`: every action. TEMP ADMIN needs #login or the host and goes through `tacbft_common_fnc_adminSource` ("grants"). Revoking it, or a `#logout`, also takes the Zeus the ZEUS button made (`tacbft_common_fnc_adminFlags`); that Zeus never makes anyone an admin. What must run where the unit lives goes to `fnc_cltLocal`: healing, arsenal, fuel and ammo, and righting a vehicle for UNSTUCK (`setVectorUp` works only where the vehicle is local).
- `fnc_srvAnswer`: an answer from `fnc_cltLocal` ("Healed", "Woke", "Rearmed") comes back through the server to the admin, who takes notes from the server only. Only from a machine the server sent that admin's action to in the last 30 s; one answer each. HEAL ALL sends none: its one note is the server's.
- `fnc_safePos`: where GO TO, BRING, a map send and UNSTUCK put him, ASL. A man's or vehicle's own place keeps its height (a deck, a floor, the sea's surface). A map spot: the ground on land; over water the highest surface (a carrier's deck), else the sea's surface. On land at ground level, a free place within 10 m. GO TO or BRING to a man in the air (his height above what is under him over 1 m) does not use his height: a man alone gets a free seat in that aircraft (the place below if the seat fails), a vehicle or no free seat the ground, deck or sea below.
- `fnc_srvCode`, `fnc_cltCode`, `fnc_srvCodeReply`: the code box, LOCAL, SERVER and REMOTE, for the host, #login and the listed admins only (not a Zeus or a TEMP ADMIN). LOCAL goes through the server too: it is sent back to the admin's own machine to run. A REMOTE answer is taken only from the machine it was sent to.
- `fnc_srvStats`: FPS, AI, players, lock, grants, shot log to the admins every 5 s.
- `fnc_srvMsg`: messages; anyone to the admins, an admin to all or one player.
- `fnc_srvShots`: the shot log, one RPT line per player every 10 s.
- KICK, BAN, LOCK are the game's own commands, sent from the logged-in admin's machine (`fnc_serverCommand`).

Not carried over: MKS / SNP / HVY skills (only TAC//PAC read them), loadout / radio / notes (unused in the old panel), ROLE ACCESS (TAC-BFT has no roles), SECRETS (nothing in TAC-BFT reads them), the TAC//PAC button.

App id `adminpanel`. Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_adminpanel_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no ADMIN PANEL app. Tab 2 Apps. Needs a restart. |

## A tab from another mod

A mod adds a tab to the right pane with a class in its config:

```
class CfgTacbftAdminTabs {
    class quals {
        label = "QUALS";
        function = "tacunit_roster_fnc_adminTab";
    };
};
```

The function is called with `[body, width, row height, the man]`, as the panel's own tabs are. It may draw with `tacbft_app_adminpanel_fnc_heading`, `_fnc_buttons` and `_fnc_redraw`, and answer the admin with `tacbft_app_adminpanel_fnc_cltNote` (`[text, bad]`). A tab whose mod is not loaded shows ACTIONS.
