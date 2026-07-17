#!/usr/bin/env ruby

# Reads a Hack assembly file (.asm), runs the comment-removal helper
# to produce a cleaned .out file, and then creates a machine code file (.hack)

# The assembler uses a two-pass process:
#   1 - First pass: find all labels and record their addresses
#   2 - Second pass: translate each instruction into 16-bit binary

require_relative 'parser'
require_relative 'code'
require_relative 'symbol_table'

class Assembler
  def initialize(input_path)
    @input_path = input_path
    @cleaned_input_path = File.join(File.dirname(input_path), File.basename(input_path, File.extname(input_path)) + '.out')

    @output_path = File.join(File.dirname(input_path), File.basename(input_path, '.asm') + '.hack')

    @code = Code.new
    @symbol_table = SymbolTable.new
  end

  # Run the full assembly process
  def assemble
    clean_source_file
    first_pass
    second_pass
    puts "Created #{@output_path}"
  end

  private

  # Run the comment-cleaning helper script
  def clean_source_file
    success = system('ruby', File.expand_path('remove_comments.rb', __dir__), @input_path)

    unless success
      puts 'Failed to clean the source file before assembly.'
      exit 1
    end
  end

  # First pass: look for labels and store their positions
  def first_pass
    parser = Parser.new(@cleaned_input_path)
    instruction_count = 0

    while parser.has_more_commands?
      parser.advance

      case parser.command_type
      when :label
        @symbol_table.add_entry(parser.symbol, instruction_count)
      when :a, :c
        instruction_count += 1
      end
    end
  end

  # Second pass: translate the real code into Hack binary
  # A-instructions become 15-bit address values with a leading 0
  # C-instructions are translated using the code tables
  def second_pass
    parser = Parser.new(@cleaned_input_path)
    output_lines = []
    next_ram_address = 16

    while parser.has_more_commands?
      parser.advance

      case parser.command_type
      when :a
        symbol = parser.symbol

        address = if symbol.match?(/\A\d+\z/)
                    symbol.to_i
                  elsif @symbol_table.contains?(symbol)
                    @symbol_table.get_address(symbol)
                  else
                    @symbol_table.add_entry(symbol, next_ram_address)
                    next_ram_address += 1
                  end

        # A-instructions are always 16 bits long
        output_lines << format('%016b', address)
      when :c
        output_lines << @code.assemble(parser)
      when :label
        # Labels are not output into machine code
        next
      end
    end

    File.write(@output_path, output_lines.join("\n") + "\n")
  end
end

if ARGV.length != 1
  puts 'Usage: ruby assembler.rb <filename.asm>'
  exit 1
end

input_path = ARGV[0]

unless File.exist?(input_path)
  puts "File not found: #{input_path}"
  exit 1
end

Assembler.new(input_path).assemble
