# Parser reads a clean Hack assembly file and turns it into a simple stream of commands.
# It understands 3 kinds of Hack commands:
#   1. A-instructions: @value
#   2. C-instructions: D=M;JGT
#   3. Labels: (LOOP)
# This parser expects the source to already have comments removed. The file is cleaned first by remove_comments.rb before assembly begins.
class Parser
  def initialize(filename)
    # Read the whole cleaned file into an array of lines
    @instructions = File.readlines(filename, chomp: true)

    # Current position in the file
    @index = 0

    # The command currently being worked on
    @current_command = nil
  end

  # Returns true if there is another line to read
  def has_more_commands?
    @index < @instructions.length
  end

  # Moves to the next meaningful instruction. Skips blank lines only, because comments have already been removed
  def advance
    loop do
      break unless has_more_commands?

      line = @instructions[@index]
      @index += 1

      cleaned_line = line.strip
      next if cleaned_line.empty?

      @current_command = cleaned_line
      return @current_command
    end
  end

  # Determines type of Hack command
  def command_type
    return :a if @current_command.start_with?('@')
    return :label if @current_command.start_with?('(') && @current_command.end_with?(')')

    :c
  end

  # For A-instructions, return the symbol or number after @
  # For labels, return the label name without the parentheses
  def symbol
    case command_type
    when :a
      @current_command[1..]
    when :label
      @current_command[1..-2]
    end
  end

  # For a C-instruction like D=M, return the destination part
  def dest
    return nil unless command_type == :c

    @current_command.include?('=') ? @current_command.split('=', 2).first : nil
  end

  # For a C-instruction like D=M;JGT, return the computation part
  def comp
    return nil unless command_type == :c

    instruction = @current_command
    instruction = instruction.split(';', 2).first if instruction.include?(';')
    instruction = instruction.split('=', 2).last if instruction.include?('=')
    instruction
  end

  # For a C-instruction like D=M;JGT, return the jump part
  def jump
    return nil unless command_type == :c

    @current_command.include?(';') ? @current_command.split(';', 2).last : nil
  end
end