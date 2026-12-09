main:
    # 1. 手動初始化 sp，確保 Venus 與 Logisim 行為一致
    lui  sp, 0x10000
    addi sp, sp, 0x100

    # 2. 在 0x10000000 寫入 v0 = [1, 2, 3]
    lui  a0, 0x10000
    addi t0, x0, 1
    sw   t0, 0(a0)
    addi t0, x0, 2
    sw   t0, 4(a0)
    addi t0, x0, 3
    sw   t0, 8(a0)

    # 3. 在 0x10000020 寫入 v1 = [4, 5, 6]
    addi a1, a0, 0x20
    addi t0, x0, 4
    sw   t0, 0(a1)
    addi t0, x0, 5
    sw   t0, 4(a1)
    addi t0, x0, 6
    sw   t0, 8(a1)

    # 4. 設定參數：len = 3, stride0 = 1, stride1 = 1
    addi a2, x0, 3
    addi a3, x0, 1
    addi a4, x0, 1

    # 5. 呼叫 dot，正確結果會存在 a0 (1*4 + 2*5 + 3*6 = 32 = 0x20)
    jal  ra, dot
    jal  x0, done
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
    jal done

error2:
    li a0, 17       # syscall 17 (exit2) load a0
    li a1, 76      # error code load a1
    jal done

done:
    addi s0, a0, 0