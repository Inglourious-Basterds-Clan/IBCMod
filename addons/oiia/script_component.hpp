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
#define CAT_DURATION 5.8
#define CAT_SPIN_SPEED 720
// [start, end] in seconds of oiia.ogg parts where the cat spins (pauses in between)
#define CAT_SPIN_WINDOWS [[0.46, 1.98], [3.31, 5.31]]
#define CAT_SOUND_DISTANCE 150
#define CAT_VIEW_DISTANCE 2000
