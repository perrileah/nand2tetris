#!/usr/bin/env ruby

# The CodeWriter turns VM commands into Hack assembly instructions
class CodeWriter
  def initialize(output_path)
    @output_path = output_path
    @output_lines = []
    @file_name = 'default'
    @label_counter = 0
    @call_counter = 0
    @current_function = nil
  end

  # Save the current VM file name so static variables can be named properly
  def set_file_name(file_name)
    @file_name = File.basename(file_name, '.vm')
  end

  # Set up the stack pointer and call Sys.init so the program has a starting point
  def write_init
    @output_lines << '@256'
    @output_lines << 'D=A'
    @output_lines << '@SP'
    @output_lines << 'M=D'
    write_call('Sys.init', 0)
  end

  # Translate one arithmetic command such as add, sub, eq, or not
  def write_arithmetic(command)
    case command
    when 'add'
      binary_op('M=D+M')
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

  # Marks a spot that goto/if-goto can jump to
  def write_label(label)
    @output_lines << "(#{qualified_label(label)})"
  end

  # Jumps unconditionally to a label
  def write_goto(label)
    @output_lines << "@#{qualified_label(label)}"
    @output_lines << '0;JMP'
  end

  # Jumps to a label only if the popped value is non-zero (true)
  def write_if(label)
    pop_stack_to_d
    @output_lines << "@#{qualified_label(label)}"
    @output_lines << 'D;JNE'
  end

  # Declares a function and zero-initializes its local variables
  def write_function(function_name, num_locals)
    @current_function = function_name
    @output_lines << "(#{function_name})"

    num_locals.times do
      @output_lines << 'D=0'
      push_d_to_stack
    end
  end

  # Calls a function: saves the caller's frame, repositions ARG/LCL, then jumps to it
  def write_call(function_name, num_args)
    return_label = "#{function_name}$ret.#{@call_counter}"
    @call_counter += 1

    # Push the return address
    @output_lines << "@#{return_label}"
    @output_lines << 'D=A'
    push_d_to_stack

    # Save the caller's segment pointers
    %w[LCL ARG THIS THAT].each do |segment|
      @output_lines << "@#{segment}"
      @output_lines << 'D=M'
      push_d_to_stack
    end

    # ARG = SP - 5 - num_args
    @output_lines << '@SP'
    @output_lines << 'D=M'
    @output_lines << "@#{5 + num_args}"
    @output_lines << 'D=D-A'
    @output_lines << '@ARG'
    @output_lines << 'M=D'

    # LCL = SP
    @output_lines << '@SP'
    @output_lines << 'D=M'
    @output_lines << '@LCL'
    @output_lines << 'M=D'

    @output_lines << "@#{function_name}"
    @output_lines << '0;JMP'

    @output_lines << "(#{return_label})"
  end

  # Returns to the caller: restores its frame (saved via R13/FRAME) and jumps to RET
  def write_return
    # FRAME (R13) = LCL
    @output_lines << '@LCL'
    @output_lines << 'D=M'
    @output_lines << '@R13'
    @output_lines << 'M=D'

    # RET (R14) = *(FRAME - 5)
    @output_lines << '@5'
    @output_lines << 'A=D-A'
    @output_lines << 'D=M'
    @output_lines << '@R14'
    @output_lines << 'M=D'

    # *ARG = pop(), the return value (also discards the callee's arguments)
    pop_stack_to_d
    @output_lines << '@ARG'
    @output_lines << 'A=M'
    @output_lines << 'M=D'

    # SP = ARG + 1, reclaiming the callee's stack space
    @output_lines << '@ARG'
    @output_lines << 'D=M+1'
    @output_lines << '@SP'
    @output_lines << 'M=D'

    # Restore THAT, THIS, ARG, LCL from the frame
    restore_segment('THAT', 1)
    restore_segment('THIS', 2)
    restore_segment('ARG', 3)
    restore_segment('LCL', 4)

    # Jump to RET
    @output_lines << '@R14'
    @output_lines << 'A=M'
    @output_lines << '0;JMP'
  end

  # Save the translated Hack code to a file
  def close
    File.write(@output_path, @output_lines.join("\n") + "\n")
  end

  private

  # Scopes a label to the current function so same-named labels can't collide
  def qualified_label(label)
    @current_function ? "#{@current_function}$#{label}" : label
  end

  # Restores a saved segment pointer: segment = *(FRAME - offset)
  def restore_segment(segment, offset)
    @output_lines << '@R13'
    @output_lines << 'D=M'
    @output_lines << "@#{offset}"
    @output_lines << 'A=D-A'
    @output_lines << 'D=M'
    @output_lines << "@#{segment}"
    @output_lines << 'M=D'
  end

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
    @output_lines << 'A=D+M'
    @output_lines << 'D=M'
    push_d_to_stack
  end

  # Pop the top stack value into a base segment such as local or argument
  def pop_to_base(base, index)
    @output_lines << "@#{index}"
    @output_lines << 'D=A'
    @output_lines << "@#{base}"
    @output_lines << 'D=D+M'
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
