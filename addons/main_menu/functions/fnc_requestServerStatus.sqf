#include "..\script_component.hpp"
/*
 * Author: MiszczuZPolski
 * Ask the extension for the status of every server shown in the main menu (throttled).
 * Answers arrive asynchronously through the ExtensionCallback mission event.
 *
 * Arguments:
 * 0: Ignore throttling <BOOL> (default: false)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_force", false]];

private _shown = call FUNC(resolveServerPanels);

if (!_force && {diag_tickTime < uiNamespace getVariable [QGVAR(nextStatusRequest), 0]}) exitWith {};
uiNamespace setVariable [QGVAR(nextStatusRequest), diag_tickTime + SERVER_STATUS_INTERVAL];

// Mission event handlers are dropped whenever the main menu background scene changes,
// missionNamespace is reset together with them, so the stored id tells if it still exists.
if (missionNamespace getVariable [QGVAR(statusEH), -1] == -1) then {
    private _id = addMissionEventHandler ["ExtensionCallback", {
        params ["_name", "_function", "_data"];
        if (_name != EXT || {_function != "server_status"}) exitWith {};

        // no world loaded = empty missionNamespace, functions live in uiNamespace
        with uiNamespace do {
            (parseSimpleArray _data) call FUNC(updateServerStatus);
        };
    }];
    missionNamespace setVariable [QGVAR(statusEH), _id];
};

{
    private _cfg = CFG_SERVERS >> _x;
    TRACE_3("Requesting server status",_x,getText (_cfg >> "address"),getNumber (_cfg >> "queryPort"));

    (EXT callExtension ["server_status", [_x, getText (_cfg >> "address"), getNumber (_cfg >> "queryPort")]]) params ["", "", ["_error", 0]];
    if (_error != 0) then {
        WARNING_2("server_status call for %1 failed, error code %2 (extension missing or blocked?)",_x,_error);
    };
} forEach ((_shown arrayIntersect _shown) - [""]);

nil
