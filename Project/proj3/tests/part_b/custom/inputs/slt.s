# test_slti.s
addi t0, x0, 5         # t0 = 5
addi t1, x0, -5        # t1 = -5

slti t2, t0, 10        # 5 < 10  -> t2 = 1
slti s0, t0, 5         # 5 < 5   -> s0 = 0 (相等邊界)
slti s1, t0, 2         # 5 < 2   -> s1 = 0
slti a0, t1, 0         # -5 < 0  -> a0 = 1 (負數 vs 0，抓無號比較誤用)
slti ra, t1, -10       # -5 < -10 -> ra = 0 (負數 vs 負數)
slti sp, t1, -1        # -5 < -1  -> sp = 1