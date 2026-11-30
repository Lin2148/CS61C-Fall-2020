.globl write_matrix

.text
# ==============================================================================
# FUNCTION: Writes a matrix of integers into a binary file
# FILE FORMAT:
#   The first 8 bytes of the file will be two 4 byte ints representing the
#   numbers of rows and columns respectively. Every 4 bytes thereafter is an
#   element of the matrix in row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is the pointer to the start of the matrix in memory
#   a2 (int)   is the number of rows in the matrix
#   a3 (int)   is the number of columns in the matrix
# Returns:
#   None
# Exceptions:
# - If you receive an fopen error or eof,
#   this function terminates the program with error code 93.
# - If you receive an fwrite error or eof,
#   this function terminates the program with error code 94.
# - If you receive an fclose error or eof,
#   this function terminates the program with error code 95.
# ==============================================================================
write_matrix:

    # Prologue
    addi sp, sp, -44
    sw ra, 40(sp)
    sw s0, 36(sp)
    sw s1, 32(sp)
    sw s2, 28(sp)
    sw s3, 24(sp)
    sw s4, 20(sp)   # total elem
    sw s5, 16(sp)   # file descriptor
    sw a0, 12(sp)
    sw a1, 8(sp)
    # reverse row col  so fwrite can write 8 byte once
    sw a2, 0(sp)  # row
    sw a3, 4(sp)  # col


    # store a0~a3 first
    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3    


    # Open file and read rows and columns
    # put a1 to filepath
    mv a1, a0
    li a2, 1
    jal fopen

    # check a0 is -1, means fopen error
    li t0, -1
    beq a0, t0, fopen_error

    # file describtor to s5
    mv s5, a0

    # now file open correctly, write rows and columns to first 8 bytes of file
    mv a1, s5
    mv a2, sp  # col and row are int val  we take sp address to get ptr
    li a3, 2
    li a4, 4
    jal fwrite


    # check error dont use a3 may be modify
    li t0, 2
    bne a0, t0, fwrite_error

    # now write the matrix to file
    mv a1, s5  # fd
    mv a2, s1  # Buffer to read from
    mul s4, s2, s3
    mv a3, s4
    li a4, 4
    jal fwrite

    # check error 
    bne a0, s4, fwrite_error

    # close file and check error
    mv a1, s5
    jal fclose
    bne a0, zero, fclose_error


    # Epilogue
    lw ra, 40(sp)
    lw s0, 36(sp)
    lw s1, 32(sp)
    lw s2, 28(sp)
    lw s3, 24(sp)
    lw s4, 20(sp)
    lw s5, 16(sp)
    addi sp, sp, 44

    ret


fopen_error:
    li a1, 93
    jal exit2

fwrite_error:
    li a1, 94
    jal exit2

fclose_error:
    li a1, 95
    jal exit2