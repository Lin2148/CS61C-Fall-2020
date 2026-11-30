.globl classify

.text
classify:
    # =====================================
    # COMMAND LINE ARGUMENTS
    # =====================================
    # Args:
    #   a0 (int)    argc
    #   a1 (char**) argv
    #   a2 (int)    print_classification, if this is zero, 
    #               you should print the classification. Otherwise,
    #               this function should not print ANYTHING.
    # Returns:
    #   a0 (int)    Classification
    # Exceptions:
    # - If there are an incorrect number of command line args,
    #   this function terminates the program with exit code 89.
    # - If malloc fails, this function terminats the program with exit code 88.
    #
    # Usage:
    #   main.s <M0_PATH> <M1_PATH> <INPUT_PATH> <OUTPUT_PATH>


    addi sp, sp, -88
    sw ra, 60(sp)
    sw s0, 56(sp)    # store classification final compute result
    sw s1, 52(sp)    # final scores matmul output d need alloc mem
    sw s2, 48(sp)    # hidden layer matmul output d need alloc mem  

    # use for read matrix
    sw s3, 44(sp)    # ptr input address already alloc mem
    sw s4, 40(sp)    # ptr m1 address already alloc mem
    sw s5, 36(sp)    # ptr m0 address already alloc mem
    sw s6, 32(sp)    # ptr input row
    sw s7, 28(sp)    # ptr input col
    sw s8, 24(sp)    # ptr m1 row
    sw s9, 20(sp)    # ptr m1 col 
    sw s10, 16(sp)   # ptr m0 row
    sw s11, 12(sp)   # ptr m0 col 


    sw a0, 8(sp)     # argc
    sw a1, 4(sp)     # argv  
    sw a2, 0(sp)     # print_classification

    # 6 int ptr space
    addi s6, sp, 64
    addi s7, sp, 68
    addi s8, sp, 72
    addi s9, sp, 76
    addi s10, sp, 80
    addi s11, sp, 84



    # check argc == 5
    li a1, 5
    bne a0, a1, argc_error

	# =====================================
    # LOAD MATRICES
    # =====================================



    # Load pretrained m0
    lw t0, 4(sp) # t0 = argv
    lw a0, 4(t0) # a0 = argv[1] m0 path
    mv a1, s10 # a1 = &m0_row
    mv a2, s11 # a2 = &m0_col
    jal read_matrix
    mv s5, a0 



    # Load pretrained m1
    lw t0, 4(sp) # t0 = argv
    lw a0, 8(t0) # a0 = argv[2] m1 path
    mv a1, s8 # a1 = &m1_row
    mv a2, s9 # a2 = &m1_col
    jal read_matrix
    mv s4, a0 



    # Load input matrix
    lw t0, 4(sp) # t0 = argv
    lw a0, 12(t0) # a0 = argv[3] input path
    mv a1, s6 # a1 = &input_row
    mv a2, s7 # a2 = &input_col
    jal read_matrix
    mv s3, a0 


    # =====================================
    # RUN LAYERS
    # =====================================
    # 1. LINEAR LAYER:    m0 * input

    # alloc mem for matmul output d
    lw t0, 0(s10) # m0 row
    lw t1, 0(s7)  # input col
    mul t0, t0, t1
    slli t0, t0, 2 # total bytes
    mv a0, t0
    jal malloc
    beq a0, zero, malloc_error
    mv s2, a0 # s2 = d address

    # prepare matmul para
    mv a0, s5
    lw t1, 0(s10)
    mv a1, t1
    lw t1, 0(s11)
    mv a2, t1
    mv a3, s3
    lw t1, 0(s6)
    mv a4, t1
    lw t1, 0(s7)
    mv a5, t1
    mv a6, s2
    jal matmul


    # 2. NONLINEAR LAYER: ReLU(m0 * input)
    mv a0, s2  # matmul output d
    # cal elem
    lw t0, 0(s10)
    lw t1, 0(s7)
    mul t0, t0, t1
    mv a1, t0
    jal relu
    

    # 3. LINEAR LAYER:    m1 * ReLU(m0 * input)
    # alloc mem for matmul output d
    lw t0, 0(s8)    # m1 row
    lw t1, 0(s7)    # input col
    mul t0, t0, t1
    slli t0, t0, 2  # total bytes
    mv a0, t0
    jal malloc
    beq a0, zero, malloc_error
    mv s1, a0   # s1 = d address

    mv a0, s4
    lw t1, 0(s8)
    mv a1, t1
    lw t1, 0(s9)
    mv a2, t1
    mv a3, s2
    lw t1, 0(s10)
    mv a4, t1
    lw t1, 0(s7)
    mv a5, t1
    mv a6, s1
    jal matmul




    # =====================================
    # WRITE OUTPUT
    # =====================================
    # Write output matrix
    lw t0, 4(sp)    # t0 = argv
    lw a0, 16(t0)   # a0 = argv[4] output
    mv a1, s1       # a1 = output matrix ptr
    lw a2, 0(s8)    # m1 row
    lw a3, 0(s7)    # input col
    jal write_matrix


    # =====================================
    # CALCULATE CLASSIFICATION/LABEL
    # =====================================
    # Call argmax
    mv a0, s1       # a0 = output matrix
    lw t0, 0(s8)    # m1 row
    lw t1, 0(s7)    # input col
    mul a1, t0, t1  # a1 = total elem
    jal argmax
    mv s0, a0



    # Print classification
    lw t0, 0(sp) # print_classification
    beq t0, zero, print_classification
    j epilogue

print_classification:
    # Print newline afterwards for clarity
    mv a1, a0
    jal print_int

epilogue:
    # free malloc mem
    mv a0, s1
    jal free
    mv a0, s2
    jal free
    mv a0, s3
    jal free
    mv a0, s4
    jal free
    mv a0, s5
    jal free

    # set classification to a0
    mv a0, s0

    # epilogue
    lw ra, 60(sp)
    lw s0, 56(sp)
    lw s1, 52(sp)
    lw s2, 48(sp)
    lw s3, 44(sp)
    lw s4, 40(sp)
    lw s5, 36(sp)
    lw s6, 32(sp)
    lw s7, 28(sp)
    lw s8, 24(sp)
    lw s9, 20(sp)
    lw s10, 16(sp)
    lw s11, 12(sp)
    addi sp, sp, 88
    ret





malloc_error:
    li a1, 88
    jal exit2

argc_error:
    li a1, 89
    jal exit2