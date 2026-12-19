#define COMPONENT oiia
#define COMPONENT_BEAUTIFIED Oiia
#include "..\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define CBA_DEBUG_SYNCHRONOUS
// #define ENABLE_PERFORMANCE_COUNTERS

#ifdef DEBUG_ENABLED_OIIA
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_OIIA
    #define DEBUG_SETTINGS DEBUG_SETTINGS_OIIA
#endif

#include "..\main\script_macros.hpp"


#define CAT_MODEL QPATHTOF(data\oiia_cat.p3d)
// Time (s) after which the sound is over and the cat gets launched
#define CAT_DURATION 5.31
#define CAT_LAUNCH_TIME 3
#define CAT_LAUNCH_ACCELERATION 80
// Upward component of the launch direction (0 = flat, along the ground)
#define CAT_LAUNCH_RISE 0.15
#define CAT_SPIN_SPEED 720
// [start, end] in seconds of oiia.ogg parts where the cat spins (pauses in between)
#define CAT_SPIN_WINDOWS [[0.46, 1.98], [3.31, 5.31]]
#define CAT_SOUND_DISTANCE 150
#define CAT_VIEW_DISTANCE 2000
