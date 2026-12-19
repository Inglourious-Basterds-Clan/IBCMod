class CfgAmmo {
    class SmokeShell;
    class GVAR(Grenade_Ammo): SmokeShell {
        // Practically harmless - the cat is the payload

        model = QPATHTOF(data\oiia_cat_small.p3d);
        explosionTime = 3;
        // Projectile copies on other machines disappear shortly after detonation
        timeToLive = 3.2;

        // No explosion - no effects, crater, light or sound
        grenadeFireSound[] = {};
        grenadeBurningSound[] = {};
        effectsSmoke = "";

        // ACE: no fragmentation / spalling
        ace_frag_enabled = 0;
        ace_frag_skip = 1;
        ace_frag_force = 0;
    };
};
