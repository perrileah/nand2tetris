# Project 4: Assembly Language Programming

## Mult.asm

This program multiplies the values found in memory location 0 (R0) and memory location 1 (R1) and stores the result in memory location 2 (R2).

Use the N2T supplied `Mult.tst` script and `Mult.cmp` script to test the program.

## Fill.asm

This program illustrates low-level handling of the screen and keyboard devices. In particular, the program runs an infinite loop that listens to the keyboard input. When a key is pressed (any key), the program blackens the screen, i.e. writes "black" in every pixel. When no key is pressed, the program clears the screen, i.e. writes "white" in every pixel.

Use the `Fill.tst` script to test the program.

Note: when running the program, the screen fills from left to right due to the nature of the computer hardware (it is unable to fill an entire 512-pixel row simultaneously). Therefore, be sure to adjust the speed slider on the side of "fast" to create the illusion that it is filling the screen in one fluid top-down motion.
