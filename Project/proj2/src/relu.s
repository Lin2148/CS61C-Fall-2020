.globl relu

.text
# ==============================================================================
# FUNCTION: Performs an inplace element-wise ReLU on an array of ints
# Arguments:
# 	a0 (int*) is the pointer to the array
#	a1 (int)  is the # of elements in the array
# Returns:
#	None
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 78.
# ==============================================================================
relu:
    # Prologue

    # len<1 error 78
    bge zero, a1, error

loop_start:
    lw t0, 0(a0)  # load elem

    # pos num goto Label conti 
    bge t0, zero, loop_continue   

    # neg num
    sw zero, 0(a0)
    
loop_continue:
    addi a0, a0, 4
    addi a1, a1, -1

    bne a1, zero, loop_start


loop_end:
    # no elem a1=0
    # Epilogue

	ret

error:
    li a0, 17       # syscall 17 (exit2) load a0
    li a1, 78       # error code 78 load a1
    ecall


