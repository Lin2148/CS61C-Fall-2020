# test_logic_imm.s
addi t0, x0, -1        # t0 = 0xffffffff
andi t1, t0, 0x0ff     # 正數遮罩：t1 = 0x000000ff
andi t2, t0, -1        # 負數遮罩：t2 = 0xffffffff (若是 Zero-extend 會錯成 0xfff)
ori  s0, x0, -1        # s0 = 0xffffffff
xori s1, t1, -1        # 等同 bitwise NOT：s1 = 0xffffff00
xori a0, s1, -1        # 再反相一次回來：a0 = 0x000000ff