# test_shift_imm.s
addi t0, x0, 1         # t0 = 0x00000001
slli t1, t0, 31        # t1 = 0x80000000 (最小負數，MSB = 1)
slli t2, t0, 0         # 位移 0：t2 = 1

srli s0, t1, 4         # 邏輯右移：s0 = 0x08000000 (高位補 0)
srai s1, t1, 4         # 算術右移：s1 = 0xf8000000 (高位補 1)
srli a0, t1, 31        # 邏輯右移 31：a0 = 0x00000001
srai ra, t1, 31        # 算術右移 31：ra = 0xffffffff (-1)