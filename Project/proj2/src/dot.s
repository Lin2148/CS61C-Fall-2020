.globl dot

.text
# =======================================================
# FUNCTION: Dot product of 2 int vectors
# Arguments:
#   a0 (int*) is the pointer to the start of v0
#   a1 (int*) is the pointer to the start of v1
#   a2 (int)  is the length of the vectors
#   a3 (int)  is the stride of v0
#   a4 (int)  is the stride of v1
# Returns:
#   a0 (int)  is the dot product of v0 and v1
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 75.
# - If the stride of either vector is less than 1,
#   this function terminates the program with error code 76.
# =======================================================
dot:

    # Prologue
    addi sp, sp, -20
    sw ra, 16(sp)
    sw a1, 12(sp)
    sw a2, 8(sp)
    sw a3, 4(sp)
    sw a4, 0(sp)

    # len<1 error 75 
    bge zero, a2, error

    # stride<1 error 76
    bge zero, a3, error2
    bge zero, a4, error2
    
    # load first elem of v0 and v1
    lw t0, 0(a0)  
    lw t1, 0(a1)  

    # cal stride offset for v0 and v1
    slli t2, a3, 2
    slli t3, a4, 2


    # t4 store sum of dot product
    mul t4, t0, t1
    addi a2, a2, -1
    beq a2, zero, loop_end   # only 1 elem


loop_start:
    # more elements calculate next array address by stride 
    add a0, a0, t2
    add a1, a1, t3

    lw t0, 0(a0)  # load elem of v0
    lw t1, 0(a1)  # load elem of v1

    mul t5, t0, t1
    add t4, t4, t5

    addi a2, a2, -1
    bne a2, zero, loop_start 



loop_end:

    # put t4 into a0 to return
    mv a0, t4
    
    # Epilogue
    lw ra, 16(sp)
    lw a1, 12(sp)
    lw a2, 8(sp)
    lw a3, 4(sp)  
    lw a4, 0(sp)
    addi sp, sp, 20
    
    ret

error:
    li a0, 17       # syscall 17 (exit2) load a0
    li a1, 75      # error code load a1
    ecall

error2:
    li a0, 17       # syscall 17 (exit2) load a0
    li a1, 76      # error code load a1
    ecall