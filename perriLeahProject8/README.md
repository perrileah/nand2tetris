# Project 8: Virtual Machine Translator, Part II

This project extends the Project 7 VM translator into a full-scale translator by adding program flow and function-calling commands, plus support for translating a whole directory of `.vm` files into one `.asm` program.

## What it supports

Everything from Project 7 (arithmetic/logical commands and push/pop memory access), plus:

### Program flow commands

- label
- goto
- if-goto

### Function calling commands

- function
- call
- return

### Bootstrap code

When the translator is given a directory instead of a single file, it writes the standard bootstrap code first (sets `SP=256` and calls `Sys.init`) and then translates every `.vm` file found in that directory into the single output `.asm` file.

## Files

- src/parser.rb: reads a VM file and identifies each command, including labels and function/call commands
- src/code_writer.rb: converts VM commands into Hack assembly instructions, including branching, function declarations, calls, and returns
- src/vm_translator.rb: main program that connects the parser and code writer; accepts either a single `.vm` file or a directory of `.vm` files

## How to run

Translate a single file:

```bash
ruby src/vm_translator.rb path/to/input.vm path/to/output.asm
```

Translate a whole program directory (adds bootstrap code and calls `Sys.init`):

```bash
ruby src/vm_translator.rb path/to/program_dir path/to/output.asm
```

Example:

```bash
ruby src/vm_translator.rb tests/FunctionCalls/FibonacciElement tests/FunctionCalls/FibonacciElement/FibonacciElement.asm
```
