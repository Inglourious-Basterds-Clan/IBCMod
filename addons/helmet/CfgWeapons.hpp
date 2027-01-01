class CfgWeapons {
    class H_PilotHelmetFighter_B;
    class GVAR(Fighter): H_PilotHelmetFighter_B {
        author = "kolmipilot";
        _generalMacro = QGVAR(Fighter);
        displayName = CSTRING(Fighter);
        picture = QPATHTOF(data\fighter_icon_ca.paa);
        hiddenSelectionsTextures[] = {QPATHTOF(data\fighter_co.paa)};
        // Vanilla material with matt paint and without the two clips on the forehead, they cut through the name
        hiddenSelectionsMaterials[] = {QPATHTOF(data\fighter.rvmat)};
    };

    class H_PilotHelmetHeli_B;
    class GVAR(HGU): H_PilotHelmetHeli_B {
        author = "kolmipilot";
        _generalMacro = QGVAR(HGU);
        displayName = CSTRING(HGU);
        picture = QPATHTOF(data\hgu_icon_ca.paa);
        hiddenSelectionsTextures[] = {QPATHTOF(data\hgu_co.paa)};
        // Vanilla material with matt paint instead of gloss
        hiddenSelectionsMaterials[] = {QPATHTOF(data\hgu.rvmat)};
    };
};
