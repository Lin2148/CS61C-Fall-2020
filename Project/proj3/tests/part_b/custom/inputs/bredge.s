# test_branch_edge.s
addi t0, x0, 4          # 迴圈跑 4 次
addi s0, x0, 0          # 累加器

loop:
add  s0, s0, t0         # s0 += t0 (4 + 3 + 2 + 1 = 10)
addi t0, t0, -1         # t0 -= 1
bne  t0, x0, loop       # 往回跳 (負數偏移)，前 3 次跳、最後 1 次不跳
addi s1, s1, 1          # 前 3 次都會被 Flush，只有結束時執行 1 次 -> s1 必為 1

# --- 連續跳轉測試 ---
beq  x0, x0, target_a   # 一定跳去 target_a
beq  x0, x0, target_b   # 在 Flush 位置：必須變 NOP，不能跳去 target_b
addi sp, x0, -1

target_b:
addi ra, x0, -1         # 若第二條 beq 沒被洗掉，ra 會變 -1
beq  x0, x0, done

target_a:
addi a0, x0, 42         # 正確路徑：a0 = 42

done:
addi t2, x0, 1          # 結束標記：s0 = 10, s1 = 1, a0 = 42, ra = 0, sp = 0