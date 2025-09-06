.global brainfuck

format_str: .asciz "We should be executing the following code:\n%s"
format_character: .asciz "%c"

.bss
buffer: .skip 2048

.text

# Your brainfuck subroutine will receive one argument:
# a zero terminated string containing the code to execute.
brainfuck:
	pushq %rbp
	movq %rsp, %rbp
	pushq %r15	# save initial r15 
	pushq %r15	# keep stack aligned
	pushq %r14	# save initial r14 
	pushq %r14	# keep stack aligned
	pushq %r13	# save initial r13 
	pushq %r13	# keep stack aligned
	pushq %r12 	# save initial r12
	pushq %r12  # keep stack aligned

	movq %rdi, %r15 		# save the address of the string in r15
	movq $0, %r13			# clear r13 as a space to hold the number of open square brackets at the same time

	leaq buffer, %r14  		# use r14 as a data pointer
	addq $1024, %r14		# go to the middle of the buffer

	# print the string to interpret
	movq %rdi, %rsi
	movq $format_str, %rdi
	call printf
	movq $0, %rax

	loop:					# loop to iterate through all characters
		cmpb $0, (%r15)		# check to see if we reached the end of the string
		je end_function
		cmpb $'>', (%r15)	# check to see if we have the closed angular character
		je closedAngularCase		# go to the specific case
	
		cmpb $'<', (%r15)	# check to see if we have the open angular character
		je openAngularCase		# go to the specific case

		cmpb $'+', (%r15)	# check to see if we have the plus character
		je plusCase		# go to the specific case

		cmpb $'-', (%r15)	# check to see if we have the minus character
		je minusCase		# go to the specific case

		cmpb $'.', (%r15)	# check to see if we have the point character
		je pointCase		# go to the specific case

		cmpb $',', (%r15)	# check to see if we have the comma character
		je commaCase		# go to the specific case

		cmpb $'[', (%r15) 	# check to see if we have the open square character
		je openSquareCase		# go to the specific case

		cmpb $']', (%r15)	# check to see if we have the closed square character
		je closedSquareCase		# go to the specific case

		incq %r15			# go to the next character if it is not one of the above
		jmp loop			# go to the next iteration

		closedAngularCase:
			incq %r14	# increment the data pointer by one
			incq %r15	# increment the character address by one
			jmp loop	# go to the next iteration
		
		openAngularCase:
			decq %r14 	# decrement the data pointer by one
			incq %r15	# increment the character address by one
			jmp loop 	# go to the next iteration

		plusCase:
			incb (%r14)	# increment the value stored at the data pointer by one
			incq %r15	# increment the character address by one
			jmp loop	# go to the next iteration

		minusCase:
			decb (%r14)	# decrement the value stored at the data pointer by one
			incq %r15	# increment the character address by one
			jmp loop	# go to the next iteration
		
		pointCase:
		    movq $0, %rax # no vector registers for printf 
			movq $format_character, %rdi # set the format of a char as the first parameter of the print function
			movq $0, %rsi	# clear rsi
			movb (%r14), %sil 	# set the character as the second parameter
			call printf	# call printf function
			incq %r15	# increment the character address by one
			jmp loop	# go to the next iteration

		commaCase:
    		movq $0, %rax # no vector registers for scanf
    		movq $format_character, %rdi # first parameter: format of what we are going to read (character)
			movq %r14, %rsi # second parameter: the address of where we are going to store the number (the data pointer)
    		call scanf 		# call scanf to read the number
			incq %r15		# increment the character address by one
			jmp loop		# go to the next iteration

		openSquareCase:
			movq $1, %r13	# initialise the number of open brackets with 1
			cmpb $0, (%r14)	# compare the value stored at the data pointer with 0
			je skip_case_loop	# prepare to skip the next sequence of characters
			incq %r15		# go to the first character after the paranthesis
			pushq %r15 		# save the address of the first character of the loop
			pushq %r15		# keep stack aligned
			jmp loop		# go to the next iteration

			skip_case_loop:
				incq %r15 	# go to the next character
				cmpb $'[', (%r15) # check if we have an open bracket
				je openSquareSkipCase	
				cmpb $']', (%r15) # check if we have a closed bracket
				je closedSquareSkipCase	
				jmp skip_case_loop	# go to the next iteration of the skip loop

				openSquareSkipCase:
					incq %r13	# increase the number of open brackets
					jmp skip_case_loop
				closedSquareSkipCase:
					decq %r13	# decrease the number of open brackets
					cmpq $0, %r13	# check if we have any more open square brackets
					jne skip_case_loop
					incq %r15	# go to the next character
					jmp loop	# return to the normal loop 
		
		closedSquareCase:
			incq %r15 	# go to the next character
			cmpb $0, (%r14)		# compare the value stored at the data pointer with 0
			jne continue_iteration_case	# go to the next iteration
			popq %r12	# throw the address of the first in r12 (use it as junk)
			popq %r12	# throw the address of the first in r12 (use it as junk)
			jmp loop

			continue_iteration_case:
				movq (%rsp), %r15 
				#popq %r15 	# reiterate through the current brackets
				#popq %r15 	# keep stack aligned
				#pushq %r15	# save the address again
				#pushq %r15	# keep stack aligned
				jmp loop
		

end_function:
	popq %r12	# save initial r12
	popq %r12	# keep stack aligned
	popq %r13	# save initial r13 
	popq %r13	# keep stack aligned
	popq %r14	# save initial r14 
	popq %r14	# keep stack aligned
	popq %r15	# save initial r15 
	popq %r15	# keep stack aligned
	movq %rbp, %rsp
	popq %rbp
	ret
