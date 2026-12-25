// Who may do what
PREP(canEdit);
PREP(canPlace);
PREP(filterMatch);
PREP(viewNow);
PREP(viewToggle);
PREP(pageView);
PREP(isHQ);
PREP(isMember);
PREP(owns);

// The measures: the published list, one measure, its label, the checks
PREP(measureList);
PREP(measureGet);
PREP(measureLabel);
PREP(measureCheck);
PREP(publish);

// The board: rows, the client's copy, words, view options
PREP(orbatSide);
PREP(boardRows);
PREP(board);
PREP(statusText);
PREP(columnName);
PREP(markerGet);
PREP(markerList);
PREP(columnFind);
PREP(squadGroup);
PREP(squadKeys);
PREP(boardKeyValid);
PREP(reporter);
PREP(clock);
PREP(reportLine);

// The server: requests from the clients (remoteExecCall), its own state
PREP(srvMeasureSave);
PREP(srvMeasureDelete);
PREP(srvBoardColumn);
PREP(srvBoardTrack);
PREP(srvStatus);
PREP(srvOverride);
PREP(srvTic);
PREP(srvBoard);
PREP(srvBoardPublish);
PREP(srvSetStatus);
PREP(srvStateLoad);
PREP(srvStateSave);
PREP(srvReport);
PREP(srvTick);
PREP(srvFiled);
PREP(srvOrderLoad);
PREP(registerTemplates);

// The client on the server's word: a report, a prompt, an air warning
PREP(sendReport);
PREP(promptReport);
PREP(airWarn);

// On the map, in the world, and what the player's movement means
PREP(layerRows);
PREP(nearest);
PREP(draw);
PREP(tick);
PREP(report);
PREP(inNoFire);

// The tablet app, its tile, the C2 DRAW cells
PREP(app);
PREP(appBoard);
PREP(appBoardList);
PREP(boardMenu);
PREP(boardWait);
PREP(columnDistance);
PREP(appDraw);
PREP(appList);
PREP(tile);
PREP(drawAction);
// MAP FIRST: its layer on the map while open (docs/new/PLAN_ATAK_STYLE.md step 15).
PREP(paneLayer);
