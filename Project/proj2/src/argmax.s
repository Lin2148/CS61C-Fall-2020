.globl argmax

.text
# =================================================================
# FUNCTION: Given a int vector, return the index of the largest
#	element. If there are multiple, return the one
#	with the smallest index.
# Arguments:
# 	a0 (int*) is the pointer to the start of the vector
#	a1 (int)  is the # of elements in the vector
# Returns:
#	a0 (int)  is the first index of the largest element
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 77.
# =================================================================
argmax:

    # Prologue

    # len<1 error 77
    bge zero, a1, error

    lw t0, 0(a0)  # load for first elem
    li t1, 0      # cur max idx

    li t2, 1      # cur checking idx
    
    addi a0, a0, 4
    addi a1, a1, -1

    beq a1, zero, loop_end   # only 1 elem

loop_start:
    lw t3, 0(a0)  # load elem
    bge t0, t3, loop_continue   # t3 not greater then t0 go L conti

    addi t0, t3, 0  # store greater val
    addi t1, t2, 0  # store greater idx

loop_continue:
    addi a0, a0, 4
    addi t2, t2, 1
    addi a1, a1, -1

    bne a1, zero, loop_start

loop_end:
    mv a0, t1   # return idx of max elem
    # Epilogue  no need to restore registers since we didn't use any saved registers
    ret


error:
    li a0, 17       # syscall 17 (exit2) load a0
    li a1, 77      # error code load a1
    ecall