.global sha1_chunk

sha1_chunk:
	#prologue
    pushq %rbp # push the base pointer 
    movq %rsp, %rbp # copy stack pointer value to base pointer
	
	pushq %r15	# save r15 on the stack
	pushq %r15 	# keep stack aligned
	pushq %r14
	pushq %r14
	pushq %r13
	pushq %r13
	pushq %r12
	pushq %r12

	movq $0, %r8
	movq $0, %r9
	movq $0, %r10
	movq $0, %r11
	movq $0, %r12
	movq $0, %r13
	movq $0, %r14
	movq $0, %r15
	
	movq $16, %r15	# use this as an iterator
	movq %rsi, %r14 # save the address of w[0] in r14
	addq $64, %r14 # move to w[16]

	loop:
		cmpq $80, %r15 # check if we reached the end of the vector 
		je loop_end
		subq $12, %r14	# go to v[x-3]
		movl (%r14), %r13d	# save the value into r13
		subq $20, %r14	# go to v[x-8]
		xorl (%r14), %r13d	# xor of the 2 values
		subq $24, %r14 # go to v[x-14]
		xorl (%r14), %r13d
		subq $8, %r14 # go to v[x-16]
		xorl (%r14), %r13d
		addq $64, %r14 # go to v[x]
		roll $1, %r13d
		movl %r13d, (%r14) # save v[x]
		addq $4, %r14 # go to v[x+1]
		incq %r15 # increase iterator
		jmp loop # go to the next iteration

	loop_end:
		movq $0, %r15 # reinitialise r15 as an iterator
		movq %rsi, %rcx # initialise rcx with the address of w[0]
		movl (%rdi), %r8d	 # save h0 to r8 (a)
		addq $4, %rdi
		movl (%rdi), %r9d # save h1 to r9 (b)
		addq $4, %rdi
		movl (%rdi), %r10d # save h2 to r10 (c)
		addq $4, %rdi
		movl (%rdi), %r11d # save h3 to r11 (d)
		addq $4, %rdi
		movl (%rdi), %r12d # save h4 to r12 (e)
		subq $16, %rdi

	main_loop:
		cmpq $80, %r15 # check if we reached 80
		je main_loop_end	

		movl $0, %r13d # initialise r13 to hold k
		movl $0, %r14d # initialise r14 to hold f
		movl $0, %edx # initialise rdx to use as a temporary value 

		cmpq $19, %r15 # check if the iterator is between 0 and 19
		jle first_case

		cmpq $39, %r15 # check if the iterator is between 20 and 39
		jle second_case

		cmpq $59, %r15 # check if the iterator is between 40 and 59
		jle third_case

		#fourth case
			movl %r9d, %r14d # f = b
			xorl %r10d, %r14d # f = b xor c
			xorl %r11d, %r14d # f = b xor c xor d
			movl $0xCA62C1D6, %r13d # k = 0xCA62C1D6
			jmp update_values

		first_case:
			movl %r9d, %edx # tempValue = b
			notl %edx # tempValue = not b
			andl %r11d, %edx # tempValue = (not b) and d
			movl %r9d, %r14d # f = b
			andl %r10d, %r14d # f = b and c
			orl  %edx, %r14d # f = (b and c) or tempValue
			movl $0x5A827999, %r13d # k = 0x5A827999
			jmp update_values

		second_case:
			movl %r9d, %r14d # f = b
			xorl %r10d, %r14d # f = b xor c
			xorl %r11d, %r14d # f = b xor c xor d
			movl $0x6ED9EBA1, %r13d
			jmp update_values
		
		third_case: 
			movl $0, %r13d # use r13 as a second temp Value
			movl %r10d, %r13d # tempValue2 = c
			andl %r11d, %r13d # tempValue2 = c and d
			movl %r9d, %edx # tempValue = b
			andl %r11d, %edx # tempValue = b and d
			movl %r9d, %r14d # f = b
			andl %r10d, %r14d # f = b and c
			orl %edx, %r14d # f = (b and c) or tempValue
			orl %r13d, %r14d # f = (b and c) or tempValue or tempValue2
			movl $0x8F1BBCDC, %r13d # k = 0x8F1BBCDC

		update_values:
			# calculate temp
			movl %r8d, %edx # temp = a
			roll $5, %edx # temp = a rol 5
			addl %r14d, %edx # temp = a rol 5 + f 
			addl %r12d, %edx # temp = a rol 5 + f + e 
			addl %r13d, %edx # temp = a rol 5 + f + e + k
			addl (%rcx), %edx # temp = a rol 5 + f + e + k + w[i]
			addq $4, %rcx # go to next index in w[]

			# update a,b,c,d,e
			movl %r11d, %r12d # e = d
			movl %r10d, %r11d # d = c
			movl %r9d, %r10d # c = b
			roll $30, %r10d # c = b leftrotate 30
			movl %r8d, %r9d # b = a
			movl %edx, %r8d # a = temp

			incq %r15 # go to next iteration
			jmp main_loop
			
	main_loop_end:

	addl %r8d, (%rdi) # h0 = h0 + a
	addq $4, %rdi
	addl %r9d, (%rdi) # h1 = h1 + b
	addq $4, %rdi
	addl %r10d, (%rdi) # h2 = h2 + c
	addq $4, %rdi
	addl %r11d, (%rdi) # h3 = h3 + d
	addq $4, %rdi
	addl %r12d, (%rdi) # h4 = h4 + e
	subq $16, %rdi

	#epilogue 
	popq %r12
	popq %r12
	popq %r13
	popq %r13
	popq %r14
	popq %r14
	popq %r15
	popq %r15

    movq %rbp, %rsp # clear local variables from the stack
    popq %rbp # restore base pointer locations
	ret
 