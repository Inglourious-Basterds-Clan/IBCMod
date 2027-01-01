#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = QUOTE(COMPONENT);
        units[] = {};
        weapons[] = {QGVAR(CagCap)};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "ibc_main",
            "A3_Characters_F"
        };
        author = "MiszczuZPolski";
        VERSION_CONFIG;
    };
};

#include "CfgUnitInsignia.hpp"
#include "CfgWeapons.hpp"
