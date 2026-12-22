module alu(
    // Neither operand is declared as signed here as only a couple instructions require that. 
    input      [31:0] op1,  // The first operand.
    input      [31:0] op2,  // The second operand.
    input      [3:0]  sel,  // The selector bits.
    output reg [31:0] res   // The resulting value of whatever operation is carried out. This is declared as `reg` to permit procedural assignment.
);
    // The ALU is a combinational logic component. An `always @(*)` block means the block is triggered
    // on the change of any input and the internal logic changes the output in every scenario. Thus, there
    // is no memory as characteristic of sequential logic: every path assigns something new to every output.
    always @(*) begin
        // To select the proper result based on the selector bits, we use a `case` statement which
        // synthesizes directly to a mux or decoder.
        case (sel) 
            4'b0000: res = op1 + op2;                    // ADD/ADDI
            4'b1000: res = op1 - op2;                    // SUB
            4'b0001: res = op1 << op2[4:0];              // SLL/SLLI; Only the lower 5 bits of `op2` specify the shift amount. This is a logical left shift, so vacated bits are filled with 0.
            4'b0010: res = $signed(op1) < $signed(op2);  // SLT/SLTI; This compares signed values, so both operands must be cast to a signed value to ensure Verilog does a signed comparison.
            4'b0011: res = op1 < op2;                    // SLTU/SLTIU
            4'b0100: res = op1 ^ op2;                    // XOR/XORI
            4'b0101: res = op1 >> op2[4:0];              // SRL/SRLI
            4'b1101: res = $signed(op1) >>> op2[4:0];    // SRA/SRAI; This is an arithmetic right shift, so it fills vacated bits with the sign bit. Thus, we must treat `op1` as signed and cast it on the left of the arithmetic right shift operator (`>>>`).
            4'b0110: res = op1 | op2;                    // OR/ORI
            4'b0111: res = op1 & op2;                    // AND/ANDI
            default: res = 0;
        endcase
    end
endmodule