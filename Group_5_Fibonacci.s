
        .global _start

/*===========================================================
 * Program: Iterative Fibonacci (Stack-Based Counter Demo)
 * Course:  CST-307 – Recursive Assembly Procedure Implementation
 * Author: Roman Beckman
 *
 * Description:
 *   This program computes a Fibonacci value iteratively using
 *   ARM assembly. The Fibonacci sequence is defined as:
 *
 *       F(0) = 1, F(1) = 1
 *       F(n) = F(n−1) + F(n−2)  for n ≥ 2
 *
 *   The code initializes two registers with the seed values
 *   of the Fibonacci sequence and then uses a loop to generate
 *   successive Fibonacci terms. A "loop counter" is stored on
 *   the stack (one word below the top), and is decremented
 *   each iteration until it reaches 2. At that point the loop
 *   exits and R0 holds the last computed Fibonacci term.
 *
 *   NOTE: This is an iterative implementation, not recursive.
 *===========================================================*/

_start:
    @--------------------------------------------------------
    @ Initialization
    @--------------------------------------------------------
    MOV     R1, #1          @ R1 = 1  (current Fibonacci term)
    MOV     R2, #0          @ R2 = 0  (previous Fibonacci term)

    MOV     R0, #8          @ R0 = N (number of steps / index control)
                            @ You can change 8 to any N ≥ 2

    @ If N < 2, handle base case: F(0) = 1, F(1) = 1
    CMP     R0, #2          @ Compare N to 2
    BLT     print1          @ If N < 2, branch to base-case handler

    @--------------------------------------------------------
    @ Set up stack-based loop counter
    @   We push N once onto the stack and then keep updating
    @   that word (N, N-1, N-2, ...) under the top of stack.
    @--------------------------------------------------------
    PUSH    {R0}            @ [SP] = initial loop counter N
    MOV     R0, #1          @ Initialize R0 = first Fibonacci value

fibonutty:
    @--------------------------------------------------------
    @ Compute next Fibonacci term:
    @   R0 = R1 + R2
    @   Shift R1/R2 so they track previous/current terms
    @--------------------------------------------------------
    ADD     R0, R2, R1      @ R0 = previous + current
    MOV     R2, R1          @ R2 = old current term
    MOV     R1, R0          @ R1 = new current term (R0)

    @--------------------------------------------------------
    @ Save current Fibonacci value on top of the stack
    @ so we can temporarily use R0 as a loop counter register.
    @ Stack layout after PUSH:
    @   [SP]     = current Fibonacci value
    @   [SP,#4]  = loop counter (N, N-1, N-2, ...)
    @--------------------------------------------------------
    PUSH    {R0}            @ Save current Fibonacci value on stack

    @ Load loop counter (stored one word below top of stack)
    LDR     R0, [SP, #4]    @ R0 = loop counter value

    @ Decrement loop counter and store it back
    SUB     R0, R0, #1      @ loop counter-- (N → N-1 → N-2 → ...)
    STR     R0, [SP, #4]    @ write updated counter back to [SP,#4]

    @ Check if loop counter reached 2
    CMP     R0, #2          @ Are we done? (counter == 2)
    POP     {R0}            @ Restore current Fibonacci value into R0

    BEQ     end             @ If counter == 2, exit loop and finish

    B       fibonutty       @ Otherwise, repeat: compute next Fibonacci

print1:
    @--------------------------------------------------------
    @ Base case: if N < 2, Fibonacci(N) = 1
    @--------------------------------------------------------
    MOV     R0, #1          @ Return value for N = 0 or 1

end:
    @--------------------------------------------------------
    @ End of program – infinite loop placeholder.
    @ In CPULATOR this just keeps the program from running off.
    @--------------------------------------------------------
    B       end
