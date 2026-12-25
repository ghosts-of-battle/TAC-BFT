PREP(init);
PREP(autoEnable);
PREP(loop);
PREP(draw);
PREP(drawMemberKey);
PREP(drawMembers);
PREP(drawHeight);
PREP(drawLabel);
PREP(memberNumber);
// The buddy pair, picked by ACE interaction (user, 2026-11-05)
PREP(buddyAdd);
PREP(buddySet);
PREP(buddyOf);
// The friendlies the picture tracks, for the danger-close check and Point Man
PREP(remove);

PREP(getGroupPosition);
PREP(getGroupMarkerShape);

PREP(settingsAdd);
PREP(settingsIcons);
PREP(settingsColors);
PREP(settingsNames);

PREP(networkAdd);
PREP(networkRemove);
PREP(networkClear);
PREP(networkAddObserver);
PREP(networkRemoveObserver);
PREP(networkClearObserved);

PREP(findGroups);
PREP(describeGroup);
PREP(isAdmin);

// The track table: one track per device carrier or crewed vehicle
// (docs/DESIGN_BFT_FUNCTIONS.md, PORT.md P7)
PREP(carriesDevice);
PREP(canRead);
PREP(trackType);
PREP(trackIcon);
PREP(trackState);
PREP(trackTick);
PREP(linkUpdate);
PREP(linkState);
PREP(getTracks);
PREP(getCounts);
PREP(drawPrepare);
PREP(drawTracks);
PREP(ageText);
PREP(squadAbbrev);
PREP(squadShort);
PREP(addReportedTrack);
PREP(clearTrack);
PREP(assignTargetNumber);

// Mode, break-through (DESIGN_BFT_UI.md section 3)
PREP(openClass);
// SETTINGS > BFT and the BFT tile (sections 5, 11)
PREP(filter);
PREP(setFilter);
PREP(tile);
PREP(settingsRows);
// Icon action menus (section 8)
PREP(trackById);
PREP(hitTest);
PREP(mapClick);
PREP(menuOpen);
PREP(menuClose);
PREP(menuActions);
PREP(menuAct);
PREP(act);
PREP(details);
PREP(editTrack);
PREP(drawOverlays);
// Layers
PREP(viewClass);
PREP(layerShow);
PREP(layerGroups);
PREP(markerLayer);
PREP(markerControl);
PREP(layersPanel);
PREP(layersList);
PREP(setLayer);
PREP(registerLayer);
PREP(registerChannelLayer);
// Measures and shapes (DESIGN_C2_APP.md "BFT changes")
PREP(measureTypes);
PREP(measureType);
PREP(shapeOutline);
PREP(shapeContains);
PREP(shapeCrossed);
PREP(shapeDistance);
PREP(shapeGeometry);
PREP(shapeDraw);
PREP(segmentsCross);
PREP(segmentDistance);
PREP(triangulate);
PREP(runwayNumbers);
PREP(drawRunway);
// Runways and helipads (DESIGN_VIEWS.md sections 6, 7)
PREP(placeName);
PREP(scanAirfields);
PREP(scanHelipads);
PREP(scanTerrain);
PREP(radialTarget);
PREP(radialItems);
