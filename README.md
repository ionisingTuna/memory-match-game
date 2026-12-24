# Memory Match

https://github.com/user-attachments/assets/6c38408e-3c75-429b-8038-0fd357d953b8

[Watch the 8 second promo](./promo/promo.mp4)

A tiny memory game for iOS and Android, built with [Solar2D](https://solar2d.com/) (formerly Corona SDK).

Nine objects are hidden under a grid of boxes. Watch where they are before the boxes cascade over them, then tap the boxes to reveal what is held within. Avoid the empty boxes: three wrong reveals and you lose. Find all nine objects to clear the board and build a streak. Double-tap to restart.

## Screenshots

![Memory Match showing all 25 covered tiles, with nine objects and three chances left](./covered-board.png)

The original game screenshot shows the covered board at the start of a round.

## Run it in the simulator

1. Install Solar2D (free) from <https://solar2d.com/>.
2. Open the Solar2D Simulator and choose **Open Project...**.
3. Select this folder's `main.lua`. The game runs immediately.

## Run the tests

With Lua 5.1 installed, run these commands from the repository root:

```sh
luac5.1 -p main.lua config.lua build.settings tests/game_test.lua
lua5.1 tests/game_test.lua
```

The tests exercise `main.lua` with stand-ins for Solar2D display objects, taps,
and timers. They do not check rendering or builds on a device. GitHub Actions
runs the same checks on pull requests and pushes to `main`.

## Licence

The original code and documentation are available under the [MIT License](LICENSE).
That licence does not cover the sprite images (`box.png`, `circle.png`,
`square.png`, and `triangle.png`), whose reuse terms have not been verified.
Solar2D is separate and remains under its own licence.

## Architecture

```mermaid
flowchart TD
    A["Solar2D starts main.lua"] --> B["Build the card grid and display the HUD"]
    C["Player taps a card"] --> D["Reveal and compare cards"]
    B --> D
    D --> E["Update the board and outcome"]
    E -->|"Restart"| B
```

## Local setup

```mermaid
flowchart TD
    A["Install Solar2D Simulator"] --> B["Open main.lua in the simulator"]
    C["Lua 5.1 for checks"] --> D["luac5.1 -p for syntax"]
    C --> E["lua5.1 tests/game_test.lua"]
```
