#!/usr/bin/env ruby

# The CodeWriter turns VM commands into Hack assembly instructions
class CodeWriter
  def initialize(output_path)
    @output_path = output_path
    @output_lines = []
    @file_name = 'default'
    @label_counter = 0
  end

  # Save the current VM file name so static variables can be named properly
  def set_file_name(file_name)
    @file_name = File.basename(file_name, '.vm')
  end

  # Set up the stack pointer for the program
  def write_init
    @output_lines << '@256'
    @output_lines << 'D=A'
    @output_lines << '@SP'
    @output_lines << 'M=D'
  end

  # Translate one arithmetic command such as add, sub, eq, or not
  def write_arithmetic(command)
    case command
    when 'add'
      binary_op('M=M+D')
    when 'sub'
      binary_op('M=M-D')
    when 'neg'
      unary_op('M=-M')
    when 'eq'
      compare_op('JEQ')
    when 'gt'
      compare_op('JGT')
    when 'lt'
      compare_op('JLT')
    when 'and'
      binary_op('M=D&M')
    when 'or'
      binary_op('M=D|M')
    when 'not'
      unary_op('M=!M')
    else
      raise "Unsupported arithmetic command: #{command}"
    end
  end

  # Translate one push or pop command
  def write_push_pop(command_type, segment, index)
    case command_type
    when :push
      push_segment(segment, index)
    when :pop
      pop_segment(segment, index)
    else
      raise "Unsupported command type: #{command_type}"
    end
  end

  # Save the translated Hack code to a file
  def close
    File.write(@output_path, @output_lines.join("\n") + "\n")
  end

  private

  # Translate a push command depending on which memory segment is used
  def push_segment(segment, index)
    case segment
    when 'constant'
      # Put the constant value directly onto the stack
      @output_lines << "@#{index}"
      @output_lines << 'D=A'
      push_d_to_stack
    when 'local'
      push_from_base('LCL', index)
    when 'argument'
      push_from_base('ARG', index)
    when 'this'
      push_from_base('THIS', index)
    when 'that'
      push_from_base('THAT', index)
    when 'temp'
      push_from_temp(index)
    when 'pointer'
      push_pointer(index)
    when 'static'
      push_static(index)
    else
      raise "Unsupported segment: #{segment}"
    end
  end

  # Translate a pop command depending on which memory segment is used
  def pop_segment(segment, index)
    case segment
    when 'local'
      pop_to_base('LCL', index)
    when 'argument'
      pop_to_base('ARG', index)
    when 'this'
      pop_to_base('THIS', index)
    when 'that'
      pop_to_base('THAT', index)
    when 'temp'
      pop_to_temp(index)
    when 'pointer'
      pop_pointer(index)
    when 'static'
      pop_static(index)
    else
      raise "Unsupported segment: #{segment}"
    end
  end

  # Push the value from a base segment such as local or argument
  def push_from_base(base, index)
    @output_lines << "@#{index}"
    @output_lines << 'D=A'
    @output_lines << "@#{base}"
    @output_lines << 'A=M+D'
    @output_lines << 'D=M'
    push_d_to_stack
  end

  # Pop the top stack value into a base segment such as local or argument
  def pop_to_base(base, index)
    @output_lines << "@#{index}"
    @output_lines << 'D=A'
    @output_lines << "@#{base}"
    @output_lines << 'D=M+D'
    @output_lines << '@R13'
    @output_lines << 'M=D'
    pop_stack_to_d
    @output_lines << '@R13'
    @output_lines << 'A=M'
    @output_lines << 'M=D'
  end

  # Push a value from the temp segment
  def push_from_temp(index)
    @output_lines << '@5'
    @output_lines << 'D=A'
    @output_lines << "@#{index}"
    @output_lines << 'A=D+A'
    @output_lines << 'D=M'
    push_d_to_stack
  end

  # Pop the stack value into the temp segment
  def pop_to_temp(index)
    @output_lines << "@#{index}"
    @output_lines << 'D=A'
    @output_lines << '@5'
    @output_lines << 'D=D+A'
    @output_lines << '@R13'
    @output_lines << 'M=D'
    pop_stack_to_d
    @output_lines << '@R13'
    @output_lines << 'A=M'
    @output_lines << 'M=D'
  end

  # Push the value stored in THIS or THAT for pointer commands
  def push_pointer(index)
    pointer_symbol = index.zero? ? 'THIS' : 'THAT'
    @output_lines << "@#{pointer_symbol}"
    @output_lines << 'D=M'
    push_d_to_stack
  end

  # Pop the stack value into THIS or THAT
  def pop_pointer(index)
    pointer_symbol = index.zero? ? 'THIS' : 'THAT'
    @output_lines << "@#{pointer_symbol}"
    @output_lines << 'D=A'
    @output_lines << '@R13'
    @output_lines << 'M=D'
    pop_stack_to_d
    @output_lines << '@R13'
    @output_lines << 'A=M'
    @output_lines << 'M=D'
  end

  # Push a value from a static variable using the VM file name
  def push_static(index)
    @output_lines << "@#{@file_name}.#{index}"
    @output_lines << 'D=M'
    push_d_to_stack
  end

  # Pop a value into a static variable
  def pop_static(index)
    pop_stack_to_d
    @output_lines << "@#{@file_name}.#{index}"
    @output_lines << 'M=D'
  end

  # Helper for binary operations such as add and and
  def binary_op(operation)
    @output_lines << '@SP'
    @output_lines << 'AM=M-1'
    @output_lines << 'D=M'
    @output_lines << '@SP'
    @output_lines << 'A=M-1'
    @output_lines << operation
  end

  # Helper for unary operations such as neg and not
  def unary_op(operation)
    @output_lines << '@SP'
    @output_lines << 'A=M-1'
    @output_lines << operation
  end

  # Helper for comparison operations such as eq, gt, and lt
  def compare_op(jump_instruction)
    true_label = "TRUE_#{@label_counter}"
    end_label = "END_#{@label_counter}"
    @label_counter += 1

    @output_lines << '@SP'
    @output_lines << 'AM=M-1'
    @output_lines << 'D=M'
    @output_lines << '@SP'
    @output_lines << 'A=M-1'
    @output_lines << 'D=M-D'
    @output_lines << "@#{true_label}"
    @output_lines << "D;#{jump_instruction}"
    @output_lines << '@SP'
    @output_lines << 'A=M-1'
    @output_lines << 'M=0'
    @output_lines << "@#{end_label}"
    @output_lines << '0;JMP'
    @output_lines << "(#{true_label})"
    @output_lines << '@SP'
    @output_lines << 'A=M-1'
    @output_lines << 'M=-1'
    @output_lines << "(#{end_label})"
  end

  # Put a value from the D register onto the top of the stack
  def push_d_to_stack
    @output_lines << '@SP'
    @output_lines << 'M=M+1'
    @output_lines << 'A=M-1'
    @output_lines << 'M=D'
  end

  # Remove the top stack value and place it in the D register
  def pop_stack_to_d
    @output_lines << '@SP'
    @output_lines << 'AM=M-1'
    @output_lines << 'D=M'
  end
end
