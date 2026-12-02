// Mux.v : 8-bit 2:1 Multiplexer
module mux2to1_8 (
    input  wire [7:0] in0,   // Input 0
    input  wire [7:0] in1,   // Input 1
    input  wire       sel,   // Select signal
    output reg  [7:0] out    // Output
);

    always @(*) begin
        case (sel)
            1'b0: out = in0;   // When sel = 0, choose in0
            1'b1: out = in1;   // When sel = 1, choose in1
            default: out = 8'b0; // Safety net
        endcase
    end

endmodule
