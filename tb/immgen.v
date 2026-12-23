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
        // TODO

        // Output final result and exit simulation.
        $display("IMMEDIATE GENERATOR TESTS COMPLETE, with %0d errors", errors);  
        $finish;
    end
endmodule