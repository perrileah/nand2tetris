#!/usr/bin/env ruby

# The Parser is the first step in the translator. It reads a VM file line by line and turns each line into a simple command
class Parser
  attr_reader :current_command

  def initialize(path)
    # Read the whole VM file into an array of lines
    @lines = File.readlines(path, chomp: true)
    @index = 0
    @current_command = nil
  end

  # Return true if there are still commands left to read
  def has_more_commands?
    @index < @lines.length
  end

  # Move to the next real command and store it
  def advance
    loop do
      break unless has_more_commands?

      line = @lines[@index]
      @index += 1

      # Remove comments and blank space so the command is easier to understand
      cleaned = strip_comments(line)
      cleaned = cleaned.to_s.strip
      next if cleaned.empty?

      @current_command = cleaned
      return @current_command
    end

    nil
  end

  # Decide what kind of VM command this is
  def command_type
    return :arithmetic if arithmetic_command?(current_command)
    return :push if current_command.start_with?('push ')
    return :pop if current_command.start_with?('pop ')
    return :label if current_command.start_with?('label ')
    return :goto if current_command.start_with?('goto ')
    return :if if current_command.start_with?('if-goto ')
    return :function if current_command.start_with?('function ')
    return :call if current_command.start_with?('call ')
    return :return if current_command == 'return'

    :unknown
  end

  # Return the first argument of the command
  # For arithmetic commands this is the operation itself
  # For push/pop it is the memory segment name
  # For label/goto/if-goto it is the label name
  # For function/call it is the function name
  def arg1
    case command_type
    when :arithmetic
      current_command.split(/\s+/).first
    when :push, :pop, :label, :goto, :if, :function, :call
      current_command.split(/\s+/)[1]
    else
      nil
    end
  end

  # Return the second argument for push/pop/function/call commands
  def arg2
    return nil unless %i[push pop function call].include?(command_type)

    current_command.split(/\s+/)[2].to_i
  end

  private

  # Remove everything after // so comments do not interfere with the instruction
  def strip_comments(line)
    line.split('//', 2).first
  end

  # Check whether the command is one of the simple arithmetic operations we support
  def arithmetic_command?(command)
    %w[add sub neg eq gt lt and or not].include?(command)
  end
end
