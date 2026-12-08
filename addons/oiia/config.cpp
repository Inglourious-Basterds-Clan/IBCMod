#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        magazines[] = {QGVAR(Grenade_Mag)};
        ammo[] = {QGVAR(Grenade_Ammo)};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"ibc_main", "A3_Weapons_F", "ace_common"};
        author = "MiszczuZPolski";
        authors[] = {"MiszczuZPolski"};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgAmmo.hpp"
#include "CfgMagazines.hpp"
#include "CfgWeapons.hpp"
#include "CfgSounds.hpp"
