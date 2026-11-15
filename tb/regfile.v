// Generate an error if an undeclared name is used in a port connection.
`default_nettype none 

// Define: 1) how long a unit, #1, should be; and 2) the precision, or step to round to.
`timescale 1ns/1ps

module tb_regfile;
    reg         clk = 0;
    reg  [4:0]  rs1 = 0, rs2 = 0, rd = 0;
    reg         we = 0;
    reg  [31:0] rd_data = 0;
    wire [31:0] rs1_data, rs2_data;

    // Connect DUT ports to the values we will modify in tests.
    regfile dut(.clk(clk), .rs1(rs1), .rs1_data(rs1_data), .rs2(rs2), .rs2_data(rs2_data), .we(we), .rd(rd), .rd_data(rd_data));

    // Invert the clock every 5 nanoseconds.
    always #5 clk = ~clk;

    reg [31:0] ref_regs [0:31];
    integer errors = 0;

    // Used for looping purposes.
    integer i;

    task write_reg(input [4:0] dest, input [31:0] dest_data);
        begin
            // Wait for (sleep until, essentially) the negedge before changing inputs to ensure the previous posedge's work is complete.    
            @(negedge clk);

            // At this point, the negedge has been reached. Here, we appropriately set `we`, `rd`, and `rd_data` 
            // before the posedge to ensure they are what we expect.
            we = 1; rd = dest; rd_data = dest_data;
            
            // Wait for the posedge before writing. In sequential logic, writes only happen on the posedge.
            @(posedge clk);

            // Update the proper register in our reference register set if that register isn't R0.
            if (dest != 0) ref_regs[dest] = dest_data;

            // Let nonblocking assignment settle.
            #1;
            
            // Wait until the negative clock edge to deassert write enable (set it to low) to prevent accidental writes at future posedge's.
            @(negedge clk); 
            we = 0; 
        end
    endtask

    // Check if the values in registers `src1` and `src2` match with the DUT's reading of the same registers.
    // This will check against our reference registers, so it must be used after `write` is called to ensure 
    // the reference register set properly reflects what we want to check.
    task check(input [4:0] src1, input [4:0] src2);
        // These are the values expected to be read from `src1` and `src2` respectively 
        reg [31:0] src1_out, src2_out;

        begin
            rs1 = src1; rs2 = src2; 
            #1;
            src1_out = (src1 == 0) ? 32'd0 : ref_regs[src1];
            src2_out = (src2 == 0) ? 32'd0 : ref_regs[src2];

            // In these two if blocks, the output values from the DUT (`rs1_data` and `rs2_data`) are compared to what is expected to be read from those registers.
            // The `!==` operator ensures that all types of value mismatches, including if any value is `x` (unknown) or `z` (high-impedance), are treated as failures and evaluate the branch.
            if (rs1_data !== src1_out) begin
                errors = errors + 1;
                $display("ERROR (t=%0t); rs1=%0d got %h, expected %h", $time, src1, rs1_data, src1_out);
            end

            if (rs2_data !== src2_out) begin
                errors = errors + 1;
                $display("ERROR (t=%0t): rs2=%0d got %h, expected %h", $time, src2, rs2_data, src1_out);
            end
        end
    endtask

    // Check all registers against the model.
    task check_all_regs; 
        integer r;
        for (r = 0; r < 32; r = r + 1) check(r, 31 - r);
    endtask

    // always @(posedge clk) begin
    //    $display("POSEDGE (t=%0t): we=%0d, rd=%h, rd_data=%h", $time, we, rd, rd_data);
    // end

    initial begin
        // Ensure all registere in the reference are zeroed to start.
        for (i = 0; i < 32; i = i + 1) ref_regs[i] = 32'd0; 

        // Test 1: Ensure x0 is zero.
        check(0, 0);

        // Test 2: Confirm writes to x0 are ignored.
        write_reg(0, 32'hFFFFFFFF);
        check(0, 0);

        // Test 3: Write unique values to each register and confirm the write occurred successfully.
        // Write the unique values.
        for (i = 1; i < 32; i = i + 1) write_reg(i, 32'hDEAD0000 + i);
        // Now, check that all registers are written to properly.
        check_all_regs;

        // Test 4: Confirm that writes do not occur when `we = 0`.
        @(negedge clk);          // Wait for the negedge.
        we = 0;                  // Ensure `we` is deasserted.
        rd = 5'd1;               // Let's just use x1 as the register we will try to write to. Based on test 3, x1's value in the reference should be xDEAD0001.
        rd_data = ~ref_regs[1];  // Ensure that the data we try to write is unique from what was already in `rd`. Because of this, we will blatantly know if a write occurred.
        @(posedge clk);          // Wait for the posedge.
        check(1, 1);             // Ensure the DUT sample did not change the value in `rd` by comparing to the unchanged model.
    
        // Test 5: Ensure that writing to a register doesn't impact other registers.
        write_reg(1,  32'hA1A2A3A4);  // Write a value to x1.
        check_all_regs;
        write_reg(16, 32'hB1B2B3B4);  // Write a value to x16.
        check_all_regs;
        write_reg(31, 32'hC1C2C3C4);  // Write a value to x31.
        check_all_regs;

        // Test 6: Read-during-Write, ensure a read returns the old value of a register if that register is also being written to.
        @(negedge clk);                          
        we = 1; rd = 5; rd_data = 32'hD1D2D3D4;  // Drive all values. Can't use the `write` task since it doesn't return until after the posedge.
        check(5, 5);                             // Ensure the DUT holds the register's old value.
        @(posedge clk); 
        ref_regs[rd] = rd_data;                  // Update the model accordingly.
        check(5, 5);                             // Ensure the model and DUT match post-write.
        @(negedge clk);
        we = 0;                                  // Deassert `we`.
        
        // Output final result and exit simulation.
        $display("REGFILE TESTS COMPLETE, with %0d errors", errors);        
        $finish;
    end
endmodule