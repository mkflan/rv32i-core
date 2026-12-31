`default_nettype none 
`timescale 1ns/1ps

module tb_immgen;
    reg  [31:0] inst;
    reg  [2:0]  imm_sel;
    wire [31:0] imm_out;

    immgen dut(.inst(inst[31:7]), .imm_sel(imm_sel), .imm_out(imm_out));

    integer errors = 0;

    // Check if the immediate generated from the given instruction is correct.
    task check_gen(input [31:0] instruction, input [2:0] sel, input [31:0] expected); 
        begin
            inst = instruction; imm_sel = sel; 
            #1;

            if (imm_out !== expected) begin
                errors = errors + 1;
                $display("ERROR (t=%0t); got %h, expected %h from inst=%h, type=%h", $time, imm_out, expected, instruction, sel);
            end
        end
    endtask

    initial begin
        // Test 1: S-type immediate construction with positive 12-bit immediate: `sw x2, 0x452(x1)`
        check_gen(32'h4420A923, 3'b001, 32'h00000452);

        // Test 2: I-type immediate construction with positive 12-bit immediate: `addi x2, x1, 0x452`
        check_gen(32'h45208113, 3'b000, 32'h00000452);

        // Test 3: S-type immediate construction with negative immediate: `sw x2, -32(x1)`
        check_gen(32'hFE20A023, 3'b001, 32'hFFFFFFE0);

        // Test 4: I-type immediate construction with negative immediate: `addi x2, x1, -32`
        check_gen(32'hFE008113, 3'b000, 32'hFFFFFFE0);

        // Test 5: B-type immediate construction with positive immediate: `beq x1, x2, 0x0B58`
        check_gen(32'h34208CE3, 3'b010, 32'h00000B58);

        // Test 6: B-type immediate construction with negative immediate: `beq x1, x2, -3240`
        check_gen(32'hB4208C63, 3'b010, 32'hFFFFF358);

        // Output final result and exit simulation.
        $display("IMMEDIATE GENERATOR TESTS COMPLETE, with %0d errors", errors);  
        $finish;
    end
endmodule