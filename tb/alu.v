`default_nettype none 
`timescale 1ns/1ps

module tb_alu;
    reg  [31:0] op1 = 0, op2 = 0;
    reg  [3:0]  sel = 0;
    wire [31:0] res;

    alu dut(.op1(op1), .op2(op2), .sel(sel), .res(res));

    integer errors = 0;

    // Carry out an ALU operation and ensure the result is as expected.
    task check_op(input [31:0] lhs, input [31:0] rhs, input [3:0] selector, input [31:0] expected);
        begin
            op1 = lhs; op2 = rhs; sel = selector;
            #1; // Wait a bit to ensure DUT updates.

            if (res !== expected) begin
                errors = errors + 1;
                $display("ERROR (t=%0t); got %h, expected %h from lhs=%h, rhs=%h, selector=%h", $time, res, expected, lhs, rhs, selector);
            end
        end
    endtask

    initial begin
        // Test 1: Check addition.
        check_op(1, 1, 4'b0000, 2);

        // Test 2: Check subtraction.
        check_op(2, 1, 4'b1000, 1);

        // Output final result and exit simulation.
        $display("ALU TESTS COMPLETE, with %0d errors", errors);        
        $finish;
    end
endmodule