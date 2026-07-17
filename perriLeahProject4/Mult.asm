// Result starts at 0
@R2
M=0

// set value of R1 to D
@R1
D=M

// set counter n to value of R1 (D)
@n
M=D

(LOOP)
    // load n into D
    @n
    D=M

    // if n is equal to zero, jump to end
    @END
    D;JEQ

    // if n is not zero, add R0 to R2
    // access R0 and load into D
    @R0
    D=M

    // access R2 and add D and the value of R2 together
    @R2
    M=D+M

    // decrement n
    @n
    M=M-1

    // Repeat
    @LOOP
    0;JMP
(END)
    // make END an infinite loop
    @END
    0;JMP







    
    

    


        
