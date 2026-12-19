#define COMPONENT main_menu
#include "\z\ibc\addons\main\script_mod.hpp"

#include "\a3\ui_f\hpp\defineCommonGrids.inc"
#include "\a3\ui_f\hpp\defineResincl.inc"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_MAIN_MENU
    #define DEBUG_MODE_FULL
#endif
    #ifdef DEBUG_SETTINGS_MAIN_MENU
    #define DEBUG_SETTINGS DEBUG_SETTINGS_MAIN_MENU
#endif

#include "\z\ibc\addons\main\script_macros.hpp"
#include "\a3\ui_f\hpp\defineResincl.inc"


#define MP_PWD_BORDER_CONTROL (_display displayCtrl ([108, 143] select (_displayName == 'RscDisplayRemoteMissions')))

#define POS_X(N) ((N) * GUI_GRID_W + GUI_GRID_CENTER_X)
#define POS_Y(N) ((N) * GUI_GRID_H + GUI_GRID_CENTER_Y)
#define POS_W(N) ((N) * GUI_GRID_W)
#define POS_H(N) ((N) * GUI_GRID_H)

#define COLOR_BCG { \
    "(profilenamespace getVariable ['GUI_BCG_RGB_R',0.13])", \
    "(profilenamespace getVariable ['GUI_BCG_RGB_G',0.54])", \
    "(profilenamespace getVariable ['GUI_BCG_RGB_B',0.21])", \
    "(profilenamespace getVariable ['GUI_BCG_RGB_A',0.8])" \
}

#define COLOR_BCG_TRANS { \
    "(profilenamespace getVariable ['GUI_BCG_RGB_R',0.13])", \
    "(profilenamespace getVariable ['GUI_BCG_RGB_G',0.54])", \
    "(profilenamespace getVariable ['GUI_BCG_RGB_B',0.21])", \
    0.3 \
}

#define IDC_SERVERSTATUS_TITLE 1000
#define IDC_SERVERSTATUS_DESCRIPTION 1001
#define IDC_SERVERSTATUS_PASSWORD 1002
#define IDC_SERVERSTATUS_LOGIN 1003
#define IDC_SERVERSTATUS_MISSIONS 1004
#define IDC_MSGBOX_TEXT 1005

// Server list lives in CfgServers.hpp
#define CFG_SERVERS (configFile >> QGVAR(servers))
#define DEFAULT_SERVER "server1"

// Seconds between server status queries
#define SERVER_STATUS_INTERVAL 30

// Spotlight tiles of RscDisplayMain (defineResinclDesign.inc)
#define IDC_MAIN_SPOTLIGHT_GROUP_1 1020
#define IDC_MAIN_SPOTLIGHT_GROUP_2 1021
#define IDC_MAIN_SPOTLIGHT_GROUP_3 1022
#define IDC_MAIN_SPOTLIGHT_PICTURE 1023
#define IDC_MAIN_SPOTLIGHT_BUTTON 1026
#define IDC_MAIN_SPOTLIGHT_ACTION 1027
#define IDC_MAIN_SPOTLIGHT_TEXT 1028
#define IDC_MAIN_SPOTLIGHT_PREV 1060
#define IDC_MAIN_SPOTLIGHT_NEXT 1061
#define SPOTLIGHT_GROUPS [IDC_MAIN_SPOTLIGHT_GROUP_1, IDC_MAIN_SPOTLIGHT_GROUP_2, IDC_MAIN_SPOTLIGHT_GROUP_3]
