## Main menu

Adds custom menu, making it possible to join server using button.

Shows one spotlight tile per IBC server, each with a status panel above it
(status, mission, players, map). The data comes from the `ibc_mods` extension
(`server_status` command), which queries each server over Steam A2S on its query port.

Servers (name, address, port, query port, password) are set in `CfgServers.hpp`.
Each server needs a matching spotlight class in `CfgMainMenuSpotlight.hpp` whose
`actionText` is the same string as the server `name` - panels use it to find their tile.

Vanilla shows every spotlight in a carousel on the center tile and keeps Quick Play and
Editor on the side tiles. `FUNC(layoutSpotlights)` moves the server spotlights into all three
slots (left to right in `CfgServers` order), hides Quick Play/Editor and stops the carousel.

For IBC Mod, source code was taken from [Arma Forces Mod](https://github.com/ArmaForces/Mods/tree/master/addons/main_menu), which is licensed under GPL-2.0.

## Authors

- [MiszczuZPolski](https://github.com/MiszczuZPolski)
- [veteran29](https://github.com/veteran29)