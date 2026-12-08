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

// panels start empty, FUNC(renderServerStatus) sizes them to their text
private _panels = _tiles apply {
    ctrlPosition _x params ["_posX", "_posY", "_posW"];

    private _ctrlGroup = _display ctrlCreate ["RscControlsGroupNoScrollbars", -1];
    _ctrlGroup ctrlSetPosition [_posX, _posY, _posW, 0];
    _ctrlGroup ctrlCommit 0;

    // colored by server status
    private _ctrlBar = _display ctrlCreate ["RscText", -1, _ctrlGroup];
    _ctrlBar ctrlSetPosition [0, 0, _posW, 0];
    _ctrlBar ctrlEnable false;
    _ctrlBar ctrlCommit 0;

    // server name and status
    private _ctrlText = _display ctrlCreate ["RscStructuredText", -1, _ctrlGroup];
    _ctrlText ctrlSetBackgroundColor [0, 0, 0, 0.65];
    _ctrlText ctrlSetPosition [0, 0, _posW, 0];
    _ctrlText ctrlEnable false;
    _ctrlText ctrlCommit 0;

    [_x, _ctrlGroup, _ctrlText, _ctrlBar]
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
// Also lays the server spotlights out once vanilla created them (on the first mouse move).
{
    _display displayAddEventHandler [_x, {
        params ["_display"];
        with uiNamespace do {
            [_display] call FUNC(layoutSpotlights);
            [] call FUNC(requestServerStatus);
        };
    }];
} forEach ["MouseMoving", "MouseHolding"];

[true] call FUNC(requestServerStatus);

nil
