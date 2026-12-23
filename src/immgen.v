module immgen (
    input      [31:7] inst,    // Instruction bits without the seven opcode bits.
    input      [2:0] imm_sel,  // Selector field determining how to generate the immediate.
    output reg [31:0] imm_out  // The resulting immediate.
);
    always @(*) begin
        imm_out[31] = inst[31];  // The MSB of the instruction is always copied to the MSB of the immediate.
    
        case (imm_sel) 
            3'b000: imm_out[30:0] = {{20{inst[31]}}, inst[30:25], inst[24:21], inst[20]};                     // I-type
            3'b001: imm_out[30:0] = {{20{inst[31]}}, inst[30:25], inst[11:8], inst[7]};                       // S-type
            3'b010: imm_out[30:0] = {{19{inst[31]}}, inst[7], inst[30:25], inst[11:8], 1'b0};                 // B-type
            3'b011: imm_out[30:0] = {inst[30:20], inst[19:12], 12'b0};                                        // U-type
            3'b100: imm_out[30:0] = {{11{inst[31]}}, inst[19:12], inst[20], inst[30:25], inst[24:21], 1'b0};  // J-type
            default: imm_out = 32'b0;
        endcase
    end
endmodule