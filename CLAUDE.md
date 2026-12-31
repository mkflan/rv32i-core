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
- **ALU (`src/alu.v`):** done. Reviewed, simulated with 0 errors, and mutation-checked (each mutation made a test fail).
- **ALU testbench (`tb/alu.v`):** done. Directed vectors with hand-derived literals cover all ten operations, wraparound, shift amounts and masking, SLT vs SLTU, and invalid selectors.
- **Immediate generator (`src/immgen.v`):** all five formats written and reviewed (fields and widths checked by eye), not yet compiled or simulated.
- **Immediate generator testbench (`tb/immgen.v`):** in progress. As of 2026-12-31 it has six hand-encoded vectors (positive and negative for I, S, B), encodings and expected values reviewed. Not yet compiled or run.
  - Next: run `make testbench MODULE=immgen`, then add U and J vectors (positive and negative, fields that expose swaps) and unused selectors `101`, `110`, `111`.
- **Branch comparator:** after the immediate generator. I want to implement it entirely by myself: no design guidance or hints unless I ask, review when I send it.
- **Makefile:** works with `MODULE=`. Minor open item: the `ifndef MODULE` check also fires for `make clean`.

## Design decisions made

- ALU selector is 4 bits, `{instruction bit 30, funct3}`, so the low 3 bits are the real `funct3`:
  ADD 0000, SUB 1000, SLL 0001, SLT 0010, SLTU 0011, XOR 0100, SRL 0101, SRA 1101, OR 0110, AND 0111. Anything else gives 0.
- I-type instructions reuse their R-type twin's ALU operation. BSel chooses rs2 or the immediate.
- Control unit rule (to implement later): pass bit 30 to the selector MSB only for R-type instructions and for I-type shifts with `funct3 = 101`. Otherwise the MSB is 0, so a negative ADDI is not read as SUB. Loads, stores, branch targets, `jal`, `jalr` and `auipc` must force ADD whatever their `funct3`.
- `lui`: force ALU `op1` to zero in the datapath (so ASel becomes 2 bits: rs1, PC, 0). The ALU itself has no copy-B operation.
- No zero or overflow output from the ALU. Branch decisions come from the separate branch comparator.
- Shifts use only `op2[4:0]`. (For SRAI, the immediate's upper bits contain `0x400`, so masking is required.)

- Immediate generator: port is `inst[31:7]` (indices match the spec; no format uses the opcode), connected as `instruction[31:7]`. `imm_sel`: I 000, S 001, B 010, U 011, J 100. Unused values give 0. It is separate from the control unit, which drives `imm_sel`.
- Bit 31 of the immediate is `inst[31]` for all five formats, so it is assigned outside the `case`. B and J reuse the I/S bit positions wherever possible to keep the output muxes small.

## Reference material

- Textbook: Patterson and Hennessy, RISC-V Edition. Reading tracker and immediate bit map (spreadsheet): https://claude.ai/artifact/X3pxt6F8ApK4t6XhqwBHbm

## Conventions and lessons so far

- Testbenches: drive inputs, sample after a delay or the right clock edge. Use `!==` so X counts as a failure. Expected values must be independent of the DUT's own operators (hand-derived literals).
- Register-file testbench timing: drive at negedge, the DUT samples at posedge, update the model right after the posedge, `#1`, then check.
- `` `default_nettype none `` is used in testbenches to catch undeclared names.
- Verilog: `always @(*)` with a `default` branch (no latches); `output reg` so procedural code can assign; `$signed(...)` locally for SLT and SRA; comparisons are signed only if both operands are signed.
- Concatenation: widths must add up exactly (Verilog silently truncates or pads); replication needs its own braces inside a concatenation (`{{n{x}}, y}`); constants must be sized (`1'b0`).
- A port range such as `[31:7]` only sets width and numbering. The connection at instantiation decides which bits arrive.
