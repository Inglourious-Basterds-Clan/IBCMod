#include "..\script_component.hpp"
/*
 * Author: MiszczuZPolski
 * Handles OIIA grenade explosion, broadcasts cat spawn to all clients.
 *
 * Arguments:
 * 0: Projectile <OBJECT>
 * 1: Position ASL <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_projectile, _posASL] call ibc_oiia_fnc_handleExplode
 *
 * Public: No
 */

params ["_projectile", "_posASL"];

// Remove the thrown cat right away (deleting inside its own EH is unsafe, so wait a frame)
[{deleteVehicle _this}, _projectile] call CBA_fnc_execNextFrame;

// Find the surface below the explosion (terrain, floor, roof...)
private _from = _posASL vectorAdd [0, 0, 0.5];
private _to = _posASL vectorAdd [0, 0, -20];
private _hits = lineIntersectsSurfaces [_from, _to, _projectile, objNull, true, 1, "GEOM", "NONE"];
private _groundASL = if (_hits isEqualTo []) then {
    [_posASL select 0, _posASL select 1, getTerrainHeightASL _posASL]
} else {
    (_hits select 0) select 0
};

[QGVAR(spawnCat), [_groundASL, random 360]] call CBA_fnc_globalEvent;
