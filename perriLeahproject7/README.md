# Project 7: Virtual Machine Translator

This project is the first part of the Hack VM Translator. It translates a small set of VM (middle-level language) commands into Hack assembly code (low level). The VM Translator takes in a .vm file and outputs an .asm file.

## What it supports

### Arithmetic commands

- add
- sub
- neg
- eq
- gt
- lt
- and
- or
- not

### Memory access commands

- push / pop for:
  - constant
  - local
  - argument
  - this
  - that
  - temp
  - pointer
  - static

## Files

- src/parser.rb: reads the VM file and identifies each command
- src/code_writer.rb: converts VM commands into Hack assembly instructions
- src/vm_translator.rb: main program that connects the parser and code writer

## How to run

From the project root, run:

```bash
ruby src/vm_translator.rb path/to/input.vm path/to/output.asm
```

Example:

```bash
ruby src/vm_translator.rb tests/SimpleAdd.vm tests/SimpleAdd.asm
```
