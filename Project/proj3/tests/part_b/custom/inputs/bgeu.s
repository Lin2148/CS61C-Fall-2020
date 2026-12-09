# test_signed_unsigned_br.s
addi t0, x0, -1         # t0 = 0xffffffff (有號 -1 / 無號極大值)
addi t1, x0, 1          # t1 = 0x00000001
addi t2, x0, 1          # t2 = 0x00000001 (測相等邊界用)

# --- 有號比較 (-1 < 1) ---
blt  t0, t1, s_blt_ok   # 應跳轉
addi sp, x0, -1         # 必須被 Flush
s_blt_ok:
bge  t0, t1, fail       # -1 >= 1 (不跳)
addi s0, x0, 1          # s0 = 1

# --- 無號比較 (0xffffffff > 1) ---
bltu t0, t1, fail       # 0xffffffff < 1 (不跳；若 BrUn 壞掉會誤跳)
bgeu t0, t1, u_bgeu_ok  # 0xffffffff >= 1 (應跳轉)
addi sp, x0, -2         # 必須被 Flush
u_bgeu_ok:
addi s1, x0, 2          # s1 = 2

# --- 相等邊界 (1 vs 1) ---
blt  t1, t2, fail       # 1 < 1 (不跳)
bltu t1, t2, fail       # 1 < 1 (不跳)
bge  t1, t2, eq_bge_ok  # 1 >= 1 (應跳轉)
addi sp, x0, -3
eq_bge_ok:
bgeu t1, t2, done       # 1 >= 1 (應跳轉)
addi sp, x0, -4

fail:
addi ra, x0, -1         # 任何錯誤跳轉會讓 ra = -1

done:
addi a0, x0, 100        # 全過：a0 = 100 (且 sp = 0, ra = 0)