# CS61CPU

This project is implemented using **Logisim** , an open-source graphical tool for designing and simulating digital logic circuits. It supports building and verifying hardware components—from basic logic gates to full CPU datapaths—through schematic interface.

## Part A 

### ALU

Create an ALU that supports all the operations needed by the instructions in RISC-V ISA
- Using inner tools provided by Logisim to fulfill all operations.


Below is the Table of ALU operations for implement
| Switch Value | Instruction |
| :---: | :--- |
| 0 | **add**: `Result = A + B` |
| 1 | **and**: `Result = A & B` |
| 2 | **or**: `Result = A \| B` |
| 3 | **xor**: `Result = A ^ B` |
| 4 | **srl**: `Result = (unsigned) A >> B` |
| 5 | **sra**: `Result = (signed) A >> B` |
| 6 | **sll**: `Result = A << B` |
| 7 | **slt**: `Result = (A < B (signed)) ? 1 : 0` |
| 8 | *Unused* |
| 9 | *Unused* |
| 10 | **mul**: `Result = (signed) (A * B)[31:0]` |
| 11 | **mulhu**: `Result = (A * B)[63:32]` |
| 12 | **sub**: `Result = A - B` |
| 13 | **bsel**: `Result = B` |
| 14 | **mulh**: `Result = (signed) (A * B)[63:32]` |
### RegFile

Implements a 32-register, 32-bit RISC-V register file (`x0`–`x31`) supporting two asynchronous reads and one synchronous write per clock cycle.

- **Hardwired Zero (`x0`)**: `x0` is permanently hardwired to `0`; writes to `x0` are ignored.
- **Read Ports (Asynchronous)**: Uses two 32-to-1 MUXes to output `Read Data 1` and `Read Data 2` combinationally based on `Read Register 1` and `Read Register 2`.
- **Write Port (Synchronous)**: Writes `Write Data` to the target register on the rising clock edge when `RegWEn` is asserted, using a DeMUX to control individual register write-enable signals (avoiding clock gating).
- **Test Outputs**: Exposes key registers (`ra`, `sp`, `t0`, `t1`, `t2`, `s0`, `s1`, `a0`) for verification and debugging.

### `addi` Instruction (Datapath Integration)

Integrates the ALU, Register File, and Immediate Generator into a functional datapath capable of executing the RISC-V I-type `addi` instruction (`rd = rs1 + imm`).

- **Instruction Fetch (PC Update)**: Maintains a 32-bit `PC` that increments by 4 on each rising clock edge to fetch sequential instructions from IMEM.
- **Instruction Decoding (I-Type)**: Splits the 32-bit instruction into its specific format.
- **Immediate Generator (`imm_gen`)**: Sign-extends the 12-bit immediate value to 32 bits according to `ImmSel` before routing it to the ALU.
- **2-Stage Pipelining**: Separates **Instruction Fetch (IF)** from **Decode/Execute/Write-Back** using pipeline registers for `PC` and `Instruction`, improving throughput by overlapping instruction fetch with execution.