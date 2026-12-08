#include "..\script_component.hpp"
/*
 * Author: veteran29
 * Join a server. Meant to be used from main menu.
 * Based on article from KillZonekid
 *
 * Arguments:
 * 0: Spotlight tile control that was clicked <CONTROL>
 * 1: Server id, class name from CfgServers.hpp <STRING> (default: DEFAULT_SERVER)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_button", ["_serverId", DEFAULT_SERVER, [""]]];

private _cfg = CFG_SERVERS >> _serverId;
if (!isClass _cfg) exitWith {
    ERROR_1("Unknown server id %1",_serverId);
};

private _server = getText (_cfg >> "address");
private _port = getNumber (_cfg >> "port");
private _password = getText (_cfg >> "password");

// if no world is loaded missionNamespace will be empty
// copy logging function from uiNamespace
if (isNil "CBA_fnc_log") then {
    CBA_fnc_log = uiNamespace getVariable "CBA_fnc_log";
};
// Disable Enchanced Multiplayer Menu for compatiblity with this script
uiNamespace setVariable ["EMM_multiplayerMenu_enabled", false];

INFO_3("Auto joining %1 - %2:%3",_serverId,_server,_port);

connectToServer [_server, _port, _password];
nil
