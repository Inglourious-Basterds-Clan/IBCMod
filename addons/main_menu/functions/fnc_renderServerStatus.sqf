#include "..\script_component.hpp"
/*
 * Author: veteran29, MiszczuZPolski
 * Draw server status into a status panel, fit the panel to its text and color its status bar.
 * Also shows the current map picture on the panel's spotlight tile.
 * Empty data shows the loading state.
 *
 * Arguments:
 * 0: Status panel, see FUNC(addServerStatusPanel) <ARRAY>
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
// status bar on top of the panel
#define BAR_H (4 * pixelH)
#define COLOR_MAP_MISSING "#fdca47"
// size of the IBC logo on a tile, relative to the tile
#define LOGO_SCALE 0.5

params ["_panel", ["_data", []]];
_panel params ["_ctrlTile", "_ctrlGroup", "_ctrlText", "_ctrlBar"];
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
private _stateNumber = parseNumber _state;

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
        private _stateName = _stateNames param [_stateNumber, ""];

        format ["<t color='#77dd77'>%1</t>%2", LLSTRING(Online), ["", format [" - %1", _stateName]] select (_stateName != "")]
    };
    case "Offline": {
        format ["<t color='#ff6961'>%1</t>", LLSTRING(Offline)]
    };
    default {LLSTRING(Loading)};
};

// no mission is running while the server waits in mission selection
private _missionText = ["-", _mission] select (_online && {_mission != ""} && {!(_stateNumber in [0, 1])});
private _playersText = ["-", format ["%1/%2", _players, _playersMax]] select _online;
private _mapText = ["-", _map] select (_online && {_map != ""});

// map set by the server, missing when this client does not have it (Zeus ops often add one)
private _mapPicture = "";
private _mapMissing = false;
if (_online && {_map != ""}) then {
    private _cfgWorld = configFile >> "CfgWorlds" >> _map;
    _mapMissing = !isClass _cfgWorld;
    _mapPicture = getText (_cfgWorld >> "pictureMap");
};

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
private _mapLine = [_mapText, format ["<t color='%1'>%2 (%3)</t>", COLOR_MAP_MISSING, _mapText, LLSTRING(MapMissing)]] select _mapMissing;

private _name = (toUpper (_ctrlText getVariable [QGVAR(serverName), ""])) call _fnc_escape;

private _text = [
    format ["<t align='center' size='1.25' font='RobotoCondensedBold'>%1</t>", _name],
    "<t size='1.1'>",
    format ["<br/>%1:  <t size='1'>%2</t>", LLSTRING(Status), _statusText],
    format ["<br/>%1:  <t size='1'>%2</t>", LLSTRING(Mission), _missionText],
    format ["<br/>%1:  <t size='1'>%2</t>", LLSTRING(Players), _playersText],
    format ["<br/>%1:  <t size='1'>%2</t>", LLSTRING(Map), _mapLine],
    "</t>"
] joinString "";

_ctrlText ctrlSetStructuredText parseText _text;

///--- Fit the panel to its text, bottom edge stays on top of the tile
private _barH = BAR_H;
private _textH = ctrlTextHeight _ctrlText;
ctrlPosition _ctrlTile params ["_tileX", "_tileY", "_tileW"];

_ctrlGroup ctrlSetPosition [_tileX, _tileY - _barH - _textH, _tileW, _barH + _textH];
_ctrlGroup ctrlCommit 0;
_ctrlBar ctrlSetPosition [0, 0, _tileW, _barH];
_ctrlBar ctrlCommit 0;
_ctrlText ctrlSetPosition [0, _barH, _tileW, _textH];
_ctrlText ctrlCommit 0;

// green playing a mission, yellow waiting / loading, red offline, grey unknown yet
_ctrlBar ctrlSetBackgroundColor (switch (true) do {
    case (_status == "Offline"): {[1, 0.41, 0.38, 1]};
    case (_online && {_stateNumber in [6, 7, 8]}): {[0.47, 0.87, 0.47, 1]};
    case _online: {[0.99, 0.79, 0.28, 1]};
    default {[0.5, 0.5, 0.5, 1]};
});

///--- Map picture on the tile, IBC logo when there is no map or it is not installed
if !(ctrlIDC _ctrlTile in SPOTLIGHT_GROUPS) then { // only tiles moved by FUNC(layoutSpotlights)
    private _ctrlPicture = _ctrlTile controlsGroupCtrl IDC_MAIN_SPOTLIGHT_PICTURE;
    private _default = _ctrlPicture getVariable QGVAR(defaultPicture);
    if (isNil "_default") then {
        _default = ctrlText _ctrlPicture;
        _ctrlPicture setVariable [QGVAR(defaultPicture), _default];
    };

    private _picture = ["", _mapPicture] select _online;
    if (_picture == "") then {_picture = _default};
    if (ctrlText _ctrlPicture != _picture) then {_ctrlPicture ctrlSetText _picture};

    // map fills the tile, the logo is shown at LOGO_SCALE in its center
    private _fullPos = _ctrlPicture getVariable QGVAR(picturePos);
    if (isNil "_fullPos") then {
        _fullPos = ctrlPosition _ctrlPicture;
        _ctrlPicture setVariable [QGVAR(picturePos), _fullPos];
    };
    _fullPos params ["_picX", "_picY", "_picW", "_picH"];
    private _scale = [1, LOGO_SCALE] select (_picture == _default);
    _ctrlPicture ctrlSetPosition [
        _picX + _picW * (1 - _scale) / 2,
        _picY + _picH * (1 - _scale) / 2,
        _picW * _scale,
        _picH * _scale
    ];

    // offline server dimmed against the black tile background
    // (fade, not text color: vanilla resets the picture color on hover)
    _ctrlPicture ctrlSetFade ([0, 0.7] select (_status == "Offline"));
    _ctrlPicture ctrlCommit 0;

    // label over the logo when the server runs a map this client does not have
    private _ctrlLabel = _ctrlTile getVariable [QGVAR(mapMissingLabel), controlNull];
    if (_mapMissing && {isNull _ctrlLabel}) then {
        ctrlPosition _ctrlTile params ["", "", "_tileW", "_tileH"];
        _ctrlLabel = (ctrlParent _ctrlTile) ctrlCreate ["RscStructuredText", -1, _ctrlTile];
        _ctrlLabel ctrlSetPosition [0, _tileH * 0.8, _tileW, _tileH * 0.2];
        _ctrlLabel ctrlSetBackgroundColor [0, 0, 0, 0.7];
        _ctrlLabel ctrlEnable false;
        _ctrlLabel ctrlCommit 0;
        _ctrlTile setVariable [QGVAR(mapMissingLabel), _ctrlLabel];
    };
    if (!isNull _ctrlLabel) then {
        _ctrlLabel ctrlShow _mapMissing;
        if (_mapMissing) then {
            _ctrlLabel ctrlSetStructuredText parseText format [
                "<t align='center' size='1.1' color='%1' font='RobotoCondensedBold'>%2</t><br/><t align='center'>%3</t>",
                COLOR_MAP_MISSING, toUpper LLSTRING(MapMissing), _mapText
            ];
            // vertically center the text in the label
            private _labelPos = ctrlPosition _ctrlLabel;
            ctrlPosition _ctrlTile params ["", "", "", "_tileH"];
            private _labelH = (ctrlTextHeight _ctrlLabel) max (_tileH * 0.2);
            _ctrlLabel ctrlSetPosition [_labelPos select 0, _tileH - _labelH, _labelPos select 2, _labelH];
            _ctrlLabel ctrlCommit 0;
        };
    };
};

nil
