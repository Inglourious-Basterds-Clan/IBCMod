// IBC servers shown in the main menu. Class names are the server ids used by
// CfgMainMenuSpotlight, FUNC(join) and the server status panels.
//   name      - shown as spotlight title and status panel header
//   address   - IP or hostname
//   port      - game port
//   queryPort - Steam query port, Arma default is game port + 1 (steamQueryPort in server.cfg)
//   password  - server password used when joining, empty for none
class GVAR(servers) {
    class server1 {
        name = CSTRING(Server1_Name);
        address = "94.130.68.96";
        port = 2302;
        queryPort = 2303;
        password = "bagieta";
    };
    class server2 {
        name = CSTRING(Server2_Name);
        address = "94.130.68.96";
        port = 2402;
        queryPort = 2403;
        password = "";
    };
    class server3 {
        name = CSTRING(Server3_Name);
        address = "94.130.68.96";
        port = 2502;
        queryPort = 2503;
        password = "";
    };
};
