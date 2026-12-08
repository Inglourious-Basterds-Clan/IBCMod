#include "..\script_component.hpp"
/*
 * Author: veteran29, MiszczuZPolski
 * Inject a server status panel above every spotlight tile of the main menu.
 * Based on Arma Forces Mod extension_main_menu.
 *
 * Arguments:
 * 0: Main display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_display"];

private _tiles = (SPOTLIGHT_GROUPS apply {_display displayCtrl _x}) select {!isNull _x};
if (_tiles isEqualTo []) exitWith {
    WARNING("Spotlight tiles not found, server status panels not added");
};

// same panel height everywhere, the side tiles are smaller than the center one
private _ctrlCenter = _display displayCtrl IDC_MAIN_SPOTLIGHT_GROUP_1;
if (isNull _ctrlCenter) then {_ctrlCenter = _tiles select 0};
private _panelH = ((ctrlPosition _ctrlCenter) select 3) / 2.4;

private _panels = _tiles apply {
    ctrlPosition _x params ["_posX", "_posY", "_posW"];

    private _ctrlGroup = _display ctrlCreate ["RscControlsGroupNoScrollbars", -1];
    _ctrlGroup ctrlSetPosition [_posX, _posY - _panelH, _posW, _panelH];
    _ctrlGroup ctrlCommit 0;

    // header (server name), shown through the empty first line of the body text
    private _ctrlHeader = _display ctrlCreate ["RscStructuredText", -1, _ctrlGroup];
    _ctrlHeader ctrlSetPosition [0, 0, _posW, _panelH];
    _ctrlHeader ctrlEnable false;
    _ctrlHeader ctrlCommit 0;

    private _ctrlText = _display ctrlCreate ["RscStructuredText", -1, _ctrlGroup];
    _ctrlText ctrlSetBackgroundColor [0, 0, 0, 0.5];
    _ctrlText ctrlSetPosition [0, 0, _posW, _panelH];
    _ctrlText ctrlEnable false;
    _ctrlText ctrlCommit 0;

    [_x, _ctrlGroup, _ctrlHeader, _ctrlText]
};

private _servers = "true" configClasses CFG_SERVERS;
uiNamespace setVariable [QGVAR(serverIds), _servers apply {configName _x}];
uiNamespace setVariable [QGVAR(serverNames), _servers apply {getText (_x >> "name")}];
uiNamespace setVariable [QGVAR(statusPanels), _panels];
uiNamespace setVariable [QGVAR(panelServers), _panels apply {"?"}]; // forces first resolve
if (isNil {uiNamespace getVariable QGVAR(statusCache)}) then {
    uiNamespace setVariable [QGVAR(statusCache), createHashMap];
};

// Mouse events fire continuously while the menu is in use, requests are throttled.
// Used instead of a spawned loop, which would not survive main menu scene changes.
_display displayAddEventHandler ["MouseMoving", {with uiNamespace do {[] call FUNC(requestServerStatus)}}];
_display displayAddEventHandler ["MouseHolding", {with uiNamespace do {[] call FUNC(requestServerStatus)}}];

[true] call FUNC(requestServerStatus);

nil
