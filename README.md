# CS 240 Game Boy Game

You are not allowed to post any code or assets from this game until the end of the semester.

Once the semester is over, you can make your repo public and even make your game playable online!

Highway Dodge
Highway Dodge is a Game Boy game written entirely in RGBDS assembly. The goal of the game is to steer your vehicle through traffic, avoid collisions, and survive until the timer reaches zero.

Building the Game
You can build the project on any machine with RGBDS installed. The simplest way to do this is to use Visual Studio Code with a standard terminal:

1. Clone the repository from github

2. Open the project folder in Visual Studio Code.

3. Build the game by running the following command in the terminal inside VS Code:
       make

   This assembles all of the source files and produces a final ROM file named `game.gb`.

4. To play the game, download the Emulicious Game Boy emulator from:
   https://www.emulicious.net/

5. Once installed, open Emulicious and load the `game.gb` file. Alternatively, you can drag and drop the file into the emulator window. The game will start immediately.

How to Play
- Use the directional pad to move the car left, right, up, and down.
- Pressing left and right at the same time moves the car downward deliberately.
- Avoid enemy cars; colliding with them ends the game.
- A timer counts down from sixty seconds. Reaching zero without crashing results in moving to the next level and eventually winning when there's no collision.
- The start button on the Game Boy allows you to restart from the end screen.

The project is made up of several assembly files, organized for clarity:

- **main.asm** handles the main game loop and dispatches control to different game states.
- **graphics.asm** initializes palettes, loads tile data, manages scrolling, and updates the screen.
- **player.asm** manages player movement and input handling.
- **enemies.inc** contains enemy initialization and movement routines.
- **collision.inc** handles collisions between the player and obstacles.
- **timer.asm** maintains an accurate, frame-based countdown timer.
- **window.asm** manages window text and messages such as the win and loss screens.
- **assets** includes the tile graphics, background tilemaps, and end-screen layouts.

- Deterministic movement and collision logic.
- Per-frame timer with rollover handling.
- Flexible screen update routines.
- Modular code structure for extending levels or adding additional animations later.

Testing

The ROM produced by the Makefile has been tested using Emulicious. The game behaves consistently and uses the Game Boy's hardware capabilities correctly. The program is also compatible with other emulators such as BGB.

The project was created by:

- Gideon Kobea — programming, system logic, and game design
- George Gordon — programming, graphics data setup, and support code
