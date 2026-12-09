# test_sb.s
lui  s0, 0x10000
addi s0, s0, 16         # s0 = 0x10000010

lui  t0, 0x11223
addi t0, t0, 0x344      # t0 = 0x11223344
sw   t0, 0(s0)          # 先放基準值

addi t1, x0, 0x0aa      # 寫入 byte 0: 0xaa
sb   t1, 0(s0)          # Write_En = 0001
lw   t2, 0(s0)          # 驗證：t2 = 0x112233aa

addi t1, x0, 0x0bb      # 寫入 byte 1: 0xbb
sb   t1, 1(s0)          # Write_En = 0010
lw   s1, 0(s0)          # 驗證：s1 = 0x1122bbaa

addi t1, x0, 0x0cc      # 寫入 byte 2: 0xcc
sb   t1, 2(s0)          # Write_En = 0100
lw   a0, 0(s0)          # 驗證：a0 = 0x11ccbbaa

addi t1, x0, 0x5dd      # 故意在高位加 0x5，只應取低 8-bit: 0xdd
sb   t1, 3(s0)          # Write_En = 1000
lw   ra, 0(s0)          # 驗證：ra = 0xddccbbaa

sw   t0, -4(s0)         # 在 0x0c 放基準值 0x11223344
sb   t1, -1(s0)         # 負偏移 0x0f (該 word 的 byte 3)
lw   sp, -4(s0)         # 驗證：sp = 0xdd223344