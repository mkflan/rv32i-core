# RV32I core: notes for Claude sessions

## How to work with me (most important)

This is a learning project. The goal is for me to understand the reasoning behind every line I write.

- **Do not write code for me unless I explicitly ask.** Guide me: ask questions, explain why each piece exists, point out problems as hints, and let me fix them.
- Review my code when I send it. Tell me what is wrong and why, but let me write the fix.
- Don't add files to the repo that I didn't ask for.
- I make the design decisions. Give a recommendation with reasoning, not a survey.

## Project

Single-cycle RV32I CPU in Verilog. Simulator: Icarus Verilog (`iverilog -g2012`, `vvp`). Layout: `src/` for modules, `tb/` for testbenches. Source and testbench share a file name (`src/alu.v` and `tb/alu.v`).

Run a test: `make testbench MODULE=alu` (or `MODULE=regfile`).

Roadmap: regfile, ALU, immediate generator, branch comparator, control unit, data memory/LSU, PC and instruction memory, single-cycle top, then riscv-tests. Datapath reference: Berkeley CS61C single-cycle datapath.

## Status

- **Register file:** done, directed tests pass. Deferred (optional): data-pattern test and random test.
- **ALU (`src/alu.v`):** written and reviewed, not yet simulated.
- **ALU testbench (`tb/alu.v`):** `check_op(lhs, rhs, selector, expected)` task exists (drive, `#1`, compare with `!==`, count errors). Only a couple of vectors so far. Next: write the full vector list with hand-derived literal expected values, then mutation-check (e.g. remove `$signed` from SRA and confirm a test fails).
- **Makefile:** works with `MODULE=`. Minor open item: the `ifndef MODULE` check also fires for `make clean`.

## Design decisions made

- ALU selector is 4 bits, `{instruction bit 30, funct3}`, so the low 3 bits are the real `funct3`:
  ADD 0000, SUB 1000, SLL 0001, SLT 0010, SLTU 0011, XOR 0100, SRL 0101, SRA 1101, OR 0110, AND 0111. Anything else gives 0.
- I-type instructions reuse their R-type twin's ALU operation. BSel chooses rs2 or the immediate.
- Control unit rule (to implement later): pass bit 30 to the selector MSB only for R-type instructions and for I-type shifts with `funct3 = 101`. Otherwise the MSB is 0, so a negative ADDI is not read as SUB. Loads, stores, branch targets, `jal`, `jalr` and `auipc` must force ADD whatever their `funct3`.
- `lui`: force ALU `op1` to zero in the datapath (so ASel becomes 2 bits: rs1, PC, 0). The ALU itself has no copy-B operation.
- No zero or overflow output from the ALU. Branch decisions come from the separate branch comparator.
- Shifts use only `op2[4:0]`. (For SRAI, the immediate's upper bits contain `0x400`, so masking is required.)

## Conventions and lessons so far

- Testbenches: drive inputs, sample after a delay or the right clock edge. Use `!==` so X counts as a failure. Expected values must be independent of the DUT's own operators (hand-derived literals).
- Register-file testbench timing: drive at negedge, the DUT samples at posedge, update the model right after the posedge, `#1`, then check.
- `` `default_nettype none `` is used in testbenches to catch undeclared names.
- Verilog: `always @(*)` with a `default` branch (no latches); `output reg` so procedural code can assign; `$signed(...)` locally for SLT and SRA; comparisons are signed only if both operands are signed.
