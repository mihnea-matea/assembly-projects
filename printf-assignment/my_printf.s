.bss
buffer: .skip 300

.data
    minus_sign: .asciz "-"

.text
    format_string: .asciz "Hello  %u %s %s %u %d %d %u %% \n"   # Example format string
    arg1: .asciz "Alice"                          # Example first argument
    arg2: .asciz "How are you?"                   # Example second argument
    arg3: .asciz "Nice to meet you!"              # Example third argument
    arg4: .asciz "Nice to meet you!"              # Example third argument
    arg5: .asciz "Nice to meet you!"              # Example third argument
    arg6: .asciz "Nice to meet you!"              # Example third argument


.global main
.global my_printf

# main function
main:
    # Prologue
    pushq %rbp                    # Save base pointer
    movq %rsp, %rbp               # Set up stack frame
    
    # Set up arguments for my_printf
    #pushq $(-345)
    #pushq $345
    movq $format_string, %rdi     # First argument: format string
    movq $4567, %rsi              # Second argument: first %s placeholder
    movq $arg2, %rdx              # Third argument: second %s placeholder
    movq $arg3, %rcx              # Fourth argument: third %s placeholder
    movq $1000, %r8
    movq $-543, %r9

    pushq $770
    pushq $(-333)



    # Call my_printf
    call my_printf               # This should print: "Hello, Alice! How are you? Nice to meet you!"

    # Exit system call
    movq $60, %rax                # sys_exit system call number (60)
    movq $0, %rdi               # Exit code 0
    syscall                      # Invoke the system call to exit
    
    # epilogue
    movq %rbp, %rsp               # Restore stack pointer
    popq %rbp                     # Restore base pointer

my_printf:
    # prologue
    pushq %rbp                    # Save base pointer
    movq %rsp, %rbp               # Set up stack frame
    
    subq $80, %rsp      #save space on the stack for the arguments
    pushq %r15          # save r15 on the stack (points to current character in the format string)
    pushq %r15          # keep stack aligned
    pushq %r14          # save r14 on the stack 
    pushq %r14          # keep stack aligned
    pushq %r13          # save r13 on the stack 
    pushq %r13          # keep stack aligned
    pushq %r12          # save r12 on the stack       
    pushq %r12          # keep stack aligned
    pushq %rdi          # save rdi on the stack
    pushq %rdi          # keep stack aligned 
    addq $160, %rsp     # restore initial rsp

    movq %rdi, %r15     # copy format_string pointer to r15
    movq $0, %r12       # initialise as a counter for how many arguments I have processed so far

    pushq %r9       # save sixth argument on stack
    pushq %r8       # save fifth argument on stack
    pushq %rcx      # save fourth argument on stack
    pushq %rdx      # save third argument on stack
    pushq %rsi      # save second argument on stack




    loop:
        cmpb $0, (%r15)     # check to see if we reached the end of the format string
        je function_end     # stop iterating if we reached the end

        cmpb $'%', (%r15)   # check if we have a parameter place 
        je parameter_found

        movq %r15, %rdi     # set the address of the current character as the only parameter of the print char function
        #print char
        movq $1, %rax   # system call 1 is sys_write
        movq $0, %rsi   # clear rsi
        movq %rdi, %rsi # save the second argument as the address what to write
        movq $1, %rdi   # first argument is where to write; stdout is 1
        movq $1, %rdx   # last argument: how many bytes to write
        syscall   

        incq %r15           # go to the next char
        jmp loop            # go to the next iteration

        parameter_found:
            incq %r15       # go to see what the next character is
            
            cmpb $'%', (%r15)      # compare current character to %
            je percent_case

            cmpb $'s', (%r15)       # compare current character to s
            je string_case
            
            cmpb $'d', (%r15)       # compare current character to d
            je decimal_case
            
            cmpb $'u', (%r15)       # compare current character to u
            je unsigned_case

            decq %r15       # decrement pointer to get to the percent from before
            movq %r15, %rdi  # send the percent as the only parameter of print char
            #print char
            movq $1, %rax # system call 1 is sys_write
            movq $0, %rsi   #clear rsi
            movq %rdi, %rsi # save the second argument as the address what to write
            movq $1, %rdi # first argument is where to write; stdout is 1
            movq $1, %rdx # last argument: how many bytes to write
            syscall

            incq %r15       # go to the next character and treat it as a normal character
            jmp loop

            percent_case:
                movq %r15, %rdi # send a percent case as the only parameter of print char
                #print char
                movq $1, %rax # system call 1 is sys_write
                movq $0, %rsi   #clear rsi
                movq %rdi, %rsi # save the second argument as the address what to write
                movq $1, %rdi # first argument is where to write; stdout is 1
                movq $1, %rdx # last argument: how many bytes to write
                syscall

                incq %r15  # go to the next character
                jmp loop   # go to the next iteration

            string_case:
                incq %r12       # increase the number of arguments processed so far
                cmpq $6, %r12   # check to see if we reached the point where we need to take parameters from the stack
                jne string_processing   #jump in order not to modify rsp
                addq $16, %rsp  # jump over ret and old rbp

                string_processing:
                    popq %r14  # save the argument we are at in the register r14 and remove it from the stack
                    loop_through_string:
                        cmpb $0, (%r14)     # check to see if we reached the end of the first parameter
                        je end_loop_through_string     # stop iterating if we reached the end
                        movq %r14, %rdi # send the current char of the parameter as the only argument to print char
                        #print char
                        movq $1, %rax # system call 1 is sys_write
                        movq $0, %rsi   #clear rsi
                        movq %rdi, %rsi # save the second argument as the address what to write
                        movq $1, %rdi # first argument is where to write; stdout is 1
                        movq $1, %rdx # last argument: how many bytes to write
                        syscall

                        incq %r14      # go to the next char of the parameter   
                        jmp loop_through_string
                    
                    end_loop_through_string:
                        incq %r15   # go to the next char of the format string
                        jmp loop
            
            decimal_case:
                incq %r12       # increase the number of arguments processed so far
                cmpq $6, %r12   # check to see if we reached the point where we need to take parameters from the stack
                jne decimal_processing  #jump in order not to alter rsp
                addq $16, %rsp  # jump over ret and old rbp
                
                decimal_processing:
                    cmpq $0, (%rsp) # compare the current argument from the stack to 0
                    jge unsigned_processing # if it is positive it is the same as unsigned
                    #print char
                    leaq minus_sign, %rdi
                    movq $1, %rax # system call 1 is sys_write
                    movq $0, %rsi   #clear rsi
                    movq %rdi, %rsi # save the second argument as the address what to write
                    movq $1, %rdi # first argument is where to write; stdout is 1
                    movq $1, %rdx # last argument: how many bytes to write
                    syscall
                    
                    popq %rax   # take the number out of the stack
                    notq %rax   # turn it into one's complement
                    incq %rax   # turn it into two's complement
                    pushq %rax  # put it back in the stack and process it as an unsigned
                    jmp unsigned_processing #after printing the minus sign, treat as positive


            unsigned_case:
                incq %r12       # increase the number of arguments processed so far
                cmpq $6, %r12   # check to see if we reached the point where we need to take parameters from the stack
                jne unsigned_processing #jump such that rsp is not altered
                addq $16, %rsp  # jump over ret and old rbp

                unsigned_processing:
                    popq %rax   # save the argument we are at in the register rax and remove it from the stack
                    leaq buffer, %r13   # make r13 data pointer in the buffer
                    addq $250, %r13 #make space for the digits of the number
                    movq $0, (%r13) #place terminator in the buffer
                    movq $0, %rdx   # clear rdx for the first division
                    loop_through_number:
                        movq $10, %r10 # use r10 as temporary register to hold value 10
                        divq %r10    # divide the number in rax by 10
                        addq $48, %rdx  # add 0's ascii code to rdx
                        #pushq %rdx  # save the digit(as char) on the sta
                        decq %r13   #go to the position of the next(right to left) digit of the number
                        movb %dl, (%r13)    #place the digit in the buffer
                        movq $0, %rdx  # clear rdx for the next division
                        cmpq $0, %rax   # check if we have any remainding digits
                        jne loop_through_number

                    loop_display_number:
                        cmpb $0, (%r13)   # check if we have any more digits to print
                        je end_loop_display_number
                        movq $0, %rdi   #clear rdi
                        movq %r13, %rdi # send the current digit's address from the buffer as the parameter to print char
                        incq %r13       #go to the next digit(iterate the digits from left to right to get the actual number)
                        movq $1, %rax # system call 1 is sys_write
                        movq $0, %rsi   #clear rsi
                        movq %rdi, %rsi # save the second argument as the address what to write
                        movq $1, %rdi # first argument is where to write; stdout is 1
                        movq $1, %rdx # last argument: how many bytes to write
                        syscall
                        jmp loop_display_number
                    end_loop_display_number:
                        incq %r15   # go to the next char of the format string
                        jmp loop



    function_end:   
        # epilogue
        movq %rbp, %rsp             #restore the initial rbp
        subq $160, %rsp             #move rsp to get callee-saved registers
        #retrieve callee-saved registers(+rdi -> not necessary):
        popq %rdi
        popq %rdi
        popq %r12
        popq %r12
        popq %r13
        popq %r13
        popq %r14
        popq %r14
        popq %r15
        popq %r15
        
        #retrieve parameters(not necessary)
        movq %rbp, %rsp
        subq $40, %rsp
        popq %rsi
        popq %rdx
        popq %rcx
        popq %r8
        popq %r9

        movq %rbp, %rsp               # Restore stack pointer
        popq %rbp                     # Restore base pointer
        ret                           # Return to caller
