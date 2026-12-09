# test_beq_bne_flush.s
addi t0, x0, 5
addi t1, x0, 5
addi t2, x0, 10

beq  t0, t2, fail1      # 5 == 10 (不跳)
addi s0, x0, 1          # 應執行：s0 = 1

beq  t0, t1, pass1      # 5 == 5 (跳轉)
addi sp, x0, -1         # 必須被 Flush：sp 應維持 0
fail1:
addi ra, x0, -1         # 誤跳才會踩到

pass1:
bne  t0, t1, fail2      # 5 != 5 (不跳)
addi s1, x0, 2          # 應執行：s1 = 2

bne  t0, t2, done       # 5 != 10 (跳轉)
addi sp, x0, -2         # 必須被 Flush：sp 應維持 0
fail2:
addi ra, x0, -2

done:
addi a0, x0, 99         # 正常結束：a0 = 99 (且 sp = 0, ra = 0)