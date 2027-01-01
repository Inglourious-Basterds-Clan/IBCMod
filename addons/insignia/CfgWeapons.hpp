class CfgWeapons {
    class H_Cap_red;
    class GVAR(CagCap): H_Cap_red {
        author = "kolmipilot";
        _generalMacro = QGVAR(CagCap);
        displayName = CSTRING(CagCap);
        picture = QPATHTOF(data\cagcap_icon_ca.paa);
        hiddenSelectionsTextures[] = {QPATHTOF(data\cagcap_co.paa)};
    };
};
