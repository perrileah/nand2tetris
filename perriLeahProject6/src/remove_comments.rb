#!/usr/bin/env ruby

# Removes:
#   - Blank lines
#   - Leading spaces/tabs
#   - // comments
#   - /* */ comments (including multiline)

# Make sure a filename was provided
if ARGV.length != 1
  puts "Usage: ruby remove_comments.rb <filename.asm>"
  exit
end

input_file = ARGV[0]

# Create output filename
output_file = input_file.sub(/\.asm$/, ".out")

inside_block_comment = false

File.open(output_file, "w") do |output|
  File.foreach(input_file) do |line|

    result = ""
    i = 0

    while i < line.length

      # Currently inside /* */
      if inside_block_comment
        if line[i,2] == "*/"
          inside_block_comment = false
          i += 2
        else
          i += 1
        end

      # Beginning of block comment
      elsif line[i,2] == "/*"
        inside_block_comment = true
        i += 2

      # Beginning of single-line comment
      elsif line[i,2] == "//"
        break

      # Regular character
      else
        result << line[i]
        i += 1
      end
    end

    # Remove leading spaces/tabs
    result.lstrip!

    # Skip blank lines
    next if result.strip.empty?

    output.puts result
  end
end

puts "Created #{output_file}"