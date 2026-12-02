//==============================================================
// 64-bit Arithmetic Logic Unit (ALU) for ARMv8 Datapath
//==============================================================


`define AND   4'b0000
`define OR    4'b0001
`define ADD   4'b0010
`define SUB   4'b0110
`define PassB 4'b0111


module ALU(
    output reg [63:0] BusW,
    input      [63:0] BusA,
    input      [63:0] BusB,
    input      [3:0]  ALUCtrl,
    output            Zero
);


    //==========================================================
    // Combinational ALU Logic
    //==========================================================
    always @(*) begin
        case (ALUCtrl)
            `AND:   BusW = BusA & BusB;      // Bitwise AND
            `OR:    BusW = BusA | BusB;      // Bitwise OR
            `ADD:   BusW = BusA + BusB;      // Addition
            `SUB:   BusW = BusA - BusB;      // Subtraction
            `PassB: BusW = BusB;             // Pass-through operand B
            default: BusW = 64'b0;           // Default to zero (no latches)
        endcase
    end


    //==========================================================
    // Zero Flag
    //==========================================================
    assign Zero = (BusW == 64'b0);


endmodule