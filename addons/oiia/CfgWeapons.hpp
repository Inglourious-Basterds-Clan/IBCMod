class CfgWeapons {
    class GrenadeLauncher;
    class Throw: GrenadeLauncher {
        muzzles[] += {QGVAR(Grenade_Muzzle)};

        class ThrowMuzzle;
        class GVAR(Grenade_Muzzle): ThrowMuzzle {
            magazines[] = {QGVAR(Grenade_Mag)};
        };
    };
};
