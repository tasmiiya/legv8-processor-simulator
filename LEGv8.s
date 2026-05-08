main:
        ADDI    X28, XZR, #0            // clear X28 before setting stack pointer
        ADDI    X28, X28, #512          // stack pointer = 512 (grows downward, away from array data)

        ADDI    X19, XZR, #0            // base address = 0 (array starts at mem[0])

        ADDI    X11, XZR, #10           // load value 10 into temp register
        STUR    X11, [X19, #0]          // mem[0*8] = mem[0] = 10

        SUBI    X11, XZR, #5            // load value -5 (0 - 5) into temp register
        STUR    X11, [X19, #1]          // mem[1*8] = mem[8] = -5

        ADDI    X11, XZR, #15           // load value 15 into temp register
        STUR    X11, [X19, #2]          // mem[2*8] = mem[16] = 15

        SUBI    X11, XZR, #3            // load value -3 (0 - 3) into temp register
        STUR    X11, [X19, #3]          // mem[3*8] = mem[24] = -3

        ADDI    X11, XZR, #20           // load value 20 into temp register
        STUR    X11, [X19, #4]          // mem[4*8] = mem[32] = 20

        ADDI    X1, XZR, #5             // X1 = N = 5 (array size)
        ADDI    X2, XZR, #0             // X2 = sum = 0 (accumulator)
        ADDI    X3, XZR, #0             // X3 = i = 0 (loop counter)
        ADD     X4, X19, XZR            // X4 = array pointer = base address

LOOP:
        SUBS    X10, X1, X3             // X10 = N - i; sets condition flags
        CBZ     X10, DONE               // if N - i == 0 then i == N, exit loop

        LDUR    X5, [X4, #0]            // X5 = mem[X4] = array[i] (load current element)

        SUBS    XZR, X5, XZR            // subtract 0 from X5 to set flags (discard result)
        B.LE    SKIP                    // if X5 <= 0, skip (not a positive number)

        ADD     X0, X5, XZR             // X0 = X5 (move element into argument register for transform)

        SUBI    X28, X28, #16           // allocate stack space (2 registers x 8 bytes)
        STUR    X30, [X28, #8]          // save return address (BL will overwrite X30)
        STUR    X4,  [X28, #0]          // save array pointer (transform may shift X28)

        BL      transform               // call transform(X0); result returned in X0

RETURN_HERE:
        LDUR    X4,  [X28, #0]          // restore array pointer from stack
        LDUR    X30, [X28, #8]          // restore return address from stack
        ADDI    X28, X28, #16           // deallocate stack space (pop 2 registers)

        ADD     X2, X2, X0              // sum += transform result (accumulate)

SKIP:
        ADDI    X4, X4, #1              // advance pointer to next element (simulator scales #1 which is 8 bytes)
        ADDI    X3, X3, #1              // i++ (increment loop counter)
        B       LOOP                    // go back to loop

DONE:
        ADDI    X10, X19, #8            // X10 = base + (8*8) = address 0x40 (simulator scales #8 which is 64)
        STUR    X2, [X10, #0]           // mem[0x40] = final sum (should be 90)

        B       END                     // jump past transform function to end

transform:
        SUBI    X28, X28, #8            // allocate stack space for X22 (1 register)
        STUR    X22, [X28, #0]          // save X22 to stack (callee-save: must not corrupt caller's X22)

        ADD     X22, X0, XZR            // X22 = X0 (copy input value into intermediate register)
        ADD     X0,  X0, X22            // X0 = X0 + X22 = value * 2 (double the input)

        LDUR    X22, [X28, #0]          // restore X22 from stack (undo callee-save)
        ADDI    X28, X28, #8            // deallocate stack space

        B       RETURN_HERE             // return to caller (BR X30 on real hardware; simulator uses B)

END:
