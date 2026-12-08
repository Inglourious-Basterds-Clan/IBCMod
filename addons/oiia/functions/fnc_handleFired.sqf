#include "..\script_component.hpp"
/*
 * Author: MiszczuZPolski
 * Adds the Explode handler to a thrown OIIA grenade.
 * Called from ace_firedPlayer and ace_firedNonPlayer events.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Weapon <STRING>
 * 2: Muzzle <STRING>
 * 3: Mode <STRING>
 * 4: Ammo <STRING>
 * 5: Magazine <STRING>
 * 6: Projectile <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "Throw", "ibc_oiia_Grenade_Muzzle", "ibc_oiia_Grenade_Muzzle", "ibc_oiia_Grenade_Ammo", "ibc_oiia_Grenade_Mag", _projectile] call ibc_oiia_fnc_handleFired
 *
 * Public: No
 */

params ["_unit", "", "", "", "_ammo", "", "_projectile"];

if (_ammo != QGVAR(Grenade_Ammo) || {!local _unit}) exitWith {};

_projectile addEventHandler ["Explode", LINKFUNC(handleExplode)];
