# Hack Assembler in Ruby - Nand2Tetris Project 6

The Assembler takes a file like `Add.asm` and turns it into a `.hack` file that the CPU emulator can run.

The Assembler follows these steps in order:

1. `assembler.rb` reads the original `.asm` file.
2. `remove_comments.rb` removes comments and blank lines and writes a cleaned `.out` file.
3. `parser.rb` reads the cleaned file and separates each instruction into a command for processing.
4. `symbol_table.rb` builds the symbol table for labels and variables, assigning addresses as needed.
5. `code.rb` converts each parsed instruction into its binary machine code.
6. `assembler.rb` writes the final `.hack` file.

## Files in this folder

- `src/assembler.rb` - the main program that orchestrates the full assembly process
- `src/remove_comments.rb` - helper script that strips comments and blank lines from the source .asm file
- `src/parser.rb` - reads the cleaned assembly file and breaks it into instructions for processing
- `src/code.rb` - maps Hack mnemonics to their binary machine-code encodings
- `src/symbol_table.rb` - stores labels and variable addresses used during assembly

## How to run it

From the `src` folder, run:

```bash
ruby assembler.rb your_file.asm
```

That will create `.out` and `.hack` files beside your source file.

Example:

```bash
ruby assembler.rb ~/Desktop/nand2tetris/projects/6/rect/Rect.asm
```
