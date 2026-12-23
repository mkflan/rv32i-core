# rv32i-core

To learn more about computer architecture and apply some concepts that I have been learning in my introductory ECE computing class, I am implementing a RISC-V core conforming to the RV32I (unprivileged 32-bit base integer ISA) specification using Verilog. This project serves as my first exposure to Verilog, which I am self-teaching.

I will be guiding my implementation using the official RV32I specification, as mentioned, but also with Patterson and Hennessy's textbook *Computer Organization and Design: RISC-V Edition*. The datapath I will be implementing is reminiscent of the following image taken from a lecture based on material from Berkeley's CS 61C class:
![The Complete Datapath for an RV32I CPU](images/rv32i-datapath.png)

## Roadmap
As the project progresses, changes will likely be made to the roadmap.

- [ ] Implement a complete single-cycle datapath.
    - [x] Implement register file.
    - [x] Test register file.
        - [x] Ensure x0 is hardwired to zero.
        - [x] Confirm writes to x0 are discarded.
        - [x] Write to all registers and confirm that the writes are realized.
        - [x] Confirm that writes do not occur when `we = 0`.
        - [x] Ensure that a write to one register does not modify any other registers.
        - [x] Ensure that reading a register that is to be written to returns the old value.
    - [x] Implement ALU.
        - [x] Determine appropriate ALU selector encoding.
    - [x] Test ALU.
    - [x] Implement immediate generator.
        - [x] Determine appropriate immediate selector encoding for different instruction formats.
    - [ ] Test immediate generator.
    - [ ] Implement and test decoder and control unit.
    - [ ] Implement and test branch comparator.
    - [ ] Implement and test memory unit.
    - [ ] Implement and test PC and instruction fetching.
    - [ ] Verify functionality against [`riscv-tests`](https://github.com/riscv-software-src/riscv-tests) suite.
- [ ] Extend to a traditional 5 stage pipeline datapath.