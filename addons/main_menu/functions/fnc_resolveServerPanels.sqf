#include "..\script_component.hpp"
/*
 * Author: MiszczuZPolski
 * Work out which server each spotlight tile shows and redraw panels whose server changed.
 * Tiles are matched by their title (spotlight actionText == server name).
 * Visible tiles whose title can not be matched get the remaining servers in config order,
 * hidden tiles get no server (their panel is hidden).
 * Cheap, safe to call every frame.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Server ids shown by the panels <ARRAY>
 *
 * Public: No
 */

private _ids = uiNamespace getVariable [QGVAR(serverIds), []];
private _names = uiNamespace getVariable [QGVAR(serverNames), []];
private _panels = uiNamespace getVariable [QGVAR(statusPanels), []];
private _previous = uiNamespace getVariable [QGVAR(panelServers), []];
private _cache = uiNamespace getVariable [QGVAR(statusCache), createHashMap];

// -2 hidden tile, -1 title not matched, otherwise server index
private _titles = [];
private _matched = _panels apply {
    _x params ["_ctrlTile"];

    private _tileTitles = [IDC_MAIN_SPOTLIGHT_ACTION, IDC_MAIN_SPOTLIGHT_TEXT] apply {ctrlText (_ctrlTile controlsGroupCtrl _x)};
    _titles pushBack _tileTitles;

    if (!ctrlShown _ctrlTile) then {
        -2
    } else {
        _names findIf {
            private _name = _x;
            (_tileTitles findIf {_x == _name}) != -1
        }
    };
};

// servers no tile title matched, handed out to unmatched visible tiles
private _free = [];
for "_i" from 0 to (count _ids - 1) do {
    if !(_i in _matched) then {_free pushBack _i};
};
private _current = _matched apply {
    private _index = _x;
    if (_index == -1 && {_free isNotEqualTo []}) then {
        _index = _free deleteAt 0;
    };
    [_ids param [_index, ""], ""] select (_index < 0)
};

if (_current isNotEqualTo _previous) then {
    {
        _x params ["_ctrlTile", "_ctrlGroup", "_ctrlHeader", "_ctrlText"];
        private _id = _current select _forEachIndex;

        INFO_4("Spotlight tile %1 (shown: %2, titles: %3) -> server '%4'",ctrlIDC _ctrlTile,ctrlShown _ctrlTile,_titles select _forEachIndex,_id);

        if (_id != (_previous param [_forEachIndex, "?"])) then {
            private _nameIndex = _ids find _id;
            _ctrlGroup ctrlShow (_nameIndex != -1);
            _ctrlHeader ctrlSetStructuredText parseText format ["<t align='center'>%1</t>", toUpper ([_names param [_nameIndex, ""], ""] select (_nameIndex < 0))];
            [_ctrlText, _cache getOrDefault [_id, []]] call FUNC(renderServerStatus);
        };
    } forEach _panels;

    uiNamespace setVariable [QGVAR(panelServers), _current];
};

_current
