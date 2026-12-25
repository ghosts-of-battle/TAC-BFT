// The shared row. Every list in the suite is drawn with it, so they cannot
// drift apart in padding, type size or divider weight.
PREP(row);
// ...and the shared key/value list (review 2026-11-01, decision R2)
PREP(kvRow);
PREP(readerRow);

// Panels
PREP(panelTiles);
PREP(panelSquad);
PREP(panelReader);
PREP(panelTools);
PREP(toolsRefresh);
PREP(c2Can);
PREP(c2Cells);
PREP(panelToolsBtn);
PREP(panelSettings);
PREP(panelHide);
PREP(panelTic);
PREP(ticSend);

// Tile contents, in one place so the band has one source, and the band's
// order of them, shared with the settings
PREP(tileData);
PREP(tileOpen);
// ...and a tile's live words and colours, written in place on refresh (R8)
PREP(tileLive);
PREP(tileOrder);
// ...and the device arrows' page turn (user, 2026-10-31)
PREP(tilePageStep);

// Full-size apps. The other apps are their own addons (tacbft_app_*,
// DESIGN_OS.md 7.4 step 11, O29).
PREP(appSettings);
PREP(appMenu);
PREP(setSetting);
PREP(settingLocked);
PREP(settingStep);
PREP(settingCycle);
PREP(missionSchemes);
PREP(toggleNet);

// The page kit - the shared panel vocabulary for boards. The RADIO board (the
// TAC//VOIP app) is TAC-VOIP's tacbft_app_voip; it draws with these panels.
PREP(appPagePanel);
PREP(appPageTabs);
PREP(appPageButton);
PREP(appPageBar);
// RF's quality on the player's own sets (tacbft_app_squad reads it,
// and the TAC//VOIP app). Calling is TAC-VOIP's (DESIGN_OS.md O27).
PREP(radioRfNodes);
PREP(radioRfQuality);

// The notices log, opened from settings, the MSG tile and the reader rail.
PREP(openLog);
// The LOG app - the notices log in the MENU and on a tile (2026-11-09).
PREP(appLog);
PREP(appLogPane);
// The player's live-tile layout: which tiles, in which slots.
PREP(tileLayout);
PREP(tileLayoutSet);
// ...and every tile it can place, the providers' included (notes, 2026-10-30).
PREP(tileChoices);
