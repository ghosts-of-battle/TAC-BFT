# Squad

`tacbft_app_squad`

SQUAD STATUS (DESIGN_OS.md 7.4 step 11: its own addon, O29). Moved out of `tacbft_tacpad_apps` unchanged. The squad rail on the map stays `tacbft_tacpad_apps`' `panelSquad`, and opens this.

- Full size: the strength in one line, then the section table (a leader: the platoon) the whole width of a wide pane. A picked man's MEMBER page (`fnc_member`) stands on the right, and the table keeps `COLS_PICKED`.
- **MY STATUS** (`fnc_status`, app id `mystatus`, `CfgTacbftApps.hpp`): your own ACE report and a note. Only the tablet bar's MY STATUS opens it: not in MENU, on no key. A press is published at once; the note (160 characters) with SEND NOTE. The note shows on the man's MEMBER page. The pane is as tall as what is in it (`pane = "small"`).
- Each row: his BFT mark (`fnc_icon`), his LINK on DATA (`fnc_link`); AMMO is `fnc_ammoState`.
- On the tablet SQUAD is a button on the top bar (beside MY STATUS), not an app: not in MENU, MORE or the tablet's keys (user, 2026-12-22). The phone and side devices keep its page.
- A medic (`tacbft_app_medic_fnc_isMedic`) pressing a name gets the MEDIC app's patient page on that man; the rest of the row selects him as before.
- No tile on the band.
- Small devices (16:7, 3:5): its own page (DESIGN_OS.md 7.1 / 7.3: "quick view-only", filters all / squad / platoon). `fnc_page` gives the page (`tacbft_devices_pageProviders`); `fnc_pageView` draws it; Shift + UP / DOWN step the filter, hinted with the filter each goes to (`fnc_pageKeys`).
  - SQUAD: his men, one a line: name, KIA / DOWN / WIA / OK, distance and bearing.
  - PLATOON: his platoon's squads (`tacbft_players_fnc_platoonOf`; without it his own squad). ALL: every squad on his side with a player. One squad a line: effective, and DOWN / WIA / KIA counts.
- Kept names: the selection (`tacbft_tacpad_apps_squadSelected`, the rail sets it), a man's ACE letters (`tacbft_tacpad_apps_ace`, on the unit), his note (`tacbft_tacpad_apps_aceNote`, on the unit) and his radio (`tacbft_tacpad_apps_radio`, on the unit).

App id `squad`. Not checked in game.

## Server settings

CBA settings, global: the server's value goes to every player. Addon Options (the TAC-BFT Server tabs) or the mission's `cba_settings.sqf` (docs/new/SETTINGS_CONFIG.md). The variable is `tacbft_app_squad_<name>`.

| Name | Type | Default | What |
|---|---|---|---|
| `on` | CHECKBOX | on | Off: no SQUAD (and no MY STATUS) app. Tab 2 Apps. Needs a restart. |
