.globl matmul

.text
# =======================================================
# FUNCTION: Matrix Multiplication of 2 integer matrices
# 	d = matmul(m0, m1)
# Arguments:
# 	a0 (int*)  is the pointer to the start of m0 
#	a1 (int)   is the # of rows (height) of m0
#	a2 (int)   is the # of columns (width) of m0
#	a3 (int*)  is the pointer to the start of m1
# 	a4 (int)   is the # of rows (height) of m1
#	a5 (int)   is the # of columns (width) of m1
#	a6 (int*)  is the pointer to the the start of d
# Returns:
#	None (void), sets d = matmul(m0, m1)
# Exceptions:
#   Make sure to check in top to bottom order!
#   - If the dimensions of m0 do not make sense,
#     this function terminates the program with exit code 72.
#   - If the dimensions of m1 do not make sense,
#     this function terminates the program with exit code 73.
#   - If the dimensions of m0 and m1 don't match,
#     this function terminates the program with exit code 74.
# =======================================================
matmul:

    # Error checks
    # Check if m0 dimensions are valid
    bge zero, a1, error_m0
    bge zero, a2, error_m0
    # check if m1 dimensions are valid
    bge zero, a4, error_m1
    bge zero, a5, error_m1

    # check if m0 and m1 dimensions match
    bne a2, a4, error_mul

    # Prologue  we need to call dot function so need to save a0-a6 and ra
    addi sp, sp, -60
    sw ra, 56(sp)
    # store s0~s5 because matmul now is callee be call from main
    sw s0, 52(sp)
    sw s1, 48(sp)
    sw s2, 44(sp)
    sw s3, 40(sp)
    sw s4, 36(sp)
    sw s5, 32(sp)
    sw s6, 28(sp)
    # store a0~a6 because we need to call dot function
    sw a0, 24(sp)
    sw a1, 20(sp)
    sw a2, 16(sp)
    sw a3, 12(sp)
    sw a4, 8(sp)
    sw a5, 4(sp)
    sw a6, 0(sp)

    # load m0 row address
    mv s0, a0
    # store rows of m0
    mv s1, a1
    # store length of the vectors
    mv s2, a2

    # m0 stride is 1 no need to store it
    
    # load m1 column address
    mv s3, a3
    # store stride of m1, row major m1 stride = m1 width
    mv s4, a5
    # sotre columns of m1
    mv s5, a5

    # store d address
    mv s6, a6
outer_loop_start:
    # check if we have finished all rows of m0
    beq s1, zero, outer_loop_end


inner_loop_start:
    # check if we have finished all columns of m1
    beq s5, zero, inner_loop_end

    # call dot function to calculate dot product of m0 row and m1 column
    mv a0, s0
    mv a1, s3
    mv a2, s2     # length of the vectors 
    li a3, 1   # stride is 1 
    mv a4, s4
    jal dot

    # store a0 result into d
    sw a0, 0(s6)
    addi s6, s6, 4

    # increment m1 column address by 1 column
    addi s3, s3, 4

    # decrement m1 column count
    addi s5, s5, -1

    # check if we have finished all columns of m1
    bne s5, zero, inner_loop_start


inner_loop_end:
    # prepare for next row of m0
    slli t0, s2, 2   # t0 = s2 *4
    add s0, s0, t0  

    # recover m1  from stack we store first
    lw s3, 12(sp)
    lw s5, 4(sp)

    addi s1, s1, -1
    j outer_loop_start


outer_loop_end:


    # Epilogue
    lw ra, 56(sp)
    lw s0, 52(sp)
    lw s1, 48(sp)
    lw s2, 44(sp)
    lw s3, 40(sp)
    lw s4, 36(sp)
    lw s5, 32(sp)
    lw s6, 28(sp)
    # no need restore a0~a6 due to CV
    addi sp, sp, 60

    ret


error_m0:
    li a0, 17
    li a1, 72
    ecall

error_m1:
    li a0, 17
    li a1, 73
    ecall

error_mul:
    li a0, 17
    li a1, 74
    ecall
