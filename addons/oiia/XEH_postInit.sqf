#include "script_component.hpp"

// Every machine with an interface spawns its own local cat
if (hasInterface) then {
    [QGVAR(spawnCat), LINKFUNC(spawnCat)] call CBA_fnc_addEventHandler;
};

// Hook the projectile where the thrower is local (Explode EH is local argument)
// ace_firedPlayer also covers ACE Advanced Throwing
["ace_firedPlayer", LINKFUNC(handleFired)] call CBA_fnc_addEventHandler;
["ace_firedNonPlayer", LINKFUNC(handleFired)] call CBA_fnc_addEventHandler;
