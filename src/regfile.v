module regfile(
  input          clk,       // Clock
  input  [4:0]   rs1,       // First source register index
  output [31:0]  rs1_data,  // Data read from rs1
  input  [4:0]   rs2,       // Second source register index
  output [31:0]  rs2_data,  // Data read from rs2
  input          we,        // Write-enable  
  input  [4:0]   rd,        // Destination register index
  input  [31:0]  rd_data    // Data to write to destination register
);
  reg [31:0] registers [0:31];

  // Sequential logic: write to rd only on positive clock edge.
  // Inside the `always @(...)` is the "sensitivity list" which are the conditions in which the code in the block will execute.
  always @(posedge clk) begin
    // The non-blocking assignment (<=) ensures that the assignment occurs after all values are set in this block.
    // In this case, there are no other value changes, so it does not matter as much, but this is crucial for more 
    // complicated components to prevent race conditions.
    if (we && rd != 5'd0) registers[rd] <= rd_data; 
  end

  // Combinational logic: for either, if the index is zero read out zero, otherwise the data in that register
  // Both synthesize to 2-to-1 multiplexers.
  assign rs1_data = (rs1 == 5'd0) ? 32'd0 : registers[rs1];
  assign rs2_data = (rs2 == 5'd0) ? 32'd0 : registers[rs2];
endmodule
