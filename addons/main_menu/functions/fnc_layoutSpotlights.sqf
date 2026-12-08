#include "..\script_component.hpp"
/*
 * Author: MiszczuZPolski
 * Show the server spotlights side by side instead of the vanilla Quick Play and Editor tiles.
 *
 * Vanilla RscDisplayMain puts every CfgMainMenuSpotlight entry into a carousel on the center
 * tile (IDC_MAIN_SPOTLIGHT_GROUP_1), the side tiles are hardcoded Quick Play and Editor.
 * The carousel tiles are created on the first mouse move, so this is retried until they exist.
 * Server spotlights (actionText == server name) are placed first, in CfgServers order,
 * left to right. Vanilla tiles stay in slots that have no spotlight left to fill them.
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

if (_display getVariable [QGVAR(spotlightsLaidOut), false]) exitWith {};

private _ctrlCenter = _display displayCtrl IDC_MAIN_SPOTLIGHT_GROUP_1;
private _spotlights = _ctrlCenter getVariable ["spotlights", []];
if (_spotlights isEqualTo []) exitWith {}; // vanilla spotlightInit did not run yet

_display setVariable [QGVAR(spotlightsLaidOut), true];

// server spotlights first, in config order, any other spotlight after them
private _names = uiNamespace getVariable [QGVAR(serverNames), []];
private _ordered = [];
{
    private _name = _x;
    private _index = _spotlights findIf {ctrlText (_x controlsGroupCtrl IDC_MAIN_SPOTLIGHT_ACTION) == _name};
    if (_index != -1) then {_ordered pushBackUnique (_spotlights select _index)};
} forEach _names;
_ordered append (_spotlights - _ordered);

// vanilla slots, left to right
private _slots = (SPOTLIGHT_GROUPS apply {_display displayCtrl _x}) select {!isNull _x};
private _order = [];
{_order pushBack [(ctrlPosition _x) select 0, _forEachIndex]} forEach _slots;
_order sort true;
_slots = _order apply {_slots select (_x select 1)};

private _allControls = allControls _display;
private _placed = [];
{
    private _ctrlSlot = _x;
    private _ctrlTile = _ordered param [_forEachIndex, controlNull];
    if (isNull _ctrlTile) then {continue};

    ctrlPosition _ctrlTile params ["", "", "_oldW", "_oldH"];
    private _slotPos = ctrlPosition _ctrlSlot;
    _slotPos params ["", "", "_newW", "_newH"];
    private _scaleW = _newW / (_oldW max 1e-6);
    private _scaleH = _newH / (_oldH max 1e-6);

    _ctrlTile ctrlSetPosition _slotPos;
    _ctrlTile ctrlCommit 0;
    _ctrlTile ctrlShow true;
    _ctrlTile ctrlSetFade 0;
    _ctrlTile ctrlCommit 0;

    // side slots are smaller than the center one, scale the tile content with it
    {
        if (ctrlParentControlsGroup _x isEqualTo _ctrlTile) then {
            ctrlPosition _x params ["_x0", "_y0", "_w0", "_h0"];
            _x ctrlSetPosition [_x0 * _scaleW, _y0 * _scaleH, _w0 * _scaleW, _h0 * _scaleH];
            _x ctrlCommit 0;
        };
    } forEach _allControls;

    // keep the title vertically centered, like vanilla does
    private _ctrlText = _ctrlTile controlsGroupCtrl IDC_MAIN_SPOTLIGHT_TEXT;
    private _textPos = ctrlPosition _ctrlText;
    private _textH = ctrlTextHeight _ctrlText;
    _textPos set [1, (_newH - _textH) / 2];
    _textPos set [3, _textH];
    _ctrlText ctrlSetPosition _textPos;
    _ctrlText ctrlCommit 0;
    _ctrlText setVariable ["pos", _textPos];

    private _ctrlButton = _ctrlTile controlsGroupCtrl IDC_MAIN_SPOTLIGHT_BUTTON;
    _ctrlButton ctrlEnable true;


    _ctrlSlot ctrlShow false;
    _placed pushBack _ctrlTile;

    // status panel above this slot now belongs to the tile placed in it
    {
        if ((_x select 0) isEqualTo _ctrlSlot) then {_x set [0, _ctrlTile]};
    } forEach (uiNamespace getVariable [QGVAR(statusPanels), []]);
} forEach _slots;

// spotlights that did not get a slot
{_x ctrlShow false} forEach (_spotlights - _placed);

// stop the carousel: vanilla spotlightChange exits when it has less than 2 spotlights
_ctrlCenter setVariable ["spotlights", []];
{(_display displayCtrl _x) ctrlShow false} forEach [IDC_MAIN_SPOTLIGHT_PREV, IDC_MAIN_SPOTLIGHT_NEXT];

// force panels to resolve their servers again
uiNamespace setVariable [QGVAR(panelServers), (uiNamespace getVariable [QGVAR(statusPanels), []]) apply {"?"}];

INFO_1("Spotlights laid out: %1",_placed apply {ctrlText (_x controlsGroupCtrl IDC_MAIN_SPOTLIGHT_ACTION)});

nil
