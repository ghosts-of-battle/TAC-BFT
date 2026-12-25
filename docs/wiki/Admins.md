# Admins

## Add an admin

> **Put his Steam ID in the CBA setting `tacbft_common_admins`.**
> A comma between IDs. It is read when the mission starts, so restart the mission after a change.

Use one of these:

| Where | What to do |
|---|---|
| Server, for every mission | Add the line below to `Arma 3\userconfig\cba_settings.sqf` on the server |
| One mission, in a file | Add the line below to `cba_settings.sqf` in the mission folder |
| One mission, in Eden | Settings > Addon Options > **Mission** tab > **TAC-BMS Server: Admins** > **Admins** |

```sqf
force tacbft_common_admins = "76561190000000001,76561190000000002";
```

What each file needs to work: [cba_settings.sqf](File-cba-settings).

## Find a Steam ID

- It is 17 digits and starts with 7656.
- **In game, as an admin:** SETTINGS > ADMINS on the tablet lists every player with his Steam ID, to copy.
- **In Steam:** click your name at the top right > Account details. It is under your account name.

## Who else is an admin

- The host.
- Anyone logged in with `#login`.
- Anyone with a Zeus.

The code box on the admin panel is only for the host, `#login` and the Steam IDs on the list.

## Open the admin panel

Press **Pause**, or **ADMIN** on the tablet's top bar. Any player can write to the admins with **Shift + Pause**.

| Tab | What it does |
|---|---|
| ACTIONS | Go to, bring, unstuck, spectate, message, arsenal, kick, ban |
| FIND | A camera on the player. Marks him with smoke, a flare or an IR strobe |
| MEDICAL | Stabilize, wake up, heal |
| VEHICLE | Repair, refuel, rearm, unstuck |
| SKILLS | Makes him a medic, engineer, EOD or UAV operator for this mission |
| Top bar | Time and weather, end the mission, messages, server |

![Admin panel](images/admin.jpg)

![Admin panel: medical](images/admin_medical.jpg)

![Admin panel: skills](images/admin_skills.jpg)

![Admin panel: server](images/admin_server.jpg)

On the panel's map:

| Press | Does |
|---|---|
| A man | Picks him |
| Shift + the map | Sends the picked man there |
| Shift + Ctrl + the map | Sends his group there |
| Alt + the map | Takes you there |
