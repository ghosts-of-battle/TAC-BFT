#include "script_component.hpp"
/*
 * Author: YonV
 * How to use the devices, in the map screen's diary (user, 2026-12-24: "write
 * a diary for how to use the devices"): a TAC-BMS subject, one page a device
 * or topic, then every setting, a page per Addon Options tab (user,
 * 2026-12-24: "all settings need to be listed and described in the diary";
 * diary_settings.inc.sqf, written by tools/gen_settings_doc.py). Added once to each unit the player is (CBA "unit" event), so it is
 * there again after a respawn. The keys named are the defaults; ESC >
 * Options > Controls > Configure Addons > TAC-BMS changes them.
 *
 * Arguments:
 * 0: The unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call tacbft_devices_fnc_diary
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit || {_unit getVariable [QGVAR(diaryDone), false]}) exitWith {};
_unit setVariable [QGVAR(diaryDone), true];

private _pages = [
    ["Start here", [
        "TAC-BMS: battle management on the devices you carry.",
        "",
        "Carry a device in the GPS slot or the inventory:",
        "- BMS Handheld or BMS RDC: walking view, bottom centre.",
        "- BMS Flight Handheld: bottom centre, on foot and flying.",
        "- BMS Flight Panel: one panel, lower corner.",
        "- BMS Flight Panels (Left) / (Right): two panels, one each lower corner.",
        "- BMS Tablet: the full screen.",
        "- ATAK S20 / S23: the ATAK phone.",
        "- BMS Watch: watch slot.",
        "",
        "Bind your keys first: ESC > Options > Controls > Configure Addons > TAC-BMS.",
        "Open Tablet has no default key. Bind it, or use ACE self-interaction.",
        "Pick what each app key opens: tablet > MENU > SETTINGS > KEYS."
    ]],
    ["Keys", [
        "F1 - F4: your apps 1 - 4.",
        "Shift + F1 - F4: tablet apps 5 - 8.",
        "F5 / F6: zoom in / out. On the tablet: scroll up / down.",
        "F7 / F8: left / right. A question on the screen: yes / no.",
        "Shift + F5 / F6: pick a message. Shift + F8: replies on the keys. Shift + F7: take them off.",
        "F9 / F10: watch back / next. Shift + F9 / F10: watch option / light.",
        "F11: troops in contact.",
        "Ctrl + F1 - F8: first radio, channel 1 - 8 (TFAR / ACRE), or select net 1 - 8.",
        "Ctrl + Shift + F1 - F8: second radio (TFAR / ACRE), or mute net 1 - 8.",
        "Ctrl + End: hide the device, and show it again.",
        "",
        "Numpad instead: Addon Options, Key layout. F1 - F9 move to numpad 1 - 9, F10 to numpad 0."
    ]],
    ["The tablet", [
        "Open Tablet opens it. Press again or ESC to close.",
        "No tablet: Open Tablet makes your phone or side device big.",
        "",
        "The map is first. Your apps open on the keys or from MENU.",
        "Same key again closes the app and goes back to the map.",
        "",
        "On the map:",
        "- Click the map or a mark: the tap wheel.",
        "- Hold left mouse: the action menu.",
        "- Mouse over the map: what you point at, box on the left.",
        "- Drag: move. Wheel: zoom.",
        "- Crosshair, top left: centre on you and follow.",
        "- Compass beside it: the arrow points north.",
        "- Top bar: your heading (HDG), grid, time, battery.",
        "- Layer drop-down: the layer you draw on.",
        "- Squad names: bottom left."
    ]],
    ["Vehicle tablets", [
        "In a vehicle, aircraft or boat, from a seat that has the system:",
        "ACE self-interaction > Vehicle System, Aircraft System or Boat System.",
        "Open Tablet opens it too when you are in an aircraft.",
        "",
        "It runs on the vehicle: no battery drain.",
        "VEHICLE tile: fuel, damage, ammo, crew. Fuel is green, yellow, then red.",
        "It closes when you get out."
    ]],
    ["Handheld and flight panel", [
        "F1 - F4: your app. Again: back to the map.",
        "F5 (up): back to the map from anywhere.",
        "Hold F6 - F8: a quick look at your app. Let go: the map.",
        "Open Tablet: make it big. Again: small.",
        "Ctrl + End: hide it.",
        "",
        "Top bar: network, mesh, grid, heading (HDG), new messages, battery.",
        "Compass, top left of the map: the arrow points north. Dark by day, white at night.",
        "Squad names, bottom left. Size: SETTINGS > SQUAD NAMES SIZE.",
        "In a vehicle the squad names are hidden."
    ]],
    ["Two flight panels", [
        "BMS Flight Panels (Left): F keys on the left panel. (Right): on the right.",
        "",
        "F-key panel, your apps:",
        "- F1 - F4: apps 1 - 4. F1 messages, F2 FLIGHT, F3 RADIO.",
        "- F5 / F6: up / down. Pick a message, or scroll it.",
        "- F8: read the message in full; its quick replies go on F1 - F4,",
        "  listed under it. F7: back, F1 - F4 are apps again.",
        "- Shift + F3 / F4: the app before / after.",
        "- Top bar: grid, heading, new messages, battery.",
        "",
        "FLIGHT (in an aircraft): status, speed, height, heading, engine,",
        "fuel, minutes of fuel left, joker / bingo, weapons, damage.",
        "",
        "The other panel is always the map:",
        "- Shift + F1 / F2: zoom in / out.",
        "- Alt + F3: turn a layer on / off. Default height shading.",
        "- Alt + F4: open an app. Set it in SETTINGS > KEYS.",
        "",
        "Each radio: two chips on each panel."
    ]],
    ["ATAK", [
        "Open ATAK: full screen. No default key. Or ACE self > Open ATAK.",
        "With no tablet carried, Open Tablet opens it too.",
        "",
        "Walking view at the bottom of the screen.",
        "Full screen: apps from the icons on top.",
        "Grey top bar: centre on you (left end), layer, heading (HDG), battery, the apps.",
        "Compass under the bar, the arrow points north (press: heading line).",
        "Mouse wheel: zoom. Drag: move the map. + / - buttons: setting Zoom buttons.",
        "BMS handheld full screen: its walking status bar on top.",
        "",
        "Carrying an ATAK and a BMS device: SETTINGS > DEVICE UP picks one.",
        "Switch ATAK / battle management: key, no default."
    ]],
    ["Watch", [
        "BMS Watch in the watch slot.",
        "Raise wrist watch: tap to keep it up, hold to look, again to put it away.",
        "F9 / F10: back / next screen.",
        "Time, squad, navigation, HALO, dive and nets.",
        "With a phone, side device or tablet it shows your squad and nets."
    ]],
    ["Messages", [
        "TAC//MSG, on the key you set for it.",
        "Open Message Reader: its own key, no default.",
        "",
        "Tablet: NEW, + TEMPLATE for a report, CHANGE for who gets it, SEND.",
        "Phone and one panel: Shift + F5 / F6 pick, Shift + F8 replies on the keys.",
        "Two flight panels: F5 / F6 pick, F8 read in full, F7 back.",
        "A question: F1 - F4 picks an answer. F7 / F8 yes / no.",
        "",
        "QUICK REPLIES: one key sends a reply into the thread.",
        "- The replies the thread takes: ROGER, WILCO, CLOSE and so on.",
        "  Only what you may send: your own message offers no WILCO.",
        "- Your own phrases: Addon Options, Quick replies (default WAIT ONE,",
        "  SMOKE OUT, LZ SECURE, NEGATIVE). Sent as the words.",
        "- More than four: Shift + F5 / F6 turns the page.",
        "- One sent, the keys go back to your apps.",
        "F11: troops in contact, from anywhere."
    ]],
    ["Marks and drawing", [
        "Tablet: MARK. Pick a tool: marker, line, square, circle or freehand.",
        "Marker: pick the side and icon. CONTROL makes it a control measure.",
        "Press the map, then PLACE. UNDO / REDO.",
        "",
        "It goes on the layer picked in the map's drop-down.",
        "MAP TOOLS: ruler, rings, route, line of sight. Press the tool, then the map."
    ]],
    ["Batteries", [
        "Each device has a battery. It runs down only while its screen is up.",
        "Notice at 20 %. At 0 the device goes down.",
        "",
        "Charging Pack: 3 charges. Fills every device you carry.",
        "ACE self-interaction > Connect charging pack, or its key."
    ]],
    ["Settings", [
        "Tablet > MENU > SETTINGS.",
        "- KEYS: what each key opens, for each device.",
        "- SQUAD ON THE MAP: number and name, or number only.",
        "- SQUAD NAMES SIZE: the handheld's squad names.",
        "- Key labels, frame light and more.",
        "",
        "Everything also in ESC > Options > Addon Options > TAC-BMS.",
        "Every setting is on the Settings pages below, by tab."
    ]]
];
// EVERY SETTING, a page per Addon Options tab, the player's first.
_pages append (
#include "\z\tacbft\addons\devices\diary_settings.inc.sqf"
);

if (!(_unit diarySubjectExists DIARY_SUBJECT)) then {_unit createDiarySubject [DIARY_SUBJECT, DIARY_NAME]};
// Each new page goes on top: added last to first, they read in order.
reverse _pages;
{
    _x params ["_title", "_lines"];
    _unit createDiaryRecord [DIARY_SUBJECT, [_title, _lines joinString "<br/>"]];
} forEach _pages;
