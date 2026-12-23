`default_nettype none 
`timescale 1ns/1ps

module tb_alu;
    reg  [31:0] op1 = 0, op2 = 0;
    reg  [3:0]  sel = 0;
    wire [31:0] res;

    alu dut(.op1(op1), .op2(op2), .sel(sel), .res(res));

    integer errors = 0;

    // Carry out an ALU operation and ensure the result is as expected.
    task check_op(
        input [31:0] lhs, input [31:0] rhs, input [3:0] selector, input [31:0] expected
    );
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

        // Test 2: Ensure that overflow in addition retains only the lower 32 bits.
        check_op(32'hFFFFFFFF, 5, 4'b0000, 32'h00000004);

        // Test 3: Check subtraction.
        check_op(2, 1, 4'b1000, 1);

        // Test 4: Ensure that overflow in subtraction retains only the lower 32 bits.
        check_op(5, 6, 4'b1000, 32'hFFFFFFFF);

        // Test 5: Check bitwise OR.
        check_op(32'hABBCCDDE, 32'hEDDCCBBA, 4'b0110, 32'hEFFCCFFE);

        // Test 6: Check bitwise AND.
        check_op(32'hABBCCDDE, 32'hEDDCCBBA, 4'b0111, 32'hA99CC99A);

        // Test 7: Check bitwise XOR.
        check_op(32'hABBCCDDE, 32'hEDDCCBBA, 4'b0100, 32'h46600664);

        // Test 8: Ensure logical left shift only uses the lower 5 bits as the shift value.
        check_op(1, 32'hFFFFFFE4, 4'b0001, 32'h00000010);

        // Test 9: Ensure a logical left shift of 0 bits does not change the value.
        check_op(1, 32'hFFFFFFE0, 4'b0001, 1);

        // Test 10: Check a logical left shift of 31 bits.
        check_op(1, 32'hFFFFFFFF, 4'b0001, 32'h80000000);

        // Test 11: Ensure logical right shift only uses the lower 5 bits as the shift value.
        check_op(32'h00000010, 32'hFFFFFFE4, 4'b0101, 1);

        // Test 12: Ensure a logical right shift of 0 bits does not change the value.
        check_op(32'h00000010, 32'hFFFFFFE0, 4'b0101, 32'h00000010);

        // Test 13: Check a logical right shift of 31 bits.
        check_op(32'h80000000, 32'hFFFFFFFF, 4'b0101, 1);

        // Test 14: Ensure logical right shift does not preserve a set sign bit.
        check_op(32'h80000010, 32'hFFFFFFE4, 4'b0101, 32'h08000001);

        // Test 15: Ensure arithmetic right shift only uses the lower 5 bits as the shift value.
        check_op(32'h00000010, 32'hFFFFFFE4, 4'b1101, 1);

        // Test 16: Ensure arithmetic right shift preserves a set sign bit.
        check_op(32'h80000010, 32'hFFFFFFE4, 4'b1101, 32'hF8000001);

        // Test 17: Check an arithmetic right shift of 31 bits.
        check_op(32'h80000000, 32'hFFFFFFFF, 4'b1101, 32'hFFFFFFFF);

        // Test 18: Ensure an arithmetic right shift of 0 does not change the value.
        check_op(32'h00000010, 32'hFFFFFFE0, 4'b1101, 32'h00000010);
        check_op(32'h80000010, 32'hFFFFFFE0, 4'b1101, 32'h80000010);

        // Test 19: Ensure SLTU treats operands as unsigned.
        check_op(1, 32'h80000001, 4'b0011, 1);  // In unsigned representation, 1 < 0x80000001 but is greater than 0x80000001 in signed representation. 
        check_op(32'h80000001, 1, 4'b0011, 0);

        // Test 20: Check SLTU with equal operands.
        check_op(1, 1, 4'b0011, 0);

        // Test 21: Ensure SLT treats operands as signed.
        check_op(1, 32'h80000001, 4'b0010, 0);
        check_op(32'h80000001, 1, 4'b0010, 1);

        // Test 22: Check SLT with equal operands.
        check_op(1, 1, 4'b0010, 0);

        // Test 23: Ensure invalid selectors yield a result of 0. 
        // It is important to choose operands that won't result in a 0 for a supported selector as an invalid selector would be masked by an output of 0.
        check_op(32'hFFFFFFFB, 32'hFFFFFFFF, 4'b1001, 0);
        check_op(32'hFFFFFFFB, 32'hFFFFFFFF, 4'b1010, 0);
        check_op(32'hFFFFFFFB, 32'hFFFFFFFF, 4'b1011, 0);
        check_op(32'hFFFFFFFB, 32'hFFFFFFFF, 4'b1100, 0);
        check_op(32'hFFFFFFFB, 32'hFFFFFFFF, 4'b1110, 0);
        check_op(32'hFFFFFFFB, 32'hFFFFFFFF, 4'b1111, 0);

        // Output final result and exit simulation.
        $display("ALU TESTS COMPLETE, with %0d errors", errors);        
        $finish;
    end
endmodule