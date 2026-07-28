#!/usr/bin/env ruby

require_relative 'parser'
require_relative 'code_writer'

# VMTranslator connects the Parser and the CodeWriter together
class VMTranslator
  def initialize(input_path, output_path)
    @input_path = input_path
    @output_path = output_path
    @parser = Parser.new(input_path)
    @code_writer = CodeWriter.new(output_path)
  end

  # Read the VM file, translate each command, and save the Hack assembly result
  def translate
    # Tell the code writer the current VM file name for static variables
    @code_writer.set_file_name(@input_path)

    # Start by setting up the stack pointer
    @code_writer.write_init

    # Read the file one command at a time
    while @parser.has_more_commands?
      @parser.advance
      next if @parser.current_command.nil?

      case @parser.command_type
      when :arithmetic
        # Translate operations like add, sub, and eq
        @code_writer.write_arithmetic(@parser.arg1)
      when :push, :pop
        # Translate memory access instructions
        @code_writer.write_push_pop(@parser.command_type, @parser.arg1, @parser.arg2)
      end
    end

    # Write the finished Hack assembly to disk
    @code_writer.close
  end
end

if $PROGRAM_NAME == __FILE__
  if ARGV.length != 2
    puts 'Usage: ruby vm_translator.rb <input.vm> <output.asm>'
    exit 1
  end

  input_path = ARGV[0]
  output_path = ARGV[1]

  unless File.exist?(input_path)
    puts "File not found: #{input_path}"
    exit 1
  end

  VMTranslator.new(input_path, output_path).translate
end
