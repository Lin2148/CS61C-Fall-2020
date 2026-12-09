# test_sw.s
lui  s0, 0x10000
addi s0, s0, 16         # s0 = 0x10000010 (基底位址)

lui  t0, 0x12345
addi t0, t0, 0x678      # t0 = 0x12345678
addi t1, x0, -1         # t1 = 0xffffffff
addi t2, x0, 0x555      # t2 = 0x00000555

sw   t0, 0(s0)          # 寫入 0x10
sw   t1, 4(s0)          # 正偏移：寫入 0x14
sw   t2, -4(s0)         # 負偏移：寫入 0x0c (測 S-type Sign-extend)

lw   s1, 0(s0)          # 驗證：s1 = 0x12345678
lw   a0, 4(s0)          # 驗證：a0 = 0xffffffff
lw   ra, -4(s0)         # 驗證：ra = 0x00000555

sw   t2, 0(s0)          # 覆寫 0x10
lw   sp, 0(s0)          # 驗證覆寫：sp = 0x00000555