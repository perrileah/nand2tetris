# SymbolTable stores the names that the assembler sees and the numbers they represent as a Ruby hash

class SymbolTable
  DEFAULT_SYMBOLS = {
    'SP' => 0,
    'LCL' => 1,
    'ARG' => 2,
    'THIS' => 3,
    'THAT' => 4,
    'R0' => 0,
    'R1' => 1,
    'R2' => 2,
    'R3' => 3,
    'R4' => 4,
    'R5' => 5,
    'R6' => 6,
    'R7' => 7,
    'R8' => 8,
    'R9' => 9,
    'R10' => 10,
    'R11' => 11,
    'R12' => 12,
    'R13' => 13,
    'R14' => 14,
    'R15' => 15,
    'SCREEN' => 16384,
    'KBD' => 24576
  }.freeze

  def initialize
    @table = DEFAULT_SYMBOLS.dup
  end

  # Save a name and its address
  def add_entry(symbol, address)
    @table[symbol] = address
  end

  # Check whether a symbol has already been stored
  def contains?(symbol)
    @table.key?(symbol)
  end

  # Look up the numeric address for a symbol
  def get_address(symbol)
    @table[symbol]
  end
end