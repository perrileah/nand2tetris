# Project 9 Jack Game

This project is a Jack game called Star Catcher, similar in spirit to classic arcade games where you move a paddle or platform to collect or intercept falling objects.

![Gameplay Screenshot](game_play.png)

## Rules of Play

- The goal is to catch falling stars with the moving catcher.
- Use the left and right arrow keys to move the catcher across the bottom of the screen.
- Each star you catch increases your score.
- If a star reaches the bottom without being caught, you lose one life.
- The game ends when you run out of lives or reach the score target.

## Features

- Splash screen with instructions
- Keyboard controls using left and right arrows
- Animation with falling stars
- Branching and looping logic
- Score and lives tracking

## Files

- Main.jack: creates the Game and starts it running
- Game.jack: coordinates one play-through (creates the player and stars, runs the main loop, tracks score/lives)
- Player.jack: the catcher's position, movement, and collision logic (no drawing code)
- Star.jack: one falling star's position, falling speed, and reset logic (no drawing code)
- Renderer.jack: the only class that talks to Screen/Output/Keyboard - all drawing and screens live here
- Rng.jack: a small static pseudo-random number generator shared by all the stars

## How to run

Use the Nand2Tetris Jack tools to compile and run the project in the VM emulator. Recommended to run at a fast Execution Speed (75%).
