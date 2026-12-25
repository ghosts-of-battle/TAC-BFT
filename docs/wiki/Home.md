# TAC-BMS

- [Features](Features): what each device and app does
- [In-game settings](In-Game-Settings): every page of SETTINGS on the device
- [Message templates](Message-Templates): what each one is for, and how to edit them
- [Admins](Admins): where to put Steam IDs, and the admin panel
- CBA settings: [server](Server-Settings), [player](Player-Settings)
- [Config files](Mission-Setup): what they are and how to edit them
- [Keybinds](Keybinds)

## Quick FYIs

> **HOW TO ADD ADMINS**
>
> Put their Steam IDs in this CBA setting, a comma between:
>
> `force tacbft_common_admins = "76561190000000001,76561190000000002";`
>
> **Every mission:** in `Arma 3\userconfig\cba_settings.sqf` on the server, which needs `-filePatching`.  
> **One mission:** in the mission's `cba_settings.sqf`, or Eden's Addon Options.
>
> Restart the mission after. More: [Admins](Admins).

<!-- -->

> **HOW TO EDIT MESSAGE TEMPLATES**
>
> 1. Put your template in `tac\bft\cards.hpp` in the mission folder.
> 2. Set this CBA setting, or your templates are not used:
>
> `force tacbft_messaging_templateSet = "custom";`
>
> Load the mission again after. How to write one: [Message templates](Message-Templates#edit-them).
