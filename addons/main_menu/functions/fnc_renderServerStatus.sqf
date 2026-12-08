#include "..\script_component.hpp"
/*
 * Author: veteran29, MiszczuZPolski
 * Draw server status into a status panel text control.
 * Empty data shows the loading state.
 *
 * Arguments:
 * 0: Status panel text control <CONTROL>
 * 1: Status data <ARRAY>
 *    0: Status, "Online" or "Offline" <STRING>
 *    1: Server state number as string, or error message when offline <STRING>
 *    2: Mission name <STRING>
 *    3: Players count <STRING>
 *    4: Max players <STRING>
 *    5: Map <STRING>
 *    6: Server name <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

// standard margins of text controls
#define MARGINS 0.0016
#define FONT "RobotoCondensed"

params ["_ctrlText", ["_data", []]];
_data params [
    ["_status", ""],
    ["_state", "-1"],
    ["_mission", ""],
    ["_players", ""],
    ["_playersMax", ""],
    ["_map", ""]
];

if (isNull _ctrlText) exitWith {};

private _online = _status == "Online";

private _statusText = switch (_status) do {
    case "Online": {
        private _stateNames = [
            LLSTRING(State_Waiting),    // 0 none
            LLSTRING(State_Waiting),    // 1 selecting mission
            LLSTRING(State_Editing),    // 2 editing
            LLSTRING(State_Roles),      // 3 assigning roles
            LLSTRING(State_Loading),    // 4 sending mission
            LLSTRING(State_Loading),    // 5 loading
            LLSTRING(State_Briefing),   // 6 briefing
            LLSTRING(State_Playing),    // 7 playing
            LLSTRING(State_Debriefing), // 8 debriefing
            LLSTRING(State_Aborted)     // 9 mission aborted
        ];
        private _stateName = _stateNames param [parseNumber _state, ""];

        format ["<t color='#77dd77'>%1</t>%2", LLSTRING(Online), ["", format [" - %1", _stateName]] select (_stateName != "")]
    };
    case "Offline": {
        format ["<t color='#ff6961'>%1</t>", LLSTRING(Offline)]
    };
    default {LLSTRING(Loading)};
};

// no mission is running while the server waits in mission selection
private _missionText = ["-", _mission] select (_online && {_mission != ""} && {!(parseNumber _state in [0, 1])});
private _playersText = ["-", format ["%1/%2", _players, _playersMax]] select _online;
private _mapText = ["-", _map] select (_online && {_map != ""});

///--- Trim mission name to fit into the container
private _fontH = ctrlFontHeight _ctrlText;
private _headerW = (format ["%1:  ", LLSTRING(Mission)]) getTextWidth [FONT, _fontH * 1.1];
private _maxW = (ctrlPosition _ctrlText) select 2;

while {
    count _missionText > 3
    && {_headerW + (_missionText getTextWidth [FONT, _fontH * 1.11]) + MARGINS > _maxW}
} do {
    _missionText = (_missionText select [0, count _missionText - 4]) + "...";
};
///-------------

// names come from the server, keep them from breaking structured text
private _fnc_escape = {((_this regexReplace ["&", "&amp;"]) regexReplace ["<", "&lt;"]) regexReplace [">", "&gt;"]};
_missionText = _missionText call _fnc_escape;
_mapText = _mapText call _fnc_escape;

private _text = [
    "<t size='1.1'>",
    format ["<br/>%1:  <t size='1'>%2</t>", LLSTRING(Status), _statusText],
    format ["<br/>%1:  <t size='1'>%2</t>", LLSTRING(Mission), _missionText],
    format ["<br/>%1:  <t size='1'>%2</t>", LLSTRING(Players), _playersText],
    format ["<br/>%1:  <t size='1'>%2</t>", LLSTRING(Map), _mapText],
    "</t>"
] joinString "";

_ctrlText ctrlSetStructuredText parseText _text;

nil
