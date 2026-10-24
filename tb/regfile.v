`timescale 1ns/1ps

module tb_regfile;
    reg         clk = 0;
    reg  [4:0]  rs1 = 0, rs2 = 0, rd = 0;
    reg         we = 0;
    reg  [31:0] rd_data = 0;
    wire [31:0] rs1_data, rd2_data;

    regfile dut(.clk(clk), .rs1(rs1), .rs1_data(rs1_data), .rs2(rs2), .rs2_data(rs2_data), .we(we), .rd(rd), .rd_data(rd_data));

    // Invert the clock every 5 nanoseconds.
    always #5 clk = ~clk;

    reg [31:0] ref [0:31];
    integer errors = 0;

    task write(input [4:0] dest, input [31:0] dest_data);
        begin
            @(negedge clk);
            we = 1; rd = dest; rd_data = dest_data;
            @(posedge clk);
            if (dest != 0) ref[dest] = dest_data; // Update the proper register in our reference register set if that register isn't R0.
            #1 // Let nonblocking assignment settle
            
            // Wait until the negative clock edge to set write enable to low.
            @(negedge clk); 
            we = 0; 
        end
    endtask

    task check(input [4:0] src1, input [4:0] src2);
        // These are the values expected to be read from `src1` and `src2` respectively 
        reg [31:0] src1_out, src2_out;

        begin
            rs1 = src1; rs2 = src2; 
            #1;
            src1_out = (src1 == 0) ? 32'd0 : ref[src1];
            src2_out = (src2 == 0) ? 32'd0 : ref[src2];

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

    initial begin
        // Ensure all registere in the reference are zeroed to start.
        for (i = 0; i < 32; i = i + 1) ref[i] = 32'd0; 

        // Test 1: Ensure x0 is zero.
        check(0, 0);

        // Test 2: Confirm writes to x0 are ignored.
        write(0, 32'hFFFFFFFF);
        check(0, 0);

        // TODO: other tests and final output
    end
endmodule