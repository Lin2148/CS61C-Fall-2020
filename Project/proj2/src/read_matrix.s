.globl read_matrix

.text
# ==============================================================================
# FUNCTION: Allocates memory and reads in a binary file as a matrix of integers
#
# FILE FORMAT:
#   The first 8 bytes are two 4 byte ints representing the # of rows and columns
#   in the matrix. Every 4 bytes afterwards is an element of the matrix in
#   row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is a pointer to an integer, we will set it to the number of rows
#   a2 (int*)  is a pointer to an integer, we will set it to the number of columns
# Returns:
#   a0 (int*)  is the pointer to the matrix in memory
# Exceptions:
# - If malloc returns an error,
#   this function terminates the program with error code 88.
# - If you receive an fopen error or eof, 
#   this function terminates the program with error code 90.
# - If you receive an fread error or eof,
#   this function terminates the program with error code 91.
# - If you receive an fclose error or eof,
#   this function terminates the program with error code 92.
# ==============================================================================
read_matrix:

    # Prologue
	addi sp, sp, -36
    sw ra, 32(sp)
    # store s0~s4 because read_matrix now is callee be call from main
    sw s0, 28(sp)
    sw s1, 24(sp)
    sw s2, 20(sp)
    sw s3, 16(sp)
    sw s4, 12(sp)

    # store a0~a2 because we need to call other function
    sw a0, 8(sp)
    sw a1, 4(sp)
    sw a2, 0(sp)



    # Open file and read rows and columns
    # put a1 to filepath
    mv a1, a0
    li a2, 0
    jal fopen

    # check a0 is -1, means fopen error
    li t0, -1
    beq a0, t0, fopen_error

    # now file open correctly, read rows and columns
    # fread nead to store a0 first
    mv s0, a0

    # put arg for fread
    lw s1, 4(sp) 
    lw s2, 0(sp)  

    # read row
    mv a1, s0  # a1 = fd
    mv a2, s1  # a2 = pointer to the buffer
    li a3, 4   # a3 = num of bytes to read
    jal fread

    # check error  dont use a3 may be modify
    li t0, 4
    bne a0, t0, fread_error

    # read col
    mv a1, s0  # a1 = fd
    mv a2, s2  # a2 = pointer to the buffer
    li a3, 4   # a3 = num of bytes to read
    jal fread

    # check error  dont use a3 may be modify
    li t0, 4
    bne a0, t0, fread_error
    

    # compute total elem and byte of matrix
    lw t0, 0(s1)  
    lw t1, 0(s2)  
    mul t2, t0, t1 
    slli t2, t2, 2  
    mv s4, t2       # s4 = num of bytes to read

    # close file
    # malloc for matrix
    mv a0, t2
    jal malloc
    # s3 is pointer to the heap
    mv s3, a0 
    
    
    # check error 
    li t0, 0
    beq a0, t0, malloc_error

    # malloc success, now read matrix data
    mv a1, s0  # a1 = fd
    mv a2, s3  # a2 = pointer to the heap
    mv a3, s4  # a3 = num of bytes to read
    jal fread

    # check error
    bne a0, s4, fread_error


    # close file
    mv a0, s0
    jal fclose

    # check error
    bne a0, zero, fclose_error

    #return val
    #put s1 s2 to a1 a2 because riscv only return a0 and a1 not enough space
    mv a1, s1
    mv a2, s2
    mv a0, s3


    # Epilogue
    lw ra, 32(sp)
    lw s0, 28(sp)
    lw s1, 24(sp)
    lw s2, 20(sp)
    lw s3, 16(sp)
    lw s4, 12(sp)
    addi sp, sp, 36
    
    ret


fopen_error:
    li a1, 90
    jal exit2

fread_error:
    li a1, 91
    jal exit2

malloc_error:
    li a1, 88
    jal exit2

fclose_error:
    li a1, 92
    jal exit2