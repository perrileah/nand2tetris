#!/usr/bin/env ruby

require_relative 'parser'
require_relative 'code_writer'

# VMTranslator connects the Parser and the CodeWriter together.
# It accepts either a single .vm file or a directory containing multiple
# .vm files. When given a directory, it writes bootstrap code that
# initializes the stack and calls Sys.init before translating each file.
class VMTranslator
  def initialize(input_path, output_path)
    @input_path = input_path
    @output_path = output_path
    @code_writer = CodeWriter.new(output_path)
  end

  # Translate the input (file or directory) and save the Hack assembly result
  def translate
    if File.directory?(@input_path)
      @code_writer.write_init
      vm_files_in(@input_path).each { |vm_file| translate_file(vm_file) }
    else
      translate_file(@input_path)
    end

    @code_writer.close
  end

  private

  # Find every .vm file in a directory, sorted for consistent output
  def vm_files_in(directory)
    Dir.glob(File.join(directory, '*.vm')).sort
  end

  # Translate a single .vm file's commands into the shared output
  def translate_file(path)
    @code_writer.set_file_name(path)
    parser = Parser.new(path)

    while parser.has_more_commands?
      parser.advance
      next if parser.current_command.nil?

      case parser.command_type
      when :arithmetic
        @code_writer.write_arithmetic(parser.arg1)
      when :push, :pop
        @code_writer.write_push_pop(parser.command_type, parser.arg1, parser.arg2)
      when :label
        @code_writer.write_label(parser.arg1)
      when :goto
        @code_writer.write_goto(parser.arg1)
      when :if
        @code_writer.write_if(parser.arg1)
      when :function
        @code_writer.write_function(parser.arg1, parser.arg2)
      when :call
        @code_writer.write_call(parser.arg1, parser.arg2)
      when :return
        @code_writer.write_return
      end
    end
  end
end

if $PROGRAM_NAME == __FILE__
  if ARGV.length != 2
    puts 'Usage: ruby vm_translator.rb <input.vm|input_dir> <output.asm>'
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
