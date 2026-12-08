#include "..\script_component.hpp"
/*
 * Author: MiszczuZPolski
 * Handle a server status answer from the extension: cache it and redraw the panels showing that server.
 *
 * Arguments:
 * 0: Server id <STRING>
 * 1..: Status data, see FUNC(renderServerStatus) <ANY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_serverId", ""], ["_status", ""], ["_info", ""]];

private _data = _this select [1];
TRACE_2("Server status received",_serverId,_data);

if (_status == "Offline") then {
    WARNING_2("Server %1 status query failed: %2",_serverId,_info);
};

(uiNamespace getVariable [QGVAR(statusCache), createHashMap]) set [_serverId, _data];

private _panels = uiNamespace getVariable [QGVAR(statusPanels), []];
{
    if (_x == _serverId) then {
        [(_panels select _forEachIndex) select 3, _data] call FUNC(renderServerStatus);
    };
} forEach (uiNamespace getVariable [QGVAR(panelServers), []]);

nil
