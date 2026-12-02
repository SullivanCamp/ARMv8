`timescale 1ns/1ps

module RegisterFile(
    output wire [63:0] BusA,      // Read port A output
    output wire [63:0] BusB,      // Read port B output
    input  wire [63:0] BusW,      // Write data input
    input  wire [4:0]  RA,        // Read address A
    input  wire [4:0]  RB,        // Read address B
    input  wire [4:0]  RW,        // Write address
    input  wire        RegWr,     // Register write enable
    input  wire        Clk        // Clock signal
);


    // Register array: 32 registers, each 64 bits wide
    reg [63:0] registers [0:31];

    integer i;
    initial begin
    	for (i = 0; i  < 32 ; i = i + 1) begin
		registers[i] = 64'h0;
	end
    end
    
    // Combinatorial read operations (blocking assignments)
    // Register 31 (XZR) always reads as 0
    assign BusA = (RA == 5'd31) ? 64'b0 : registers[RA];
    assign BusB = (RB == 5'd31) ? 64'b0 : registers[RB];
    
    // Sequential write operation (non-blocking assignment)
    always @(posedge Clk) begin
        // Only write if RegWr is enabled and not writing to register 31 (XZR)
        if (RegWr && (RW != 5'd31)) begin
            registers[RW] <= #3 BusW;  // 3-tick delay for write
        end
    end


endmodule


