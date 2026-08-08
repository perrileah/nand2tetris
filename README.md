# Nand2Tetris Projects

This repository is organized to follow the nand2tetris curriculum in order. The course begins with elementary logic gates and builds upward through arithmetic, memory, machine language, assemblers, virtual machines, and compilers until it culminates in a simple computer game built in the Jack programming language. Along the way, it shows how a complete computer system can be constructed from the ground up, starting with the physical building blocks of hardware and ending with high-level software running on the HACK platform.

![Star Catcher gameplay screenshot](perriLeahproject9/game_play.png)

## Project Overview

1. Project 1: Boolean Logic
   - Focus: Build the basic logic gates and multiplexers from NAND gates.
   - Key files: `And.hdl`, `Or.hdl`, `Not.hdl`, `Mux.hdl`, `DMux.hdl`

2. Project 2: Arithmetic Logic
   - Focus: Design adders and the ALU using the logic built in Project 1.
   - Key files: `HalfAdder.hdl`, `FullAdder.hdl`, `Add16.hdl`, `Inc16.hdl`, `ALU.hdl`

3. Project 3: Sequential Logic
   - Focus: Implement memory elements such as registers, counters, and RAM.
   - Key files: `Bit.hdl`, `Register.hdl`, `PC.hdl`, `RAM8.hdl`, `RAM64.hdl`

4. Project 4: Machine Language Programming
   - Focus: Write Hack assembly programs to perform simple tasks and manipulate memory.
   - Key files: `Fill.asm`, `Mult.asm`

5. Project 5: Computer Architecture
   - Focus: Assemble the CPU, memory, and computer hardware into a complete computer.
   - Key files: `CPU.hdl`, `Memory.hdl`, `Computer.hdl`

6. Project 6: Assembler
   - Focus: Build the assembler that translates Hack assembly into machine code.
   - Key files: `assembler.rb`, `parser.rb`, `code.rb`, `symbol_table.rb`

7. Project 7: Virtual Machine - Part 1
   - Focus: Build first part of the VM translator that takes VM programs written in a simple stack-based language and translates them into Hack assembly code.
   - Key files: `vm_translator.rb`, `parser.rb`, `code_writer.rb`

8. Project 8: Virtual Machine - Part 2
   - Focus: Extend the VM translator with program flow commands, function calls, and return handling for full VM programs.
   - Key files: `vm_translator.rb`, `parser.rb`, `code_writer.rb`

9. Project 9: High-Level Programming
   - Focus: Build a simple game using the Jack programming language and the Hack platform.
   - Key files: `Main.jack`, `Game.jack`, `Player.jack`, `Renderer.jack`, `Rng.jack`, `Star.jack`
