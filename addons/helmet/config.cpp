#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {
            QGVAR(Fighter),
            QGVAR(HGU)
        };
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "ibc_main",
            "A3_Characters_F"
        };
        author = "kolmipilot";
        authors[] = {"kolmipilot"};
        VERSION_CONFIG;
    };
};

#include "CfgWeapons.hpp"
