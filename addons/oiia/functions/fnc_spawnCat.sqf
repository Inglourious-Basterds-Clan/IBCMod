#include "..\script_component.hpp"
/*
 * Author: MiszczuZPolski
 * Spawns a local spinning OIIA cat that plays the OIIA sound.
 *
 * Arguments:
 * 0: Ground position ASL <ARRAY>
 * 1: Start direction <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [getPosASL player, 0] call ibc_oiia_fnc_spawnCat
 *
 * Public: No
 */

params ["_groundASL", ["_dir", 0]];

if (_groundASL distance AGLToASL positionCameraToWorld [0, 0, 0] > CAT_VIEW_DISTANCE) exitWith {};

private _cat = createSimpleObject [CAT_MODEL, _groundASL, true];
_cat setDir _dir;
// Model origin is at the cat's feet - align it with the ground position
private _posWorld = _groundASL vectorAdd ((getPosWorld _cat) vectorDiff (_cat modelToWorldWorld [0, 0, 0]));
_cat setPosWorld _posWorld;

// Simple objects can't reliably "say" - use a local dummy as the sound source
private _soundSource = "#particlesource" createVehicleLocal ASLToAGL _groundASL;
_soundSource say3D [QGVAR(oiia), CAT_SOUND_DISTANCE, 1, 0, 0, true];

// Sound is delayed by speed of sound - keep the spin in sync with what this client hears
private _start = CBA_missionTime + (_groundASL distance AGLToASL positionCameraToWorld [0, 0, 0]) / 343;

[{
    params ["_args", "_handle"];
    _args params ["_cat", "_soundSource", "_posWorld", "_dir", "_start"];

    private _elapsed = CBA_missionTime - _start;
    private _flightTime = _elapsed - CAT_DURATION;
    if (isNull _cat || {_flightTime > CAT_LAUNCH_TIME}) exitWith {
        deleteVehicle _cat;
        deleteVehicle _soundSource;
        [_handle] call CBA_fnc_removePerFrameHandler;
    };

    // Spin only while the sound is "singing", stand still during its pauses
    private _spinTime = 0;
    {
        _x params ["_from", "_to"];
        _spinTime = _spinTime + (0 max ((_elapsed min _to) - _from));
    } forEach CAT_SPIN_WINDOWS;

    private _catDir = _dir + _spinTime * CAT_SPIN_SPEED;
    _cat setDir _catDir;

    if (_flightTime <= 0) exitWith {
        _cat setPosWorld _posWorld;
    };

    // Sound is over - launch the cat head first towards the horizon (model head points to -Y)
    private _headDir = _catDir + 180;
    private _launchDir = vectorNormalized [sin _headDir, cos _headDir, CAT_LAUNCH_RISE];
    private _distance = 0.5 * CAT_LAUNCH_ACCELERATION * _flightTime ^ 2;
    _cat setPosWorld (_posWorld vectorAdd (_launchDir vectorMultiply _distance));
}, 0, [_cat, _soundSource, _posWorld, _dir, _start]] call CBA_fnc_addPerFrameHandler;
