// Geometry: where a frame and its screen land on this monitor.
PREP(layout);
PREP(frameAspect);
PREP(frameTexture);
PREP(frameClass);
PREP(hintDraw);
PREP(hintPlace);
PREP(hintWords);
PREP(battIcon);
PREP(boot);
PREP(presetUnit);
PREP(appOrder);
PREP(appReady);
PREP(orderChoices);
PREP(orderPick);

// The dialog's own lifecycle - handing the host to the shell and taking it back.
PREP(onLoad);
PREP(onUnload);
PREP(crewSeat);
PREP(handheldFull);
PREP(vehicleSystemSeats);

// The frame's keys: F1-F4 to an app, left/right round the apps.
PREP(keyDown);
PREP(keyButtons);
PREP(scrollScreen);
PREP(softKey);
// The key sets per device, a key's word, and the nets while a radio key is held.
PREP(keyValues);
PREP(keyWord);
PREP(keyNets);
PREP(hintFit);
// The pop-up hints.
PREP(tips);
PREP(tipDue);
PREP(tipShow);
PREP(tipClose);
PREP(tipReset);
PREP(tipSmall);
PREP(tipSmallClose);
// The apps an app key may open: the built-ins, then CfgTacbftApps.
PREP(appKeyChoices);
PREP(tabletRadioTab);
PREP(tabletReframe);

// THE TABLET SCREEN: its rows round the map, the tick that keeps them, what
// each row draws, the notification line's click, and the vehicle's ON BOARD rail.
PREP(tabletRows);
PREP(tabletChrome);
PREP(tabletTick);
PREP(tabletBar);
PREP(tabletNotify);
PREP(tabletLog);
PREP(tabletNets);
// The tablet's readout over the map's foot, and reopening the tablet.
PREP(tabletCursor);
PREP(tabletReopen);
PREP(vehicleName);
PREP(vehicleSeats);

// VEHICLE STATUS, the vehicle tablet's own app: the reads it is made of, the
// lines it draws, a column of them, the page and its live tile.
PREP(vehicleDamage);
PREP(vehicleFuel);
PREP(vehicleAmmo);
PREP(vehicleRf);
PREP(vehicleLines);
PREP(vehicleMeasure);
PREP(vehicleColumn);
PREP(appVehicle);
PREP(vehicleTile);

// The way in and out.
PREP(open);
PREP(close);
PREP(toggle);

// THE WALKING VIEW: the phone and side devices as a title layer.
// Which device is assigned, where it lands, and the layer's lifecycle.
PREP(overlayDevice);
PREP(overlayItem);
PREP(carries);
PREP(fullScreen);
PREP(overlayDevices);
PREP(overlayFlying);
PREP(overlayPage);
PREP(overlayTable);
PREP(radioPageView);
PREP(overlayPageKey);
PREP(overlayPageSet);
PREP(overlaySlot);
PREP(lookEnd);
PREP(lookStart);
PREP(lookValues);
PREP(pageTiles);
PREP(overlayKeysEdge);
PREP(replyPage);
PREP(altTrack);
PREP(wheelScroll);
PREP(workspaces);
PREP(mapPanelZoom);
PREP(overlayEdge);
PREP(overlayLayout);
// full / landscape / portrait (notes, 2026-10-30)
PREP(deviceClass);
PREP(overlayOpen);
PREP(overlayClose);
PREP(overlayPlace);
PREP(overlayRows);
PREP(overlayHidden);
PREP(overlaySetShown);
// The tick that keeps it honest, and what it draws.
PREP(overlayTick);
PREP(overlayDraw);
PREP(overlayDrawRings);
// Drone marks on its map: the fleet re-read on the tick, drawn each frame.
PREP(overlayFollow);
PREP(overlayNets);
PREP(overlayRf);
// Whether voice has the player on radio silence, for the receive-only R.
PREP(radioSilent);
PREP(overlaySquad);
// Wounded and no link: the tests the squad list and the map's member marks
// share, and the marks left on the map control for tacbft_bft to draw.
PREP(overlayMemberFlags);
PREP(overlayMap);
PREP(overlayMsg);
PREP(msgThreads);
PREP(msgReply);
PREP(overlayMarks);
PREP(overlayTalker);
PREP(overlayAsk);
// The ways in and the player's choices: the key, the edge a side device sits
// on, the six buttons printed on the frame (by keybind - the layer takes no
// mouse), and the rows the tablet's SETTINGS shows for all of it.
PREP(overlayToggle);
PREP(overlaySetEdge);
PREP(overlayButton);
PREP(overlayZoom);
PREP(settingsRows);

// GAME VOICE on the devices: who is talking, and the RADIO app on the phone and
// side devices - its toggle, its rows, its keys and its drawing. Calling is
// TAC-VOIP's (DESIGN_OS.md O27, tacbft_tacpad_callHooks).
PREP(voiceTalkers);
PREP(radioApp);
PREP(radioRows);
PREP(radioKey);
PREP(radioDraw);

PREP(overlayGrid);
PREP(netOutline);
PREP(netSelect);
// The eight net buttons, two pages of four (user, 2026-11-07).
PREP(netEntries);
PREP(netButtons);
PREP(netChannels);
PREP(radioChip);
PREP(radioPages);
PREP(radioRowsDraw);
PREP(overlayRadioRows);
PREP(netChip);
PREP(netPageStep);
PREP(netAssign);
PREP(keybindFree);
PREP(keyDefault);
PREP(keyOwned);
PREP(channelText);
PREP(deviceFacts);
PREP(overlayStatus);
PREP(overlayProviders);

// A bound key named for a screen line (user, 2026-10-24).
PREP(keyLabel);
PREP(keyIcon);
// Ctrl + the net's number mutes it (user, 2026-10-25).
PREP(netMute);
PREP(mfBuild);
PREP(mfFloat);
PREP(mfUnit);
PREP(mfTop);
PREP(mfLayer);
PREP(mfFollowSet);
PREP(mfFollow);
PREP(mfRegisterTool);
PREP(mfToolPress);
PREP(mfFlyout);
PREP(keyPage);
PREP(mfAccent);
PREP(mfContacts);
PREP(mfContactShow);
PREP(mfPaneRect);
PREP(mfPaneDraw);
PREP(mfTiles);
PREP(picture);
PREP(mfLive);
PREP(mfKey);
PREP(appName);
PREP(mfDetails);
PREP(mfTap);
PREP(mfSelectDraw);
PREP(navPageArrow);
PREP(navPageEntry);
PREP(navPageView);
PREP(presetApply);
PREP(presetReset);
PREP(setup);
PREP(setupPick);
// SIDE LAYOUT A: a 3:5 panel's app page, and two side panels as one device.
PREP(sidePage);
PREP(sideReplies);
PREP(sideList);
PREP(sideDraw);
PREP(sideKey);
PREP(pairApp);
PREP(pairRadioRows);
PREP(mapLayerToggle);
PREP(msgList);
PREP(radioList);
PREP(overlayPair);
PREP(overlayRole);
PREP(overlayPageSlot);
// The net chips' transmit risk, set by another mod.
PREP(setNetRisk);
PREP(netRisk);
PREP(netRiskBar);
PREP(tabletRiskBar);
PREP(diary);
