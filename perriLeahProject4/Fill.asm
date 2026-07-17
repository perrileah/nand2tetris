// counter stores how many screen rows are currently black
@counter
M=0

// pixelAddress points to the current screen row we are changing
@SCREEN
D=A
@pixelAddress
M=D

(LOOP)
  // Check the keyboard.
  // KBD = 0 means no key is pressed.
  // KBD != 0 means a key is being pressed.
  @KBD
  D=M

  // If a key is pressed, go to the blackening part (jump if not equal)
  @BLACKEN
  D;JNE

  // No key is pressed, so clear one row back to white
  // Stop if there is nothing left to clear
  @counter
  D=M

  @1
  D=D-A
  @LOOP
  D;JLT

  // Move back one row to the row we most recently blackened
  @1
  D=A
  @pixelAddress
  M=M-D

  // Write white to that row
  @pixelAddress
  A=M
  M=0

  // One less row is black now
  @counter
  M=M-1

  @LOOP
  0;JMP

(BLACKEN)
  // A key is pressed, so blacken one row.
  // Stop once the full screen is already black
  @counter
  D=M
  // total number of memory registers that make up the screen (32*256)
  @8192
  D=D-A
  @LOOP
  D;JGE

  // Write black to the current row
  @pixelAddress
  A=M
  M=-1

  // Move down one row for the next blackening step
  @1
  D=A
  @pixelAddress
  M=D+M

  // One more row is black now
  @counter
  M=M+1

  @LOOP
  0;JMP