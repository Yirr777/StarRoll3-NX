First release of Star Roll 3, a native recompilation of Mario Party 3 (N64) as Nintendo Switch homebrew, built on n64hub's [Mario Party 3: Recompiled](https://github.com/n64hub/mario-party-3-recomp). It follows [Star Roll](https://github.com/Yirr777/StarRoll-NX) (Mario Party) and [Star Roll 2](https://github.com/Yirr777/StarRoll2-NX) (Mario Party 2) and has the same Switch features.

**You need your own copy of the game.** This release contains no ROM and no game data: the game is read from your ROM.

## Features

- **Native resolution in each mode:** 720p handheld, 1080p docked, in 16:9 widescreen.
- **A steady 30 fps** (the game's own rate) by default: Framerate Auto picks the steadiest rate for the dock, the charger or the battery. 60 fps interpolation is optional (Framerate: Display).
- **Nintendo Switch Online's N64 layout:** Pro Controller, Joy-Con in pairs or held sideways, and the original GameCube controller through Nintendo's adapter. Button prompts follow the controller, in the Switch's or the GameCube's colours.
- **Up to four players**, also in handheld mode. The system's controller screen opens when controllers change, or from Controls > Connect Controllers.
- **German, French and Spanish** from the European ROM placed beside the North American one. Language: Auto follows the console.
- **Power profiles like sys-clk's:** in handheld the GPU runs at 460.8 MHz on the battery and 768 MHz on a charger. Turn this off in Graphics > Faster GPU in Handheld.
- **HD texture packs** in RT64's format in `sd:/switch/starroll3/textures/` (docked only by default).
- **A menu on −** like the Switch Online apps': Continue, Connect Controllers, Options and Quit Game, with the game paused. The settings follow the game's language and colours; X puts an option back to its default.
- **New characters:** Toad (blue, yellow or Battle T), Baby Bowser (green, red or blue) and Belltop, made from what your own copy of the game has of them. On a party's character select, press + to open the bar at the top, then ZL to turn them on. They are experimental.
- **GameCube button icons on each player's turn:** on a board, the icons follow the controller of the player whose turn it is. With the Joy-Con on the console and a controller in port 1, the icons and the rumble follow whichever of the two player 1 used last.
- **Fast-forward** for the computer players' turns: hold the right stick's button. The game's own skips (Startup Logos and others) are in General.
- **Video capture** from the HOME menu forwarder, save backups, logs of the last runs, and a check for new releases on GitHub.

## Install

1. Extract `StarRoll3-switch.zip` to the root of your SD card (this creates `sd:/switch/starroll3/`).
2. Copy your *Mario Party 3* (USA) ROM there, beside `starroll3.nro` (.z64, .n64 or .v64, any name; SHA-1 of the .z64: `6beb80ff822b96bcf85dcdb512e8b2b7969d8259`). For the other languages, add *Mario Party 3 (Europe) (En,Fr,De,Es)* beside it.
3. Hold **R** while opening any installed game to open the Homebrew Menu in title mode, then start Star Roll 3. It will not run from the Album.

**HOME menu icon (optional):** install `StarRoll3-forwarder.nsp` with DBI or Goldleaf (needs up-to-date sigpatches). It starts the game with full memory, without holding R, and allows video capture.

## Known problems

- The first time a scene appears it can stutter for a moment while its shaders compile. They are kept on the SD card, so it happens once.
- No screenshot or recording notice shows on screen, though both are saved to the Album.
- The settings menu takes a moment to draw a tab when switching with L and R.
- Rewind and save states, which the PC version has, are not on Switch.

## Reporting bugs

Include `sd:/switch/starroll3/log.txt` and the newest file in `sd:/atmosphere/crash_reports/`.

## Credits

Built on [Mario Party 3: Recompiled](https://github.com/n64hub/mario-party-3-recomp) by n64hub, with [N64Recomp](https://github.com/N64Recomp/N64Recomp), [N64ModernRuntime](https://github.com/N64Recomp/N64ModernRuntime), [RT64](https://github.com/rt64/rt64) and Mesa's NVK driver for Switch. See the README for the full list and licenses.

Mario Party is a trademark of Nintendo. This project is not affiliated with Nintendo or with n64hub.
